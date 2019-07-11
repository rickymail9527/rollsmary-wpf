CREATE PROCEDURE [spq].[GetForeignTranSettleByTourNo]
(
	@pForeignTourNo varchar(20)
)
AS
BEGIN
    SELECT fts.wSettleDateTime, fts.wAgentCodeIn, m.wAgentCode, ft.wRefNo, ft.wCustExtID, ftd.wCapital, ftd.wWinLoss, ftd.wRolling, fts.wCommRate, fts.wDrinkRate, fts.wDiscountRebateRate
		,fts.wAirTicketRebate, fts.wCustCommission, fts.wCapitalDrink, fts.wCapitalExpense AS wExpense, fts.wCapitalDiscountRebate, fts.wCapitalCashOut AS wCashOut, fts.wRatio
		,fts.wCapitalRealWinLoss, fts.wCapitalCurrCode, fts.wCustCurrCode, fts.wCustRealWinLoss, fts.RowID, fts.wForeignTourNo, fts.wSettleCommission, fts.wSettleRealWinLoss, fts.wType                              
     FROM dbo.eForeignTranSettle AS fts LEFT OUTER JOIN	 
          dbo.mAgent AS m ON fts.wAgentCodeIn = m.wAgentCodeIn LEFT OUTER JOIN
          dbo.eForeignTran AS ft ON ft.wForeignTourNo = fts.wForeignTourNo AND ft.RowID = fts.wForeignTranRID LEFT OUTER JOIN
		  (SELECT wForeignTranRID, MAX(wCapital) AS wCapital, SUM(wWinLoss) AS wWinLoss, SUM(wRolling) AS wRolling
			  FROM dbo.eForeignTranDtl
			  WHERE (wStatusForeign = '11')
			  GROUP BY wForeignTranRID) AS ftd ON ftd.wForeignTranRID = fts.wForeignTranRID                             
	WHERE fts.wForeignTourNo = @pForeignTourNo;
END