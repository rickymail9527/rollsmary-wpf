SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spa].[SetTurnoverTranBetHist]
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
        SET @pErrMsg = NULL;
        
        DECLARE @sThisTableName  VARCHAR(50)  = 'TurnoverTranBetHist' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = GETDATE();

        CREATE TABLE #vTurnoverTranBetHist_DataSet (
            RowNum             INT,
            RowID              BIGINT,
            ImportRID          BIGINT,
            RouteSessionID     VARCHAR(50),
            TranDt             DATETIME2(7),
            BetAmt             NUMERIC(18, 4),
            Result             VARCHAR(10),
            [Status]           CHAR(1),
            CrtDt              DATETIME2(7),
            UpdDt              DATETIME2(7),
            RecordState        CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO #vTurnoverTranBetHist_DataSet(
                RowNum,
                RowID,
                ImportRID,
                RouteSessionID,
                TranDt,
                BetAmt,
                Result,
                [Status],
                CrtDt,
                UpdDt
            )
            SELECT RowNum = ROW_NUMBER() OVER (ORDER BY tmp.ImportRID),
                   tmp.*
            FROM ( SELECT  RowID          = T.tmp.value('@RowID',            'BIGINT'),
                           ImportRID      = T.tmp.value('@ImportRID',        'BIGINT'),
                           RouteSessionID = T.tmp.value('@RouteSessionID',   'VARCHAR(50)'),
                           TranDt         = T.tmp.value('@TranDt',           'DATETIME2(7)'),
                           BetAmt         = T.tmp.value('@BetAmt',           'NUMERIC(18, 4)'),
                           Result         = T.tmp.value('@Result',           'VARCHAR(10)'),
                           [Status]       = T.tmp.value('@Status',           'CHAR(1)'),
                           CrtDt          = @sNow,
                           UpdDt          = @sNow
                    FROM @pXML.nodes('/DataSet/Record') T(tmp)
            ) tmp;
        END;
        
        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid + Status = 'N' => update
        -- 如果"有"傳rowid + Status = 'C' => delete
        UPDATE #vTurnoverTranBetHist_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0 AND [Status] = 'N', 'I', IIF([Status] = 'C', 'D', 'U')) WHERE ISNULL([Status], '') IN ('C', 'N');
        
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
                BEGIN TRAN
            END

            -- Insert
            IF EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM #vTurnoverTranBetHist_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                        UPDATE #vTurnoverTranBetHist_DataSet
                        SET    RowID = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.TurnoverTranBetHist(
                    RowID, 
                    ImportRID, 
                    RouteSessionID, 
                    TranDt, 
                    BetAmt, 
                    Result,
                    CrtDt, 
                    UpdDt, 
                    [Status]
                )
                SELECT
                    RowID, 
                    ImportRID, 
                    RouteSessionID, 
                    TranDt, 
                    BetAmt, 
                    UPPER(Result),
                    CrtDt, 
                    UpdDt, 
                    [Status] = 'A'
                FROM #vTurnoverTranBetHist_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE ttb
                SET ImportRID      = vttb.ImportRID,
                    RouteSessionID = vttb.RouteSessionID,
                    TranDt         = vttb.TranDt,
                    BetAmt         = vttb.BetAmt,
                    Result         = UPPER(vttb.Result),
                    UpdDt          = vttb.UpdDt
                FROM dbo.TurnoverTranBetHist ttb
                INNER JOIN #vTurnoverTranBetHist_DataSet vttb ON vttb.RowID = ttb.RowID
                WHERE ttb.[Status] = 'A' AND vttb.RecordState = 'U';
            END;
            
            -- Delete
            IF EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE ttb
                SET [Status]       = 'T',
                    UpdDt          = vttb.UpdDt
                FROM dbo.TurnoverTranBetHist ttb
                INNER JOIN #vTurnoverTranBetHist_DataSet vttb ON vttb.RowID = ttb.RowID
                WHERE ttb.[Status] = 'A' AND vttb.RecordState = 'D';
            END;

            -- 統計投注額、輸贏數
            DECLARE @vXML XML;
            SET @vXML = ( SELECT DISTINCT SessionID = RouteSessionID FROM #vTurnoverTranBetHist_DataSet WHERE NULLIF(RouteSessionID, '') IS NOT NULL FOR XML RAW('Record'), ROOT('DataSet'));
            IF @vXML IS NOT NULL
                EXEC util.RecalTurnoverTranAmt @vXML;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK
                ELSE
                    COMMIT;
            END;

            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vTurnoverTranBetHist_DataSet;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate INT ,
                    @sProcedureName VARCHAR(100) ,
                    @sRtnCodeLog INT ,
                    @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

            IF NULLIF(@pErrMsg, '') IS NULL
                SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND @xstate <> 0
            BEGIN
                ROLLBACK;
            END;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        IF OBJECT_ID('tempdb..#vTurnoverTranBetHist_DataSet') IS NOT NULL
            DROP TABLE #vTurnoverTranBetHist_DataSet;
    END;
    
GO
