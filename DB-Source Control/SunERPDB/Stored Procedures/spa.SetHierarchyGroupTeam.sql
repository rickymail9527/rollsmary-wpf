SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetHierarchyGroupTeam]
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

        DECLARE @sThisTable         VARCHAR(50) = 'HierarchyGroupTeam',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        DECLARE @vGroupTeam_DataSet TABLE (
            RowNum          INT IDENTITY(1, 1),
            RowID           BIGINT,
            [GUID]          VARCHAR(36),
            CName           NVARCHAR(100),
            EName           NVARCHAR(100),
            UpLvlTeamRID    BIGINT,
            -- [Level]         INT, -- 通過UpLvlTeamRID算出：when UpLvlTeamRID = 0 then Level = 1 else UpLevel + 1
            GroupRID        BIGINT, -- 綁定上層GroupTeam.GroupRID
            [Type]          VARCHAR(30),
            CompNo          VARCHAR(4000),
            OldRowID        BIGINT, -- DB保存的RowID，RecordState = U/D時，Get到的值不能為空
            OldGUID         VARCHAR(36),
            OldUpLvlTeamRID BIGINT,
            IsSetLvlTeam    CHAR(1), -- 上層設置為子層的下層（層級間有上下級關係，不能將上級設為下級的下級）
            -- RecStatus   CHAR(1),
            -- CrtBy       BIGINT,
            -- CrtDT       DATETIME2(7), -- 默認取系統時間
            UpdBy       BIGINT,
            -- UpdDT       DATETIME2(7), -- 默認取系統時間
            RecordState    CHAR(1) -- I/U/D
        );

        INSERT INTO @vGroupTeam_DataSet (
            RowID,
            [GUID],
            CName,
            EName,
            UpLvlTeamRID,
            -- [Level]
            GroupRID,
            [Type],
            CompNo,
            -- RecStatus,
            -- CrtBy,
            -- CrtDT, -- 默認取系統時間
            UpdBy,
            -- UpdDt, -- 默認取系統時間
            RecordState
        )
        SELECT  RowID           = T.tmp.value('@RowID',         'BIGINT'),
                [GUID]          = T.tmp.value('@GUID',          'VARCHAR(36)'),
                CName           = T.tmp.value('@CName',         'NVARCHAR(100)'),
                EName           = T.tmp.value('@EName',         'NVARCHAR(100)'),
                UpLvlTeamRID    = T.tmp.value('@UpLvlTeamRID',  'BIGINT'),
                -- [Level]         = T.tmp.value('@Level',         'INT'),
                GroupRID        = T.tmp.value('@GroupRID',      'BIGINT'),
                [Type]          = T.tmp.value('@Type',          'VARCHAR(30)'),
                CompNo          = T.tmp.value('@CompNo',        'VARCHAR(4000)'),
                -- RecStatus       = T.tmp.value('@RecStatus',     'CHAR(1)'),
                -- CrtBy           = T.tmp.value('@CrtBy',         'BIGINT'),
                -- CrtDT           = T.tmp.value('@CrtDT',         'DATETIME2(7)'),
                UpdBy           = T.tmp.value('@UpdBy',         'BIGINT'),
                -- UpdDT           = T.tmp.value('@UpdDT',         'DATETIME2(7)'),
                RecordState     = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        -- Checking
        ----------------------------------------------------------------------------------
        UPDATE tmp
        SET OldRowID = gt.RowID,
            OldGUID = CONVERT(VARCHAR(36), gt.[GUID]),
            OldUpLvlTeamRID = gt.UpLvlTeamRID,
            IsSetLvlTeam = (SELECT TOP(1) 'Y' FROM dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK) WHERE tmp.RecordState = 'U' AND gtl.TeamRID = tmp.UpLvlTeamRID AND gtl.UpLvlTeamRID = tmp.RowID AND gtl.RecStatus = 'A')
        FROM @vGroupTeam_DataSet tmp
        LEFT JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = tmp.RowID
        WHERE tmp.RecordState IN ('U', 'D');

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('U', 'D') AND tmp.OldRowID IS NOT NULL AND NULLIF(NULLIF(tmp.[GUID], ''), '00000000-0000-0000-0000-000000000000') IS NULL)
            SET @sErrMsg = N'GUID is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('U', 'D') AND tmp.[GUID] <> tmp.[OldGUID])
            SET @sErrMsg = N'組別信息已被修改';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.CName, '') = '')
            SET @sErrMsg = N'CName is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.[Type], '') = '')
            SET @sErrMsg = N'Type is invalid';

        --IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.EName, '') = '')
        --    SET @sErrMsg = N'EName is invalid';
        
        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.GroupRID, 0) <= 0 AND ISNULL(tmp.UpLvlTeamRID, 0) <= 0)
            SET @sErrMsg = N'Team.UpLvlTeamRID is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.UpLvlTeamRID, 0) <= 0 AND ISNULL(tmp.GroupRID, 0) <= 0 )
            SET @sErrMsg = N'Team.GroupRID is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp LEFT JOIN dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = tmp.GroupRID WHERE tmp.RecordState IN ('I', 'U') AND tmp.GroupRID > 0 AND g.RowID IS NULL)
            SET @sErrMsg = N'Team.GroupRID doesn''t exist';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp  WHERE tmp.RecordState IN ('U', 'D') AND ISNULL(tmp.RowID, 0) > 0 AND tmp.OldRowID IS NULL)
            SET @sErrMsg = N'Team.RowID doesn''t exist';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp LEFT JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = tmp.UpLvlTeamRID WHERE tmp.RecordState IN ('I', 'U') AND tmp.UpLvlTeamRID > 0 AND (gt.RowID IS NULL OR gt.RecStatus <> 'A' ))
            SET @sErrMsg = N'Team.UpLvlTeamRID doesn''t exist';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState = 'U' AND ISNULL(tmp.OldUpLvlTeamRID, 0) = 0 AND tmp.UpLvlTeamRID > 0)
            SET @sErrMsg = N'第一層級組別不能設為子組別';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp WHERE tmp.RecordState = 'U' AND ISNULL(tmp.IsSetLvlTeam, 'N') = 'Y')
            SET @sErrMsg = N'上層與組別有上下層關聯，不能直接調整上下層關係';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.GroupRID = tmp.GroupRID WHERE gt.RecStatus = 'A' AND gt.UpLvlTeamRID = 0 AND ((tmp.RecordState = 'I' AND ISNULL(tmp.UpLvlTeamRID, 0) <= 0) OR (tmp.RecordState = 'U' AND ISNULL(tmp.UpLvlTeamRID, 0) <= 0 AND tmp.RowID <> gt.RowID)))
            SET @sErrMsg = N'上層組別不能為空';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet tmp LEFT JOIN dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = tmp.GroupRID WHERE tmp.RecordState ='D' AND tmp.OldRowID IS NOT NULL AND tmp.OldUpLvlTeamRID = 0 AND (ISNULL(tmp.GroupRID, 0) <= 0 OR g.RecStatus = 'A'))
            SET @sErrMsg = N'第一層級組別不能刪除';
        ----------------------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END
            
            IF @sErrMsg IS NOT NULL AND @sErrMsg <> ''
                THROW 50001, @sErrMsg, 1;

            -- INSERT: RecordState = 'I'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroupTeam_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vGroupTeam_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vGroupTeam_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTable, @sRowID OUTPUT;

                        UPDATE @vGroupTeam_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END
            END

            INSERT INTO dbo.HierarchyGroupTeam (
                RowID,
                [GUID],
                CName,
                EName,
                UpLvlTeamRID,
                [Level],
                GroupRID,
                [Type],
                RecStatus,
                CrtBy,
                CrtDT,
                UpdBy,
                UpdDT
            )
            SELECT  tmp.RowID,
                    NEWID(),
                    tmp.CName,
                    ISNULL(tmp.EName, ''),
                    ISNULL(tmp.UpLvlTeamRID, 0),
                    [Level] = ISNULL(gt_lvl.[Level], 0) + 1,
                    GroupRID = ISNULL(gt_lvl.GroupRID, tmp.GroupRID),
                    UPPER(tmp.[Type]),
                    RecStatus = 'A',
                    CrtBy = tmp.UpdBy,
                    CrtDT = @sNow,
                    tmp.UpdBy,
                    UpdDT = @sNow
            FROM @vGroupTeam_DataSet tmp
            LEFT JOIN dbo.HierarchyGroupTeam gt_lvl WITH(NOLOCK) ON gt_lvl.RowID = tmp.UpLvlTeamRID
            WHERE tmp.RecordState = 'I';

            -- UPDATE： RecordState = 'U'
            ----------------------------------------------------------------------------------
            IF ISNULL(@sErrMsg, '') = '' AND EXISTS (SELECT 1 FROM @vGroupTeam_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE gt
                SET -- RowID           = tmp.RowID,
                    [GUID]          = NEWID(),
                    CName           = tmp.CName,
                    EName           = ISNULL(tmp.EName, ''),
                    UpLvlTeamRID    = ISNULL(tmp.UpLvlTeamRID, 0),
                    [Level]         = ISNULL(gt_lvl.[Level], 0) + 1,
                    GroupRID        = IIF(ISNULL(gt_lvl.[Level], 0) + 1 = 1, tmp.GroupRID, ISNULL(gt_lvl.GroupRID, tmp.GroupRID)), -- 第一層不能換組織
                    [Type]          = UPPER(tmp.[Type]),
                    -- RecStatus       = tmp.RecStatus,
                    -- CrtBy           = tmp.CrtBy,
                    -- CrtDT           = tmp.CrtDT,
                    UpdBy           = tmp.UpdBy,
                    UpdDT           = @sNow
                FROM dbo.HierarchyGroupTeam gt
                INNER JOIN @vGroupTeam_DataSet tmp ON tmp.RowID = gt.RowID
                LEFT JOIN dbo.HierarchyGroupTeam gt_lvl WITH(NOLOCK) ON gt_lvl.RowID = tmp.UpLvlTeamRID
                WHERE tmp.RecordState = 'U';
            END

            -- DELETE： RecordState = 'D'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroupTeam_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE gt
                SET -- RowID           = tmp.RowID,
                    [GUID]          = NEWID(),
                    -- CName           = tmp.CName,
                    -- EName           = ISNULL(tmp.EName, 0),
                    -- UpLvlTeamRID    = ISNULL(tmp.UpLvlTeamRID, 0),
                    -- [Level]         = ISNULL(lvl.[Level], 0) + 1,
                    -- GroupRID        = ISNULL(lvl.GroupRID, tmp.GroupRID),
                    -- [Type]          = tmp.[Type],
                    RecStatus       = 'T',
                    -- CrtBy           = tmp.CrtBy,
                    -- CrtDT           = tmp.CrtDT,
                    UpdBy           = tmp.UpdBy,
                    UpdDT           = @sNow
                FROM dbo.HierarchyGroupTeam gt
                INNER JOIN @vGroupTeam_DataSet tmp ON tmp.RowID = gt.RowID
                WHERE tmp.RecordState = 'D';
            END
            
            -- Update 父組別下的所有子組別
            ----------------------------------------------------------------------------------
            ;WITH tUpLvlGroupTeam AS ( -- 父組別下的所有子組別
                SELECT CurLvlTeamRID = tmp.RowID, gt.RowID, gt.[Level], gt.GroupRID, gt.RecStatus, gt.UpdBy
                FROM dbo.HierarchyGroupTeam gt WITH(NOLOCK)
                INNER JOIN @vGroupTeam_DataSet tmp ON tmp.RowID = gt.RowID
                UNION ALL
                SELECT gt_lvl.CurLvlTeamRID, gt.RowID, [Level] = gt_lvl.[Level] + 1, gt_lvl.GroupRID, gt_lvl.RecStatus, gt_lvl.UpdBy
                FROM tUpLvlGroupTeam gt_lvl -- 父組別
                INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.UpLvlTeamRID = gt_lvl.RowID AND gt.RecStatus = 'A' -- 子組別
            )

            SELECT  RowID,
                    [Level],
                    GroupRID,
                    RecStatus,
                    UpdBy 
            INTO #vUpLvlTeam_DataSet
            FROM (
                SELECT  RowNum = ROW_NUMBER() OVER (PARTITION BY RowID ORDER BY RecStatus DESC, CurLvlTeamRID ASC), -- 每一組數據，優先級排序，狀態T的優先級高于A
                        CurLvlTeamRID, -- 當前所在層
                        RowID,
                        [Level],
                        GroupRID,
                        RecStatus,
                        UpdBy
                FROM tUpLvlGroupTeam
            ) tmp WHERE tmp.RowNum = 1; -- 選擇每一組數據的第一條（同一組數據，狀態有A、T，選擇T）

            UPDATE gt
            SET [GUID]      = NEWID(),
                [Level]     = gt_lvl.[Level],
                GroupRID    = gt_lvl.GroupRID,
                RecStatus   = gt_lvl.RecStatus,
                UpdBy       = gt_lvl.UpdBy,
                UpdDT       = @sNow
            FROM dbo.HierarchyGroupTeam gt
            INNER JOIN #vUpLvlTeam_DataSet gt_lvl ON gt_lvl.RowID = gt.RowID;
            
            -- Write Group Team Company
            ----------------------------------------------------------------------------------
            DECLARE @sTeamRID BIGINT,
                    @sUpdBy BIGINT,
                    @vXML   XML;

            DECLARE @vGroupTeamCompany_DataSet TABLE (
                TeamRID     BIGINT,
                CompNo      INT,
                UpdBy       BIGINT,
                RecordState CHAR(1)
            );

            SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY RowID),
                    RowID,
                    UpdBy,
                    CompNoXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(ISNULL(CompNo, ''), ',', '</Record><Record>') + '</Record></DataSet>')
            INTO #vGroupTeamCompany_DataSet
            FROM @vGroupTeam_DataSet 
            WHERE RecordState IN ('I', 'U');

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM #vGroupTeamCompany_DataSet);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SELECT  @sTeamRID = RowID, 
                        @sUpdBy = UpdBy, 
                        @vXML = CompNoXML 
                FROM #vGroupTeamCompany_DataSet 
                WHERE RowNum = @sRuningIndex;

                INSERT INTO @vGroupTeamCompany_DataSet (
                    TeamRID,
                    CompNo,
                    UpdBy,
                    RecordState
                )
                SELECT TeamRID = @sTeamRID, -- 用來刪除舊的場館，再Insert新的場館
                       CompNo = 0,
                       UpdBy = @sUpdBy,
                       RecordState = 'D'
                UNION
                SELECT TeamRID = @sTeamRID,
                       CompNo = tmp.CompNo,
                       UpdBy = @sUpdBy,
                       RecordState = 'I'
                FROM (
                    SELECT CompNo = T.tmp.value('.', 'INT') 
                    FROM @vXML.nodes('DataSet/Record') T(tmp)
                ) tmp WHERE ISNULL(CompNo, 0) > 0 GROUP BY tmp.CompNo;

                SET @sRuningIndex = @sRuningIndex + 1;
            END

            SET @vXML = (SELECT * FROM @vGroupTeamCompany_DataSet FOR XML RAW('Record'), ROOT('DataSet'));
            
            EXEC spa.SetHierarchyGroupTeamCompany  @pXML          = @vXML,
                                                   @pMainCompNo   = @pMainCompNo,
                                                   @pReturnResult = 'N',
                                                   @pTestMode     = 0,
                                                   @pErrCode      = @sErrCode OUTPUT,
                                                   @pErrMsg       = @sErrMsg OUTPUT;
            
             IF @sErrMsg IS NOT NULL AND @sErrMsg != ''
                THROW 50001, @sErrMsg, 1;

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
                SELECT RowID FROM @vGroupTeam_DataSet;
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

        IF OBJECT_ID('tempdb..#vUpLvlTeam_DataSet') IS NOT NULL
            DROP TABLE #vUpLvlTeam_DataSet;

        IF OBJECT_ID('tempdb..#vGroupTeamCompany_DataSet') IS NOT NULL
            DROP TABLE #vGroupTeamCompany_DataSet;
    END
GO
