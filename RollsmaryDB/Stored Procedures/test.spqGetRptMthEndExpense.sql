SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結
*/
CREATE PROCEDURE [test].[spqGetRptMthEndExpense] (
	/*
		exec spqGetRptMthEndExpense 'mac01','1000010180', '2014', '05','1'
		exec spqGetRptMthEndExpense 'mac01','1000010951', '2014', '05','1'
	*/
	@pLocationGrp NVARCHAR(15) = 'mac01',
	@pAgentCodeIn varchar(20),
	@pYear NVARCHAR(4),
	@pMonth NVARCHAR(2),
	@pTryRunMode NVARCHAR(2) = '0'
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sExpenseShare NUMERIC(18, 4)
	DECLARE @sExpenseNonShare NUMERIC(18, 4)
	DECLARE @sCardExpenseIntAmt NUMERIC(18, 4)
	DECLARE @sCardExpenseExtAmt NUMERIC(18, 4)
	DECLARE @sBFExpenseShare NUMERIC(18, 4)
	DECLARE @sBFExpenseNonShare NUMERIC(18, 4)
	DECLARE @sBonusPoint NUMERIC(18, 4) = 1000

	CREATE TABLE #sCompPeriodDateDiff (
		wCompNo INT PRIMARY KEY,
		wDateDiff INT
		)

	------------------------------------------------------------------------------------------------------------------------
	-- find Company datediff between period (use current period to find out)
	INSERT INTO #sCompPeriodDateDiff
	SELECT s.wCompNo,
		DateDiff(d, DateAdd(d, - 1, DateAdd(m, 1, Convert(DATETIME, s.wYear + s.wMonth + '01'))), s.wEndDate) AS wDateDiff
	FROM mSettlePeriod s
	WHERE wYear + wMonth = @pYear + @pMonth

	------------------------------------------------------------------------------------------------------------------------
	SELECT wCompNo,
		wCName,
		wShareValue = (CASE WHEN wDrinkGrp = 0 THEN 1 ELSE 0 END),
		wNonShareValue = (CASE WHEN wDrinkGrp = 1 THEN 1 ELSE 0 END),
		wDrinkGrp,
		wLocationGrp
	INTO #Company
	FROM mCompany
	WHERE wLocationGrp = @pLocationGrp

	--當月消費數
	SELECT @sExpenseShare = SUM(CASE WHEN wExpGroup != 'UO' THEN isnull(wAmount, 0) ELSE 0 END * cc.wShareValue),
		@sExpenseNonShare = SUM(CASE WHEN wExpGroup != 'UO' THEN isnull(wAmount, 0) ELSE 0 END * cc.wNonShareValue),
		@sCardExpenseIntAmt = SUM(CASE WHEN wExpGroup = 'UO'
					AND wExpType = 'I' THEN wAmount ELSE 0 END),
		@sCardExpenseExtAmt = SUM(CASE WHEN wExpGroup = 'UO'
					AND wExpType = 'E' THEN wAmount ELSE 0 END)
	FROM mSettlePeriod msp
	INNER JOIN eExpTran eet
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn
	INNER JOIN #Company cc
		ON cc.wCompNo = eet.wCompNo
	WHERE msp.wYear = @pYear
		AND msp.wMonth = @pMonth
		AND eet.wAgentCodeIn = @pAgentCodeIn
	GROUP BY eet.wAgentCodeIn

	--欠前消費
	SELECT @sBFExpenseShare = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * cc.wShareValue),
		@sBFExpenseNonShare = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * cc.wNonShareValue)
	FROM eBFTran e
	INNER JOIN mSettlePeriod p1
		ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
	INNER JOIN mSettlePeriod pg
		ON pg.wCompNo = e.wCompNo
			AND pg.wYear = @pYear
			AND pg.wMonth = @pMonth
	LEFT JOIN (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM eBFTranSettle bs
		INNER JOIN eBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		INNER JOIN #Company cc
			ON bs.wCompNo = cc.wCompNo
		WHERE (
				wYear < @pYear
				OR (
					wYear = @pYear
					AND wMonth <= @pMonth
					)
				)
		--AND m.wExpirePeriod = ''
		GROUP BY bs.wBFRID
		) AS s
		ON s.wBFRID = e.RowID
	INNER JOIN #Company cc
		ON e.wCompNo = cc.wCompNo
	WHERE e.wActionType = ''
		AND wItemGrp = 'BFEXP'
		AND (
			p1.wYear < @pYear
			OR (
				p1.wYear = @pYear
				AND p1.wMonth <= @pMonth
				)
			)
		AND (
			e.wStatus = 'O'
			OR e.wLastSettleDate IS NULL
			OR e.wLastSettleDate > pg.wEndDate
			)
		AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		AND e.wAgentCodeIn = @pAgentCodeIn
	GROUP BY e.wAgentCodeIn

	--積分結餘
	IF @pTryRunMode = '1'
	BEGIN
		--Gen 積分Detail(前月)	
		SELECT e.wAgentCodeIn,
			wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
			mc.wDrinkGrp,
			wBalShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0))),
			wIsCurrunt = 'N'
		INTO #ShrBalDtl_L
		FROM eBFTran e
		LEFT JOIN mSettlePeriod ms
			ON ms.wCompNo = e.wCompNo
				AND ms.wYear + ms.wMonth = e.wExpirePeriod
		LEFT JOIN #sCompPeriodDateDiff cpd
			ON cpd.wCompNo = e.wCompNo
		LEFT JOIN (
			SELECT bs.wBFRID,
				wTotSetAmt = SUM(bs.wAmount)
			FROM eBFTranSettle bs
			INNER JOIN eBFTran m
				ON bs.wSettleRID = m.RowID
			INNER JOIN mSettlePeriod p
				ON p.wPeriodCodeIn = m.wPeriodCodeIn
			--WHERE m.wAgentCodeIn = @pAgentCodeIn
			GROUP BY bs.wBFRID
			) AS s
			ON s.wBFRID = e.RowID
		INNER JOIN mCompany mc
			ON e.wCompNo = mc.wCompNo
		WHERE e.wActionType = ''
			AND wItemGrp = 'DRINK'
			AND (e.wStatus = 'O')
			AND (e.wExpirePeriod >= @pYear + @pMonth)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
			--AND e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wAgentCodeIn,
			e.wExpirePeriod,
			mc.wDrinkGrp,
			(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END)

		--select * from #ShrBalDtl;return;
		------------------------------------------------------------------------------------------------------------------------
		--Gen 共用積分Detail(本月)
		INSERT INTO #ShrBalDtl_L
		SELECT e.wAgentCodeIn,
			wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
			mc.wDrinkGrp,
			wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink)),
			wIsCurrunt = 'Y'
		FROM (
			SELECT wAgentCodeIn,
				wSettleCompNo,
				wC_Drink,
				wS_Drink,
				wI_Drink,
				(CASE WHEN wDrinkShareExpirePeriod <> '' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) AS wDrinkExpirePeriod
			FROM eSettleTranDtl_TryRun
			WHERE (
					wDrinkShareExpirePeriod <> ''
					OR wDrinkNonShareExpirePeriod <> ''
					)
				AND wTranType = 'H'
				AND wYearMth = @pYear + @pMonth
				AND wAgentCodeIn = @pAgentCodeIn
			) AS e
		LEFT JOIN mSettlePeriod ms
			ON ms.wCompNo = e.wSettleCompNo
				AND ms.wYear + ms.wMonth = e.wDrinkExpirePeriod
		LEFT JOIN #sCompPeriodDateDiff cpd
			ON cpd.wCompNo = e.wSettleCompNo
		INNER JOIN mCompany mc
			ON mc.wCompNo = e.wSettleCompNo
		WHERE e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wAgentCodeIn,
			e.wDrinkExpirePeriod,
			mc.wDrinkGrp,
			(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END)
		HAVING (sum((e.wC_Drink + wS_Drink + wI_Drink)) <> 0)

		------------------------------------------------------------------------------------------------------------------------
		SELECT wAgentCodeIn = sbdl.wAgentCodeIn,
			wEndDate = wEndDate,
			wDrinkGrp = wDrinkGrp,
			wBalShare = SUM(wBalShare)
		INTO #ShrBalDtl
		FROM #ShrBalDtl_L sbdl
		GROUP BY sbdl.wAgentCodeIn,
			wEndDate,
			wDrinkGrp

		SELECT *
		FROM #ShrBalDtl_L ORDER BY #ShrBalDtl_L.wEndDate
	END
END

GO
