
CREATE PROCEDURE [CRMspq].[GetAgentCustWLSettleInstant]
(
	@pAgentCodeIn varchar(14),
	@pMonth varchar(2) = '',
	@pYear varchar(4)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wWinLossHKD numeric(18,4),
		wCommissionHKD numeric(18,4),
		wExpenseAmtHKD numeric(18,4)
	)

	/*
	SELECT * FROM @sRtn sr
	RETURN
	*/

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH etcCustWinLossTran AS (
		SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCurrCode, ecwlt.wFxRate, ecwlt.wWinLoss, ecwlt.wWinLoss * ert.wFxRate AS wWinLossHKD
		FROM eRollTran ert
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		INNER JOIN dbo.eCustWinLossTran ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
		WHERE msp.wMonth = @pMonth AND msp.wYear = @pYear AND ert.wAgentCodeIn = @pAgentCodeIn
	), etcAgentCommission AS (
		SELECT h.wAgentCodeIn, s.wCurrCode, SUM(s.wRolling) AS wRolling, SUM(s.wCommCutOff) AS wCommission--, SUM(s.wCommCutOff) * scr.wFxRate AS wCommissionHKD
		FROM eSettleTranInstant h
		INNER JOIN eSettleTranInstantDtlSum s ON s.wSettleTranNo=h.wSettleTranNo
		--LEFT JOIN #sCurrRate scr ON h.wCurrCode = scr.wCurrCode
		WHERE h.wAgentCodeIn = @pAgentCodeIn
		AND h.wType='NORMAL'
		AND h.wYearMth = @pYear + @pYear
		AND s.wTranType='H'
		GROUP BY h.wAgentCodeIn, s.wCurrCode 
	), etcAgentExpense AS (
		SELECT h.wAgentCodeIn, ex.wCurCode, SUM(ex.wAmount * - 1) AS wAmount--, SUM(ex.wAmount * - 1) * scr.wFxRate AS wAmountHKD
		FROM eSettleTranInstant h
		INNER JOIN eExpTran ex ON ex.wSettleInstantTranNo = h.wSettleTranNo AND ex.wAgentCodeIn = h.wAgentCodeIn
		--LEFT JOIN #sCurrRate scr ON h.wCurrCode = scr.wCurrCode
		WHERE h.wAgentCodeIn = @pAgentCodeIn 
		AND h.wType = 'NORMAL'
		AND h.wYearMth = @pYear + @pMonth
		GROUP BY h.wAgentCodeIn, ex.wCurCode
	)
	SELECT ma.wAgentCodeIn, SUM(wWinLossHKD) AS wWinLossHKD, SUM(eac.wCommission * scrc.wFxRate) AS wCommissionHKD, SUM(eae.wAmount * scre.wFxRate) AS wExpenseAmtHKD
	FROM dbo.mAgent ma
	LEFT JOIN etcCustWinLossTran ecwlt ON ma.wAgentCodeIn = ecwlt.wAgentCodeIn
	LEFT JOIN etcAgentCommission eac ON ma.wAgentCodeIn = eac.wAgentCodeIn
	LEFT JOIN etcAgentExpense eae ON ma.wAgentCodeIn = eae.wAgentCodeIn
	LEFT JOIN #sCurrRate scrc ON scrc.wCurrCode = eac.wCurrCode
	LEFT JOIN #sCurrRate scre ON scre.wCurrCode = eae.wCurCode
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ma.wAgentCodeIn

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

END