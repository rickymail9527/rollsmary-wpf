SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranDtl]
AS
SELECT
    eftd.RowID,
    eftd.wForeignTranRID,
    eftd.wSeqNo,
    eftd.wCompNo,
    eftd.wCageCodeIn,
    eftd.wCurDateTime,
    eftd.wDate,
    eftd.wShift,
    eftd.wGunterID,
    eftd.wPeriodCodeIn,
    eftd.wGameSite,
    eftd.wGameSiteTax,
    eftd.wAgentCodeIn,
    eftd.wRollTranNo,
    eftd.wCommType,
    eftd.wCommRate,
    eftd.wDrinkRate,
    eftd.wDiscountRebateRate,
    eftd.wTableName,
    eftd.wPlayType,
    eftd.wRemark,
    eftd.wStatusPlace,
    eftd.wStatusForeign,
    eftd.wStatusSMS,
    eftd.wCapitalType,
    eftd.wCapital,
    eftd.wCapitalTypeTemp,
    eftd.wCapitalTemp,
    eftd.wCapitalTempSMS,
    eftd.wCapitalCurrCode,
    eftd.wCapitalFxRate,
    eftd.wCapitalFxRateDiv,
    eftd.wDateFxRate,
    eftd.wDateFxRateDiv,
    eftd.wCustAmount,
    eftd.wCustCurrCode,
    eftd.wCustFxRate,
    eftd.wCustFxRateDiv,
    eftd.wSettleCurrCode,
    eftd.wAmount,
    eftd.wCapitalToCompFxRate,
    eftd.wCapitalToCompFxRateDiv,
    eftd.wCustToCompFxRate,
    eftd.wCustToCompFxRateDiv,
    eftd.wRolling,
    eftd.wWinLoss,
    eftd.wSendAgentSMS,
    eftd.wOpenBalance,
    eftd.wOpenBalanceRemark,
    eftd.wStartBy,
    eftd.wEndBy,
    eftd.wUpdBy,
    eftd.wUpdDt,
    eftd.wGunterLogin,
    eftd.wGunterPassword,
    eftd.wExternalAgentCodeName,
    eftd.wFollowStaff,
    eftd.wCapitalTempRemark,
    eftd.wMainDailySeqNo,
    eftd.wOnTableCapitalAmt,
    eftd.wExpense,
    eftd.wCashOut,
    eftd.wCreditDay,
    eftd.wAirTicketRebate,
    eftd.wInDateTime,
    eftd.wOutDateTime,
    eftd.wAuthBy,
    eftd.wPoint,
    eftd.wFollowStaffTel,
    eftd.wCapitalThisGame,
    eftd.wCreditExpireDate,
    eftd.wQuickRepayDay,
    eftd.wQuickRepayExpireDate,
    eftd.wQuickRepayCommRebateRate,
    eftd.wForeignCashRollQuickRepayRebateRate,
    eftd.wGambleTableDownAmt,
    eftd.wGambleTableUpAmt,
    eftd.wCapitalTmpStr,
    eftd.wIsTourFinish
FROM [RollsMary].[dbo].eForeignTranDtl AS eftd
WHERE 1 = 0;








GO
