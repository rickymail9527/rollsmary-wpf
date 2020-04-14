SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranDtl]
AS
SELECT
    ebptd.RowID,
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
FROM [RollsMary].[dbo].eBPlayTranDtl AS ebptd
WHERE 1 = 0;








GO
