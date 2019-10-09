SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranSettle]
AS
SELECT
    ebpts.RowID,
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
FROM [RollsMary].[dbo].eBPlayTranSettle AS ebpts
WHERE 1 = 0;








GO
