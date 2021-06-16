SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranSettle]
AS
SELECT
    efts.RowID,
    efts.wCompNo,
    efts.wCurDateTime,
    efts.wDate,
    efts.wShift,
    efts.wAgentCodeIn,
    efts.wCapitalType,
    efts.wCommRate,
    efts.wRatio,
    efts.wCapitalCurrCode,
    efts.wCapitalCommission,
    efts.wCapitalDrink,
    efts.wCapitalExpense,
    efts.wCapitalCashOut,
    efts.wCapitalCashIn,
    efts.wCapitalRedEnv,
    efts.wCapitalPettyCash,
    efts.wCapitalExpRebate,
    efts.wCapitalDiscountRebate,
    efts.wCapitalRealWinLoss,
    efts.wCustCurrCode,
    efts.wCustCommission,
    efts.wCustDrink,
    efts.wCustDiscountRebate,
    efts.wCustRealWinLoss,
    efts.wSettleCurrCode,
    efts.wSettleCommission,
    efts.wSettleDrink,
    efts.wSettleDiscountRebate,
    efts.wSettleRealWinLoss,
    efts.wSettleRealWinLossDiff,
    efts.wSettleCommissionDiff,
    efts.wSettleDrinkDiff,
    efts.wSettleExchangeDiff,
    efts.wCommissionHKD,
    efts.wDrinkHKD,
    efts.wRealWinLossHKD,
    efts.wRealWinLossDiffHKD,
    efts.wCommissionDiffHKD,
    efts.wDrinkDiffHKD,
    efts.wExchangeDiffHKD,
    efts.wSettleDateTime,
    efts.wType,
    efts.wUpdBy,
    efts.wUpdDt,
    efts.wForeignTourNo,
    efts.wForeignTranRID,
    efts.wTranDate,
    efts.wForeignAgentCodeIn,
    efts.wParticipantName,
    efts.wDrinkRate,
    efts.wFxRate,
    efts.wDiscountRebateRate,
    efts.wAirTicketRebate,
    efts.wCapitalAirTicketRebate,
    efts.wCustAirTicketRebate,
    efts.wSettleExpense,
    efts.wSettleCashOut,
    efts.wSettleCashIn,
    efts.wSettleRedEnv,
    efts.wSettlePettyCash,
    efts.wSettleExpRebate,
    efts.wSettleAirTicketRebate,
    efts.wCapitalQuickRepayCommRebate,
    efts.wCustQuickRepayCommRebate,
    efts.wSettleQuickRepayCommRebate,
    efts.wCapitalFCashRollQuickRepayRebate,
    efts.wCustFCashRollQuickRepayRebate,
    efts.wSettleFCashRollQuickRepayRebate,
    efts.wRemark,
    efts.wCapitalTips,
    efts.wDateFxRate,
    efts.wDateFxRateDiv
FROM [RollsMary].[dbo].eForeignTranSettle AS efts
WHERE 1 = 0;








GO
