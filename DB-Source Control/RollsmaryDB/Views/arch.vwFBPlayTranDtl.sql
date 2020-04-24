SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTranDtl]
AS
SELECT
    efptd.RowID,
    efptd.wFBPlayTranRID,
    efptd.wSeqNo,
    efptd.wCompNo,
    efptd.wCageCodeIn,
    efptd.wCurDateTime,
    efptd.wDate,
    efptd.wShift,
    efptd.wGunterID,
    efptd.wPeriodCodeIn,
    efptd.wGameSite,
    efptd.wGameSiteTax,
    efptd.wAgentCodeIn,
    efptd.wRollTranNo,
    efptd.wCommType,
    efptd.wCommRate,
    efptd.wDrinkRate,
    efptd.wDiscountRebateRate,
    efptd.wTableName,
    efptd.wPlayType,
    efptd.wRemark,
    efptd.wStatusPlace,
    efptd.wStatusFBPlay,
    efptd.wStatusSMS,
    efptd.wCapitalType,
    efptd.wCapital,
    efptd.wCapitalTemp,
    efptd.wCapitalTempSMS,
    efptd.wCapitalCurrCode,
    efptd.wCapitalFxRate,
    efptd.wCapitalFxRateDiv,
    efptd.wCustAmount,
    efptd.wCustCurrCode,
    efptd.wCustFxRate,
    efptd.wCustFxRateDiv,
    efptd.wSettleCurrCode,
    efptd.wAmount,
    efptd.wCapitalToCompFxRate,
    efptd.wCapitalToCompFxRateDiv,
    efptd.wCustToCompFxRate,
    efptd.wCustToCompFxRateDiv,
    efptd.wRolling,
    efptd.wWinLoss,
    efptd.wSendAgentSMS,
    efptd.wOpenBalance,
    efptd.wOpenBalanceRemark,
    efptd.wStartBy,
    efptd.wEndBy,
    efptd.wUpdBy,
    efptd.wUpdDt,
    efptd.wGunterLogin,
    efptd.wGunterPassword,
    efptd.wExternalAgentCodeName,
    efptd.wFollowStaff,
    efptd.wCapitalTempRemark,
    efptd.wMainDailySeqNo,
    efptd.wOnTableCapitalAmt,
    efptd.wExpense,
    efptd.wCashOut,
    efptd.wCreditDay,
    efptd.wAirTicketRebate,
    efptd.wCustType,
    efptd.wTableCheckOutAmt
FROM [RollsMary].[dbo].eFBPlayTranDtl AS efptd
WHERE 1 = 0;








GO
