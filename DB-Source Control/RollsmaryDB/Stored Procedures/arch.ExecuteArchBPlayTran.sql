SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchBPlayTran]
    /*
		eBPlayExchangeLog
		eBPlayTran
		eBPlayTranAgent
		eBPlayTranDtl
		eBPlayTranDtlInOut
		eBPlayTranDtlPhoto
		eBPlayTranSettle
		eBPlayTranSMS
	*/

    -- Add the parameters for the stored procedure here
    @pCutOffDate DATETIME2,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS OFF;

    ----------------------------------------

    DECLARE @sContext_info VARBINARY(128),
            @sTableName VARCHAR(50),
            @sBeginTranCount INT = 0;

    SET @sContext_info = CAST('skipLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    SET @sContext_info = CAST('skiptableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    ----------------------------------------

    PRINT 'eBPlayExchangeLog, eBPlayTran, eBPlayTranAgent, eBPlayTranDtl, eBPlayTranDtlInOut, eBPlayTranDtlPhoto, eBPlayTranSettle, eBPlayTranSMS';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;

            SET @sTableName = 'eBPlayTranSettle';

            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranSettle ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranSettle
            (
                RowID,
                wRefNo,
                wCompNo,
                wCurDateTime,
                wDate,
                wShift,
                wAgentCodeIn,
                wCommRate,
                wRatio,
                wCapitalCurrCode,
                wCapitalCommission,
                wCapitalDrink,
                wCapitalExpense,
                wCapitalCashOut,
                wCapitalDiscountRebate,
                wCapitalRealWinLoss,
                wCustCurrCode,
                wCustCommission,
                wCustDrink,
                wCustDiscountRebate,
                wCustRealWinLoss,
                wSettleCurrCode,
                wSettleCommission,
                wSettleDrink,
                wSettleDiscountRebate,
                wSettleRealWinLoss,
                wSettleRealWinLossDiff,
                wSettleCommissionDiff,
                wSettleDrinkDiff,
                wSettleExchangeDiff,
                wCommissionHKD,
                wDrinkHKD,
                wRealWinLossHKD,
                wRealWinLossDiffHKD,
                wCommissionDiffHKD,
                wDrinkDiffHKD,
                wExchangeDiffHKD,
                wSettleDateTime,
                wType,
                wUpdBy,
                wUpdDt,
                wBPlayTranRID,
                wTranDate,
                wBPlayAgentCodeIn,
                wParticipantName,
                wDrinkRate,
                wFxRate,
                wDiscountRebateRate,
                wAirTicketRebate,
                wCapitalAirTicketRebate,
                wCustAirTicketRebate,
                wSettleExpense,
                wSettleCashOut,
                wSettleAirTicketRebate,
                wRemark,
                wCapitalTips,
                wTableCheckOutAmt,
                wDiff,
                wRollTranDtlRID,
                wRollTranYearMth,
                wSettleInstantTranNo
            )
            SELECT ebpt.RowID,
                   ebpts.wRefNo,
                   ebpts.wCompNo,
                   ebpts.wCurDateTime,
                   ebpts.wDate,
                   ebpts.wShift,
                   ebpts.wAgentCodeIn,
                   ebpts.wCommRate,
                   ebpts.wRatio,
                   ebpts.wCapitalCurrCode,
                   ebpts.wCapitalCommission,
                   ebpts.wCapitalDrink,
                   ebpts.wCapitalExpense,
                   ebpts.wCapitalCashOut,
                   ebpts.wCapitalDiscountRebate,
                   ebpts.wCapitalRealWinLoss,
                   ebpts.wCustCurrCode,
                   ebpts.wCustCommission,
                   ebpts.wCustDrink,
                   ebpts.wCustDiscountRebate,
                   ebpts.wCustRealWinLoss,
                   ebpts.wSettleCurrCode,
                   ebpts.wSettleCommission,
                   ebpts.wSettleDrink,
                   ebpts.wSettleDiscountRebate,
                   ebpts.wSettleRealWinLoss,
                   ebpts.wSettleRealWinLossDiff,
                   ebpts.wSettleCommissionDiff,
                   ebpts.wSettleDrinkDiff,
                   ebpts.wSettleExchangeDiff,
                   ebpts.wCommissionHKD,
                   ebpts.wDrinkHKD,
                   ebpts.wRealWinLossHKD,
                   ebpts.wRealWinLossDiffHKD,
                   ebpts.wCommissionDiffHKD,
                   ebpts.wDrinkDiffHKD,
                   ebpts.wExchangeDiffHKD,
                   ebpts.wSettleDateTime,
                   ebpts.wType,
                   ebpts.wUpdBy,
                   ebpts.wUpdDt,
                   ebpts.wBPlayTranRID,
                   ebpts.wTranDate,
                   ebpts.wBPlayAgentCodeIn,
                   ebpts.wParticipantName,
                   ebpts.wDrinkRate,
                   ebpts.wFxRate,
                   ebpts.wDiscountRebateRate,
                   ebpts.wAirTicketRebate,
                   ebpts.wCapitalAirTicketRebate,
                   ebpts.wCustAirTicketRebate,
                   ebpts.wSettleExpense,
                   ebpts.wSettleCashOut,
                   ebpts.wSettleAirTicketRebate,
                   ebpts.wRemark,
                   ebpts.wCapitalTips,
                   ebpts.wTableCheckOutAmt,
                   ebpts.wDiff,
                   ebpts.wRollTranDtlRID,
                   ebpts.wRollTranYearMth,
                   ebpts.wSettleInstantTranNo
            FROM RollsMary.dbo.eBPlayTranSettle AS ebpts
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.wAgentCodeIn = ebpts.wAgentCodeIn
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranSettle yebpts
                    ON ebpts.RowID = yebpts.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebpts.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranSettle OFF;

            SET @sTableName = 'eBPlayExchangeLog';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayExchangeLog ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayExchangeLog
            (
                RowID,
                wBPlayRefNo,
                wSeqNo,
                wTranType,
                wAgentCodeIn,
                wCashChip,
                wRemark,
                wAgentCode,
                wCName,
                wGuidGen,
                wGuidVoid,
                wStatus,
                wCurrCode,
                wRequestLog
            )
            SELECT ebpel.RowID,
                   ebpel.wBPlayRefNo,
                   ebpel.wSeqNo,
                   ebpel.wTranType,
                   ebpel.wAgentCodeIn,
                   ebpel.wCashChip,
                   ebpel.wRemark,
                   ebpel.wAgentCode,
                   ebpel.wCName,
                   ebpel.wGuidGen,
                   ebpel.wGuidVoid,
                   ebpel.wStatus,
                   ebpel.wCurrCode,
                   ebpel.wRequestLog
            FROM RollsMary.dbo.eBPlayExchangeLog AS ebpel
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.wAgentCodeIn = ebpel.wAgentCodeIn
                LEFT JOIN RollsMaryArch.dbo.eBPlayExchangeLog yebpel
                    ON ebpel.RowID = yebpel.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebpel.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayExchangeLog OFF;
            SET @sTableName = 'eBPlayTranDtlPhoto';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtlPhoto ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranDtlPhoto
            (
                RowID,
                wBPlayTranDtlRID,
                wSeqNo,
                wPhoto,
                wStatus,
                wUpdBy,
                wUpdDt
            )
            SELECT ebptdp.RowID,
                   ebptdp.wBPlayTranDtlRID,
                   ebptdp.wSeqNo,
                   ebptdp.wPhoto,
                   ebptdp.wStatus,
                   ebptdp.wUpdBy,
                   ebptdp.wUpdDt
            FROM RollsMary.dbo.eBPlayTranDtlPhoto AS ebptdp
                INNER JOIN RollsMary.dbo.eBPlayTranDtl AS ebptd
                    ON ebptd.RowID = ebptdp.wBPlayTranDtlRID
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranDtlPhoto yebptdp
                    ON ebptdp.RowID = yebptdp.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebptdp.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtlPhoto OFF;
            SET @sTableName = 'eBPlayTranDtlInOut';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtlInOut ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranDtlInOut
            (
                RowID,
                wBPlayTranDtlRID,
                wCurDateTime,
                wInOutType,
                wAmount,
                wCustFxRate,
                wCustFxRateDiv,
                wCustToCompFxRate,
                wCustToCompFxRateDiv,
                wRemark,
                wUpdBy,
                wUpdDt,
                wCustomerRID,
                wCustExtID,
                wCustExtName,
                wRefNo,
                wCustName,
                wCustToBPlaySiteFxRate,
                wCustToBPlaySiteFxRateDiv,
                wExpType
            )
            SELECT ebptdio.RowID,
                   ebptdio.wBPlayTranDtlRID,
                   ebptdio.wCurDateTime,
                   ebptdio.wInOutType,
                   ebptdio.wAmount,
                   ebptdio.wCustFxRate,
                   ebptdio.wCustFxRateDiv,
                   ebptdio.wCustToCompFxRate,
                   ebptdio.wCustToCompFxRateDiv,
                   ebptdio.wRemark,
                   ebptdio.wUpdBy,
                   ebptdio.wUpdDt,
                   ebptdio.wCustomerRID,
                   ebptdio.wCustExtID,
                   ebptdio.wCustExtName,
                   ebptdio.wRefNo,
                   ebptdio.wCustName,
                   ebptdio.wCustToBPlaySiteFxRate,
                   ebptdio.wCustToBPlaySiteFxRateDiv,
                   ebptdio.wExpType
            FROM RollsMary.dbo.eBPlayTranDtlInOut AS ebptdio
                INNER JOIN RollsMary.dbo.eBPlayTranDtl AS ebptd
                    ON ebptd.RowID = ebptdio.wBPlayTranDtlRID
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranDtlInOut ybptdio
                    ON ebptdio.RowID = ybptdio.RowID
            WHERE ebptdio.wCurDateTime < @pCutOffDate
                  AND ybptdio.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtlInOut OFF;

            SET @sTableName = 'eBPlayTranSMS';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranSMS ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranSMS
            (
                RowID,
                wDate,
                wSMSType,
                wRecType,
                wAgentCodeIn,
                wBPlayTranRID,
                wBPlayTranDtlRID,
                wSMSRID,
                wMessage,
                wSendDateTime,
                wStatus,
                wUpdBy,
                wUpdDt,
                wNeedNotSend
            )
            SELECT ebtsms.RowID,
                   ebtsms.wDate,
                   ebtsms.wSMSType,
                   ebtsms.wRecType,
                   ebtsms.wAgentCodeIn,
                   ebtsms.wBPlayTranRID,
                   ebtsms.wBPlayTranDtlRID,
                   ebtsms.wSMSRID,
                   ebtsms.wMessage,
                   ebtsms.wSendDateTime,
                   ebtsms.wStatus,
                   ebtsms.wUpdBy,
                   ebtsms.wUpdDt,
                   ebtsms.wNeedNotSend
            FROM RollsMary.dbo.eBPlayTranSMS AS ebtsms
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebtsms.wBPlayTranRID
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranSMS yebtsms
                    ON ebtsms.RowID = yebtsms.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebtsms.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranSMS OFF;
            SET @sTableName = 'eBPlayTranAgent';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranAgent ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranAgent
            (
                RowID,
                wBPlayTranRID,
                wAgentCodeIn,
                wParticipantName,
                wParticipantType,
                wRatio,
                wCommRate,
                wUpdBy,
                wUpdDt,
                wShareRatio
            )
            SELECT ecwltd.RowID,
                   ecwltd.wBPlayTranRID,
                   ecwltd.wAgentCodeIn,
                   ecwltd.wParticipantName,
                   ecwltd.wParticipantType,
                   ecwltd.wRatio,
                   ecwltd.wCommRate,
                   ecwltd.wUpdBy,
                   ecwltd.wUpdDt,
                   ecwltd.wShareRatio
            FROM RollsMary.dbo.eBPlayTranAgent AS ecwltd
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ecwltd.wBPlayTranRID
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranAgent yecwltd
                    ON ecwltd.RowID = yecwltd.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yecwltd.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranAgent OFF;
            SET @sTableName = 'eBPlayTranDtl';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtl ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTranDtl
            (
                RowID,
                wBPlayTranRID,
                wSeqNo,
                wCompNo,
                wCageCodeIn,
                wCurDateTime,
                wDate,
                wShift,
                wGunterID,
                wPeriodCodeIn,
                wGameSite,
                wGameSiteTax,
                wAgentCodeIn,
                wRollTranNo,
                wCommType,
                wCommRate,
                wDrinkRate,
                wDiscountRebateRate,
                wTableName,
                wPlayType,
                wRemark,
                wStatusPlace,
                wStatusBPlay,
                wStatusSMS,
                wCapitalType,
                wCapital,
                wCapitalTemp,
                wCapitalTempSMS,
                wCapitalCurrCode,
                wCapitalFxRate,
                wCapitalFxRateDiv,
                wCustAmount,
                wCustCurrCode,
                wCustFxRate,
                wCustFxRateDiv,
                wSettleCurrCode,
                wAmount,
                wCapitalToCompFxRate,
                wCapitalToCompFxRateDiv,
                wCustToCompFxRate,
                wCustToCompFxRateDiv,
                wRolling,
                wWinLoss,
                wSendAgentSMS,
                wOpenBalance,
                wOpenBalanceRemark,
                wStartBy,
                wEndBy,
                wUpdBy,
                wUpdDt,
                wGunterLogin,
                wGunterPassword,
                wExternalAgentCodeName,
                wFollowStaff,
                wCapitalTempRemark,
                wMainDailySeqNo,
                wOnTableCapitalAmt,
                wExpense,
                wCashOut,
                wCreditDay,
                wAirTicketRebate,
                wCustType,
                wTableCheckOutAmt,
                wAgentPaySettle,
                wChipCode,
                wAuthBy,
                wRollAmount
            )
            SELECT ebptd.RowID,
                   ebptd.wBPlayTranRID,
                   ebptd.wSeqNo,
                   ebptd.wCompNo,
                   ebptd.wCageCodeIn,
                   ebptd.wCurDateTime,
                   ebptd.wDate,
                   ebptd.wShift,
                   ebptd.wGunterID,
                   ebptd.wPeriodCodeIn,
                   ebptd.wGameSite,
                   ebptd.wGameSiteTax,
                   ebptd.wAgentCodeIn,
                   ebptd.wRollTranNo,
                   ebptd.wCommType,
                   ebptd.wCommRate,
                   ebptd.wDrinkRate,
                   ebptd.wDiscountRebateRate,
                   ebptd.wTableName,
                   ebptd.wPlayType,
                   ebptd.wRemark,
                   ebptd.wStatusPlace,
                   ebptd.wStatusBPlay,
                   ebptd.wStatusSMS,
                   ebptd.wCapitalType,
                   ebptd.wCapital,
                   ebptd.wCapitalTemp,
                   ebptd.wCapitalTempSMS,
                   ebptd.wCapitalCurrCode,
                   ebptd.wCapitalFxRate,
                   ebptd.wCapitalFxRateDiv,
                   ebptd.wCustAmount,
                   ebptd.wCustCurrCode,
                   ebptd.wCustFxRate,
                   ebptd.wCustFxRateDiv,
                   ebptd.wSettleCurrCode,
                   ebptd.wAmount,
                   ebptd.wCapitalToCompFxRate,
                   ebptd.wCapitalToCompFxRateDiv,
                   ebptd.wCustToCompFxRate,
                   ebptd.wCustToCompFxRateDiv,
                   ebptd.wRolling,
                   ebptd.wWinLoss,
                   ebptd.wSendAgentSMS,
                   ebptd.wOpenBalance,
                   ebptd.wOpenBalanceRemark,
                   ebptd.wStartBy,
                   ebptd.wEndBy,
                   ebptd.wUpdBy,
                   ebptd.wUpdDt,
                   ebptd.wGunterLogin,
                   ebptd.wGunterPassword,
                   ebptd.wExternalAgentCodeName,
                   ebptd.wFollowStaff,
                   ebptd.wCapitalTempRemark,
                   ebptd.wMainDailySeqNo,
                   ebptd.wOnTableCapitalAmt,
                   ebptd.wExpense,
                   ebptd.wCashOut,
                   ebptd.wCreditDay,
                   ebptd.wAirTicketRebate,
                   ebptd.wCustType,
                   ebptd.wTableCheckOutAmt,
                   ebptd.wAgentPaySettle,
                   ebptd.wChipCode,
                   ebptd.wAuthBy,
                   ebptd.wRollAmount
            FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
                LEFT JOIN RollsMaryArch.dbo.eBPlayTranDtl yebptd
                    ON ebptd.RowID = yebptd.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebptd.RowID IS NULL;;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTranDtl OFF;
            SET @sTableName = 'eBPlayTran';
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTran ON;
            INSERT INTO RollsMaryArch.dbo.eBPlayTran
            (
                RowID,
                wCompNo,
                wCageCodeIn,
                wCurDateTime,
                wDate,
                wShift,
                wPeriodCodeIn,
                wRefNo,
                wSPIOURefNo,
                wAgentCodeIn,
                wCustomerRID,
                wCustCName,
                wBPlayType,
                wStatus,
                wStatusSMS,
                wCurrCode,
                wCapital,
                wRolling,
                wWinLoss,
                wStartDate,
                wEndDate,
                wLastSeqNo,
                wUpdBy,
                wUpdDt,
                wCountryCode,
                wCustExtID,
                wCustExtName,
                wCompCommRate,
                wCompDrinkRate,
                wCompDiscountRebateRate,
                wCapLimit,
                wGuarantor,
                wExchangeStatus,
                wCapLimitAmt,
                wForeignType,
                wForeignCommRate,
                wIsSecretPlay,
                wIsMaxIOU,
                wStoreLocal,
                wLocalFxRate,
                wLocalFxRateDiff,
                wMaxIOUHoldAmt,
                wIsStoreLocal,
                wTelbSessionID,
                wTelebetRid,
                wTelebetSessionID,
                wExchangeCurrCode,
                wIOURtnDigit,
                wRollSource,
                wIsDiffRate,
                wRateType,
                wSourceCurrCode
            )
            SELECT ebpt.RowID,
                   ebpt.wCompNo,
                   ebpt.wCageCodeIn,
                   ebpt.wCurDateTime,
                   ebpt.wDate,
                   ebpt.wShift,
                   ebpt.wPeriodCodeIn,
                   ebpt.wRefNo,
                   ebpt.wSPIOURefNo,
                   ebpt.wAgentCodeIn,
                   ebpt.wCustomerRID,
                   ebpt.wCustCName,
                   ebpt.wBPlayType,
                   ebpt.wStatus,
                   ebpt.wStatusSMS,
                   ebpt.wCurrCode,
                   ebpt.wCapital,
                   ebpt.wRolling,
                   ebpt.wWinLoss,
                   ebpt.wStartDate,
                   ebpt.wEndDate,
                   ebpt.wLastSeqNo,
                   ebpt.wUpdBy,
                   ebpt.wUpdDt,
                   ebpt.wCountryCode,
                   ebpt.wCustExtID,
                   ebpt.wCustExtName,
                   ebpt.wCompCommRate,
                   ebpt.wCompDrinkRate,
                   ebpt.wCompDiscountRebateRate,
                   ebpt.wCapLimit,
                   ebpt.wGuarantor,
                   ebpt.wExchangeStatus,
                   ebpt.wCapLimitAmt,
                   ebpt.wForeignType,
                   ebpt.wForeignCommRate,
                   ebpt.wIsSecretPlay,
                   ebpt.wIsMaxIOU,
                   ebpt.wStoreLocal,
                   ebpt.wLocalFxRate,
                   ebpt.wLocalFxRateDiff,
                   ebpt.wMaxIOUHoldAmt,
                   ebpt.wIsStoreLocal,
                   ebpt.wTelbSessionID,
                   ebpt.wTelebetRid,
                   ebpt.wTelebetSessionID,
                   ebpt.wExchangeCurrCode,
                   ebpt.wIOURtnDigit,
                   ebpt.wRollSource,
                   ebpt.wIsDiffRate,
                   ebpt.wRateType,
                   ebpt.wSourceCurrCode
            FROM RollsMary.dbo.eBPlayTran ebpt
                LEFT JOIN RollsMaryArch.dbo.eBPlayTran yebpt
                    ON ebpt.RowID = ebpt.RowID
            WHERE ebpt.wCurDateTime < @pCutOffDate
                  AND yebpt.RowID IS NULL;
            SET IDENTITY_INSERT RollsMaryArch.dbo.eBPlayTran OFF;
            SET @sTableName = 'eBPlayTranSettle';

            DELETE FROM ebpts
            FROM RollsMary.dbo.eBPlayTranSettle AS ebpts
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.wAgentCodeIn = ebpts.wAgentCodeIn
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayExchangeLog';

            DELETE FROM ebpel
            FROM RollsMary.dbo.eBPlayExchangeLog AS ebpel
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.wAgentCodeIn = ebpel.wAgentCodeIn
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTranDtlPhoto';

            DELETE FROM ebptdp
            FROM RollsMary.dbo.eBPlayTranDtlPhoto AS ebptdp
                INNER JOIN RollsMary.dbo.eBPlayTranDtl AS ebptd
                    ON ebptd.RowID = ebptdp.wBPlayTranDtlRID
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTranDtlInOut';

            DELETE FROM ebptdio
            FROM RollsMary.dbo.eBPlayTranDtlInOut AS ebptdio
                INNER JOIN RollsMary.dbo.eBPlayTranDtl AS ebptd
                    ON ebptd.RowID = ebptdio.wBPlayTranDtlRID
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTranSMS';

            DELETE FROM ebtsms
            FROM RollsMary.dbo.eBPlayTranSMS AS ebtsms
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebtsms.wBPlayTranRID
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTranAgent';

            DELETE FROM ebpta
            FROM RollsMary.dbo.eBPlayTranAgent AS ebpta
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebpta.wBPlayTranRID
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTranDtl';

            DELETE FROM ebptd
            FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
                INNER JOIN RollsMary.dbo.eBPlayTran AS ebpt
                    ON ebpt.RowID = ebptd.wBPlayTranRID
            WHERE ebpt.wCurDateTime < @pCutOffDate;

            SET @sTableName = 'eBPlayTran';

            DELETE FROM RollsMary.dbo.eBPlayTran
            WHERE wCurDateTime < @pCutOffDate;

            IF @sBeginTranCount = 0
               AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @xstate INT;

        SELECT @pErrCode = ERROR_NUMBER(),
               @pErrMsg = CONCAT(@pErrMsg, CHAR(10), @sTableName, ' - ', '(', ERROR_NUMBER(), ') ', ERROR_MESSAGE()),
               @xstate = XACT_STATE();

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
    END CATCH;
END;




GO
