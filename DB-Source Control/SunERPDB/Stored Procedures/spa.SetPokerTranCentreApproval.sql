SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerTranCentreApproval]
    @pRowID          BIGINT = 0,
    @pStatus         VARCHAR(10) = '',   -- CONFIRM, DENY
    @pCapitalCashAmt NUMERIC(18, 4) = 0, -- 現金出碼額
    @pNoCommAmt      NUMERIC(18, 4) = 0, -- 免佣出碼額
    @pFundAmt        NUMERIC(18, 4) = 0, -- 修改後的要求退碼額
    @pUpdBy          BIGINT = 0,
    @pMainCompNo     INT,
    @pTestMode       INT = 0,            -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken     VARCHAR(64),
    @pErrCode        INT           = 0 OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount    INT            = 0,
            @sNow               DATETIME2      = dbo.fnUTC8Now(),
            @sReqRecType        VARCHAR(10),
            @sTotFundAmt        DECIMAL(18, 4) = 0,
            @sReqFundAmt        DECIMAL(18, 4) = 0,
            @sPokerAgentRollRID BIGINT         = 0,
            @sAgentCodeIn       VARCHAR(14)    = '',
			@sCardCode          NVARCHAR(5)='',
            @sBatchGuid         VARCHAR(30),
            @sChipCode          VARCHAR(10),
            @sCurrCode          VARCHAR(3),
            @sCompNo            INT,
            @sCageCodeIn        VARCHAR(14),
            @sExcludePokerComm  CHAR(1),
			@sYearMth			VARCHAR(6);


    SELECT @sReqRecType        = ptc.RecType,
           @sPokerAgentRollRID = ptc.PokerAgentRollRID,
           @sAgentCodeIn       = ptc.AgentCodeIn,
           @sBatchGuid         = par.RollingCentreBatchGuid,
           @sChipCode          = par.ChipCode,
           @sCurrCode          = par.CurrCode,
           @sCompNo            = ptc.CompNo,
           @sCageCodeIn        = ptc.CageCodeIn,
           @sExcludePokerComm  = CASE WHEN ISNULL(pa.ExcludePokerComm, 'N')<>'Y' THEN 'N' ELSE pa.ExcludePokerComm END,
		   @sYearMth		   = FORMAT(@sNow, 'yyyyMM'),
		   @sCardCode          =par.CardCode
    FROM dbo.PokerCentre               AS ptc
    INNER JOIN dbo.PokerAgentRoll      AS par
        ON par.RowID = ptc.PokerAgentRollRID
    LEFT JOIN dbo.PokerAgent AS pa
        ON pa.AgentCodeIn = par.AgentCodeIn
    WHERE ptc.RowID = @pRowID;

    PRINT @sReqRecType;
    PRINT @sPokerAgentRollRID;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = N'';

    CREATE TABLE #sCurrList
    (
        wCurr         VARCHAR(3),
        wCName        NVARCHAR(20),
        wEName        NVARCHAR(20),
        wFxRate       NUMERIC(12, 6) DEFAULT 0,
        wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
        wToCurr       VARCHAR(3)
    );

    DECLARE @Result AS TABLE
    (
        TranID                 INT,
        DtlID                  INT,
        wTranSeq               INT,
        wTranSubSeq            INT,
        wTransferTranType      VARCHAR(6),
        wTranType              VARCHAR(6),
        wTransferType          VARCHAR(20),
        wType                  VARCHAR(10),
        wStoreType             VARCHAR(10),
        wRefNo                 VARCHAR(20),
        RowID                  BIGINT,
        wTranAgentCodeIn       VARCHAR(14),
        wTranAgentCode         NVARCHAR(20),
        wTranAgentCode_Display NVARCHAR(30),
        wRelateAgentCodeIn     VARCHAR(14),
        wRelateAgentCode       NVARCHAR(20),
        wCompNo                INT,
        wCompCName             NVARCHAR(20),
        wLocationGrp           VARCHAR(15),
        wCageCodeIn            VARCHAR(14),
        wCageCName             NVARCHAR(30),
        wCounter               VARCHAR(2),
        wCurrCode              VARCHAR(3),
        wCurDateTime           DATETIME2,
        wRemark                NVARCHAR(1500),
        wSysRemark             NVARCHAR(1500),
        wIsInternalTran        CHAR(1),
        wAmount                NUMERIC(18, 4),
        wAmountHKD             NUMERIC(18, 4),
        wFxRate                NUMERIC(12, 6),
        wFxRateToHKD           NUMERIC(12, 6),
        wPenalty               NUMERIC(18, 4),
        wPenaltyHKD            NUMERIC(18, 4),
        wAction                CHAR(1),
        wCustomerRID           BIGINT,
        wCustomer              NVARCHAR(50),
        wPrtPage               INT
    );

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

    CREATE TABLE #tmpSourceDtl
    (
        RowID            BIGINT,
        wCompNo          INT,
        wCageCodeIn      VARCHAR(14),
        wCurDateTime     DATETIME2(7),
        wBatchGuid       VARCHAR(30),
        wGuid            VARCHAR(30),
        wRefRid          BIGINT,
        wRefNo           VARCHAR(50),
        wType            VARCHAR(20),
        wTranType        VARCHAR(5),
        wCurrCode        VARCHAR(3),
        wAmount          DECIMAL(18, 4),
        wTotSetAmt       DECIMAL(18, 4),
        wSourceType      VARCHAR(15),
        wStatus          VARCHAR(1),
        wRemark          NVARCHAR(200),
        wCurrCode_Org    VARCHAR(3),
        wFxRate          DECIMAL(12, 6),
        wCompNo_Org      INT,
        wCageCodeIn_Org  VARCHAR(14),
        wUsedAmount      DECIMAL(18, 4),
        wAgentCodeIn_Org VARCHAR(14),
        wAmount_Org      DECIMAL(18, 4),
        wSettleRid       BIGINT,
        wTotSetAmt_Org   DECIMAL(18, 4),
        wRollingXML      NVARCHAR(4000),
        wTransferXML     NVARCHAR(4000),
        RecordStage      VARCHAR(1)
    );

    DECLARE @sReturnPokerAgentRollRID TABLE
    (
        RowID       BIGINT,
        AgentCodeIn VARCHAR(14),
        RecordState VARCHAR(1)
    );

    INSERT INTO #sCurrList
    (
        wCurr,
        wCName,
        wEName,
        wFxRate,
        wFxRateDivide,
        wToCurr
    )
    EXEC RollsMary.dbo.spqGetCurrList '', 'HKD', '', '';


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        DECLARE @sXML XML;

        IF (@pStatus = 'DENY')
        BEGIN
            SET @sXML =
            (
                SELECT ptc.RowID,
                       ptc.PokerAgentRollRID,
                       ptc.AgentCodeIn,
                       ptc.CompNo,
                       ptc.CageCodeIn,
                       ptc.CrtBy,
                       ptc.CrtTimestamp,
                       ptc.PokerCentreRID,
                       ptc.UUID,
                       ptc.TranRefRID,
                       ptc.TranRefNo,
                       'T'    AS RecStatus,
                       ptc.RecType,
                       'DENY' AS TranType,
                       ptc.CurrCode,
                       ptc.SettlementRID,
                       ptc.Amount,
                       ptc.ReqChipBAmt,
                       ptc.ReqIOUAmt,
                       ptc.ReqCashAmt,
					   ptc.ReqNoCommAmt,
                       0      AS ChipAmt,
                       ptc.SourceType,
                       ptc.HasIVR,
                       ptc.UpdBy,
                       ptc.UpdDT,
                       ptc.CageDate,
                       ptc.CageShift,
                       'U'    AS RecordState
                FROM dbo.PokerCentre AS ptc
                WHERE ptc.RowID = @pRowID
                      AND RecStatus = 'A'
                      AND ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' )
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END;
        ELSE IF (@pStatus = 'CONFIRM')
        BEGIN

            BEGIN -- Check if request amount = actual amount
                DECLARE @sReturnResult TABLE
                (
                    AgentCode_Old NVARCHAR(20),
                    AgentCodeIn   VARCHAR(14),
					CardCode      NVARCHAR(5),
                    CurrCode      VARCHAR(3),
                    TranType      VARCHAR(5),
                    Amount        DECIMAL(18, 4),
                    TotSetAmt     DECIMAL(18, 4), --2019-04-26  加"TotSetAmt" 還款金額Column
                    RecType       VARCHAR(20),    -- EIOU, ECHIP_B
                    IOURefNo      VARCHAR(15),
                    TranRefRID    BIGINT,
                    UUID          VARCHAR(30),
                    IsVoid        CHAR(1)
                );



                INSERT INTO @sReturnResult
                (
                    AgentCode_Old,
                    AgentCodeIn,
					CardCode,
                    CurrCode,
                    TranType,
                    Amount,
                    TotSetAmt,
                    RecType,
                    IOURefNo,
                    TranRefRID,
                    UUID,
                    IsVoid
                )
                EXEC spq.GetPokerTranCentreResponse_ByRowID @pPokerTranCentreRID = @pRowID, -- bigint
                                                            @pAgentCodeIn = @sAgentCodeIn,       -- varchar(14)
                                                            @pCardCode =@sCardCode,         -- nvarchar(5)
                                                            @pRecType = @sReqRecType,           -- varchar(20)
                                                            @pCompNo = 0,             -- int
                                                            @pCageCodeIn = ''         -- varchar(14)
              
                -- Remove Voided Record
                DELETE @sReturnResult
                WHERE IsVoid = 'Y';

                --SELECT * FROM @sReturnResult AS srr;

                IF (@sReqRecType IN ( 'FUND_OUT', 'CREDIT' ))
                BEGIN
                    SELECT @sTotFundAmt
                        = ISNULL(
                                    SUM(IIF(srr.TranType = 'CS', -1, 1) * IIF(srr.RecType = 'ECHIP_B', srr.Amount, 0))
                                    + SUM(IIF(srr.TranType LIKE '%R%', -1, 0) * IIF(srr.RecType = 'EIOU', srr.Amount, 0)),
                                    0
                                )
                    FROM @sReturnResult AS srr;
                END;
                ELSE
                BEGIN
                    SELECT @sTotFundAmt
                        = ISNULL(
                                    SUM(IIF(srr.TranType = 'CS', -1, 1) * IIF(srr.RecType = 'ECHIP_B', srr.Amount, 0))
                                    + SUM(IIF(srr.TranType LIKE '%O%', 1, 0) * IIF(srr.RecType = 'EIOU', srr.Amount, 0)),
                                    0
                                )
                    FROM @sReturnResult AS srr;

                    SET @sTotFundAmt += ISNULL(@pCapitalCashAmt, 0) + ISNULL(@pNoCommAmt, 0);
                END;

                IF @sTotFundAmt <>
                (
                    SELECT (IIF(ptc.RecType IN ( 'FUND_OUT', 'CREDIT' ), (@pFundAmt * -1), ISNULL(ptc.Amount, 0)))
                    FROM dbo.PokerCentre AS ptc
                    WHERE ptc.RowID = @pRowID
                          AND ptc.RecStatus = 'A'
                          AND ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' )
                )
                BEGIN
                    SET @pErrCode = 999;
                    RAISERROR(N'要求出碼額與實出碼額不一致', 16, 1);
                END;

            --IF (
            --       ISNULL(
            --       (
            --           SELECT SUM(IIF(srr.TranType = 'CS', -1, 1) * IIF(srr.RecType = 'ECHIP_B', srr.Amount, 0))
            --           FROM @sReturnResult AS srr
            --       ),
            --       0
            --             ) <> ISNULL(
            --                  (
            --                      SELECT SUM(IIF(srr.TranType = 'CS', -1, 1) * IIF(srr.RecType = 'HOLD_STORE', srr.Amount, 0))
            --                      FROM @sReturnResult AS srr
            --                  ),
            --                  0
            --                        )
            --       AND @sReqRecType = 'FUND_OUT'
            --   )
            --BEGIN
            --    SET @pErrCode = 999;
            --    RAISERROR(N'存卡額與凍存卡額不一致', 16, 1);
            --END;
            END;

            -- 出碼佣金
            DECLARE @sTtlIOUComm  NUMERIC(18, 4) = 0,
                    @sTtlCashComm NUMERIC(18, 4) = 0;

            DECLARE @sIOUCommRate  NUMERIC(12, 6) = 0,
                    @sCashCommRate NUMERIC(12, 6) = 0;

            IF (@sExcludePokerComm = 'N')
            BEGIN
                SELECT @sIOUCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100
                FROM RollsMary.dbo.mSysTable AS st
                WHERE st.wItemCode = 'POKER_IOU_COMMRATE';
                SELECT @sCashCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100
                FROM RollsMary.dbo.mSysTable AS st
                WHERE st.wItemCode = 'POKER_CASH_COMMRATE';

                SET @sTtlIOUComm = ISNULL(
                                   (
                                       SELECT SUM(IIF(srr.TranType LIKE '%O%', 1, 0) * IIF(srr.RecType = 'EIOU', srr.Amount, 0)) * @sIOUCommRate
                                       FROM @sReturnResult AS srr
                                   ),
                                   0
                                         );

                SET @sTtlCashComm = ISNULL(
                                    (
                                        SELECT SUM(IIF(srr.TranType = 'CR', 1, 0) * IIF(srr.RecType = 'ECHIP_B', srr.Amount, 0)) * @sCashCommRate
                                        FROM @sReturnResult AS srr
                                    ),
                                    0
                                          ) + (ISNULL(@pCapitalCashAmt, 0) * @sCashCommRate);
            END;

            --        BEGIN -- 保險加彩 SetPokerInsurance
            --DECLARE @sMaxSeq INT = 0;

            --SELECT @sMaxSeq = MAX(pit.SeqNo)
            --FROM dbo.PokerInsuranceTran    AS pit
            --INNER JOIN dbo.PokerCentre AS ptc
            --	ON ptc.PokerTranRID = pit.PokerTranRID
            --WHERE ptc.RowID = @pRowID
            --	  AND ptc.RecStatus = 'A'
            --	  AND ptc.RecType IN ( 'FILL', 'CREDIT' );

            --            SET @sXML =
            --            (
            --                SELECT pit.RowID,
            --                       pit.PokerTranRID,
            --                       pit.PokerTranRefNo,
            --                       pit.SeqNo,
            --                       IIF(ptc.RecType = 'FILL', pit.CapitalChipAmt + ptc.Amount, pit.CapitalChipAmt) AS CapitalChipAmt,
            --                       IIF(ptc.RecType = 'FILL', pit.SysBalChipAmt + ptc.Amount, pit.SysBalChipAmt) AS SysBalChipAmt,
            --                       pit.BalChipAmt/*IIF(ptc.RecType = 'FILL', pit.BalChipAmt, @pFundAmt)*/                           AS BalChipAmt,
            --                       pit.WinLossAmt/*IIF(ptc.RecType = 'FILL', pit.WinLossAmt, @pFundAmt - pit.CapitalChipAmt)*/      AS WinLossAmt,
            --                       pit.StartDT,
            --                       pit.EndDT,
            --                       pit.RecStatus,
            --                       pit.UpdBy,
            --                       pit.UpdDT,
            --                       pit.CrtBy,
            --                       pit.CrtTimestamp,
            --                       'U'                                                                            AS RecordState
            --                FROM dbo.PokerInsuranceTran    AS pit
            --                INNER JOIN dbo.PokerCentre AS ptc
            --                    ON ptc.PokerTranRID = pit.PokerTranRID
            --                WHERE ptc.RowID = @pRowID
            --                      AND ptc.RecStatus = 'A'
            --                      AND ptc.RecType IN ( 'FILL', 'CREDIT' )
            --		  AND pit.SeqNo = @sMaxSeq
            --                FOR XML RAW('Record'), ROOT('DataSet')
            --            );

            --            IF (@sXML IS NULL AND @sReqRecType IN ( 'FILL', 'CREDIT' ))
            --            BEGIN
            --                SET @pErrCode = 888;
            --                RAISERROR(N'找不到相關記錄', 16, 1);
            --            END;

            --            EXEC spa.SetPokerInsuranceTran @pXML = @sXML,
            --                                           @pMainCompNo = @pMainCompNo,
            --                                           @pTestMode = 0,
            --                                           @pNonceToken = '',
            --                                           @pErrCode = @pErrCode OUTPUT,
            --                                           @pErrMsg = @pErrMsg OUTPUT;

            --            IF @pErrCode <> 0
            --            BEGIN
            --                RAISERROR(@pErrMsg, 16, 1);
            --            END;
            --        END;

            DECLARE @sXMLStr XML = '';
            DECLARE @sPOKER_COMM_AGENTCODEIN VARCHAR(14);
            DECLARE @sPOKER_AGENT_COMM_AGENTCODEIN VARCHAR(14);
            DECLARE @sUUID VARCHAR(30);

            SELECT @pMainCompNo = (CASE WHEN ISNULL(@pMainCompNo, 0) = 0 THEN ptc.CompNo ELSE @pMainCompNo END)
            FROM dbo.PokerCentre AS ptc
            WHERE ptc.RowID = @pRowID;

            SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'PTA');

            SELECT @sPOKER_COMM_AGENTCODEIN = wValue
            FROM RollsMary.dbo.mSysTable
            WHERE wItemCode = 'POKER_COMM_AGENTCODEIN';
            SELECT @sPOKER_AGENT_COMM_AGENTCODEIN = wValue
            FROM RollsMary.dbo.mSysTable
            WHERE wItemCode = 'POKER_AGENT_COMM_AGENTCODEIN';

            PRINT @sTtlIOUComm;
            PRINT @sTtlCashComm;


            BEGIN --存入佣金到 佣金卡
                IF ISNULL(
                   (
                       SELECT ptc.RecType
                       FROM dbo.PokerCentre AS ptc
                       WHERE ptc.RowID = @pRowID
                             AND (ISNULL(ptc.Amount, 0) - ISNULL(ptc.ChipAmt, 0)) <> 0
                   ),
                   ''
                         ) = 'FUND_IN'
                   AND (ISNULL(@sTtlIOUComm, 0) + ISNULL(@sTtlCashComm, 0)) > 0
                BEGIN

                    SET @sXMLStr = '';

                    SET @sXMLStr =
                    (
                        SELECT
                            (
                                SELECT ptc.CompNo                       AS wMainCompNo,
                                       ptc.CageCodeIn                   AS wMainCageCodeIn,
                                       1                                AS wMainCounter,
                                       ptc.CompNo                       AS wCompNo,
                                       ptc.CageCodeIn                   AS wCageCodeIn,
                                       1                                AS wCounter,
                                       ptc.UpdBy                        AS wUpdBy,
                                       0                                AS wAuthBy,
                                       ''                               AS wDepositor,
                                       0                                AS wCustomerRid,
                                       ''                               AS wIDNo,
                                       'spa.SetPokerTranCentreApproval' AS wFuncCd,
                                       ptc.AgentCodeIn                  AS wAgentCodeIn
                                FROM dbo.PokerCentre AS ptc
                                WHERE ptc.RowID = @pRowID
                                FOR XML RAW('TransferModel'), TYPE
                            ),
                            (
                                SELECT 'Y'                                                                                                                AS RunData,
                                       1                                                                                                                  AS TranID,
                                       1                                                                                                                  AS DtlID,
                                       '1'                                                                                                                AS wTranSeq,
                                       0                                                                                                                  AS RowID,
                                       ptc.AgentCodeIn                                                                                                    AS wAgentCodeIn,
                                       'FROM'                                                                                                             AS wTransferTranType,
                                       'CASH'                                                                                                             AS wTransferType,
                                       ''                                                                                                                 AS wType,
                                       ptc.CompNo                                                                                                         AS wCompNo,
                                       ptc.CageCodeIn                                                                                                     AS wCageCodeIn,
                                       1                                                                                                                  AS wCounter,
                                       CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ AS NUMERIC(18, 4)) AS wAmount,
                                       ptc.CurrCode                                                                                                       AS wCurrCode,
                                       1                                                                                                                  AS wFxRate,
                                       cl.wFxRate                                                                                                         AS wFxRateToHKD,
                                       ''                                                                                                                 AS wRefNo,
                                       N'本金 ' + ma.wAgentCode_Display + N' 提 '
                                       + CONVERT(
                                                    NVARCHAR(20),
                                                    CONVERT(REAL, CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ / 10000 AS NUMERIC(18, 4)))
                                                ) + N' 萬' + ptc.CurrCode                                                                                  AS wRemark,
                                       N'本金 ' + ma.wAgentCode_Display + N' 提 '
                                       + CONVERT(
                                                    NVARCHAR(20),
                                                    CONVERT(REAL, CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ / 10000 AS NUMERIC(18, 4)))
                                                ) + N' 萬' + ptc.CurrCode                                                                                  AS wSysRemark
                                FROM dbo.PokerCentre            AS ptc
                                INNER JOIN RollsMary.dbo.mAgent AS ma
                                    ON ma.wAgentCodeIn = ptc.AgentCodeIn
                                INNER JOIN #sCurrList           AS cl
                                    ON cl.wCurr = ptc.CurrCode
                                WHERE ptc.RowID = @pRowID
                                FOR XML RAW('TransferModelDtl'), TYPE
                            ),
                            (
                                SELECT '1' AS DtlID,
                                       ''  AS wStoreType
                                FROM dbo.PokerCentre AS ptc
                                WHERE ptc.RowID = @pRowID
                                FOR XML RAW('ChipTranDtl'), TYPE
                            ),
                            (
                                SELECT 'Y'                                                                                                                AS RunData,
                                       1                                                                                                                  AS TranID,
                                       2                                                                                                                  AS DtlID,
                                       '2'                                                                                                                AS wTranSeq,
                                       0                                                                                                                  AS RowID,
                                       @sPOKER_AGENT_COMM_AGENTCODEIN                                                                                     AS wAgentCodeIn,
                                       'TO'                                                                                                               AS wTransferTranType,
                                       'CHIP'                                                                                                             AS wTransferType,
                                       'B'                                                                                                                AS wType,
                                       ptc.CompNo                                                                                                         AS wCompNo,
                                       ptc.CageCodeIn                                                                                                     AS wCageCodeIn,
                                       1                                                                                                                  AS wCounter,
                                       CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ AS NUMERIC(18, 4)) AS wAmount,
                                       ptc.CurrCode                                                                                                       AS wCurrCode,
                                       1                                                                                                                  AS wFxRate,
                                       cl.wFxRate                                                                                                         AS wFxRateToHKD,
                                       ''                                                                                                                 AS wRefNo,
                                       N'本金 ' + ma.wAgentCode_Display + N' 存 '
                                       + CONVERT(
                                                    NVARCHAR(20),
                                                    CONVERT(REAL, CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ / 10000 AS NUMERIC(18, 4)))
                                                ) + N' 萬' + ptc.CurrCode                                                                                  AS wRemark,
                                       N'本金 ' + ma.wAgentCode_Display + N' 存 '
                                       + CONVERT(
                                                    NVARCHAR(20),
                                                    CONVERT(REAL, CAST((@sTtlIOUComm + @sTtlCashComm) /** CAST(1 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4))*/ / 10000 AS NUMERIC(18, 4)))
                                                ) + N' 萬' + ptc.CurrCode                                                                                  AS wSysRemark
                                FROM dbo.PokerCentre            AS ptc
                                INNER JOIN RollsMary.dbo.mAgent AS ma
                                    ON ma.wAgentCodeIn = ptc.AgentCodeIn
                                INNER JOIN #sCurrList           AS cl
                                    ON cl.wCurr = ptc.CurrCode
                                WHERE ptc.RowID = @pRowID
                                FOR XML RAW('TransferModelDtl'), TYPE
                            ),
                            (
                                SELECT '2'       AS DtlID,
                                       'STORE_C' AS wStoreType
                                FROM dbo.PokerCentre AS ptc
                                WHERE ptc.RowID = @pRowID
                                FOR XML RAW('ChipTranDtl'), TYPE
                            )
                        --(
                        --    SELECT 'Y'                                                                                            AS RunData,
                        --           1                                                                                              AS TranID,
                        --           3                                                                                              AS DtlID,
                        --           '3'                                                                                            AS wTranSeq,
                        --           0                                                                                              AS RowID,
                        --           ptc.AgentCodeIn                                                                                AS wAgentCodeIn,
                        --           'FROM'                                                                                         AS wTransferTranType,
                        --           'CASH'                                                                                         AS wTransferType,
                        --           ''                                                                                             AS wType,
                        --           ptc.CompNo                                                                                     AS wCompNo,
                        --           ptc.CageCodeIn                                                                                 AS wCageCodeIn,
                        --           1                                                                                              AS wCounter,
                        --           CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) AS NUMERIC(18, 4)) AS wAmount,
                        --           ptc.CurrCode                                                                                   AS wCurrCode,
                        --           1                                                                                              AS wFxRate,
                        --           cl.wFxRate                                                                                     AS wFxRateToHKD,
                        --           ''                                                                                             AS wRefNo,
                        --           N'本金 ' + ma.wAgentCode_Display + N' 提 '
                        --           + CONVERT(NVARCHAR(20), CONVERT(REAL, CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) / 10000 AS NUMERIC(18, 4)))) + N' 萬'
                        --           + ptc.CurrCode                                                                                 AS wRemark,
                        --           N'本金 ' + ma.wAgentCode_Display + N' 提 '
                        --           + CONVERT(NVARCHAR(20), CONVERT(REAL, CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) / 10000 AS NUMERIC(18, 4)))) + N' 萬'
                        --           + ptc.CurrCode                                                                                 AS wSysRemark
                        --    FROM dbo.PokerCentre            AS ptc
                        --    INNER JOIN RollsMary.dbo.mAgent AS ma
                        --        ON ma.wAgentCodeIn = ptc.AgentCodeIn
                        --    INNER JOIN #sCurrList           AS cl
                        --        ON cl.wCurr = ptc.CurrCode
                        --    WHERE ptc.RowID = @pRowID
                        --    FOR XML RAW('TransferModelDtl'), TYPE
                        --),
                        --(
                        --    SELECT '3' AS DtlID,
                        --           ''  AS wStoreType
                        --    FROM dbo.PokerCentre AS ptc
                        --    WHERE ptc.RowID = @pRowID
                        --    FOR XML RAW('ChipTranDtl'), TYPE
                        --),
                        --(
                        --    SELECT 'Y'                                                                                            AS RunData,
                        --           1                                                                                              AS TranID,
                        --           4                                                                                              AS DtlID,
                        --           '4'                                                                                            AS wTranSeq,
                        --           0                                                                                              AS RowID,
                        --           @sPOKER_AGENT_COMM_AGENTCODEIN                                                                 AS wAgentCodeIn,
                        --           'TO'                                                                                           AS wTransferTranType,
                        --           'CHIP'                                                                                         AS wTransferType,
                        --           'B'                                                                                            AS wType,
                        --           ptc.CompNo                                                                                     AS wCompNo,
                        --           ptc.CageCodeIn                                                                                 AS wCageCodeIn,
                        --           1                                                                                              AS wCounter,
                        --           CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) AS NUMERIC(18, 4)) AS wAmount,
                        --           ptc.CurrCode                                                                                   AS wCurrCode,
                        --           1                                                                                              AS wFxRate,
                        --           cl.wFxRate                                                                                     AS wFxRateToHKD,
                        --           ''                                                                                             AS wRefNo,
                        --           N'本金 ' + ma.wAgentCode_Display + N' 存 '
                        --           + CONVERT(NVARCHAR(20), CONVERT(REAL, CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) / 10000 AS NUMERIC(18, 4)))) + N' 萬'
                        --           + ptc.CurrCode                                                                                 AS wRemark,
                        --           N'本金 ' + ma.wAgentCode_Display + N' 存 '
                        --           + CONVERT(NVARCHAR(20), CONVERT(REAL, CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18, 4)) / CAST(3 AS NUMERIC(18, 4)) / 10000 AS NUMERIC(18, 4)))) + N' 萬'
                        --           + ptc.CurrCode                                                                                 AS wSysRemark
                        --    FROM dbo.PokerCentre            AS ptc
                        --    INNER JOIN RollsMary.dbo.mAgent AS ma
                        --        ON ma.wAgentCodeIn = ptc.AgentCodeIn
                        --    INNER JOIN #sCurrList           AS cl
                        --        ON cl.wCurr = ptc.CurrCode
                        --    WHERE ptc.RowID = @pRowID
                        --    FOR XML RAW('TransferModelDtl'), TYPE
                        --),
                        --(
                        --    SELECT '4'       AS DtlID,
                        --           'STORE_C' AS wStoreType
                        --    FROM dbo.PokerCentre AS ptc
                        --    WHERE ptc.RowID = @pRowID
                        --    FOR XML RAW('ChipTranDtl'), TYPE
                        --)
                        FOR XML PATH('DataSet')
                    );

                  --  SELECT @sXMLStr

                 --  SELECT CAST((@sTtlIOUComm) * CAST(2 AS NUMERIC(18,4)) / CAST(3 AS NUMERIC(18,4)) / 10000 AS NUMERIC(18,4))
                 --     FROM dbo.PokerTranCentre AS ptc
                 --    WHERE ptc.RowID = @pRowID


                   
                    EXEC RollsMary.spa.SetTransferCentre @sXMLStr,
                                                         'N',
                                                         '',
                                                         'Y',
                                                         @sUUID OUTPUT,
                                                         @pErrCode OUTPUT,
                                                         @pErrMsg OUTPUT;

				

                    IF @pErrCode > 0
                    BEGIN
                        RAISERROR(@pErrMsg, 16, 1);
                    END;

                    WITH cteRequest AS
                    (
                        SELECT ptc.RowID,
                               ptc.PokerAgentRollRID AS PokerAgentRollRID
                        FROM dbo.PokerCentre AS ptc
                        WHERE ptc.RowID = @pRowID
                    ),
                         cteResponse AS
                    (
                        SELECT 'ECHIP_B'        AS RecType,
                               ect.wTranType    AS TranType,
                               ect.wAgentCodeIn AS AgentCodeIn,
                               ect.wCompNo      AS CompNo,
                               ect.wCageCodeIn  AS CageCodeIn,
                               ect.RowID        AS TranRefRID,
                               ect.wRefNo       AS TranRefNo,
                               ect.wCurrCode    AS CurrCode,
                               ect.wCashChip    AS Amount,
                               ect.wStoreType   AS SourceType,
                               ect.wUpdBy       AS UpdBy,
                               ect.wDate        AS CageDate,
                               ect.wShift       AS CageShift
                        FROM RollsMary.dbo.eChipTran AS ect
                        WHERE ect.wGuid = @sUUID
                              AND ect.wIsInternal = 'N'
                    )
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
                    SELECT 0        AS RowID,
                           rt.PokerAgentRollRID,
                           rp.AgentCodeIn,
                           rp.CompNo,
                           rp.CageCodeIn,
                           rp.CageDate,
                           rp.CageShift,
                           rp.UpdBy AS CrtBy,
                           @sNow    AS CrtTimestamp,
                           rt.RowID AS PokerCentreRID,
                           @sUUID   AS UUID,
                           rp.TranRefRID,
                           rp.TranRefNo,
                           'T'      AS RecStatus,
                           rp.RecType,
                           rp.TranType,
                           rp.CurrCode,
                           0        AS SettlementRID,
                           rp.Amount,
                           0        AS ReqChipBAmt,
                           0        AS ReqIOUAmt,
                           0        AS ReqCashAmt,
						   0		AS ReqNoCommAmt,
                           0        AS ChipAmt,
                           rp.SourceType,
                           'N'      AS HasIVR,
                           rp.UpdBy,
                           @sNow    AS UpdDT,
                           'I'      AS RecordState
                    FROM cteRequest        AS rt
                    INNER JOIN cteResponse AS rp
                        ON 1 = 1;
                END;
            END;

            SET @sXML = NULL;


            -- 現金買碼
            IF (@pCapitalCashAmt > 0 AND @sReqRecType = 'FUND_IN')
            BEGIN
                DECLARE @sCashGuid         VARCHAR(30) = '',
                        @sRollCentreDtlXML XML;

                SET @sCashGuid = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'PTA');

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
                SELECT 0                                 AS RowID,
                       ptc.PokerAgentRollRID             AS PokerAgentRollRID,
                       ptc.AgentCodeIn,
                       ptc.CompNo,
                       ptc.CageCodeIn,
                       ISNULL(ecs.wDate, ptc.CageDate)   AS CageDate,
                       ISNULL(ecs.wShift, ptc.CageShift) AS CageShift,
                       @pUpdBy                           AS CrtBy,
                       @sNow                             AS CrtTimestamp,
                       ptc.RowID                         AS PokerCentreRID,
                       @sCashGuid                        AS UUID,
                       0                                 AS TranRefRID,
                       ''                                AS TranRefNo,
                       'T'                               AS RecStatus,
                       'CASH'                            AS RecType,
                       ''                                AS TranType,
                       ptc.CurrCode,
                       0                                 AS SettlementRID,
                       @pCapitalCashAmt                  AS Amount,
                       0                                 AS ReqChipBAmt,
                       0                                 AS ReqIOUAmt,
                       0                                 AS ReqCashAmt,
					   0 AS ReqNoCommAmt,
                       0                                 AS ChipAmt,
                       ''                                AS SourceType,
                       'N'                               AS HasIVR,
                       @pUpdBy                           AS UpdBy,
                       @sNow                             AS UpdDT,
                       'I'                               AS RecordState
                FROM dbo.PokerCentre               AS ptc
                LEFT JOIN RollsMary.dbo.eCompShift AS ecs
                    ON ecs.wCompNo = ptc.CompNo
                       AND ecs.wCageCodeIn = ptc.CageCodeIn
                       AND ecs.wComplete = 0
                WHERE ptc.RowID = @pRowID
                      AND ptc.RecStatus = 'A';

                -- Set Rolling Centre Dtl for Cash
                BEGIN
                    INSERT INTO #tmpSourceDtl
                    (
                        RowID,
                        wCompNo,
                        wCageCodeIn,
                        wCurDateTime,
                        wBatchGuid,
                        wGuid,
                        wRefRid,
                        wRefNo,
                        wType,
                        wTranType,
                        wCurrCode,
                        wAmount,
                        wTotSetAmt,
                        wSourceType,
                        wStatus,
                        wRemark,
                        wCurrCode_Org,
                        wFxRate,
                        wCompNo_Org,
                        wCageCodeIn_Org,
                        wUsedAmount,
                        wAmount_Org,
                        wTotSetAmt_Org,
                        wRollingXML,
                        wTransferXML,
                        RecordStage
                    )
                    SELECT 0,
                           ptc.CompNo,
                           ptc.CageCodeIn,
                           @sNow,
                           par.RollingCentreBatchGuid,
                           @sCashGuid,
                           0,
                           '',
                           'CASH',
                           'CS',
                           ptc.CurrCode,
                           @pCapitalCashAmt,
                           0,
                           'CASH',
                           'C',
                           '',
                           ptc.CurrCode,
                           1,
                           ptc.CompNo,
                           ptc.CageCodeIn,
                           0,
                           @pCapitalCashAmt,
                           0,
                           '',
                           '',
                           'I'
                    FROM dbo.PokerCentre               AS ptc
                    INNER JOIN dbo.PokerAgentRoll      AS par
                        ON par.RowID = ptc.PokerAgentRollRID
                    LEFT JOIN RollsMary.dbo.eCompShift AS ecs
                        ON ecs.wCompNo = ptc.CompNo
                           AND ecs.wCageCodeIn = ptc.CageCodeIn
                           AND ecs.wComplete = 0
                    WHERE ptc.RowID = @pRowID
                          AND ptc.RecStatus = 'A';

                    SET @sRollCentreDtlXML =
                    (
                        SELECT trtd.RowID,
                               trtd.wCompNo,
                               trtd.wCageCodeIn,
                               trtd.wCurDateTime,
                               trtd.wBatchGuid,
                               trtd.wGuid,
                               trtd.wRefRid,
                               trtd.wRefNo,
                               trtd.wType,
                               trtd.wTranType,
                               trtd.wCurrCode,
                               trtd.wAmount,
                               trtd.wTotSetAmt,
                               trtd.wSourceType,
                               trtd.wStatus,
                               trtd.wRemark,
                               trtd.wCurrCode_Org,
                               trtd.wFxRate,
                               trtd.wCompNo_Org,
                               trtd.wCageCodeIn_Org,
                               trtd.wAgentCodeIn_Org,
                               trtd.wAmount_Org,
                               trtd.wSettleRid,
                               trtd.wTotSetAmt_Org,
                               trtd.wRollingXML,
                               trtd.wTransferXML,
                               trtd.RecordStage
                        FROM #tmpSourceDtl AS trtd
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );


				
                    EXEC RollsMary.spa.SetProcessRollingCentre @pRollingCentreDtlXML = @sRollCentreDtlXML,
                                                               @pRollingCentreRatioXML = NULL,
                                                               @pBatchGuid = @sBatchGuid,
                                                               @pSystage = NULL,
                                                               @pStatus = NULL,
                                                               @pAgentCodeIn = @sAgentCodeIn,
                                                               @pChipCode = @sChipCode,
                                                               @pCurrCode = @sCurrCode,
                                                               @pRateType = 'D',
                                                               @pIsSkipNation = 'N',
                                                               @pSettleCurrCode = @sCurrCode,
                                                               @pCompNo = @sCompNo,
                                                               @pMainCompNo = @pMainCompNo,
                                                               @pUpdBy = @pUpdBy,
                                                               @pUpdDt = @sNow,
                                                               @pNonceToken = '',
                                                               @pRefNo = '',
                                                               @pPlayType = 'P',
                                                               @pFxRate = NULL,
															   @pRemark = NULL,
															   @pCustomerRid=0,
															   @pDepositor='',
															   @pIDNo='',
															   @pIsOneToOneProgram='N',
                                                               @pErrCode = @pErrCode OUTPUT,
                                                               @pErrMsg = @pErrMsg OUTPUT;

						
                    IF @pErrCode > 0
                    BEGIN
                        RAISERROR(@pErrMsg, 16, 1);
                    END;
                END;
            END;

			-- 上一場離枱數
			BEGIN
			    DECLARE @sLatestLeaveAmt DECIMAL(18, 4) = 0,
						@sLatestPokerTranAgentRollRID BIGINT = 0;

				SELECT TOP 1 @sLatestPokerTranAgentRollRID = ptar.RowID 
				FROM dbo.PokerTranAgentRoll AS ptar
				WHERE ptar.PokerAgentRollRID = @sPokerAgentRollRID AND ptar.RecStatus = 'T'
				ORDER BY ptar.EndDT DESC

				SELECT @sLatestLeaveAmt = SUM(parc.Amt) FROM dbo.PokerAgentRollCapital AS parc
				WHERE parc.PokerTranAgentRollRID = @sLatestPokerTranAgentRollRID
				AND parc.RecType = 'LEAVE' AND parc.RecStatus = 'A';
			END


			-- 免佣額出碼
            IF (@pNoCommAmt > 0 AND @sReqRecType = 'FUND_IN')
            BEGIN
				IF (@pNoCommAmt > @sLatestLeaveAmt)
				BEGIN
				    SET @pErrCode = 999;
					SET @pErrMsg = N'免佣額不能大於上場離枱數';
					RAISERROR(@pErrMsg, 16, 1);
				END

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
                SELECT 0                                 AS RowID,
                       ptc.PokerAgentRollRID             AS PokerAgentRollRID,
                       ptc.AgentCodeIn,
                       ptc.CompNo,
                       ptc.CageCodeIn,
                       ISNULL(ecs.wDate, ptc.CageDate)   AS CageDate,
                       ISNULL(ecs.wShift, ptc.CageShift) AS CageShift,
                       @pUpdBy                           AS CrtBy,
                       @sNow                             AS CrtTimestamp,
                       ptc.RowID                         AS PokerCentreRID,
                       ''                                AS UUID,
                       0                                 AS TranRefRID,
                       ''                                AS TranRefNo,
                       'T'                               AS RecStatus,
                       'NOCOMM'                          AS RecType,
                       ''                                AS TranType,
                       ptc.CurrCode,
                       0                                 AS SettlementRID,
                       @pNoCommAmt                       AS Amount,
                       0                                 AS ReqChipBAmt,
                       0                                 AS ReqIOUAmt,
                       0                                 AS ReqCashAmt,
					   0 AS ReqNoCommAmt,
                       0                                 AS ChipAmt,
                       ''                                AS SourceType,
                       'N'                               AS HasIVR,
                       @pUpdBy                           AS UpdBy,
                       @sNow                             AS UpdDT,
                       'I'                               AS RecordState
                FROM dbo.PokerCentre               AS ptc
                LEFT JOIN RollsMary.dbo.eCompShift AS ecs
                    ON ecs.wCompNo = ptc.CompNo
                       AND ecs.wCageCodeIn = ptc.CageCodeIn
                       AND ecs.wComplete = 0
                WHERE ptc.RowID = @pRowID
                      AND ptc.RecStatus = 'A';
            END;



            -- 更新 PokerAgentRoll Capital
            BEGIN
                SET @sXML =
                (
                    SELECT par.RowID,
                           par.AgentCodeIn,
                           par.AuthAgentCodeIn,
                           par.CompNo,
                           par.CageCodeIn,
                           par.CurrCode,
                           par.ChipCode,
                           par.FxRate,
                           IIF(pc.RecType = 'FUND_IN', par.CapitalAmt + pc.Amount - ISNULL(@pNoCommAmt, 0), par.CapitalAmt) AS CapitalAmt, -- 免佣額不計Capital
                           par.ChipAmt,
                           par.TableChipAmt,
                           par.WinLossAmt,
                           IIF(pc.RecType = 'FUND_IN' AND par.StartDT IS NULL, @sNow, par.StartDT)                          AS StartDT,
                           IIF(pc.RecType = 'FUND_OUT', @sNow, par.EndDT)                                                   AS EndDT,
                           par.SysRemark,
                           par.SMSRemark,
                           IIF(pc.RecType = 'FUND_OUT', 'T', par.RecStatus)                                                 AS RecStatus,
                           IIF(pc.RecType = 'FUND_OUT', 'TERM', 'ACTIVE')                                                   AS RecStage,
                           @pUpdBy                                                                                          AS UpdBy,
                           par.UpdDT,
                           par.CompCommRate,
                           par.AgentCommRate,
                           par.IsOwner,
                           par.CrtBy,
                           par.CrtTimestamp,
                           ISNULL(erc.wRefNo, '')                                                                           AS RollingCentreRefNo,
                           'U'                                                                                              AS RecordState
                    FROM dbo.PokerAgentRoll                AS par
                    INNER JOIN dbo.PokerCentre             AS pc
                        ON pc.PokerAgentRollRID = par.RowID
                    LEFT JOIN RollsMary.dbo.eRollingCentre AS erc
                        ON erc.wBatchGuid = par.RollingCentreBatchGuid
                    WHERE pc.RowID = @pRowID
                          AND pc.RecStatus = 'A'
                          AND pc.RecType IN ( 'FUND_IN', 'FUND_OUT' )
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                PRINT CAST(@sXML AS NVARCHAR(MAX));

                IF (@sXML IS NULL AND @sReqRecType IN ( 'FUND_IN', 'FUND_OUT' ))
                BEGIN
                    SET @pErrCode = 888;
                    RAISERROR(N'找不到相關記錄 PokerAgentRoll', 16, 1);
                END;


			  --2019-09-20  no retrun value 
              --- INSERT INTO @sReturnPokerAgentRollRID
                       
                EXEC spa.SetPokerAgentRoll @pXML = @sXML,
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
			
			

            SET @sXML = NULL;

            -- Perpare XML for SetPokerTranCentre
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
            SELECT ptc.RowID,
                   ptc.PokerAgentRollRID                                                                             AS PokerTranAgentRID,
                   ptc.AgentCodeIn,
                   ptc.CompNo,
                   ptc.CageCodeIn,
                   ISNULL(ecs.wDate, ptc.CageDate)                                                                   AS CageDate,
                   ISNULL(ecs.wShift, ptc.CageShift)                                                                 AS CageShift,
                   ptc.CrtBy,
                   ptc.CrtTimestamp,
                   ptc.PokerCentreRID                                                                                AS PokerCentreRID,
                   ptc.UUID,
                   ptc.TranRefRID,
                   ptc.TranRefNo,
                   'T'                                                                                               AS RecStatus,
                   ptc.RecType,
                   ptc.TranType,
                   ptc.CurrCode,
                   ptc.SettlementRID,
                   IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), ptc.Amount, @pFundAmt)                                  AS Amount,
                   ptc.ReqChipBAmt,
                   ptc.ReqIOUAmt,
                   ptc.ReqCashAmt,
				   ptc.ReqNoCommAmt,
                   IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), ptc.Amount - (@sTtlIOUComm + @sTtlCashComm), @pFundAmt) AS ChipAmt,
                   ptc.SourceType,
                   ptc.HasIVR,
                   @pUpdBy                                                                                           AS UpdBy,
                   ptc.UpdDT,
                   'U'                                                                                               AS RecordState
            FROM dbo.PokerCentre               AS ptc
            LEFT JOIN RollsMary.dbo.eCompShift AS ecs
                ON ecs.wCompNo = ptc.CompNo
                   AND ecs.wCageCodeIn = ptc.CageCodeIn
                   AND ecs.wComplete = 0
            WHERE ptc.RowID = @pRowID
                  AND ptc.RecStatus = 'A'
                  AND ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' );

            SET @sXML =
            (
                SELECT *
                FROM #tmpPokerTranCentre
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END;

        IF (@sXML IS NULL)
        BEGIN
            SET @pErrCode = 888;
            RAISERROR(N'找不到相關記錄 PokerCentre', 16, 1);
        END;

        EXEC spa.SetPokerTranCentre @pXML = @sXML,
                                    @pMainCompNo = @pMainCompNo,
                                    @pTestMode = 0,
                                    @pNonceToken = '',
                                    @pErrCode = @pErrCode OUTPUT,
                                    @pErrMsg = @pErrMsg OUTPUT;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        SET @sXML = NULL;

        -- Set PokerAgentRollRatio
        BEGIN
            DECLARE @sFundInResult TABLE
            (
                AgentCode_Old NVARCHAR(20),
                AgentCodeIn   VARCHAR(14),
                CurrCode      VARCHAR(3),
                TranType      VARCHAR(5),
                Amount        DECIMAL(18, 4),
                TotSetAmt     DECIMAL(18, 4), --2019-04-26  加"TotSetAmt" 還款金額Column
                RecType       VARCHAR(20),    -- EIOU, ECHIP_B
                IOURefNo      VARCHAR(15),
                TranRefRID    BIGINT,
                UUID          VARCHAR(30),
                IsVoid        CHAR(1)
            );

            INSERT INTO @sFundInResult
            EXEC spq.GetPokerAgentFundIn_ByPokerAgentRollRID @pPokerAgentRollRID = @sPokerAgentRollRID;

            CREATE TABLE #sTmpPokerAgentRollRatio
            (
                RowID             BIGINT         NOT NULL,
                PokerAgentRollRID BIGINT         NOT NULL,
                RollTypeCode      VARCHAR(5)     NOT NULL,
                RollKey           NUMERIC(18, 4) NOT NULL,
                Ratio             NUMERIC(12, 6) NOT NULL,
                RecordState       VARCHAR(1)
            );

            INSERT INTO #sTmpPokerAgentRollRatio
            (
                RowID,
                PokerAgentRollRID,
                RollTypeCode,
                RollKey,
                Ratio,
                RecordState
            )
            SELECT ISNULL(parr.RowID, 0),
                   @sPokerAgentRollRID,
                   'I',
                   SUM(IIF(sfir.RecType = 'EIOU', sfir.Amount, 0)),
                   SUM(IIF(sfir.RecType = 'EIOU', sfir.Amount, 0)) / SUM(sfir.Amount),
                   IIF(ISNULL(parr.RowID, 0) = 0, 'I', 'U')
            FROM @sFundInResult               AS sfir
            LEFT JOIN dbo.PokerAgentRollRatio AS parr
                ON parr.PokerAgentRollRID = @sPokerAgentRollRID
                   AND parr.RollTypeCode = 'I'
            GROUP BY ISNULL(parr.RowID, 0),
                     IIF(ISNULL(parr.RowID, 0) = 0, 'I', 'U')
            UNION ALL
            SELECT ISNULL(parr.RowID, 0),
                   @sPokerAgentRollRID,
                   'C',
                   SUM(IIF(sfir.RecType IN ( 'CASH', 'ECHIP_B' ), sfir.Amount, 0)),
                   SUM(IIF(sfir.RecType IN ( 'CASH', 'ECHIP_B' ), sfir.Amount, 0)) / SUM(sfir.Amount),
                   IIF(ISNULL(parr.RowID, 0) = 0, 'I', 'U')
            FROM @sFundInResult               AS sfir
            LEFT JOIN dbo.PokerAgentRollRatio AS parr
                ON parr.PokerAgentRollRID = @sPokerAgentRollRID
                   AND parr.RollTypeCode = 'C'
            GROUP BY ISNULL(parr.RowID, 0),
                     IIF(ISNULL(parr.RowID, 0) = 0, 'I', 'U');

            SET @sXML =
            (
                SELECT *
                FROM #sTmpPokerAgentRollRatio
                FOR XML RAW('Record'), ROOT('DataSet')
            );


            EXEC spa.SetPokerAgentRollRatio @pXML = @sXML,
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

        IF (@sReqRecType = 'FUND_IN' AND @pStatus = 'CONFIRM')
        BEGIN
		    -- Send SMS
            DECLARE @sSMSReqXml XML;
            DECLARE @sJsonRequest NVARCHAR(4000);

            SET @sJsonRequest
                = N'{"pSMSType":"POKER","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sPokerAgentRollRID AS VARCHAR(14)) + N',"pUUID":"","pPokerCentreRID":'
                  + CAST(@pRowID AS VARCHAR(14)) + N',"pCageCName":null,"pCageEName":null,"pCompNo":' + CAST(@sCompNo AS VARCHAR(5)) + N',"pCageCodeIn":"' + CAST(@sCageCodeIn AS VARCHAR(14))
                  + N'","pUpdBy":' + CAST(@pUpdBy AS VARCHAR(14)) + N'}';

            SET @sSMSReqXml =
            (
                SELECT 0             AS RowID,
                       @sCompNo      AS CompNo,
                       'POKER'       AS SMSType,
                       @pRowID       AS ReferRID,
                       ''            AS UUID,
                       @sJsonRequest AS JsonRequest,
                       ''            AS JsonContent,
                       'O'           AS RecStatus,
                       @sNow         AS CrtDT,
                       @pUpdBy       AS CrtBy,
                       @sNow         AS UpdDT,
                       @pUpdBy       AS UpdBy,
                       ''            AS Response,
                       5             AS Priority,
                       @sNow         AS ActionDT
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC spa.SetSMSQueProcs @pXML = @sSMSReqXml,
                                    @pActionType = 'I',
                                    @pMainCompNo = @pMainCompNo,
                                    @pTestMode = 0,
                                    @pIsReturnRID = 'N',
                                    @pNonceToken = '',
                                    @pErrCode = @pErrCode OUTPUT,
                                    @pErrMsg = @pErrMsg OUTPUT;

            IF @pErrCode <> 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

			-- Gen 佣金設定
			EXEC spa.SetPokerSettleItemSetGenerate @pCompNo = @sCompNo,
                                           @pCageCodeIn = @sCageCodeIn,
                                           @pAgentCodeIn = @sAgentCodeIn,
                                           @pYearMth = @sYearMth,
                                           @pCurrCode = @sCurrCode,
                                           @pFxRate = 1,
                                           --@pChipCode = @pChipCode,
                                           --@pPlayType = @pPlayType,
                                           @pShowType = '',
                                           @pUpdBy = @pUpdBy,
                                           @pUpdDt = @sNow;
        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerTranCentre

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
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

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
