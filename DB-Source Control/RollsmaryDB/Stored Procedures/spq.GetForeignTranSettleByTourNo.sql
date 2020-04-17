SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranSettleByTourNo]
(
	@pForeignTourNo varchar(20)
)
AS
BEGIN
    WITH cteAllForeignTran AS (
	   SELECT eft.wRefNo, eft.wCustExtID, eft.wForeignTourNo, eft.RowID FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.wRefNo, vft.wCustExtID, vft.wForeignTourNo, vft.RowID FROM arch.vwForeignTran AS vft
    ),
    cteAllForeignTranDtl AS (
		  SELECT eftd.wForeignTranRID, eftd.wCapital, eftd.wWinLoss, eftd.wRolling, eftd.wStatusForeign FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.wForeignTranRID, vftd.wCapital, vftd.wWinLoss, vftd.wRolling, vftd.wStatusForeign FROM arch.vwForeignTranDtl AS vftd
    ),
    cteAllForeignTranSettle AS (
	   SELECT efts.wSettleDateTime, efts.wAgentCodeIn, efts.wCommRate, efts.wDrinkRate, efts.wDiscountRebateRate, efts.wAirTicketRebate, efts.wCustCommission, efts.wCapitalDrink, efts.wCapitalExpense, efts.wCapitalDiscountRebate,
	   efts.wCapitalCashOut, efts.wRatio, efts.wCapitalRealWinLoss, efts.wCapitalCurrCode, efts.wCustCurrCode, efts.wCustRealWinLoss, efts.RowID, efts.wForeignTourNo, efts.wSettleCommission, 
	   efts.wType, efts.wForeignTranRID FROM dbo.eForeignTranSettle AS efts
	   UNION ALL
	   SELECT vfts.wSettleDateTime, vfts.wAgentCodeIn, vfts.wCommRate, vfts.wDrinkRate, vfts.wDiscountRebateRate, vfts.wAirTicketRebate, vfts.wCustCommission, vfts.wCapitalDrink, vfts.wCapitalExpense, vfts.wCapitalDiscountRebate,
	   vfts.wCapitalCashOut, vfts.wRatio, vfts.wCapitalRealWinLoss, vfts.wCapitalCurrCode, vfts.wCustCurrCode, vfts.wCustRealWinLoss, vfts.RowID, vfts.wForeignTourNo, vfts.wSettleCommission, 
	   vfts.wType, vfts.wForeignTranRID FROM arch.vwForeignTranSettle AS vfts
	)
    SELECT fts.wSettleDateTime, fts.wAgentCodeIn, m.wAgentCode, ft.wRefNo, ft.wCustExtID, ftd.wCapital, ftd.wWinLoss, ftd.wRolling, fts.wCommRate, fts.wDrinkRate, fts.wDiscountRebateRate
		,fts.wAirTicketRebate, fts.wCustCommission, fts.wCapitalDrink, fts.wCapitalExpense AS wExpense, fts.wCapitalDiscountRebate, fts.wCapitalCashOut AS wCashOut, fts.wRatio
		,fts.wCapitalRealWinLoss, fts.wCapitalCurrCode, fts.wCustCurrCode, fts.wCustRealWinLoss, fts.RowID, fts.wForeignTourNo, fts.wSettleCommission, fts.wSettleCommission, fts.wType                              
     FROM cteAllForeignTranSettle AS fts LEFT OUTER JOIN	 
          dbo.mAgent AS m ON fts.wAgentCodeIn = m.wAgentCodeIn LEFT OUTER JOIN
          cteAllForeignTran AS ft ON ft.wForeignTourNo = fts.wForeignTourNo AND ft.RowID = fts.wForeignTranRID LEFT OUTER JOIN
		  (SELECT aftd.wForeignTranRID, MAX(aftd.wCapital) AS wCapital, SUM(aftd.wWinLoss) AS wWinLoss, SUM(aftd.wRolling) AS wRolling
			  FROM cteAllForeignTranDtl AS aftd
			  WHERE (aftd.wStatusForeign = '11')
			  GROUP BY aftd.wForeignTranRID) AS ftd ON ftd.wForeignTranRID = fts.wForeignTranRID                             
	WHERE fts.wForeignTourNo = @pForeignTourNo;
END

GO
