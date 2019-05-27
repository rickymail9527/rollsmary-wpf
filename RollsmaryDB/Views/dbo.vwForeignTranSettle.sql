SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwForeignTranSettle]
AS
WITH cteCashOutDiff AS (SELECT DISTINCT wForeignTranRID, wSettleRealWinLoss AS wCashOutDiff
                                                       FROM            dbo.eForeignTranSettle
                                                       WHERE        (wType = 'CUST_CASH'))
    SELECT        fts.RowID, fts.wForeignTourNo, fts.wForeignTranRID, fts.wTranDate, fts.wCompNo, fts.wCurDateTime, fts.wDate, fts.wShift, fts.wAgentCodeIn, fts.wCommRate, 
                              fts.wDrinkRate, fts.wDiscountRebateRate, fts.wAirTicketRebate, fts.wRatio, fts.wCapitalCurrCode, fts.wCapitalCommission, fts.wCapitalDrink, fts.wCapitalExpense, 
                              fts.wCapitalCashOut, fts.wCapitalDiscountRebate, fts.wCapitalAirTicketRebate, fts.wCapitalRealWinLoss, fts.wCustCurrCode, fts.wCustCommission, fts.wCustDrink, 
                              fts.wCustDiscountRebate, fts.wCustAirTicketRebate, fts.wCustRealWinLoss, fts.wSettleCurrCode, fts.wSettleCommission, fts.wSettleDrink, fts.wSettleExpense, 
                              fts.wSettleCashOut, fts.wSettleDiscountRebate, fts.wSettleAirTicketRebate, fts.wSettleRealWinLoss AS wSettleRealWinLoss, fts.wSettleRealWinLossDiff, 
                              fts.wSettleCommissionDiff, fts.wSettleDrinkDiff, fts.wSettleExchangeDiff, fts.wCommissionHKD, fts.wDrinkHKD, fts.wRealWinLossHKD, fts.wRealWinLossDiffHKD, 
                              fts.wCommissionDiffHKD, fts.wDrinkDiffHKD, fts.wExchangeDiffHKD, fts.wSettleDateTime, fts.wType, fts.wUpdBy, fts.wUpdDt, m.wAgentCode, 
                              m.wAgentCode_Display, m.wCName AS wAgentCName, m1.wAgentCode AS wForeignAgentCode, (CASE WHEN m1.RowID IS NULL 
                              THEN fts.wParticipantName ELSE m1.wAgentCode_Display END) AS wForeignAgentCode_Display, (CASE WHEN isnull(fts.wForeignAgentCodeIn, '') 
                              = '' THEN fts.wParticipantName ELSE m1.wCName END) AS wForeignAgentCName, ftd.wCapital, ftd.wWinLoss, ftd.wRolling, fts.wCapitalExpense AS wExpense, 
                              fts.wCapitalCashOut AS wCashOut, ft.wCustExtID, ft.wRefNo
     FROM            dbo.eForeignTranSettle AS fts LEFT OUTER JOIN
                              dbo.mAgent AS m ON fts.wAgentCodeIn = m.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mAgent AS m1 ON fts.wForeignAgentCodeIn = m1.wAgentCodeIn LEFT OUTER JOIN
                              dbo.eForeignTran AS ft ON ft.wForeignTourNo = fts.wForeignTourNo AND ft.RowID = fts.wForeignTranRID LEFT OUTER JOIN
                                  (SELECT        wForeignTranRID, MAX(wCapital) AS wCapital, SUM(wWinLoss) AS wWinLoss, SUM(wRolling) AS wRolling
                                    FROM            dbo.eForeignTranDtl
                                    WHERE        (wStatusForeign = '11')
                                    GROUP BY wForeignTranRID) AS ftd ON ftd.wForeignTranRID = fts.wForeignTranRID LEFT OUTER JOIN
                              cteCashOutDiff AS cod ON ftd.wForeignTranRID = cod.wForeignTranRID



GO
