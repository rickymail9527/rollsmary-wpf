SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwBPlayTranSettle]
AS
SELECT        fts.RowID, fts.wRefNo, fts.wBPlayTranRID, fts.wTranDate, fts.wCompNo, fts.wCurDateTime, fts.wDate, fts.wShift, fts.wAgentCodeIn, fts.wCommRate, fts.wDrinkRate, 
                         fts.wDiscountRebateRate, fts.wAirTicketRebate, fts.wRatio, fts.wCapitalCurrCode, fts.wCapitalCommission, fts.wCapitalDrink, fts.wCapitalExpense, 
                         fts.wCapitalCashOut, fts.wCapitalDiscountRebate, fts.wCapitalAirTicketRebate, fts.wCapitalRealWinLoss, fts.wCustCurrCode, fts.wCustCommission, fts.wCustDrink, 
                         fts.wCustDiscountRebate, fts.wCustAirTicketRebate, fts.wCustRealWinLoss, fts.wSettleCurrCode, fts.wSettleCommission, fts.wSettleDrink, fts.wSettleExpense, 
                         fts.wSettleCashOut, fts.wSettleDiscountRebate, fts.wSettleAirTicketRebate, fts.wSettleRealWinLoss, fts.wSettleRealWinLossDiff, fts.wSettleCommissionDiff, 
                         fts.wSettleDrinkDiff, fts.wSettleExchangeDiff, fts.wCommissionHKD, fts.wDrinkHKD, fts.wRealWinLossHKD, fts.wRealWinLossDiffHKD, fts.wCommissionDiffHKD, 
                         fts.wDrinkDiffHKD, fts.wExchangeDiffHKD, fts.wSettleDateTime, fts.wType, fts.wUpdBy, fts.wUpdDt, m.wAgentCode, m.wAgentCode_Display, 
                         m.wCName AS wAgentCName, m1.wAgentCode AS wBPlayAgentCode, (CASE WHEN m1.RowID IS NULL 
                         THEN fts.wParticipantName ELSE m1.wAgentCode_Display END) AS wBPlayAgentCode_Display, (CASE WHEN isnull(fts.wBPlayAgentCodeIn, '') 
                         = '' THEN fts.wParticipantName ELSE m1.wCName END) AS wBPlayAgentCName, ftd.wCapital, ftd.wWinLoss, ftd.wRolling, fts.wCapitalExpense AS wExpense, 
                         fts.wCapitalCashOut AS wCashOut, fts.wTableCheckOutAmt
FROM            dbo.eBPlayTranSettle AS fts LEFT OUTER JOIN
                         dbo.mAgent AS m ON fts.wAgentCodeIn = m.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mAgent AS m1 ON fts.wBPlayAgentCodeIn = m1.wAgentCodeIn LEFT OUTER JOIN
                             (SELECT        wBPlayTranRID, MAX(wCapital) AS wCapital, SUM(wWinLoss) AS wWinLoss, SUM(wRolling) AS wRolling
                               FROM            dbo.eBPlayTranDtl
                               WHERE        (wStatusBPlay = '11')
                               GROUP BY wBPlayTranRID) AS ftd ON ftd.wBPlayTranRID = fts.wBPlayTranRID

GO
