SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[ROUTE_SetTurnoverTranBetHist]
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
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
        
        DECLARE @vNow DATETIME2(7) = GETDATE();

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
            UpdDt              DATETIME2(7)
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
            SELECT RowNum = ROW_NUMBER() OVER (PARTITION BY tmp.ImportRID ORDER BY tmp.TranDt DESC),
                   * 
            FROM (
                SELECT RowID          = T.tmp.value('@RowID',             'BIGINT'), 
                       ImportRID      = T.tmp.value('@wImportRID',        'BIGINT'),
                       RouteSessionID = T.tmp.value('@wRouteSessionID',   'VARCHAR(50)'),
                       TranDt         = T.tmp.value('@wTranDt',           'DATETIME2(7)'),
                       BetAmt         = T.tmp.value('@wBetAmt',           'NUMERIC(18, 4)'),
                       Result         = T.tmp.value('@wResult',           'VARCHAR(10)'),
                       [Status]       = T.tmp.value('@wStatus',           'CHAR(1)'),
                       CrtDt          = @vNow,
                       UpdDt          = @vNow
                FROM @pXML.nodes('/DataSet/Record') T(tmp)
            ) tmp;

            -- 同一條投注記錄，只取時間最大的那一條
            DELETE FROM #vTurnoverTranBetHist_DataSet WHERE RowNum > 1;
        END;

        ----------------------------------Checking-----------------------------------
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE [Status] IS NULL OR [Status] NOT IN ('N', 'C')) -- N --> normal, C --> cancel
            SET @pErrMsg = 'Status is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE ISNULL(ImportRID, 0) <= 0)
            SET @pErrMsg = 'ImportRID is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE [Status] = 'N' AND NULLIF(RouteSessionID, '') IS NULL)
            SET @pErrMsg = 'RouteSessionID is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE [Status] = 'N' AND NULLIF(TranDt, '0001-01-01') IS NULL)
            SET @pErrMsg = 'TranDt is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE [Status] = 'N' AND ISNULL(BetAmt, 0) <= 0)
            SET @pErrMsg = 'BetAmt is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet WHERE [Status] = 'N' AND ISNULL(Result, '') NOT IN ('WIN', 'LOSS', 'TIE')) -- 輸/贏/和
            SET @pErrMsg = 'Result is invalid.';
        --------------------------------END Checking---------------------------------
        
        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vTurnoverTranBetHist_DataSet)
        BEGIN
            UPDATE vttb
            SET RowID     = ISNULL(ttb.RowID, 0),
                CrtDt    = ISNULL(ttb.CrtDt, vttb.CrtDt)
            FROM #vTurnoverTranBetHist_DataSet vttb
            LEFT JOIN dbo.TurnoverTranBetHist ttb ON ttb.ImportRID = vttb.ImportRID AND ttb.[Status] = 'A'
            
            DECLARE @vXML XML;
            SET @vXML = (SELECT * FROM #vTurnoverTranBetHist_DataSet FOR XML RAW('Record'), ROOT('DataSet'));

            -- 要先刪掉臨時表，SetTurnoverTranBetHist會創建一個名字一樣的臨時表，會報Exception
            IF OBJECT_ID('tempdb..#vTurnoverTranBetHist_DataSet') IS NOT NULL
                DROP TABLE #vTurnoverTranBetHist_DataSet;

            EXEC spa.SetTurnoverTranBetHist @pXML = @vXML, @pMainCompNo = 10, @pTestMode = 0, @pReturnResult = 'N', @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;
        END;

        IF OBJECT_ID('tempdb..#vTurnoverTranBetHist_DataSet') IS NOT NULL
            DROP TABLE #vTurnoverTranBetHist_DataSet;
    END;
GO
