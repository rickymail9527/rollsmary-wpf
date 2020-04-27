SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerRollingCard]
(
    @pAgentCodeIn AS VARCHAR(14),
    @pMainCompNo AS  INT,
    @pCageCodeIn AS  VARCHAR(14),
    @pCompNo AS      INT,
    @pUpdBy AS       BIGINT,
    @pErrCode        INT           OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT
)
AS
BEGIN
	--for dbml
	--SELECT '' AS RollTranNo
	--RETURN;

    SET NOCOUNT ON;

    DECLARE @sCardLst TABLE
    (
        wCardCode  VARCHAR(10),
        wIsNewCode VARCHAR(1)
    );

    DECLARE @sBeginTranCount INT = 0;

    DECLARE @sCurrCode               VARCHAR(3),
            @sChipCode               VARCHAR(10),
            @sRollingCentreBatchGuid VARCHAR(30),
            @sRollingCentreRefNo     VARCHAR(30),
            @sDate                   DATE,
            @sPeriodCodeIn           VARCHAR(14),
            @sShift                  CHAR(1),
            @sCardCode               VARCHAR(5),
            @sGuid                   VARCHAR(30);

    DECLARE @sRollingHdrXML XML,
            @sRollingDtlXML XML,
            @sNow           DATETIME2 = dbo.fnUTC8Now();


    SELECT @sCurrCode               = par.CurrCode,
           @sChipCode               = par.ChipCode,
           @sRollingCentreBatchGuid = par.RollingCentreBatchGuid,
           @sRollingCentreRefNo     = par.RollingCentreRefNo
    FROM dbo.PokerAgentRoll AS par
    WHERE par.RecStatus = 'A'
          AND par.AgentCodeIn = @pAgentCodeIn
		  AND par.CompNo = @pCompNo;


    IF (
           ISNULL(@sRollingCentreBatchGuid, '') = ''
           OR ISNULL(@sRollingCentreRefNo, '') = ''
       )
    BEGIN
        SET @pErrCode = 999;
        SET @pErrMsg = N'戶口沒有POKER出碼記錄';
        RETURN;
    END;

	-- 如果已有轉碼卡, 不用 call SetRollingV2, 直接 return RollTranNo
    IF NOT EXISTS
    (
        SELECT 1
        FROM RollsMary.dbo.eRollingCentreDtl AS ercd
		INNER JOIN RollsMary.dbo.eRollTran AS ert
			ON ert.wTranNo = ercd.wRefNo
        WHERE ercd.wType = 'ROLLING'
              AND ercd.wStatus = 'O'
			  AND ert.wStatus = 'O'
              AND ercd.wBatchGuid = @sRollingCentreBatchGuid
    )
    BEGIN
        SET @sGuid = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'CRL');

        INSERT INTO @sCardLst
        EXEC RollsMary.spq.GetCardCodeV2 @pCompNo = @pCompNo,
                                         @pAgentCodeIn = @pAgentCodeIn,
                                         @pType = '',
                                         @pRefNo = '',
                                         @pUsingCardCodeXML = NULL;

        SELECT TOP 1
               @sCardCode = scl.wCardCode
        FROM @sCardLst AS scl;

        SELECT @sDate  = ecs.wDate,
               @sShift = ecs.wShift
        FROM RollsMary.dbo.eCompShift AS ecs
        WHERE ecs.wCompNo = @pCompNo
              AND ecs.wCageCodeIn = @pCageCodeIn
              AND ecs.wComplete = 0;

        SELECT @sPeriodCodeIn = msp.wPeriodCodeIn
        FROM RollsMary.dbo.mSettlePeriod AS msp
        WHERE msp.wCompNo = @pCompNo
              AND msp.wCageCodeIn = @pCageCodeIn
              AND @sDate
              BETWEEN msp.wStartDate AND msp.wEndDate;

        SET @sRollingHdrXML
            = CONVERT(
                         XML,
                         N'<DataSet><Record wTmpRowID="1" wAgentCodeIn="' + ISNULL(@pAgentCodeIn, '') + '" wCompNo="' + ISNULL(CAST(@pCompNo AS VARCHAR(2)), '') + '" wCageCodeIn="'
                         + ISNULL(@pCageCodeIn, '') + '" wCounter="1" wDate="' + ISNULL(CAST(@sDate AS VARCHAR(50)), '') + '" wShift="' + ISNULL(@sShift, '') + '" wRollDateTime="'
                         + ISNULL(CAST(@sNow AS VARCHAR(50)), '') + '" wChipCode="' + ISNULL(@sChipCode, '') + '" wCurrCode="' + ISNULL(@sCurrCode, '')
                         + '" wStatus="O" wCustType="N" wPlayType="" wRateType="D" wSettleCurrCode="' + ISNULL(@sCurrCode, '') + '" wUpdBy="' + ISNULL(CAST(@pUpdBy AS VARCHAR(14)), '') + '" wUpdDt="'
                         + ISNULL(CAST(@sNow AS VARCHAR(50)), '') + '" wBatchGuid="' + ISNULL(@sRollingCentreBatchGuid, '')
                         + '" wIsMthInterestRoll="N" wIsLocalCapital="N" wIsSkipNation="N" wPeriodCodeIn="' + ISNULL(@sPeriodCodeIn, '')
                         + '" wFxRate="0" wFxRateChip="0" wIsRealCash="N" wRealCashAmt="0" wRealChipAmt="0" wNNChipAmt="0" wCashAmt="0" wCapitalAmt="0" wIOUAmt="0" wCIOUAmt="0" wMIOUAmt="0" wSetType="NORM" wPokerChipAmt="0" wIsPokerRoll="Y"/></DataSet>'
                     );
        SET @sRollingDtlXML
            = CONVERT(
                         XML,
                         N'<DataSet><Record wTmpHdrRowID="1" wAgentCodeIn="' + ISNULL(@pAgentCodeIn, '') + '" wTranRowID="0" wTranNo="" wCardCode="' + ISNULL(@sCardCode, '')
                         + '" wCashAmt="0" wCapitalAmt="0" wIOUAmt="0" wCIOUAmt="0" wMIOUAmt="0" wSettleInstantTranNo="" wRefNoOperate="" wRefNoForeign="" wRefNoBPlay="" wIOURefNo="" wShowType="" wTelbSessionID="0" wRemark="" wSetType="NORM" wUpdBy="'
                         + ISNULL(CAST(@pUpdBy AS VARCHAR(14)), '') + '" wUpdDt="' + ISNULL(CAST(@sNow AS VARCHAR(50)), '') + '" wGuid="' + ISNULL(@sGuid, '')
                         + '" wRolling="0" wTotalRolling="0" wTotalRollingKey="0" wIsOperateTran="N" wRollSource="" wPassShowTypeCheck="N" wChipType="A" wRecordStage="I"/></DataSet>'
                     );


        --SELECT CAST(@sRollingHdrXML AS NVARCHAR(MAX)),
        --       CAST(@sRollingDtlXML AS NVARCHAR(MAX));

        --SELECT @pMainCompNo, @pAgentCodeIn,@sRollingCentreBatchGuid, @sRollingHdrXML, @sRollingDtlXML

        EXEC RollsMary.spa.SetRollingV2 @pMainCompNo = @pMainCompNo,
                                        @pAgentCodeIn = @pAgentCodeIn,
                                        @pBatchGuid = @sRollingCentreBatchGuid,
                                        @pRollTranXml = @sRollingHdrXML OUTPUT,
                                        @pRollTranDtlXml = @sRollingDtlXML OUTPUT,
                                        @pPitTranXml = NULL,
                                        @pOpListXML = NULL,
                                        @pErrCode = @pErrCode OUTPUT,
                                        @pErrMsg = @pErrMsg OUTPUT;

    --SELECT @pErrCode,
    --       @pErrMsg;
    END;

    SELECT TOP 1
           ert.wTranNo AS RollTranNo
    FROM RollsMary.dbo.eRollingCentreDtl AS ercd
	INNER JOIN RollsMary.dbo.eRollTran AS ert
			ON ert.wTranNo = ercd.wRefNo
    WHERE ercd.wType = 'ROLLING'
          AND ercd.wStatus = 'O'
		  AND ert.wStatus = 'O'
          AND ercd.wBatchGuid = @sRollingCentreBatchGuid;
END;






GO
