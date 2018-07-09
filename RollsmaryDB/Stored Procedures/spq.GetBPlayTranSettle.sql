SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetBPlayTranSettle] @pBPlayTranRefNo VARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBPlayTranSettle
	AS (
	   SELECT RowID
		,wRefNo
		,wBPlayTranRID
		,wTranDate
		,wCompNo
		,wCurDateTime
		,wDate
		,wShift
		,wAgentCodeIn
		,wCommRate
		,wDrinkRate
		,wDiscountRebateRate
		,wAirTicketRebate
		,wRatio
		,wCapitalCurrCode
		,wCapitalCommission
		,wCapitalDrink
		,wCapitalExpense
		,wCapitalCashOut
		,wCapitalDiscountRebate
		,wCapitalAirTicketRebate
		,wCapitalRealWinLoss
		,wCustCurrCode
		,wCustCommission
		,wCustDrink
		,wCustDiscountRebate
		,wCustAirTicketRebate
		,wCustRealWinLoss
		,wSettleCurrCode
		,wSettleCommission
		,wSettleDrink
		,wSettleExpense
		,wSettleCashOut
		,wSettleDiscountRebate
		,wSettleAirTicketRebate
		,wSettleRealWinLoss
		,wSettleRealWinLossDiff
		,wSettleCommissionDiff
		,wSettleDrinkDiff
		,wSettleExchangeDiff
		,wCommissionHKD
		,wDrinkHKD
		,wRealWinLossHKD
		,wRealWinLossDiffHKD
		,wCommissionDiffHKD
		,wDrinkDiffHKD
		,wExchangeDiffHKD
		,wSettleDateTime
		,wType
		,wUpdBy
		,wUpdDt
		,wParticipantName
		,wBPlayAgentCodeIn
		,wTableCheckOutAmt
	   FROM dbo.eBPlayTranSettle AS ebpts WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID
		,wRefNo
		,wBPlayTranRID
		,wTranDate
		,wCompNo
		,wCurDateTime
		,wDate
		,wShift
		,wAgentCodeIn
		,wCommRate
		,wDrinkRate
		,wDiscountRebateRate
		,wAirTicketRebate
		,wRatio
		,wCapitalCurrCode
		,wCapitalCommission
		,wCapitalDrink
		,wCapitalExpense
		,wCapitalCashOut
		,wCapitalDiscountRebate
		,wCapitalAirTicketRebate
		,wCapitalRealWinLoss
		,wCustCurrCode
		,wCustCommission
		,wCustDrink
		,wCustDiscountRebate
		,wCustAirTicketRebate
		,wCustRealWinLoss
		,wSettleCurrCode
		,wSettleCommission
		,wSettleDrink
		,wSettleExpense
		,wSettleCashOut
		,wSettleDiscountRebate
		,wSettleAirTicketRebate
		,wSettleRealWinLoss
		,wSettleRealWinLossDiff
		,wSettleCommissionDiff
		,wSettleDrinkDiff
		,wSettleExchangeDiff
		,wCommissionHKD
		,wDrinkHKD
		,wRealWinLossHKD
		,wRealWinLossDiffHKD
		,wCommissionDiffHKD
		,wDrinkDiffHKD
		,wExchangeDiffHKD
		,wSettleDateTime
		,wType
		,wUpdBy
		,wUpdDt
		,wParticipantName
		,wBPlayAgentCodeIn
		,wTableCheckOutAmt 
		FROM arch.vwBPlayTranSettle AS vbpts WITH (NOLOCK)
	)
	SELECT bts.RowID
		,bts.wRefNo
		,bts.wBPlayTranRID
		,bts.wTranDate
		,bts.wCompNo
		,bts.wCurDateTime
		,bts.wDate
		,bts.wShift
		,bts.wAgentCodeIn
		,bts.wCommRate
		,bts.wDrinkRate
		,bts.wDiscountRebateRate
		,bts.wAirTicketRebate
		,bts.wRatio
		,bts.wCapitalCurrCode
		,bts.wCapitalCommission
		,bts.wCapitalDrink
		,bts.wCapitalExpense
		,bts.wCapitalCashOut
		,bts.wCapitalDiscountRebate
		,bts.wCapitalAirTicketRebate
		,bts.wCapitalRealWinLoss
		,bts.wCustCurrCode
		,bts.wCustCommission
		,bts.wCustDrink
		,bts.wCustDiscountRebate
		,bts.wCustAirTicketRebate
		,bts.wCustRealWinLoss
		,bts.wSettleCurrCode
		,bts.wSettleCommission
		,bts.wSettleDrink
		,bts.wSettleExpense
		,bts.wSettleCashOut
		,bts.wSettleDiscountRebate
		,bts.wSettleAirTicketRebate
		,bts.wSettleRealWinLoss
		,bts.wSettleRealWinLossDiff
		,bts.wSettleCommissionDiff
		,bts.wSettleDrinkDiff
		,bts.wSettleExchangeDiff
		,bts.wCommissionHKD
		,bts.wDrinkHKD
		,bts.wRealWinLossHKD
		,bts.wRealWinLossDiffHKD
		,bts.wCommissionDiffHKD
		,bts.wDrinkDiffHKD
		,bts.wExchangeDiffHKD
		,bts.wSettleDateTime
		,bts.wType
		,bts.wUpdBy
		,bts.wUpdDt
		,m.wAgentCode
		,m.wAgentCode_Display
		,m.wCName AS wAgentCName
		,m1.wAgentCode AS wBPlayAgentCode
		,(CASE WHEN m1.RowID IS NULL THEN bts.wParticipantName ELSE m1.wAgentCode_Display END) AS wBPlayAgentCode_Display
		,(CASE WHEN isnull(bts.wBPlayAgentCodeIn, '') = '' THEN bts.wParticipantName ELSE m1.wCName END) AS wBPlayAgentCName
		,bts.wCapitalExpense AS wExpense
		,bts.wCapitalCashOut AS wCashOut
		,bts.wTableCheckOutAmt
	FROM cteAllBPlayTranSettle AS bts
	LEFT OUTER JOIN dbo.mAgent AS m
		ON bts.wAgentCodeIn = m.wAgentCodeIn
	LEFT OUTER JOIN dbo.mAgent AS m1
		ON bts.wBPlayAgentCodeIn = m1.wAgentCodeIn
	WHERE bts.wRefNo = @pBPlayTranRefNo
		AND bts.wType != 'MTHCOMM_EB'
END

GO
