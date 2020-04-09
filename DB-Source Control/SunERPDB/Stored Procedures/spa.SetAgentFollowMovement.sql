SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentFollowMovement]
    @pXML           XML,
    @pMainCompNo    INT,
    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pReturnResult  CHAR(1) = 'N',
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        -------------------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(RowID BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg  = NULL;
        
        DECLARE @sThisTableName  VARCHAR(50)  = 'AgentFollowMovement' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vAgentFollowMovement_DataSet TABLE(
            RowNum              INT,
            RowID               BIGINT,
            DeptRID             BIGINT,
            ExportPDFVersion    VARCHAR(20),
            ExportPDFDate       DATETIME2(7),
            ExportPDFBy         BIGINT,
            RecStatus           CHAR(1),
            ApproveStatus       CHAR(1),
            CrtBy               BIGINT,
            CrtDt               DATETIME2(7),
            UpdBy               BIGINT,
            UpdDt               DATETIME2(7),
            RecordState         CHAR(1)
        );
        
        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollowMovement_DataSet(
                RowNum,
                RowID,
                DeptRID,
                ExportPDFVersion,
                ExportPDFDate,
                ExportPDFBy,
                RecStatus,
                ApproveStatus,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt,
                RecordState
            )
            SELECT RowNum           = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@RowID', 'BIGINT')),
                   RowID            = T.tmp.value('@RowID',             'BIGINT'),
                   DeptRID          = T.tmp.value('@DeptRID',           'BIGINT'),
                   ExportPDFVersion = T.tmp.value('@ExportPDFVersion',  'VARCHAR(20)'),
                   ExportPDFDate    = T.tmp.value('@ExportPDFDate',     'DATETIME2(7)'),
                   ExportPDFBy      = T.tmp.value('@ExportPDFBy',       'BIGINT'),
                   RecStatus        = T.tmp.value('@RecStatus',         'CHAR(1)'),
                   ApproveStatus    = T.tmp.value('@ApproveStatus',     'CHAR(1)'),
                   CrtBy            = T.tmp.value('@CrtBy',             'BIGINT'),
                   CrtDt            = @sNow,
                   UpdBy            = T.tmp.value('@UpdBy',             'BIGINT'),
                   UpdDt            = @sNow,
                   RecordState      = T.tmp.value('@RecordState',       'CHAR(1)')   
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;
        
        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid => update
        UPDATE @vAgentFollowMovement_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0, 'I', 'U') WHERE NULLIF(RecordState, '') IS NULL;
        
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            -- Insert
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM @vAgentFollowMovement_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                        UPDATE @vAgentFollowMovement_DataSet
                        SET    RowID = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.AgentFollowMovement(
                    RowID,
                    DeptRID,
                    ExportPDFVersion,
                    ExportPDFDate,
                    ExportPDFBy,
                    RecStatus,
                    ApproveStatus,
                    [Status],
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                )
                SELECT 
                    RowID,
                    DeptRID,
                    ExportPDFVersion,
                    ExportPDFDate,
                    ExportPDFBy,
                    RecStatus,
                    ApproveStatus,
                    [Status] = 'A',
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                FROM @vAgentFollowMovement_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE afm
                SET DeptRID          = vafm.DeptRID,
                    ExportPDFVersion = vafm.ExportPDFVersion,
                    ExportPDFDate    = vafm.ExportPDFDate,
                    ExportPDFBy      = vafm.ExportPDFBy,
                    RecStatus        = vafm.RecStatus,
                    ApproveStatus    = vafm.ApproveStatus,
                    UpdBy            = vafm.UpdBy,
                    UpdDt            = vafm.UpdDt
                FROM dbo.AgentFollowMovement afm
                INNER JOIN @vAgentFollowMovement_DataSet vafm ON vafm.RowID = afm.RowID
                WHERE vafm.RecordState = 'U';
            END;

            -- Delete
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE afm
                SET [Status]        = 'T',
                    UpdBy           = vafm.UpdBy,
                    UpdDt           = vafm.UpdDt
                FROM dbo.AgentFollowMovement afm
                INNER JOIN @vAgentFollowMovement_DataSet vafm ON vafm.RowID = afm.RowID
                WHERE afm.[Status] = 'A' AND vafm.RecordState = 'D';
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK
                ELSE
                    COMMIT;
            END;
            
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vAgentFollowMovement_DataSet;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum          INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;
                
            IF NULLIF(@pErrMsg, '') IS NULL
            BEGIN
                IF @sBeginTranCount = 0
                    SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
                ELSE
                    SET @pErrMsg = @sCatchErrorMessage;
			END;

            IF @sBeginTranCount = 0 AND @xstate <> 0
            BEGIN
                ROLLBACK;
            END;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    END;
GO
