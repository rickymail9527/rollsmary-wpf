SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetHierarchyGroupTeamLevel]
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

        DECLARE @sThisTable         VARCHAR(50) = 'HierarchyGroupTeamLevel',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        DECLARE @vGroupTeamLevel_DataSet TABLE (
            RowNum          INT IDENTITY(1, 1),
            RowID           BIGINT,
            TeamRID         BIGINT,
            UpLvlTeamRID    BIGINT,
            [Level]         INT,
            GroupRID        BIGINT,
            -- RecStatus       CHAR(1),
            UpdBy           BIGINT,
            -- UpdDT           DATETIME2(7)
            RecordState    CHAR(1) -- I/D
        );

        INSERT INTO @vGroupTeamLevel_DataSet (
            TeamRID,
            UpLvlTeamRID,
            [Level],
            GroupRID,
            UpdBy,
            RecordState
        )
        SELECT  TeamRID         = T.tmp.value('@TeamRID',       'BIGINT'),
                UpLvlTeamRID    = T.tmp.value('@UpLvlTeamRID',  'BIGINT'),
                [Level]         = T.tmp.value('@Level',         'INT'),
                GroupRID        = T.tmp.value('@GroupRID',       'BIGINT'),
                UpdBy           = T.tmp.value('@UpdBy',         'BIGINT'),
                RecordState     = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);
        
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF EXISTS (SELECT 1 FROM @vGroupTeamLevel_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vGroupTeamLevel_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vGroupTeamLevel_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID 10, @sThisTable, @sRowID OUTPUT;

                        UPDATE @vGroupTeamLevel_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END
            END

            -- Delete Old Group Team Level Mapping
            ----------------------------------------------------------------------------------
            ;WITH tTeam AS (
                SELECT  TeamRID, 
                        UpdBy 
                FROM @vGroupTeamLevel_DataSet 
                GROUP BY TeamRID, UpdBy
            )

            UPDATE gtl
            SET RecStatus = 'T',
                UpdBy = t.UpdBy,
                UpdDT = @sNow
            FROM dbo.HierarchyGroupTeamLevel gtl
            INNER JOIN tTeam t ON t.TeamRID = gtl.TeamRID;

            -- INSERT: 
            ----------------------------------------------------------------------------------
            INSERT INTO dbo.HierarchyGroupTeamLevel (
                RowID,
                TeamRID,
                UpLvlTeamRID,
                [Level],
                GroupRID,
                RecStatus,
                UpdBy,
                UpdDT
            )
            SELECT  RowID,
                    TeamRID,
                    UpLvlTeamRID,
                    [Level],
                    GroupRID,
                    RecStatus = 'A',
                    UpdBy,
                    UpdDT = @sNow
            FROM @vGroupTeamLevel_DataSet 
            WHERE RecordState = 'I';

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
                SELECT RowID FROM @vGroupTeamLevel_DataSet;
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
