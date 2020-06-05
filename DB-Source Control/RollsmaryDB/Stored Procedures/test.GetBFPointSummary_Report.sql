SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetBFPointSummary_Report] (
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pMonth VARCHAR(2)
	/*
		exec [spq].[GetBFPointSummary_Report] '9000029569', '2018', '08'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	-- BF Settle
	;WITH cteBFPointSettle
	AS (
		SELECT ebts.wBFRID,
			SUM(ebts.wAmount) AS wTotSetAmt
		FROM dbo.eBFTranSettle ebts
		INNER JOIN dbo.eBFTran ebt
			ON ebt.RowID = ebts.wSettleRID
		INNER JOIN mSettlePeriod p
			ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
		WHERE ebt.wActionType = 'ADJ'
			AND ebt.wItemGrp = 'DRINK'
			AND p.wYear + p.wMonth <= @pYear + @pMonth
			AND ebts.wBFRID IN (
				SELECT ebt.RowID
				FROM dbo.eBFTran ebt
				INNER JOIN mSettlePeriod p
					ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
				INNER JOIN dbo.mSettlePeriod msp3
					ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn
						AND msp3.wYear + msp3.wMonth = @pYear + @pMonth
				WHERE ebt.wItemGrp = 'DRINK'
					AND ebt.wActionType = ''
					AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
					AND ebt.wExpirePeriod >= @pYear + @pMonth
					AND p.wYear + p.wMonth <= @pYear + @pMonth
					AND (
						ebt.wStatus = 'O'
						OR ebt.wLastSettleDate IS NULL
						OR (
							ebt.wStatus = 'C'
							AND ebt.wLastSettleDate > msp3.wEndDate
							)
						)
				)
		GROUP BY ebts.wBFRID
		)
	-- BF Point get
	SELECT ebt.wAgentCodeIn,
		-- Share
		SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
		SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
		-- NonShare
		SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
	FROM dbo.eBFTran ebt
	--INNER JOIN dbo.mCompany mc
	--		ON mc.wCompNo = ebt.wCompNo
	--INNER JOIN dbo.mCage cg
	--		ON cg.wCageCodeIn = ebt.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
	INNER JOIN dbo.mSettlePeriod msp2
		ON ebt.wPeriodCodeIn_Process = msp2.wPeriodCodeIn
	INNER JOIN dbo.mSettlePeriod msp3
		ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn
			AND msp3.wYear + msp3.wMonth = @pYear + @pMonth
	LEFT JOIN cteBFPointSettle csp
		ON csp.wBFRID = ebt.RowID
	WHERE ebt.wItemGrp = 'DRINK'
		AND ebt.wActionType = ''
		AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND msp2.wYear + msp2.wMonth <= @pYear + @pMonth
		AND ebt.wExpirePeriod > @pYear + @pMonth
		AND (
			ebt.wStatus = 'O'
			OR ebt.wLastSettleDate IS NULL
			OR (
				ebt.wStatus = 'C'
				AND ebt.wLastSettleDate > msp3.wEndDate
				)
			)
	GROUP BY ebt.wAgentCodeIn

	UNION ALL 
	-- Current month point
	SELECT ebt.wAgentCodeIn,
		-- Share
		SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
		SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
		-- NonShare
		SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
		SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
	FROM dbo.eBFTran ebt
	--INNER JOIN dbo.mCompany mc
	--		ON mc.wCompNo = ebt.wCompNo
	INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
	INNER JOIN dbo.eSettleTran est
		ON est.wSettleTranNo = ebt.wSettleTranNo
			AND est.wAgentCodeIn = ebt.wAgentCodeIn
	WHERE ebt.wItemGrp = 'DRINK'
		AND ebt.wActionType = ''
		AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND est.wYearMth = @pYear + @pMonth
		AND ebt.wExpirePeriod > @pYear + @pMonth
	GROUP BY ebt.wAgentCodeIn
	

END

GO
