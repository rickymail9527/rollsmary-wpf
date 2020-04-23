SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetTurnoverTran]
    @pXML               XML,
    @pMainCompNo        INT,
    @pTestMode          INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pReturnResult      CHAR(1) = 'N',
    @pErrCode           INT OUTPUT,
    @pErrMsg            NVARCHAR(200) OUTPUT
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

        DECLARE @sThisTableName  VARCHAR(50)  = 'TurnoverTran' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = GETDATE();

        DECLARE @vTurnoverTran_DataSet TABLE (
            RowNum               INT,
            RowID                BIGINT,
            RefNo                VARCHAR(14),
            CompNo               INT,
            CageCodeIn           VARCHAR(14),
            CageDate             DATE,
            CageYear             VARCHAR(4),
            CageMonth            VARCHAR(4),
            AgentCodeIn          VARCHAR(14),
            ForeignTranRid       BIGINT,
            ForeignTranDtlRid    BIGINT,
            RouteSessionID       VARCHAR(50),
            TotalAmt             NUMERIC(18,4),
            WinLossAmt           NUMERIC(18,4),
            IsInstantSettlement  VARCHAR(1),
            CrtBy                BIGINT,
            CrtDt                DATETIME2(7),
            UpdBy                BIGINT,
            UpdDt                DATETIME2(7),
            RecordState          CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vTurnoverTran_DataSet(
                RowNum,
                RowID,
                RefNo,
                CompNo,
                CageCodeIn,
                CageDate,
                CageYear,
                CageMonth,
                AgentCodeIn,
                ForeignTranRid,
                ForeignTranDtlRid,
                RouteSessionID,
                TotalAmt,
                WinLossAmt,
                IsInstantSettlement,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt,
                RecordState
            )
            SELECT  RowNum              = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@RowID', 'BIGINT')),
                    RowID               = T.tmp.value('@RowID',               'BIGINT'),
                    RefNo               = T.tmp.value('@RefNo',               'VARCHAR(14)'),
                    CompNo              = T.tmp.value('@CompNo',              'INT'),
                    CageCodeIn          = T.tmp.value('@CageCodeIn',          'VARCHAR(14)'),
                    CageDate            = T.tmp.value('@CageDate',            'DATE'),
                    CageYear            = T.tmp.value('@CageYear',            'VARCHAR(4)'),
                    CageMonth           = T.tmp.value('@CageMonth',           'VARCHAR(4)'),
                    AgentCodeIn         = T.tmp.value('@AgentCodeIn',         'VARCHAR(14)'),
                    ForeignTranRid      = T.tmp.value('@ForeignTranRid',      'BIGINT'),
                    ForeignTranDtlRid   = T.tmp.value('@ForeignTranDtlRid',   'BIGINT'),
                    RouteSessionID      = T.tmp.value('@RouteSessionID',      'VARCHAR(50)'),
                    TotalAmt            = T.tmp.value('@TotalAmt',            'NUMERIC(18,4)'),
                    WinLossAmt          = T.tmp.value('@WinLossAmt',          'NUMERIC(18,4)'),
                    IsInstantSettlement = T.tmp.value('@IsInstantSettlement', 'VARCHAR(1)'),
                    CrtBy               = T.tmp.value('@CrtBy',               'BIGINT'),
                    CrtDt               = @sNow,
                    UpdBy               = T.tmp.value('@UpdBy',               'BIGINT'),
                    UpdDt               = @sNow,
                    RecordState         = T.tmp.value('@RecordState',         'CHAR(1)')
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;
        
        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid => update
        UPDATE @vTurnoverTran_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0, 'I', 'U') WHERE NULLIF(RecordState, '') IS NULL;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            IF EXISTS (
                SELECT 1 FROM dbo.TurnoverTran tt 
                CROSS JOIN @vTurnoverTran_DataSet vtt 
                WHERE tt.[Status] = 'A'
                    AND vtt.RecordState IN ('I', 'U')
                    AND tt.RowID <> vtt.RowID
                    AND tt.RouteSessionID = vtt.RouteSessionID
                    AND NULLIF(vtt.RouteSessionID, '') IS NOT NULL 
            )
                THROW 50001, N'路址機SessionID不可以重複', 1;

            -- Insert
            IF EXISTS (SELECT 1 FROM @vTurnoverTran_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM @vTurnoverTran_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vTurnoverTran_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                        
                        UPDATE @vTurnoverTran_DataSet
                        SET    RowID  = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.TurnoverTran(
                    RowID,
                    RefNo,
                    CompNo,
                    CageCodeIn,
                    CageDate,
                    CageYear,
                    CageMonth,
                    AgentCodeIn,
                    ForeignTranRid,
                    ForeignTranDtlRid,
                    RouteSessionID,
                    TotalAmt,
                    WinLossAmt,
                    IsInstantSettlement,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    [Status]
                )
                SELECT
                    RowID,
                    RefNo,
                    CompNo,
                    CageCodeIn,
                    CageDate,
                    CageYear,
                    CageMonth,
                    AgentCodeIn,
                    ForeignTranRid,
                    ForeignTranDtlRid,
                    RouteSessionID,
                    TotalAmt,
                    WinLossAmt,
                    IsInstantSettlement = 'N',
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    [Status] = 'A'
                FROM @vTurnoverTran_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS ( SELECT 1 FROM @vTurnoverTran_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE tt
                SET CompNo              = vtt.CompNo,
                    CageCodeIn          = vtt.CageCodeIn,
                    CageDate            = vtt.CageDate,
                    CageYear            = vtt.CageYear,
                    CageMonth           = vtt.CageMonth,
                    AgentCodeIn         = vtt.AgentCodeIn,
                    ForeignTranRid      = vtt.ForeignTranRid,
                    ForeignTranDtlRid   = vtt.ForeignTranDtlRid,
                    RouteSessionID      = vtt.RouteSessionID,
                    TotalAmt            = vtt.TotalAmt,
                    WinLossAmt          = vtt.WinLossAmt,
                    IsInstantSettlement = vtt.IsInstantSettlement,
                    UpdBy               = vtt.UpdBy,
                    UpdDt               = vtt.UpdDt
                FROM dbo.TurnoverTran tt
                INNER JOIN @vTurnoverTran_DataSet vtt ON vtt.RowID = tt.RowID
                WHERE vtt.RecordState = 'U';
            END;

            -- Delete
            IF EXISTS (SELECT 1 FROM @vTurnoverTran_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE tt
                SET [Status]        = 'T',
                    UpdBy           = vtt.UpdBy,
                    UpdDt           = vtt.UpdDt
                FROM dbo.TurnoverTran tt
                INNER JOIN @vTurnoverTran_DataSet vtt ON vtt.RowID = tt.RowID
                WHERE tt.[Status] = 'A' AND vtt.RecordState = 'D';
            END;

            -- 統計投注額、輸贏數
            DECLARE @vXML XML;
            SET @vXML = ( SELECT DISTINCT SessionID = RouteSessionID FROM @vTurnoverTran_DataSet WHERE RecordState IN ('I', 'U') AND NULLIF(RouteSessionID, '') IS NOT NULL FOR XML RAW('Record'), ROOT('DataSet'));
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
                SELECT RowID FROM @vTurnoverTran_DataSet;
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
