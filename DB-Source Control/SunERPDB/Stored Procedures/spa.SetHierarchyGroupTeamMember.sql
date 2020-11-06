SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetHierarchyGroupTeamMember]
    @pXML           XML,
    @pMainCompNo    INT,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
        -- DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);
        -- SELECT * FROM @vResult;
        -----------------------------------------------------------

        DECLARE @sThisTable         VARCHAR(50) = 'HierarchyGroupTeamMember',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
        
        DECLARE @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        DECLARE @sUsrName           NVARCHAR(100);

        DECLARE @vGroupTeamMember_DataSet TABLE (
            RowNum      INT IDENTITY(1, 1),
            RowID       BIGINT,
            TeamRID     BIGINT,
            UserRID     BIGINT,
            [Role]      VARCHAR(30),
            -- RecStatus   CHAR(1),
            -- CrtBy       BIGINT,
            -- CrtDT       DATETIME2(7), -- 默認取系統時間
            UpdBy       BIGINT,
            -- UpdDT       DATETIME2(7), -- 默認取系統時間
            RecordState CHAR(1) -- I/U/D
        );

        INSERT INTO @vGroupTeamMember_DataSet (
            RowID,
            TeamRID,
            UserRID,
            [Role],
            -- RecStatus,
            -- CrtBy,
            -- CrtDT, -- 默認取系統時間
            UpdBy,
            -- UpdDT, -- 默認取系統時間
            RecordState
        )
        SELECT  RowID       = T.tmp.value('@RowID',         'BIGINT'),
                TeamRID     = T.tmp.value('@TeamRID',       'BIGINT'),
                UserRID     = T.tmp.value('@UserRID',       'BIGINT'),
                [Role]      = T.tmp.value('@Role',          'VARCHAR(30)'),
                -- RecStatus   = T.tmp.value('@RecStatus',     'CHAR(1)'),
                -- CrtBy       = T.tmp.value('@CrtBy',         'BIGINT'),
                -- CrtDT       = T.tmp.value('@CrtDT',         'DATETIME2(7)'),
                UpdBy       = T.tmp.value('@UpdBy',         'BIGINT'),
                -- UpdDT       = T.tmp.value('@UpdDT',         'DATETIME2(7)'),
                RecordState = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        -- Checking
        ----------------------------------------------------------------------------------
        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE ISNULL(TeamRID, 0) <= 0 AND RecordState IN ('I', 'U'))
            SET @sErrMsg = N'TeamRID is invalid!';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE ISNULL(UserRID, 0) <= 0 AND RecordState IN ('I', 'U'))
            SET @sErrMsg = N'UserRID is invalid!';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE RecordState IN ('I', 'U') GROUP BY UserRID, TeamRID HAVING COUNT(1) > 1)
            SET @sErrMsg = N'Repeat UserRID';

        IF @sErrMsg IS NULL 
        BEGIN
            SET @sUsrName = (
                SELECT TOP(1) UserName = CONCAT(mu.wUsrId, ' - ', ISNULL(mu.wCName, ''), IIF(ISNULL(mu.wName, '') = '', '', CONCAT('(', mu.wName, ')')))
                FROM @vGroupTeamMember_DataSet tmp 
                INNER JOIN dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = tmp.TeamRID AND gtm.UserRID = tmp.UserRID
                INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = gtm.UserRID
                WHERE gtm.RecStatus = 'A'
                    AND (tmp.RecordState = 'I' OR (tmp.RecordState = 'U' AND tmp.RowID <> gtm.RowID)) -- 新增、修改，不能添加多個重複的成員
            );

            IF ISNULL(@sUsrName, '') != ''
                SET @sErrMsg = CONCAT(N'成員「', @sUsrName, N'」已存在，不能重複添加')
        END

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet tmp LEFT JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = tmp.TeamRID WHERE gt.RowID IS NULL AND tmp.RecordState IN ('I', 'U'))
            SET @sErrMsg = N'TeamRID doesn''t exist';
        ----------------------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @sErrMsg IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            -- INSERT: RecordState = 'I'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vGroupTeamMember_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTable, @sRowID OUTPUT;

                        UPDATE @vGroupTeamMember_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END
            END

            INSERT INTO dbo.HierarchyGroupTeamMember (
                RowID,
                TeamRID,
                UserRID,
                [Role],
                RecStatus,
                CrtBy,
                CrtDT,
                UpdBy,
                UpdDT
            )
            SELECT  RowID,
                    TeamRID,
                    UserRID,
                    [Role] = ISNULL([Role], 'MEMBER'),
                    RecStatus = 'A',
                    CrtBy = UpdBy,
                    CrtDT = @sNow,
                    UpdBy,
                    UpdDT = @sNow
            FROM @vGroupTeamMember_DataSet 
            WHERE RecordState = 'I';


            -- UPDATE： RecordState = 'U'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE gtm
                SET --RowID       = tmp.RowID,
                    TeamRID     = tmp.TeamRID,
                    UserRID     = tmp.UserRID,
                    [Role]      = ISNULL(tmp.[Role], gtm.[Role]),
                    -- RecStatus   = tmp.RecStatus,
                    -- CrtBy       = tmp.CrtBy,
                    -- CrtDT       = tmp.CrtDT,
                    UpdBy       = tmp.UpdBy,
                    UpdDT       = @sNow
                FROM dbo.HierarchyGroupTeamMember gtm
                INNER JOIN @vGroupTeamMember_DataSet tmp ON tmp.RowID = gtm.RowID
                WHERE tmp.RecordState = 'U';
            END

            -- DELETE： RecordState = 'D'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroupTeamMember_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE gtm
                SET -- RowID       = tmp.RowID,
                    -- TeamRID     = tmp.TeamRID,
                    -- UserRID     = tmp.UserRID,
                    -- [Role]      = ISNULL(tmp.[Role], ctm.[Role]),
                    RecStatus   = 'T',
                    -- CrtBy       = tmp.CrtBy,
                    -- CrtDT       = tmp.CrtDT,
                    UpdBy       = tmp.UpdBy,
                    UpdDT       = @sNow
                FROM dbo.HierarchyGroupTeamMember gtm
                INNER JOIN @vGroupTeamMember_DataSet tmp ON tmp.RowID = gtm.RowID
                WHERE tmp.RecordState = 'D';
            END

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE
                    COMMIT TRAN;
            END

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vGroupTeamMember_DataSet;
            ----------------------------------------------------------------------------------
        END TRY
        BEGIN CATCH
            DECLARE @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sCatchErrorCode    INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, 'DB', 'ERROR', @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH
    END
GO
