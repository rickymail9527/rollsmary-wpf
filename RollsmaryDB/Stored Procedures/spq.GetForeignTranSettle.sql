SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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

	WITH cteAllForeignTranSettle AS (
	   SELECT
		  efts.RowID,
		  efts.wForeignTourNo,
		  efts.wForeignTranRID,
		  efts.wTranDate,
		  efts.wCompNo,
		  efts.wCurDateTime,
		  efts.wDate,
		  efts.wShift,
		  efts.wAgentCodeIn,
		  efts.wCommRate,
		  efts.wDrinkRate,
		  efts.wDiscountRebateRate,
		  efts.wAirTicketRebate,
		  efts.wRatio,
		  efts.wCapitalCurrCode,
		  efts.wCapitalCommission,
		  efts.wCapitalDrink,
		  efts.wCapitalExpense,
		  efts.wCapitalCashOut,
		  efts.wCapitalDiscountRebate,
		  efts.wCapitalAirTicketRebate,
		  efts.wCapitalQuickRepayCommRebate,
		  efts.wCapitalFCashRollQuickRepayRebate,
		  efts.wCapitalRealWinLoss,
		  efts.wCustCurrCode,
		  efts.wCustCommission,
		  efts.wCustDrink,
		  efts.wCustDiscountRebate,
		  efts.wCustAirTicketRebate,
		  efts.wCustQuickRepayCommRebate,
		  efts.wCustFCashRollQuickRepayRebate,
		  efts.wCustRealWinLoss,
		  efts.wSettleCurrCode,
		  efts.wSettleCommission,
		  efts.wSettleDrink,
		  efts.wSettleExpense,
		  efts.wSettleCashOut,
		  efts.wSettleDiscountRebate,
		  efts.wSettleAirTicketRebate,
		  efts.wSettleQuickRepayCommRebate,
		  efts.wSettleFCashRollQuickRepayRebate,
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
		  efts.wParticipantName,
		  efts.wForeignAgentCodeIn
	   FROM dbo.eForeignTranSettle AS efts
	   UNION ALL
	   SELECT
		  vfts.RowID,
		  vfts.wForeignTourNo,
		  vfts.wForeignTranRID,
		  vfts.wTranDate,
		  vfts.wCompNo,
		  vfts.wCurDateTime,
		  vfts.wDate,
		  vfts.wShift,
		  vfts.wAgentCodeIn,
		  vfts.wCommRate,
		  vfts.wDrinkRate,
		  vfts.wDiscountRebateRate,
		  vfts.wAirTicketRebate,
		  vfts.wRatio,
		  vfts.wCapitalCurrCode,
		  vfts.wCapitalCommission,
		  vfts.wCapitalDrink,
		  vfts.wCapitalExpense,
		  vfts.wCapitalCashOut,
		  vfts.wCapitalDiscountRebate,
		  vfts.wCapitalAirTicketRebate,
		  vfts.wCapitalQuickRepayCommRebate,
		  vfts.wCapitalFCashRollQuickRepayRebate,
		  vfts.wCapitalRealWinLoss,
		  vfts.wCustCurrCode,
		  vfts.wCustCommission,
		  vfts.wCustDrink,
		  vfts.wCustDiscountRebate,
		  vfts.wCustAirTicketRebate,
		  vfts.wCustQuickRepayCommRebate,
		  vfts.wCustFCashRollQuickRepayRebate,
		  vfts.wCustRealWinLoss,
		  vfts.wSettleCurrCode,
		  vfts.wSettleCommission,
		  vfts.wSettleDrink,
		  vfts.wSettleExpense,
		  vfts.wSettleCashOut,
		  vfts.wSettleDiscountRebate,
		  vfts.wSettleAirTicketRebate,
		  vfts.wSettleQuickRepayCommRebate,
		  vfts.wSettleFCashRollQuickRepayRebate,
		  vfts.wSettleRealWinLoss,
		  vfts.wSettleRealWinLossDiff,
		  vfts.wSettleCommissionDiff,
		  vfts.wSettleDrinkDiff,
		  vfts.wSettleExchangeDiff,
		  vfts.wCommissionHKD,
		  vfts.wDrinkHKD,
		  vfts.wRealWinLossHKD,
		  vfts.wRealWinLossDiffHKD,
		  vfts.wCommissionDiffHKD,
		  vfts.wDrinkDiffHKD,
		  vfts.wExchangeDiffHKD,
		  vfts.wSettleDateTime,
		  vfts.wType,
		  vfts.wUpdBy,
		  vfts.wUpdDt,
		  vfts.wParticipantName,
		  vfts.wForeignAgentCodeIn
	   FROM arch.vwForeignTranSettle AS vfts
	)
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
	FROM cteAllForeignTranSettle AS fts
	LEFT OUTER JOIN dbo.mAgent AS m
		ON fts.wAgentCodeIn = m.wAgentCodeIn
	LEFT OUTER JOIN dbo.mAgent AS m1
		ON fts.wForeignAgentCodeIn = m1.wAgentCodeIn
	WHERE fts.wForeignTourNo = @pForeignTourNo
END

GO
