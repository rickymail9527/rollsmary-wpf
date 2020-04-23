SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTranSettle]
AS
SELECT
    efpts.RowID,
    efpts.wRefNo,
    efpts.wCompNo,
    efpts.wCurDateTime,
    efpts.wDate,
    efpts.wShift,
    efpts.wAgentCodeIn,
    efpts.wCommRate,
    efpts.wRatio,
    efpts.wCapitalCurrCode,
    efpts.wCapitalCommission,
    efpts.wCapitalDrink,
    efpts.wCapitalExpense,
    efpts.wCapitalCashOut,
    efpts.wCapitalDiscountRebate,
    efpts.wCapitalRealWinLoss,
    efpts.wCustCurrCode,
    efpts.wCustCommission,
    efpts.wCustDrink,
    efpts.wCustDiscountRebate,
    efpts.wCustRealWinLoss,
    efpts.wSettleCurrCode,
    efpts.wSettleCommission,
    efpts.wSettleDrink,
    efpts.wSettleDiscountRebate,
    efpts.wSettleRealWinLoss,
    efpts.wSettleRealWinLossDiff,
    efpts.wSettleCommissionDiff,
    efpts.wSettleDrinkDiff,
    efpts.wSettleExchangeDiff,
    efpts.wCommissionHKD,
    efpts.wDrinkHKD,
    efpts.wRealWinLossHKD,
    efpts.wRealWinLossDiffHKD,
    efpts.wCommissionDiffHKD,
    efpts.wDrinkDiffHKD,
    efpts.wExchangeDiffHKD,
    efpts.wSettleDateTime,
    efpts.wType,
    efpts.wUpdBy,
    efpts.wUpdDt,
    efpts.wFBPlayTranRID,
    efpts.wTranDate,
    efpts.wFBPlayAgentCodeIn,
    efpts.wParticipantName,
    efpts.wDrinkRate,
    efpts.wFxRate,
    efpts.wDiscountRebateRate,
    efpts.wAirTicketRebate,
    efpts.wCapitalAirTicketRebate,
    efpts.wCustAirTicketRebate,
    efpts.wSettleExpense,
    efpts.wSettleCashOut,
    efpts.wSettleAirTicketRebate,
    efpts.wRemark,
    efpts.wCapitalTips,
    efpts.wTableCheckOutAmt
FROM [RollsMary].[dbo].eFBPlayTranSettle AS efpts
WHERE 1 = 0;








GO
