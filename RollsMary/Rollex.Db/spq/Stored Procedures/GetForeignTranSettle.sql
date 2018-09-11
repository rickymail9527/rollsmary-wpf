
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetForeignTranSettle] 
	@pForeignTourNo VARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT fts.RowID
		,fts.wForeignTourNo
		,fts.wForeignTranRID
		,fts.wTranDate
		,fts.wCompNo
		,fts.wCurDateTime
		,fts.wDate
		,fts.wShift
		,fts.wAgentCodeIn
		,fts.wCommRate
		,fts.wDrinkRate
		,fts.wDiscountRebateRate
		,fts.wAirTicketRebate
		,fts.wRatio
		,fts.wCapitalCurrCode
		,fts.wCapitalCommission
		,fts.wCapitalDrink
		,fts.wCapitalExpense
		,fts.wCapitalCashOut
		,fts.wCapitalDiscountRebate
		,fts.wCapitalAirTicketRebate
		,fts.wCapitalQuickRepayCommRebate
		,fts.wCapitalFCashRollQuickRepayRebate
		,fts.wCapitalRealWinLoss
		,fts.wCustCurrCode
		,fts.wCustCommission
		,fts.wCustDrink
		,fts.wCustDiscountRebate
		,fts.wCustAirTicketRebate
		,fts.wCustQuickRepayCommRebate
		,fts.wCustFCashRollQuickRepayRebate
		,fts.wCustRealWinLoss
		,fts.wSettleCurrCode
		,fts.wSettleCommission
		,fts.wSettleDrink
		,fts.wSettleExpense
		,fts.wSettleCashOut
		,fts.wSettleDiscountRebate
		,fts.wSettleAirTicketRebate
		,fts.wSettleQuickRepayCommRebate
		,fts.wSettleFCashRollQuickRepayRebate
		,fts.wSettleRealWinLoss
		,fts.wSettleRealWinLossDiff
		,fts.wSettleCommissionDiff
		,fts.wSettleDrinkDiff
		,fts.wSettleExchangeDiff
		,fts.wCommissionHKD
		,fts.wDrinkHKD
		,fts.wRealWinLossHKD
		,fts.wRealWinLossDiffHKD
		,fts.wCommissionDiffHKD
		,fts.wDrinkDiffHKD
		,fts.wExchangeDiffHKD
		,fts.wSettleDateTime
		,fts.wType
		,fts.wUpdBy
		,fts.wUpdDt
		,m.wAgentCode
		,m.wAgentCode_Display
		,m.wCName AS wAgentCName
		,m1.wAgentCode AS wForeignAgentCode
		,(CASE WHEN m1.RowID IS NULL THEN fts.wParticipantName ELSE m1.wAgentCode_Display END) AS wForeignAgentCode_Display
		,(CASE WHEN isnull(fts.wForeignAgentCodeIn, '') = '' THEN fts.wParticipantName ELSE m1.wCName END) AS wForeignAgentCName
		,fts.wCapitalExpense AS wExpense
		,fts.wCapitalCashOut AS wCashOut
	FROM dbo.eForeignTranSettle AS fts
	LEFT OUTER JOIN dbo.mAgent AS m
		ON fts.wAgentCodeIn = m.wAgentCodeIn
	LEFT OUTER JOIN dbo.mAgent AS m1
		ON fts.wForeignAgentCodeIn = m1.wAgentCodeIn
	WHERE fts.wForeignTourNo = @pForeignTourNo
END