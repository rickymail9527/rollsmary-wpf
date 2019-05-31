SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentBPlayCommDrinkDtl] (
	/*
		exec dbo.spqGetAgentBPlayCommDrinkDtl 33, '1000010180', '201504', '', 'DRINK', 'LOCAL', ''
		exec dbo.spqGetAgentBPlayCommDrinkDtl 33, '1000010180', '201504', '', 'COMM', 'LOCAL', ''

		exec dbo.spqGetAgentBPlayCommDrinkDtl 0, '1000010180', '201504', 'HKD', 'DRINK', 'GLOBAL', 'manila'
		exec dbo.spqGetAgentBPlayCommDrinkDtl 0, '1000010180', '201504', 'HKD', 'COMM', 'GLOBAL', 'manila'

	*/
	@pCompNo INT,
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(8),
	@pCurrCode VARCHAR(10),
	@pType VARCHAR(10),
	@pGroup NVARCHAR(15),
	@pLocation NVARCHAR(15) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	IF (@pGroup = 'LOCAL')
	BEGIN
		IF (@pType = 'DRINK')
		BEGIN
			SELECT st.RowID,
				st.wRefNo,
				CAST(ebtd.wGameSite AS int) as wCompNo,
				st.wCurDateTime,
				st.wDate,
				st.wShift,
				st.wAgentCodeIn,
				st.wCommRate,
				st.wRatio,
				st.wCapitalCurrCode,
				st.wCapitalCommission,
				st.wCapitalDrink,
				st.wCapitalExpense,
				st.wCapitalCashOut,
				st.wCapitalDiscountRebate,
				st.wCapitalRealWinLoss,
				st.wCustCurrCode,
				st.wCustCommission,
				st.wCustDrink,
				st.wCustDiscountRebate,
				st.wCustRealWinLoss,
				st.wSettleCurrCode,
				st.wSettleCommission,
				st.wSettleDrink,
				st.wSettleDiscountRebate,
				st.wSettleRealWinLoss,
				st.wSettleRealWinLossDiff,
				st.wSettleCommissionDiff,
				st.wSettleDrinkDiff,
				st.wSettleExchangeDiff,
				st.wCommissionHKD,
				st.wDrinkHKD,
				st.wRealWinLossHKD,
				st.wRealWinLossDiffHKD,
				st.wCommissionDiffHKD,
				st.wDrinkDiffHKD,
				st.wExchangeDiffHKD,
				st.wSettleDateTime,
				st.wType,
				st.wUpdBy,
				st.wUpdDt,
				st.wBPlayTranRID,
				st.wTranDate,
				st.wBPlayAgentCodeIn,
				st.wParticipantName,
				st.wDrinkRate,
				st.wFxRate,
				st.wDiscountRebateRate,
				st.wAirTicketRebate,
				st.wCapitalAirTicketRebate,
				st.wCustAirTicketRebate,
				st.wSettleExpense,
				st.wSettleCashOut,
				st.wSettleAirTicketRebate,
				st.wRemark,
				st.wCapitalTips,
				st.wTableCheckOutAmt,
				st.wDiff,
				st.wRollTranDtlRID,
				st.wRollTranYearMth,
				st.wSettleInstantTranNo,
				ag.wAgentCode,
				ag.wCName AS wAgentCName,
				ebt.wRefNo AS wBPlayTranRefNo
			FROM eBPlayTranSettle st
			INNER JOIN mAgent ag
				ON st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN dbo.eBPlayTran ebt
				ON ebt.RowID = st.wBPlayTranRID
			INNER JOIN dbo.eBPlayTranDtl ebtd ON ebt.RowID = ebtd.wBPlayTranRID AND ebt.wLastSeqNo = ebtd.wSeqNo 
			WHERE st.wType = 'COMP'
				AND CAST(ebtd.wGameSite AS int) = @pCompNo
				AND st.wRollTranYearMth = @pYearMth
				AND wBPlayAgentCodeIn = @pAgentCodeIn
				AND wCapitalDrink > 0
				AND isnull(st.wSettleInstantTranNo, '') = ''
		END

		IF (@pType = 'COMM')
		BEGIN
			SELECT st.RowID,
				st.wRefNo,
				CAST(ebtd.wGameSite AS int) AS wCompNo,
				st.wCurDateTime,
				st.wDate,
				st.wShift,
				st.wAgentCodeIn,
				st.wCommRate,
				st.wRatio,
				st.wCapitalCurrCode,
				st.wCapitalCommission,
				st.wCapitalDrink,
				st.wCapitalExpense,
				st.wCapitalCashOut,
				st.wCapitalDiscountRebate,
				st.wCapitalRealWinLoss,
				st.wCustCurrCode,
				st.wCustCommission,
				st.wCustDrink,
				st.wCustDiscountRebate,
				st.wCustRealWinLoss,
				st.wSettleCurrCode,
				st.wSettleCommission,
				st.wSettleDrink,
				st.wSettleDiscountRebate,
				st.wSettleRealWinLoss,
				st.wSettleRealWinLossDiff,
				st.wSettleCommissionDiff,
				st.wSettleDrinkDiff,
				st.wSettleExchangeDiff,
				st.wCommissionHKD,
				st.wDrinkHKD,
				st.wRealWinLossHKD,
				st.wRealWinLossDiffHKD,
				st.wCommissionDiffHKD,
				st.wDrinkDiffHKD,
				st.wExchangeDiffHKD,
				st.wSettleDateTime,
				st.wType,
				st.wUpdBy,
				st.wUpdDt,
				st.wBPlayTranRID,
				st.wTranDate,
				st.wBPlayAgentCodeIn,
				st.wParticipantName,
				st.wDrinkRate,
				st.wFxRate,
				st.wDiscountRebateRate,
				st.wAirTicketRebate,
				st.wCapitalAirTicketRebate,
				st.wCustAirTicketRebate,
				st.wSettleExpense,
				st.wSettleCashOut,
				st.wSettleAirTicketRebate,
				st.wRemark,
				st.wCapitalTips,
				st.wTableCheckOutAmt,
				st.wDiff,
				st.wRollTranDtlRID,
				st.wRollTranYearMth,
				st.wSettleInstantTranNo,
				ag.wAgentCode,
				ag.wCName AS wAgentCName,
				ebt.wRefNo AS wBPlayTranRefNo
			FROM eBPlayTranSettle st
			INNER JOIN mAgent ag
				ON st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN dbo.eBPlayTran ebt
				ON ebt.RowID = st.wBPlayTranRID
			INNER JOIN dbo.eBPlayTranDtl ebtd ON ebt.RowID = ebtd.wBPlayTranRID AND ebt.wLastSeqNo = ebtd.wSeqNo 
			WHERE st.wType = 'MTHCOMM'
				AND CAST(ebtd.wGameSite AS int) = @pCompNo
				AND st.wRollTranYearMth = @pYearMth
				AND wBPlayAgentCodeIn = @pAgentCodeIn
				AND isnull(st.wSettleInstantTranNo, '') = ''
		END
	END
	ELSE IF (@pGroup = 'GLOBAL')
	BEGIN
		IF (@pType = 'DRINK')
		BEGIN
			SELECT st.RowID,
				st.wRefNo,
				st.wCompNo,
				st.wCurDateTime,
				st.wDate,
				st.wShift,
				st.wAgentCodeIn,
				st.wCommRate,
				st.wRatio,
				st.wCapitalCurrCode,
				st.wCapitalCommission,
				st.wCapitalDrink,
				st.wCapitalExpense,
				st.wCapitalCashOut,
				st.wCapitalDiscountRebate,
				st.wCapitalRealWinLoss,
				st.wCustCurrCode,
				st.wCustCommission,
				st.wCustDrink,
				st.wCustDiscountRebate,
				st.wCustRealWinLoss,
				st.wSettleCurrCode,
				st.wSettleCommission,
				st.wSettleDrink,
				st.wSettleDiscountRebate,
				st.wSettleRealWinLoss,
				st.wSettleRealWinLossDiff,
				st.wSettleCommissionDiff,
				st.wSettleDrinkDiff,
				st.wSettleExchangeDiff,
				st.wCommissionHKD,
				st.wDrinkHKD,
				st.wRealWinLossHKD,
				st.wRealWinLossDiffHKD,
				st.wCommissionDiffHKD,
				st.wDrinkDiffHKD,
				st.wExchangeDiffHKD,
				st.wSettleDateTime,
				st.wType,
				st.wUpdBy,
				st.wUpdDt,
				st.wBPlayTranRID,
				st.wTranDate,
				st.wBPlayAgentCodeIn,
				st.wParticipantName,
				st.wDrinkRate,
				st.wFxRate,
				st.wDiscountRebateRate,
				st.wAirTicketRebate,
				st.wCapitalAirTicketRebate,
				st.wCustAirTicketRebate,
				st.wSettleExpense,
				st.wSettleCashOut,
				st.wSettleAirTicketRebate,
				st.wRemark,
				st.wCapitalTips,
				st.wTableCheckOutAmt,
				st.wDiff,
				st.wRollTranDtlRID,
				st.wRollTranYearMth,
				st.wSettleInstantTranNo,
				ag.wAgentCode,
				ag.wCName AS wAgentCName,
				ebt.wRefNo AS wBPlayTranRefNo
			FROM eBPlayTranSettle st
			INNER JOIN mAgent ag
				ON st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN dbo.eBPlayTran ebt
				ON ebt.RowID = st.wBPlayTranRID
			LEFT JOIN dbo.mCompany mc
				ON mc.wCompNo = st.wCompNo
			WHERE st.wType = 'COMP'
				AND mc.wLocation = @pLocation
				AND st.wRollTranYearMth = @pYearMth
				AND wBPlayAgentCodeIn = @pAgentCodeIn
				AND wCapitalDrink > 0
				AND isnull(st.wSettleInstantTranNo, '') = ''
				AND st.wCapitalCurrCode = @pCurrCode
		END

		IF (@pType = 'COMM')
		BEGIN
			SELECT st.RowID,
				st.wRefNo,
				st.wCompNo,
				st.wCurDateTime,
				st.wDate,
				st.wShift,
				st.wAgentCodeIn,
				st.wCommRate,
				st.wRatio,
				st.wCapitalCurrCode,
				st.wCapitalCommission,
				st.wCapitalDrink,
				st.wCapitalExpense,
				st.wCapitalCashOut,
				st.wCapitalDiscountRebate,
				st.wCapitalRealWinLoss,
				st.wCustCurrCode,
				st.wCustCommission,
				st.wCustDrink,
				st.wCustDiscountRebate,
				st.wCustRealWinLoss,
				st.wSettleCurrCode,
				st.wSettleCommission,
				st.wSettleDrink,
				st.wSettleDiscountRebate,
				st.wSettleRealWinLoss,
				st.wSettleRealWinLossDiff,
				st.wSettleCommissionDiff,
				st.wSettleDrinkDiff,
				st.wSettleExchangeDiff,
				st.wCommissionHKD,
				st.wDrinkHKD,
				st.wRealWinLossHKD,
				st.wRealWinLossDiffHKD,
				st.wCommissionDiffHKD,
				st.wDrinkDiffHKD,
				st.wExchangeDiffHKD,
				st.wSettleDateTime,
				st.wType,
				st.wUpdBy,
				st.wUpdDt,
				st.wBPlayTranRID,
				st.wTranDate,
				st.wBPlayAgentCodeIn,
				st.wParticipantName,
				st.wDrinkRate,
				st.wFxRate,
				st.wDiscountRebateRate,
				st.wAirTicketRebate,
				st.wCapitalAirTicketRebate,
				st.wCustAirTicketRebate,
				st.wSettleExpense,
				st.wSettleCashOut,
				st.wSettleAirTicketRebate,
				st.wRemark,
				st.wCapitalTips,
				st.wTableCheckOutAmt,
				st.wDiff,
				st.wRollTranDtlRID,
				st.wRollTranYearMth,
				st.wSettleInstantTranNo,
				ag.wAgentCode,
				ag.wCName AS wAgentCName,
				ebt.wRefNo AS wBPlayTranRefNo
			FROM eBPlayTranSettle st
			INNER JOIN mAgent ag
				ON st.wBPlayAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN dbo.eBPlayTran ebt
				ON ebt.RowID = st.wBPlayTranRID
			LEFT JOIN dbo.mCompany mc
				ON mc.wCompNo = st.wCompNo
			WHERE st.wType = 'MTHCOMM'
				AND mc.wLocation = @pLocation
				AND st.wRollTranYearMth = @pYearMth
				AND wBPlayAgentCodeIn = @pAgentCodeIn
				AND isnull(st.wSettleInstantTranNo, '') = ''
				AND st.wSettleCurrCode = @pCurrCode
		END
	END
END



GO
