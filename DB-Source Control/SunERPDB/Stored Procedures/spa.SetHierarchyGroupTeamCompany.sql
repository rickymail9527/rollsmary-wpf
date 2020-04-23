SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetHierarchyGroupTeamCompany]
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

        DECLARE @sThisTable         VARCHAR(50) = 'HierarchyGroupTeamCompany',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        DECLARE @vGroupTeamCompany_DataSet TABLE (
            RowNum      INT IDENTITY(1, 1),
            RowID       BIGINT,
            TeamRID     BIGINT,
            CompNo      INT,
            -- RecStatus   CHAR(1),
            UpdBy       BIGINT,
            -- UpdDT       DATETIME2(7),
            RecordState    CHAR(1) -- I/D
        );

        INSERT INTO @vGroupTeamCompany_DataSet (
            RowID,
            TeamRID,
            CompNo,
            -- RecStatus,
            UpdBy,
            -- UpdDT,
            RecordState
        )
        SELECT  RowID       = T.tmp.value('@RowID',         'BIGINT'),
                TeamRID     = T.tmp.value('@TeamRID',       'BIGINT'),
                CompNo      = T.tmp.value('@CompNo',        'INT'),
                -- RecStatus   = T.tmp.value('@RecStatus',     'CHAR(1)'),
                UpdBy       = T.tmp.value('@UpdBy',         'BIGINT'),
                -- UpdDT       = T.tmp.value('@UpdDT',         'DATETIME2(7)'),
                RecordState = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF EXISTS (SELECT 1 FROM @vGroupTeamCompany_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vGroupTeamCompany_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vGroupTeamCompany_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID 10, @sThisTable, @sRowID OUTPUT;

                        UPDATE @vGroupTeamCompany_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END
            END

            -- Delete: TeamRID
            ----------------------------------------------------------------------------------
            ;WITH tTeam AS (
                SELECT TeamRID, UpdBy FROM @vGroupTeamCompany_DataSet GROUP BY TeamRID, UpdBy
            )

            UPDATE gtc
            SET RecStatus   = 'T',
                UpdBy       = t.UpdBy,
                UpdDT       = @sNow
            FROM dbo.HierarchyGroupTeamCompany gtc
            INNER JOIN tTeam t ON t.TeamRID = gtc.TeamRID;

            -- INSERT: 
            ----------------------------------------------------------------------------------
            INSERT INTO dbo.HierarchyGroupTeamCompany (
                RowID,
                TeamRID,
                CompNo,
                RecStatus,
                UpdBy,
                UpdDT
            )
            SELECT  RowID,
                    TeamRID,
                    CompNo,
                    RecStatus = 'A',
                    UpdBy,
                    UpdDT = @sNow
            FROM @vGroupTeamCompany_DataSet
            WHERE RecordState = 'I' AND CompNo > 0;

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
                SELECT RowID FROM @vGroupTeamCompany_DataSet;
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
