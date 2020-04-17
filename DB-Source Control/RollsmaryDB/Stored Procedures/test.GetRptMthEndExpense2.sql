SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結
*/
CREATE PROCEDURE [test].[GetRptMthEndExpense2] (
	/*
		exec spq.GetRptMthEndExpense2 'mac01','1000010180', '2014', '05','1'
		exec spq.GetRptMthEndExpense2 'mac01','1000010951', '2014', '04',''
		exec spq.GetRptMthEndExpense2 'mac01','1000010180', '2015', '10',''
		exec spq.GetRptMthEndExpense2 'mac01','1000010180', '2014', '04','1'
		exec spq.GetRptMthEndExpense2 'mac01','1000010180', '2014', '05','Y'
		exec test.GetRptMthEndExpense2 'mac01','1000017743', '2018', '02',''
	*/
	@pLocationGrp varchar(15) = 'mac01',
	@pAgentCodeIn varchar(14),
	@pYear varchar(4),
	@pMonth varchar(2),
	@pTryRunMode VARCHAR(2) = '0'
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sExpenseShare NUMERIC(18, 4) = 0
	DECLARE @sExpenseNonShare NUMERIC(18, 4) = 0
	DECLARE @sCardExpense NUMERIC(18, 4) = 0
	DECLARE @sBFExpenseShare NUMERIC(18, 4) = 0
	DECLARE @sBFExpenseNonShare NUMERIC(18, 4) = 0
	DECLARE @sBFCardExpense NUMERIC(18, 4) = 0
	DECLARE @sPointShare NUMERIC(18, 4) = 0
	DECLARE @sPointNonShare NUMERIC(18, 4) = 0
	DECLARE @sBFPointShare NUMERIC(18, 4) = 0
	DECLARE @sBFPointNonShare NUMERIC(18, 4) = 0
	DECLARE @sBonusPoint NUMERIC(18, 4) = 0
	DECLARE @sBalExpenseShare NUMERIC(18, 4) = 0
	DECLARE @sBalExpenseNonShare NUMERIC(18, 4) = 0
	DECLARE @sBalCardExpense NUMERIC(18, 4) = 0
	DECLARE @sBalBFExpenseShare NUMERIC(18, 4) = 0
	DECLARE @sBalBFExpenseNonShare NUMERIC(18, 4) = 0
	DECLARE @sBalBFCardExpense NUMERIC(18, 4) = 0
	DECLARE @sBalPointShare NUMERIC(18, 4) = 0
	DECLARE @sBalPointNonShare NUMERIC(18, 4) = 0
	DECLARE @sBalBonusPoint NUMERIC(18, 4) = 0
	DECLARE @sIsPointRateChange BIT = 0
	DECLARE @sCardPointExpenseRate NUMERIC(18, 4) = 0.8

	/*
	SELECT wAgentCodeIn = CAST(@pAgentCodeIn as varchar(14)),
		wLocationGrp = CAST(@pLocationGrp as varchar(15)),
		wExpenseShare = CAST(ISNULL(@sExpenseShare,0) AS NUMERIC(18, 4)),
		wExpenseNonShare = CAST(ISNULL(@sExpenseNonShare,0) AS NUMERIC(18, 4)),
		wCardExpense = CAST(ISNULL(@sCardExpense,0) AS NUMERIC(18, 4)),
		wBFExpenseShare = CAST(ISNULL(@sBFExpenseShare,0) AS NUMERIC(18, 4)),
		wBFExpenseNonShare = CAST(ISNULL(@sBFExpenseNonShare,0) AS NUMERIC(18, 4)),
		wBFCardExpense = CAST(ISNULL(@sBFCardExpense,0) AS NUMERIC(18, 4)),
		wPointShare = CAST(ISNULL(@sPointShare,0) AS NUMERIC(18, 4)),
		wPointNonShare = CAST(ISNULL(@sPointNonShare,0) AS NUMERIC(18, 4)),
		wBFPointShare = CAST(ISNULL(@sBFPointShare,0) AS NUMERIC(18, 4)),
		wBFPointNonShare = CAST(ISNULL(@sBFPointNonShare,0) AS NUMERIC(18, 4)),
		wBonusPoint = CAST(ISNULL(@sBonusPoint,0) AS NUMERIC(18, 4)),
		wBalExpenseShare = CAST(ISNULL(@sBalExpenseShare,0) AS NUMERIC(18, 4)),
		wBalExpenseNonShare = CAST(ISNULL(@sBalExpenseNonShare,0) AS NUMERIC(18, 4)),
		wBalCardExpense = CAST(ISNULL(@sBalCardExpense,0) AS NUMERIC(18, 4)),
		wBalBFExpenseShare = CAST(ISNULL(@sBalBFExpenseShare,0) AS NUMERIC(18, 4)),
		wBalBFExpenseNonShare = CAST(ISNULL(@sBalBFExpenseNonShare,0) AS NUMERIC(18, 4)),
		wBalBFCardExpense = CAST(ISNULL(@sBalBFCardExpense,0) AS NUMERIC(18, 4)),
		wBalPointShare = CAST(ISNULL(@sBalPointShare,0) AS NUMERIC(18, 4)),
		wBalPointNonShare = CAST(ISNULL(@sBalPointNonShare,0) AS NUMERIC(18, 4)),
		wBalBonusPoint = CAST(ISNULL(@sBalBonusPoint,0) AS NUMERIC(18, 4)),
		wDrinkGrp = CAST('99' AS NVARCHAR(10)),
		wBalDebutExpensePoint =  CAST(ISNULL(0,0) AS NUMERIC(18, 4)),
		wEndDate = CAST( Null AS DATETIME2)
	*/
	CREATE TABLE #sCompPeriodDateDiff (
		wCompNo INT,-- PRIMARY KEY,
		wCageCodeIn varchar(14),
		wDateDiff INT
		)

	------------------------------------------------------------------------------------------------------------------------
	-- find Company datediff between period (use current period to find out)
	INSERT INTO #sCompPeriodDateDiff
	SELECT s.wCompNo, s.wCageCodeIn,
		DateDiff(d, DateAdd(d, - 1, DateAdd(m, 1, Convert(DATETIME, s.wYear + s.wMonth + '01'))), s.wEndDate) AS wDateDiff
	FROM dbo.mSettlePeriod s
	WHERE s.wYear + s.wMonth = @pYear + @pMonth

	------------------------------------------------------------------------------------------------------------------------
	SELECT c.wCompNo,
		c.wCName,
		cg.wCageCodeIn,
		cg.wCName AS wCageCName,
		wShareValue = (CASE WHEN c.wDrinkGrp = 0 THEN 1 ELSE 0 END),
		wNonShareValue = (CASE WHEN c.wDrinkGrp = 1 THEN 1 ELSE 0 END),
		c.wDrinkGrp,
		c.wLocationGrp
	INTO #Company
	FROM dbo.mCompany c
	INNER JOIN dbo.mCage cg
	ON cg.wCompNo = c.wCompNo
	WHERE c.wLocationGrp = @pLocationGrp;

	--當月消費數
	WITH cteAllExpTran AS (
		  SELECT eet.wExpGroup, eet.wAmount, eet.wExpType, eet.wPeriodCodeIn, eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wExpGroup, vet.wAmount, vet.wExpType, vet.wPeriodCodeIn, vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn FROM arch.vwExpTran AS vet
	)
	SELECT @sExpenseShare = SUM(CASE WHEN eet.wExpGroup != 'UO' THEN isnull(eet.wAmount, 0) ELSE CASE WHEN eet.wExpGroup = 'UO'
							AND eet.wExpType = 'I' THEN eet.wAmount ELSE 0 END END * cc.wShareValue),
		@sExpenseNonShare = SUM(CASE WHEN eet.wExpGroup != 'UO' THEN isnull(eet.wAmount, 0) ELSE CASE WHEN eet.wExpGroup = 'UO'
							AND eet.wExpType = 'I' THEN eet.wAmount ELSE 0 END END * cc.wNonShareValue),
		@sCardExpense = SUM(CASE WHEN eet.wExpGroup = 'UO'
					AND eet.wExpType = 'E' THEN eet.wAmount ELSE 0 END)
	FROM dbo.mSettlePeriod msp
	INNER JOIN cteAllExpTran eet
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn
	INNER JOIN #Company cc
		ON cc.wCompNo = eet.wCompNo AND cc.wCageCodeIn = eet.wCageCodeIn
	WHERE msp.wYear = @pYear
		AND msp.wMonth = @pMonth
		AND eet.wAgentCodeIn = @pAgentCodeIn
	GROUP BY eet.wAgentCodeIn;

	--欠前消費
	WITH cteAllBFTran AS (
	   SELECT RowID, wInAmt, wPeriodCodeIn_Process, wCompNo, wCageCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus,
	   wLastSettleDate, wAgentCodeIn 
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT RowID, wInAmt, wPeriodCodeIn_Process, wCompNo, wCageCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus,
	   wLastSettleDate, wAgentCodeIn  FROM arch.vwBFTran AS vbt
     ),
	cteAllBFTranSettle AS
     (
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
     )
	SELECT @sBFExpenseShare = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * cc.wShareValue),
		@sBFExpenseNonShare = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * cc.wNonShareValue)
	FROM cteAllBFTran e
	INNER JOIN dbo.mSettlePeriod p1
		ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
	INNER JOIN dbo.mSettlePeriod pg
		ON pg.wCompNo = e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
			AND pg.wYear = @pYear
			AND pg.wMonth = @pMonth
	LEFT JOIN (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM cteAllBFTranSettle bs
		INNER JOIN cteAllBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN dbo.mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		INNER JOIN #Company cc
			ON bs.wCompNo = cc.wCompNo AND bs.wCageCodeIn = cc.wCageCodeIn
		WHERE (
				p.wYear < @pYear
				OR (
					p.wYear = @pYear
					AND p.wMonth <= @pMonth
					)
				)
		--AND m.wExpirePeriod = ''
		GROUP BY bs.wBFRID
		) AS s
		ON s.wBFRID = e.RowID
	INNER JOIN #Company cc
		ON e.wCompNo = cc.wCompNo
		AND e.wCageCodeIn = cc.wCageCodeIn
	WHERE e.wActionType = ''
		AND e.wItemGrp = 'BFEXP'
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
		AND e.wAgentCodeIn = @pAgentCodeIn AND cc.wLocationGrp = @pLocationGrp
	GROUP BY e.wAgentCodeIn;

	SELECT '#1'
	;WITH cteAllBFTran AS (
	   SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wCageCodeIn, wExpirePeriod, wPeriodCodeIn, wActionType, wItemGrp, wStatus 
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wCageCodeIn, wExpirePeriod, wPeriodCodeIn, wActionType, wItemGrp, wStatus 
	   FROM arch.vwBFTran AS vbt
     ),
	cteAllBFTranSettle AS
     (
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
     )
	SELECT mc.wDrinkGrp,
	ms.RowID,
	ms.wEndDate,
	cpd.wDateDiff,
	e.wExpirePeriod
	--DATEADD(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))),
	'2099/01/01'
	--(CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END) ELSE '2099/01/01' END)
	--INTO #ShrBalDtl_L
	FROM cteAllBFTran e
	LEFT JOIN dbo.mSettlePeriod ms
		ON ms.wCompNo = e.wCompNo AND ms.wCageCodeIn = e.wCageCodeIn
			AND ms.wYear + ms.wMonth = e.wExpirePeriod
	LEFT JOIN #sCompPeriodDateDiff cpd
		ON cpd.wCompNo = e.wCompNo AND cpd.wCageCodeIn = e.wCageCodeIn
	LEFT JOIN (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM cteAllBFTranSettle bs
		INNER JOIN cteAllBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN dbo.mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		WHERE m.wAgentCodeIn = @pAgentCodeIn
		GROUP BY bs.wBFRID
		) AS s
		ON s.wBFRID = e.RowID
	INNER JOIN dbo.mCompany mc
		ON e.wCompNo = mc.wCompNo
	INNER JOIN dbo.mCage cg
		ON e.wCageCodeIn = cg.wCageCodeIn
	WHERE e.wActionType = ''
		AND e.wItemGrp = 'DRINK'
		AND (e.wStatus = 'O')
		AND (e.wExpirePeriod >= @pYear + @pMonth)
		AND (e.wPeriodCodeIn NOT LIKE '%' + @pYear + @pMonth + '%')
		AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		AND e.wAgentCodeIn = @pAgentCodeIn

	--積分結餘
	--Gen 積分Detail(前月)	
	;WITH cteAllBFTran AS (
	   SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wCageCodeIn, wExpirePeriod, wPeriodCodeIn, wActionType, wItemGrp, wStatus 
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wCageCodeIn, wExpirePeriod, wPeriodCodeIn, wActionType, wItemGrp, wStatus 
	   FROM arch.vwBFTran AS vbt
     ),
	cteAllBFTranSettle AS
     (
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
     )
	SELECT e.wAgentCodeIn,
		wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
		mc.wDrinkGrp,
		wBalShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0))),
		wIsCurrent = 'N'
	--INTO #ShrBalDtl_L
	FROM cteAllBFTran e
	LEFT JOIN dbo.mSettlePeriod ms
		ON ms.wCompNo = e.wCompNo AND ms.wCageCodeIn = e.wCageCodeIn
			AND ms.wYear + ms.wMonth = e.wExpirePeriod
	LEFT JOIN #sCompPeriodDateDiff cpd
		ON cpd.wCompNo = e.wCompNo AND cpd.wCageCodeIn = e.wCageCodeIn
	LEFT JOIN (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM cteAllBFTranSettle bs
		INNER JOIN cteAllBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN dbo.mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		WHERE m.wAgentCodeIn = @pAgentCodeIn
		GROUP BY bs.wBFRID
		) AS s
		ON s.wBFRID = e.RowID
	INNER JOIN dbo.mCompany mc
		ON e.wCompNo = mc.wCompNo
	INNER JOIN dbo.mCage cg
		ON e.wCageCodeIn = cg.wCageCodeIn
	WHERE e.wActionType = ''
		AND e.wItemGrp = 'DRINK'
		AND (e.wStatus = 'O')
		AND (e.wExpirePeriod >= @pYear + @pMonth)
		AND (e.wPeriodCodeIn NOT LIKE '%' + @pYear + @pMonth + '%')
		AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		AND e.wAgentCodeIn = @pAgentCodeIn
	GROUP BY e.wAgentCodeIn,
		e.wExpirePeriod,
		mc.wDrinkGrp,
		(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END)

	--SELECT * FROM #ShrBalDtl_L

	RETURN
	-- TEST
	--INSERT INTO #ShrBalDtl_L
	--SELECT @pAgentCodeIn,
	--	wEndDate = '2014/05/31',
	--	0,
	--	wBalShare = 3000,
	--	wIsCurrent = 'N'

	--
	IF @pTryRunMode = '1'
	BEGIN
		------------------------------------------------------------------------------------------------------------------------
		--Gen 共用積分Detail(本月)
		;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wC_Drink, wS_Drink, wI_Drink, wSettleCompNo, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
			wTranType, wYearMth
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wC_Drink, wS_Drink, wI_Drink, wSettleCompNo, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
			wTranType, wYearMth 
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
		)
		INSERT INTO #ShrBalDtl_L
		SELECT e.wAgentCodeIn,
			wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
			mc.wDrinkGrp,
			wBalShare = sum((e.wC_Drink + e.wS_Drink + e.wI_Drink)),
			wIsCurrent = 'Y'
		FROM (
			SELECT wAgentCodeIn,
				wSettleCompNo,
				wC_Drink,
				wS_Drink,
				wI_Drink,
				(CASE WHEN wDrinkShareExpirePeriod <> '' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) AS wDrinkExpirePeriod
			FROM cteAllSettleTranDtl_TryRun
			WHERE (
					wDrinkShareExpirePeriod <> ''
					OR wDrinkNonShareExpirePeriod <> ''
					)
				AND wTranType = 'H'
				AND wYearMth = @pYear + @pMonth
				AND wAgentCodeIn = @pAgentCodeIn
			) AS e
		LEFT JOIN dbo.mSettlePeriod ms
			ON ms.wCompNo = e.wSettleCompNo
				AND ms.wYear + ms.wMonth = e.wDrinkExpirePeriod
		LEFT JOIN #sCompPeriodDateDiff cpd
			ON cpd.wCompNo = e.wSettleCompNo
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = e.wSettleCompNo
		WHERE e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wAgentCodeIn,
			e.wDrinkExpirePeriod,
			mc.wDrinkGrp,
			(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END)
		HAVING (sum((e.wC_Drink + e.wS_Drink + e.wI_Drink)) <> 0)
			------------------------------------------------------------------------------------------------------------------------
	END
	ELSE
	BEGIN
		--積分結餘
		--Gen 積分Detail(本月)	
		WITH cteAllBFTran AS (
		  SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wExpirePeriod, wCageCodeIn, wActionType, wItemGrp, wStatus, wPeriodCodeIn
		  FROM dbo.eBFTran AS ebt
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wInAmt, wCompNo, wExpirePeriod, wCageCodeIn, wActionType, wItemGrp, wStatus, wPeriodCodeIn 
		  FROM arch.vwBFTran AS vbt
	     ),
		cteAllBFTranSettle AS
	     (
		  SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
	     )
		INSERT INTO #ShrBalDtl_L
		SELECT e.wAgentCodeIn,
			wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
			mc.wDrinkGrp,
			wBalShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0))),
			wIsCurrent = 'Y'
		FROM cteAllBFTran e
		LEFT JOIN dbo.mSettlePeriod ms
			ON ms.wCompNo = e.wCompNo AND ms.wCageCodeIn = e.wCageCodeIn
				AND ms.wYear + ms.wMonth = e.wExpirePeriod
		LEFT JOIN #sCompPeriodDateDiff cpd
			ON cpd.wCompNo = e.wCompNo
		LEFT JOIN (
			SELECT bs.wBFRID,
				wTotSetAmt = SUM(bs.wAmount)
			FROM cteAllBFTranSettle bs
			INNER JOIN cteAllBFTran m
				ON bs.wSettleRID = m.RowID
			INNER JOIN dbo.mSettlePeriod p
				ON p.wPeriodCodeIn = m.wPeriodCodeIn
			WHERE m.wAgentCodeIn = @pAgentCodeIn
			GROUP BY bs.wBFRID
			) AS s
			ON s.wBFRID = e.RowID
		INNER JOIN dbo.mCompany mc
			ON e.wCompNo = mc.wCompNo
		WHERE e.wActionType = ''
			AND e.wItemGrp = 'DRINK'
			AND (e.wStatus = 'O')
			AND (e.wExpirePeriod >= @pYear + @pMonth)
			AND (e.wPeriodCodeIn LIKE '%' + @pYear + @pMonth + '%')
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
			AND e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wAgentCodeIn,
			e.wExpirePeriod,
			mc.wDrinkGrp,
			(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END)
	END

	SELECT @sPointShare = SUM(CASE WHEN sbdl.wIsCurrent = 'Y'
					AND sbdl.wDrinkGrp = 0 THEN sbdl.wBalShare ELSE 0 END),
		@sPointNonShare = SUM(CASE WHEN sbdl.wIsCurrent = 'Y'
					AND sbdl.wDrinkGrp = 1 THEN sbdl.wBalShare ELSE 0 END),
		@sBFPointShare = SUM(CASE WHEN sbdl.wIsCurrent = 'N'
					AND sbdl.wDrinkGrp = 0 THEN sbdl.wBalShare ELSE 0 END),
		@sBFPointNonShare = SUM(CASE WHEN sbdl.wIsCurrent = 'N'
					AND sbdl.wDrinkGrp = 1 THEN sbdl.wBalShare ELSE 0 END)
	FROM #ShrBalDtl_L sbdl

	--/* For Test 本月扣除積分,積分結餘 及 應付金額
	--SET @sExpenseShare = 2467.8
	--SET @sExpenseNonShare = 26466
	--SET @sCardExpense = 6140
	--SET @sBFExpenseShare = 600
	--SET @sBFExpenseNonShare = 500
	--SET @sBFCardExpense = 150
	--SET @sPointShare = 99999
	--SET @sPointNonShare = 0
	--SET @sBFPointShare = 700
	--SET @sBFPointNonShare = 72122
	--SET @sBonusPoint = 1200
	--	*/
	-----Calc 本月扣除積分,積分結餘 及 應付金額
	---- IF 積分 <  咭消費 THEN 積分 * 0.8
	---- IF 積分 >= 咭消費 THEN 咭消費 /0.8
	---- Step 1 先用贈送積分   (如沒有共用積分先扣共用消費), (如沒有永利積分 先扣永利消費),( 如兩者都有, 先扣共用, 後永利消費) 
	----					扣取  欠前消費數 -> 欠前卡消費 --> 本月消費數 -->本月卡消費數
	-----Step 2 用前累積積分 + 用本月積分 扣除 欠前消費數 -> 欠前卡消費 --> 本月消費數 -->本月卡消費數
	SET @sBalExpenseShare = @sExpenseShare
	SET @sBalExpenseNonShare = @sExpenseNonShare
	SET @sBalCardExpense = @sCardExpense
	SET @sBalBFExpenseShare = @sBFExpenseShare
	SET @sBalBFExpenseNonShare = @sBFExpenseNonShare
	SET @sBalBFCardExpense = @sBFCardExpense
	SET @sBalPointShare = @sPointShare + @sBFPointShare
	SET @sBalPointNonShare = @sPointNonShare + @sBFPointNonShare
	SET @sBalBonusPoint = @sBonusPoint

	---- Step 1 先用贈送積分 扣取本月卡消費
	-- 用贈送積分來減欠前消費數 -> 欠前卡消費 --> 本月消費數 -->本月卡消費數
	----贈送積分扣欠前消費
	IF @sBalBonusPoint > 0
	BEGIN
		IF (@sBalPointShare - @sBalBFExpenseShare) >= (@sBalPointNonShare - @sBalBFExpenseNonShare)
		BEGIN
			----扣共用欠前消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalBFExpenseShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalBFExpenseShare = 0
			END
			ELSE
			BEGIN
				SET @sBalBFExpenseShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END

			----扣永利欠前消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalBFExpenseNonShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalBFExpenseNonShare = 0
			END
			ELSE
			BEGIN
				SET @sBalBFExpenseNonShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END
		END
		ELSE
		BEGIN
			----扣永利欠前消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalBFExpenseNonShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalBFExpenseNonShare = 0
			END
			ELSE
			BEGIN
				SET @sBalBFExpenseNonShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END

			----扣共用欠前消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalBFExpenseShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalBFExpenseShare = 0
			END
			ELSE
			BEGIN
				SET @sBalBFExpenseShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END
		END

		----扣欠前卡消費
		IF (@sBalBonusPoint < @sBalBFCardExpense)
		BEGIN
			SET @sIsPointRateChange = 1
			SET @sBalBonusPoint = @sBalBonusPoint * @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sIsPointRateChange = 0
			SET @sBalBFCardExpense = @sBalBFCardExpense / @sCardPointExpenseRate
		END

		SET @sBalBonusPoint = @sBalBonusPoint - @sBalBFCardExpense

		IF @sBalBonusPoint >= 0
		BEGIN
			SET @sBalBFCardExpense = 0
		END
		ELSE
		BEGIN
			SET @sBalBFCardExpense = @sBalBonusPoint * - 1
			SET @sBalBonusPoint = 0
		END

		IF (@sIsPointRateChange = 1)
		BEGIN
			SET @sBalBonusPoint = @sBalBonusPoint / @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sBalBFCardExpense = @sBalBFCardExpense * @sCardPointExpenseRate
		END

		----贈送積分扣本月消費
		IF @sBalBonusPoint > 0
			AND (@sBalPointShare - @sBalExpenseShare) >= (@sBalPointNonShare - @sBalExpenseNonShare)
		BEGIN
			----扣共用本月消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalExpenseShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalExpenseShare = 0
			END
			ELSE
			BEGIN
				SET @sBalExpenseShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END

			----扣永利本月消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalExpenseNonShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalExpenseNonShare = 0
			END
			ELSE
			BEGIN
				SET @sBalExpenseNonShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END
		END
		ELSE
		BEGIN
			----扣永利本月消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalExpenseNonShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalExpenseNonShare = 0
			END
			ELSE
			BEGIN
				SET @sBalExpenseNonShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END

			----扣共用本月消費
			SET @sBalBonusPoint = @sBalBonusPoint - @sBalExpenseShare

			IF @sBalBonusPoint >= 0
			BEGIN
				SET @sBalExpenseShare = 0
			END
			ELSE
			BEGIN
				SET @sBalExpenseShare = @sBalBonusPoint * - 1
				SET @sBalBonusPoint = 0
			END
		END

		----扣本月卡消費
		IF (@sBalBonusPoint < @sBalCardExpense)
		BEGIN
			SET @sIsPointRateChange = 1
			SET @sBalBonusPoint = @sBalBonusPoint * @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sIsPointRateChange = 0
			SET @sBalCardExpense = @sBalCardExpense / @sCardPointExpenseRate
		END

		SET @sBalBonusPoint = @sBalBonusPoint - @sBalCardExpense

		IF @sBalBonusPoint >= 0
		BEGIN
			SET @sBalCardExpense = 0
		END
		ELSE
		BEGIN
			SET @sBalCardExpense = @sBalBonusPoint * - 1
			SET @sBalBonusPoint = 0
		END

		IF (@sIsPointRateChange = 1)
		BEGIN
			SET @sBalBonusPoint = @sBalBonusPoint / @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sBalCardExpense = @sBalCardExpense * @sCardPointExpenseRate
		END
	END

	-----Step 2 用前累積積分 + 本月積分 扣除 欠前消費數 -> 欠前卡消費 --> 本月消費數 -->本月卡消費數
	--扣共通館 欠前消費
	IF @sBalPointShare > 0
		AND @sBalBFExpenseShare > 0
	BEGIN
		SET @sBalPointShare = @sBalPointShare - @sBalBFExpenseShare

		IF @sBalPointShare >= 0
		BEGIN
			SET @sBalBFExpenseShare = 0
		END
		ELSE
		BEGIN
			SET @sBalBFExpenseShare = @sBalPointShare * - 1
			SET @sBalPointShare = 0
		END
	END

	--扣共通館 欠前卡消費
	IF @sBalPointShare > 0
		AND @sBalBFCardExpense > 0
	BEGIN
		IF (@sBalPointShare < @sBalBFCardExpense)
		BEGIN
			SET @sIsPointRateChange = 1
			SET @sBalPointShare = @sBalPointShare * @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sIsPointRateChange = 0
			SET @sBalBFCardExpense = @sBalBFCardExpense / @sCardPointExpenseRate
		END

		SET @sBalPointShare = @sBalPointShare - @sBalBFCardExpense

		IF @sBalPointShare >= 0
		BEGIN
			SET @sBalBFCardExpense = 0
		END
		ELSE
		BEGIN
			SET @sBalBFCardExpense = @sBalPointShare * - 1
			SET @sBalPointShare = 0
		END

		IF (@sIsPointRateChange = 1)
		BEGIN
			SET @sBalPointShare = @sBalPointShare / @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sBalBFCardExpense = @sBalBFCardExpense * @sCardPointExpenseRate
		END
	END

	--扣共通館 當月消費
	IF @sBalPointShare > 0
		AND @sBalExpenseShare > 0
	BEGIN
		SET @sBalPointShare = @sBalPointShare - @sBalExpenseShare

		IF @sBalPointShare >= 0
		BEGIN
			SET @sBalExpenseShare = 0
		END
		ELSE
		BEGIN
			SET @sBalExpenseShare = @sBalPointShare * - 1
			SET @sBalPointShare = 0
		END
	END

	--扣共通館 當月卡消費
	IF @sBalPointShare > 0
		AND @sBalCardExpense > 0
	BEGIN
		IF (@sBalPointShare < @sBalCardExpense)
		BEGIN
			SET @sIsPointRateChange = 1
			SET @sBalPointShare = @sBalPointShare * @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sIsPointRateChange = 0
			SET @sBalCardExpense = @sBalCardExpense / @sCardPointExpenseRate
		END

		SET @sBalPointShare = @sBalPointShare - @sBalCardExpense

		IF @sBalPointShare >= 0
		BEGIN
			SET @sBalCardExpense = 0
		END
		ELSE
		BEGIN
			SET @sBalCardExpense = @sBalPointShare * - 1
			SET @sBalPointShare = 0
		END

		IF (@sIsPointRateChange = 1)
		BEGIN
			SET @sBalPointShare = @sBalPointShare / @sCardPointExpenseRate
		END
		ELSE
		BEGIN
			SET @sBalCardExpense = @sBalCardExpense * @sCardPointExpenseRate
		END
	END

	--扣永利 欠前消費
	IF @sBalPointNonShare > 0
		AND @sBalBFExpenseNonShare > 0
	BEGIN
		SET @sBalPointNonShare = @sBalPointNonShare - @sBalBFExpenseNonShare

		IF @sBalPointNonShare >= 0
		BEGIN
			SET @sBalBFExpenseNonShare = 0
		END
		ELSE
		BEGIN
			SET @sBalBFExpenseNonShare = @sBalPointNonShare * - 1
			SET @sBalPointNonShare = 0
		END
	END

	--扣永利 當月消費
	IF @sBalPointNonShare > 0
		AND @sBalExpenseNonShare > 0
	BEGIN
		SET @sBalPointNonShare = @sBalPointNonShare - @sBalExpenseNonShare

		IF @sBalPointNonShare >= 0
		BEGIN
			SET @sBalExpenseNonShare = 0
		END
		ELSE
		BEGIN
			SET @sBalExpenseNonShare = @sBalPointNonShare * - 1
			SET @sBalPointNonShare = 0
		END
	END

	SELECT wAgentCodeIn = sbdl.wAgentCodeIn,
		wEndDate = sbdl.wEndDate,
		wDrinkGrp = sbdl.wDrinkGrp,
		wBalShare = SUM(sbdl.wBalShare),
		wBalDebutExpensePoint = SUM(sbdl.wBalShare)
	INTO #ShrBalDtl
	FROM #ShrBalDtl_L sbdl
	GROUP BY sbdl.wAgentCodeIn,
		wEndDate,
		wDrinkGrp

	--DECLARE @stmpBalNonSharePoint AS NUMERIC(18, 4)
	--SELECT @stmpBalNonSharePoint = wBalDebutExpensePoint -  @sBalPointNonShare
	--FROM #ShrBalDtl
	--WHERE wDrinkGrp = 1
	--PRINT @sBalPointNonShare
	--IF @stmpBalNonSharePoint > 0
	--BEGIN
	UPDATE #ShrBalDtl
	SET wBalDebutExpensePoint = @sBalPointNonShare
	WHERE wDrinkGrp = 1
	
	--END
	IF (@sBalPointShare != 0)
	BEGIN
		DECLARE @stmpBalPont AS NUMERIC(18, 4) = @sPointShare + @sBFPointShare - @sBalPointShare
		DECLARE @stmpPoint AS NUMERIC(18, 4)
		DECLARE @EndDate AS DATETIME2
		
		
		DECLARE LoopEndDate CURSOR
		FOR
		SELECT ss.wEndDate
		FROM #ShrBalDtl ss
		WHERE ss.wDrinkGrp = 0
		ORDER BY ss.wEndDate

		OPEN LoopEndDate

		FETCH NEXT
		FROM LoopEndDate
		INTO @EndDate

		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@stmpBalPont != 0)
			BEGIN
				SELECT @stmpPoint =  sbd.wBalShare - @stmpBalPont
				FROM #ShrBalDtl sbd
				WHERE sbd.wDrinkGrp = 0
					AND sbd.wEndDate = @EndDate

				IF @stmpPoint < 0
				BEGIN
					SET @stmpBalPont = @stmpPoint

					UPDATE #ShrBalDtl
					SET wBalDebutExpensePoint = 0
					WHERE wDrinkGrp = 0
						AND wEndDate = @EndDate
				END
				ELSE
				BEGIN
					
					UPDATE #ShrBalDtl
					SET wBalDebutExpensePoint =  (wBalDebutExpensePoint - @stmpBalPont ) 
					WHERE wDrinkGrp = 0
						AND wEndDate = @EndDate

					SET @stmpBalPont = 0
				END
			END

			FETCH NEXT
			FROM LoopEndDate
			INTO @EndDate
		END

		CLOSE LoopEndDate;

		DEALLOCATE LoopEndDate;
	END
	ELSE
	BEGIN
		UPDATE #ShrBalDtl
		SET wBalDebutExpensePoint = 0
		WHERE wDrinkGrp = 0
	END

	

	SELECT wAgentCodeIn = CAST(@pAgentCodeIn AS VARCHAR(14)),
		wLocationGrp = CAST(@pLocationGrp AS VARCHAR(15)),
		wExpenseShare = CAST(ISNULL(@sExpenseShare, 0) AS NUMERIC(18, 4)),
		wExpenseNonShare = CAST(ISNULL(@sExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wCardExpense = CAST(ISNULL(@sCardExpense, 0) AS NUMERIC(18, 4)),
		wBFExpenseShare = CAST(ISNULL(@sBFExpenseShare, 0) AS NUMERIC(18, 4)),
		wBFExpenseNonShare = CAST(ISNULL(@sBFExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBFCardExpense = CAST(ISNULL(@sBFCardExpense, 0) AS NUMERIC(18, 4)),
		wPointShare = CAST(ISNULL(@sPointShare, 0) AS NUMERIC(18, 4)),
		wPointNonShare = CAST(ISNULL(@sPointNonShare, 0) AS NUMERIC(18, 4)),
		wBFPointShare = CAST(ISNULL(@sBFPointShare, 0) AS NUMERIC(18, 4)),
		wBFPointNonShare = CAST(ISNULL(@sBFPointNonShare, 0) AS NUMERIC(18, 4)),
		wBonusPoint = CAST(ISNULL(@sBonusPoint, 0) AS NUMERIC(18, 4)),
		wBalExpenseShare = CAST(ISNULL(@sBalExpenseShare, 0) AS NUMERIC(18, 4)),
		wBalExpenseNonShare = CAST(ISNULL(@sBalExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBalCardExpense = CAST(ISNULL(@sBalCardExpense, 0) AS NUMERIC(18, 4)),
		wBalBFExpenseShare = CAST(ISNULL(@sBalBFExpenseShare, 0) AS NUMERIC(18, 4)),
		wBalBFExpenseNonShare = CAST(ISNULL(@sBalBFExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBalBFCardExpense = CAST(ISNULL(@sBalBFCardExpense, 0) AS NUMERIC(18, 4)),
		wBalPointShare = CAST(ISNULL(@sBalPointShare, 0) AS NUMERIC(18, 4)),
		wBalPointNonShare = CAST(ISNULL(@sBalPointNonShare, 0) AS NUMERIC(18, 4)),
		wBalBonusPoint = CAST(ISNULL(@sBalBonusPoint, 0) AS NUMERIC(18, 4)),
		wDrinkGrp = CAST('99' AS NVARCHAR(10)),
		wBalDebutExpensePoint = CAST(ISNULL(0, 0) AS NUMERIC(18, 4)),
		wEndDate = CAST(NULL AS DATETIME2)
	
	UNION
	
	SELECT wAgentCodeIn = CAST(@pAgentCodeIn AS varchar(14)),
		wLocationGrp = CAST(@pLocationGrp AS VARCHAR(15)),
		wExpenseShare = CAST(ISNULL(@sExpenseShare, 0) AS NUMERIC(18, 4)),
		wExpenseNonShare = CAST(ISNULL(@sExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wCardExpense = CAST(ISNULL(@sCardExpense, 0) AS NUMERIC(18, 4)),
		wBFExpenseShare = CAST(ISNULL(@sBFExpenseShare, 0) AS NUMERIC(18, 4)),
		wBFExpenseNonShare = CAST(ISNULL(@sBFExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBFCardExpense = CAST(ISNULL(@sBFCardExpense, 0) AS NUMERIC(18, 4)),
		wPointShare = CAST(ISNULL(@sPointShare, 0) AS NUMERIC(18, 4)),
		wPointNonShare = CAST(ISNULL(@sPointNonShare, 0) AS NUMERIC(18, 4)),
		wBFPointShare = CAST(ISNULL(@sBFPointShare, 0) AS NUMERIC(18, 4)),
		wBFPointNonShare = CAST(ISNULL(@sBFPointNonShare, 0) AS NUMERIC(18, 4)),
		wBonusPoint = CAST(ISNULL(@sBonusPoint, 0) AS NUMERIC(18, 4)),
		wBalExpenseShare = CAST(ISNULL(@sBalExpenseShare, 0) AS NUMERIC(18, 4)),
		wBalExpenseNonShare = CAST(ISNULL(@sBalExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBalCardExpense = CAST(ISNULL(@sBalCardExpense, 0) AS NUMERIC(18, 4)),
		wBalBFExpenseShare = CAST(ISNULL(@sBalBFExpenseShare, 0) AS NUMERIC(18, 4)),
		wBalBFExpenseNonShare = CAST(ISNULL(@sBalBFExpenseNonShare, 0) AS NUMERIC(18, 4)),
		wBalBFCardExpense = CAST(ISNULL(@sBalBFCardExpense, 0) AS NUMERIC(18, 4)),
		wBalPointShare = CAST(ISNULL(@sBalPointShare, 0) AS NUMERIC(18, 4)),
		wBalPointNonShare = CAST(ISNULL(@sBalPointNonShare, 0) AS NUMERIC(18, 4)),
		wBalBonusPoint = CAST(ISNULL(@sBalBonusPoint, 0) AS NUMERIC(18, 4)),
		wDrinkGrp = CASE WHEN wDrinkGrp = 1 THEN N'永利' ELSE N'共通館' END,
		wBalDebutExpensePoint,
		wExpireDate = wEndDate
	FROM #ShrBalDtl
	WHERE wBalDebutExpensePoint != 0
END


GO
