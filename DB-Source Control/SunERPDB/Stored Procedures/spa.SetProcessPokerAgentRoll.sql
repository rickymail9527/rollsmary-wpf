SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerAgentRoll]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

    DECLARE @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sUpdBy BIGINT,
            @sCashAmt NUMERIC(18, 4),
            @sCapitalAmt NUMERIC(18, 4),
            @sChipAmt NUMERIC(18, 4);

    DECLARE @vDataSet_SetProcessPokerAgentRoll TABLE
    (
        RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
        AgentCodeIn       VARCHAR(14),
		CardCode	      NVARCHAR(5),
        PokerAgentRollRID BIGINT,
        CompNo            INT,
        CageCodeIn        VARCHAR(14),
        RecType           VARCHAR(20),    -- FUND_IN, FUND_OUT
        CurrCode          VARCHAR(3),
        CashAmt           NUMERIC(18, 4), -- 現金
        CapitalAmt        NUMERIC(18, 4), -- 總出碼額
        ChipAmt           NUMERIC(18, 4), -- 實出碼額
        UpdBy             BIGINT
    );

    INSERT INTO @vDataSet_SetProcessPokerAgentRoll
    (
        AgentCodeIn,
		CardCode,
        PokerAgentRollRID,	
        CompNo,		
        CageCodeIn,
        RecType,
        CurrCode,
        CashAmt,
        CapitalAmt,
        ChipAmt,
        UpdBy
    )
    SELECT T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')   AS AgentCodeIn,
		   T.tmp.value('@CardCode', 'NVARCHAR(5)')   AS CardCode,
           T.tmp.value('@PokerAgentRollRID', 'BIGINT')  AS PokerAgentRollRID,
           T.tmp.value('@CompNo', 'INT')                AS CompNo,
           T.tmp.value('@CageCodeIn', 'VARCHAR(14)')    AS CageCodeIn,
           T.tmp.value('@RecType', 'VARCHAR(20)')       AS RecType,
           T.tmp.value('@CurrCode', 'VARCHAR(3)')       AS CurrCode,
           T.tmp.value('@CashAmt', 'NUMERIC(18, 4)')    AS CashAmt,
           T.tmp.value('@CapitalAmt', 'NUMERIC(18, 4)') AS CapitalAmt,
           T.tmp.value('@ChipAmt', 'NUMERIC(18, 4)')    AS ChipAmt,
           T.tmp.value('@UpdBy', 'BIGINT')              AS UpdBy
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp);
    --WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;



    SELECT @sCashAmt    = vdssppar.CashAmt,
           @sCapitalAmt = vdssppar.CapitalAmt,
           @sChipAmt    = vdssppar.ChipAmt,
           @sUpdBy      = vdssppar.UpdBy
    FROM @vDataSet_SetProcessPokerAgentRoll AS vdssppar;

    DECLARE @sReturnPokerAgentRollRID TABLE
    (
        RowID       BIGINT,
        AgentCodeIn VARCHAR(14),
        RecordState VARCHAR(1)
    );

    DECLARE @sPokerTranCentreXML XML,
            @sPokerTranAgentRoll XML,
            @sPokerAgentRoll XML,
            @sPokerTranAgentRollRID BIGINT;

    DECLARE @sXML XML;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = N'';


    CREATE TABLE #tmpPokerTranCentre
    (
        RowID             BIGINT,
        PokerAgentRollRID BIGINT,
        AgentCodeIn       VARCHAR(14),
        CompNo            INT,
        CageCodeIn        VARCHAR(14),
        CageDate          DATE,
        CageShift         CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        PokerCentreRID    BIGINT,
        UUID              VARCHAR(30),
        TranRefRID        BIGINT,
        TranRefNo         VARCHAR(50),
        RecStatus         VARCHAR(10),
        RecType           VARCHAR(20),
        TranType          VARCHAR(5),
        CurrCode          VARCHAR(3),
        SettlementRID     BIGINT,
        Amount            NUMERIC(18, 4),
        ReqChipBAmt       NUMERIC(18, 4),
        ReqIOUAmt         NUMERIC(18, 4),
        ReqCashAmt        NUMERIC(18, 4),
		ReqNoCommAmt	  NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        SourceType        VARCHAR(15),
        HasIVR            CHAR(1),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking


		
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        -- 未有PokerAgentRoll, 要先CREATE
        IF
        (
            SELECT ISNULL(stpar.PokerAgentRollRID, 0)
            FROM @vDataSet_SetProcessPokerAgentRoll AS stpar
        ) = 0
        BEGIN;
			EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT;

            WITH cteData AS
            (
                SELECT @sRowID                                              AS RowID,
                       ma.wAgentCodeIn                                      AS AgentCodeIn,
					   rp.CardCode											AS CardCode,						
                       ma.wAgentCodeIn                                      AS AuthAgentCodeIn,
					   rp.CompNo											AS CompNo,
					   rp.CageCodeIn										AS CageCodeIn,
                       rp.CurrCode                                          AS CurrCode,
                       'HKD'                                                AS ChipCode,
                       fgclbd.wFxRate                                       AS FxRate,
                       0													AS CapitalAmt,
                       0                                                    AS ChipAmt,
                       0                                                    AS TableChipAmt,
                       0                                                    AS WinLossAmt,
                       @sNow                                                AS StartDT,
                       NULL                                                 AS EndDT,
                       ''                                                   AS SysRemark,
                       ''                                                   AS SMSRemark,
                       'A'                                                  AS RecStatus,
                       'ACTIVE'                                             AS RecStage,
                       rp.UpdBy                                             AS UpdBy,
                       @sNow                                                AS UpdDT,
                       CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))  AS CompCommRate,
                       CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4)) AS AgentCommRate,
                       'N'                                                  AS IsOwner,
                       rp.UpdBy                                             AS CrtBy,
                       @sNow                                                AS CrtTimestamp,
                       'I'                                                  AS RecordState
                FROM @vDataSet_SetProcessPokerAgentRoll AS rp
                INNER JOIN RollsMary.dbo.mAgent         AS ma
                    ON ma.wAgentCodeIn = rp.AgentCodeIn
                LEFT JOIN dbo.SysTable                  AS compCR
                    ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
                LEFT JOIN dbo.SysTable                  AS agentCR
                    ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'
				LEFT JOIN RollsMary.dbo.fnGetCurrListByDate('', 'HKD', @sNow) AS fgclbd
					ON fgclbd.wCurr = rp.CurrCode
            )
            SELECT @sXML =
                (
                    SELECT * FROM cteData FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPokerAgentRoll @pXML = @sXML,                -- xml
                                       @pMainCompNo = @pMainCompNo,  -- int
                                       @pTestMode = 0,               -- int
                                       @pNonceToken = '',            -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode <> 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

            UPDATE vdssppar
            SET vdssppar.PokerAgentRollRID = @sRowID
            FROM @vDataSet_SetProcessPokerAgentRoll AS vdssppar

            SET @sXML = NULL;
			SET @sRowID = 0;
        END;
	

		


        -- 是否做緊 FUND_OUT
        IF EXISTS
        (
            SELECT 1
            FROM @vDataSet_SetProcessPokerAgentRoll AS vdssppar
            INNER JOIN dbo.PokerCentre              AS pc
                ON pc.AgentCodeIn = vdssppar.AgentCodeIn
                   AND pc.PokerAgentRollRID = vdssppar.PokerAgentRollRID
                   AND pc.RecStatus = 'A'
                   AND pc.RecType = 'FUND_OUT'
        )
        BEGIN
			-- 是
            SELECT @sRowID = pc.RowID
            FROM @vDataSet_SetProcessPokerAgentRoll AS vdssppar
            INNER JOIN dbo.PokerCentre              AS pc
                ON pc.AgentCodeIn = vdssppar.AgentCodeIn
                   AND pc.PokerAgentRollRID = vdssppar.PokerAgentRollRID
                   AND pc.RecStatus = 'A'
                   AND pc.RecType = 'FUND_OUT';
        END;
        ELSE
        BEGIN
			-- 不是
            EXEC spa.GetRowID @pMainCompNo, 'PokerTranCentre', @sRowID OUTPUT;

            INSERT INTO #tmpPokerTranCentre
            (
                RowID,
                PokerAgentRollRID,
                AgentCodeIn,
                CompNo,
                CageCodeIn,
                CageDate,
                CageShift,
                CrtBy,
                CrtTimestamp,
                PokerCentreRID,
                UUID,
                TranRefRID,
                TranRefNo,
                RecStatus,
                RecType,
                TranType,
                CurrCode,
                SettlementRID,
                Amount,
                ReqChipBAmt,
                ReqIOUAmt,
                ReqCashAmt,
				ReqNoCommAmt,
                ChipAmt,
                SourceType,
                HasIVR,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT @sRowID,
                   dspta.PokerAgentRollRID AS PokerAgentRollRID,
                   dspta.AgentCodeIn       AS AgentCodeIn,
                   dspta.CompNo,
                   dspta.CageCodeIn,
                   ISNULL(cs.wDate, @sNow),
                   ISNULL(cs.wShift, 1),
                   dspta.UpdBy,
                   @sNow,
                   0,
                   '',
                   0,
                   '',
                   'A',
                   dspta.RecType,
                   '',
                   dspta.CurrCode,
                   0,
                   dspta.CapitalAmt,
                   0,
                   0,
                   0,
				   0,
                   0,
                   '',
                   'N',
                   dspta.UpdBy,
                   @sNow,
                   'I'
            FROM @vDataSet_SetProcessPokerAgentRoll AS dspta
            --LEFT JOIN RollsMary.dbo.mAgentExt       AS mae
            --    ON mae.wAgentCodeIn = dspta.AgentCodeIn
            --LEFT JOIN dbo.PokerAgentRoll            AS ptar
            --    ON ptar.RowID = dspta.PokerAgentRollRID
            --       AND ptar.RecStatus = 'A'
            LEFT JOIN RollsMary.dbo.eCompShift      AS cs (NOLOCK)
                ON dspta.CompNo = cs.wCompNo
                   AND cs.wCageCodeIn = dspta.CageCodeIn
                   AND cs.wComplete = 0;


            --UPDATE @vDataSet_PokerAddCapitalRequest
            --             SET RowID = @sPokerTranCentreRowID
            --         WHERE RowNum = @sLoopStart;  

			--SELECT * FROM #tmpPokerTranCentre AS tptc;

            SET @sPokerTranCentreXML =
            (
                SELECT tptc.RowID,
                       tptc.PokerAgentRollRID,
                       tptc.AgentCodeIn,
                       tptc.CompNo,
                       tptc.CageCodeIn,
                       tptc.CrtBy,
                       tptc.CrtTimestamp,
                       tptc.PokerCentreRID,
                       tptc.UUID,
                       tptc.TranRefRID,
                       tptc.TranRefNo,
                       tptc.RecStatus,
                       tptc.RecType,
                       tptc.TranType,
                       tptc.CurrCode,
                       tptc.SettlementRID,
                       tptc.Amount,
                       tptc.ReqChipBAmt,
                       tptc.ReqIOUAmt,
                       tptc.ReqCashAmt,
					   tptc.ReqNoCommAmt,
                       tptc.ChipAmt,
                       tptc.SourceType,
                       tptc.HasIVR,
                       tptc.UpdBy,
                       tptc.UpdDT,
                       tptc.RecordState
                FROM #tmpPokerTranCentre AS tptc
                FOR XML RAW('Record'), ROOT('DataSet')
            );


            EXEC spa.SetPokerTranCentre @pXML = @sPokerTranCentreXML,
                                        @pMainCompNo = @pMainCompNo,
                                        @pTestMode = 0,
                                        @pNonceToken = '',
                                        @pErrCode = @pErrCode OUTPUT,
                                        @pErrMsg = @pErrMsg OUTPUT;										
			
			

            IF @pErrCode <> 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

        END;

        -- Update 未有PokerCentreRID 既Response
        BEGIN
            UPDATE pc
            SET pc.PokerCentreRID = @sRowID
            FROM dbo.PokerCentre                          AS pc
            INNER JOIN @vDataSet_SetProcessPokerAgentRoll AS vdssppar
                ON vdssppar.PokerAgentRollRID = pc.PokerAgentRollRID
            WHERE pc.PokerCentreRID = 0
                  AND pc.RecType IN ( 'ECHIP_B', 'EIOU' );
        END;


	--	SELECT * FROM dbo.PokerCentre AS pc WHERE pc.PokerCentreRID = @sRowID;

        EXEC spa.SetPokerTranCentreApproval @pRowID = @sRowID,
                                            @pStatus = 'CONFIRM',
                                            @pCapitalCashAmt = @sCashAmt,
											@pNoCommAmt =0,
										    @pFundAmt = @sChipAmt,
                                            @pUpdBy = @sUpdBy,
                                            @pMainCompNo = @pMainCompNo,
                                            @pTestMode = 0,
                                            @pNonceToken = '',
                                            @pErrCode = @pErrCode OUTPUT,
                                            @pErrMsg = @pErrMsg OUTPUT;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;


        -- Return RowID affected
        --SELECT RowID AS RowID
        --FROM @vDataSet_SetProcessPokerAgentRoll;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;



END;


























GO
