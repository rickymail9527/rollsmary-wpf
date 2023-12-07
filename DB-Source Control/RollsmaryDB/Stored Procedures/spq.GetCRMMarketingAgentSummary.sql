SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCRMMarketingAgentSummary] (
	@pAgentCodeIns VARCHAR(MAX)
	/*
		EXEC [dbo].[spqGetCRMMarketingAgentSummary] '1000048718,1000018113,1000013675'
		EXEC [spq].[GetCRMMarketingAgentSummary] '1000029859,1000010180,1000010181'
		EXEC [spq].[GetCRMMarketingAgentSummary] '1000048649,1000048723,1000031235'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @Result TABLE (
		wAgentCodeIn  NVARCHAR(20),
		wCheckInCapitalPast3MonthMax DECIMAL(18, 4),
		wCheckInCapitalPast2MonthMax DECIMAL(18, 4),
		wCheckInCapitalLastMonthMax DECIMAL(18, 4),
		wCheckInCapitalThisMonthMax DECIMAL(18, 4),
		wCheckInCapitalPast3MonthTtl DECIMAL(18, 4),
		wCheckInCapitalPast2MonthTtl DECIMAL(18, 4),
		wCheckInCapitalLastMonthTtl DECIMAL(18, 4),
		wCheckInCapitalThisMonthTtl DECIMAL(18, 4),
		wCheckInCountPast3Month INT,
		wCheckInCountPast2Month INT,
		wCheckInCountLastMonth INT,
		wCheckInCountThisMonth INT,
		wLastCheckInDate DATETIME,
		wMonthlyInterest DECIMAL(18, 4),
		wCapital DECIMAL(18, 4),
		wCredit DECIMAL(18, 4),
		wUCredit DECIMAL(18, 4),
		wOperateCredit DECIMAL(18, 4),
		wForeignCredit DECIMAL(18, 4),
		wFreezeCredit DECIMAL(18, 4),
		wBookChip DECIMAL(18, 4),
		wTotalOverdueIOU DECIMAL(18, 4),
		wMaxOverdueDay INT,
		wRollingPast3Month DECIMAL(18, 4),
		wWinlossPast3Month DECIMAL(18, 4),
		wRollingPast2Month DECIMAL(18, 4),	
		wWinlossPast2Month DECIMAL(18, 4),
		wRollingLastMonth DECIMAL(18, 4),
		wWinlossLastMonth DECIMAL(18, 4),
		wRollingThisMonth DECIMAL(18, 4),
		wWinlossThisMonth DECIMAL(18, 4)
		)

		SELECT * FROM @Result
	*/
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @slstYearMth VARCHAR(6)
	DECLARE @slst2YearMth VARCHAR(6)
	DECLARE @slst3YearMth VARCHAR(6)
	DECLARE @wGetUTCDate AS DATE = DATEADD(HOUR, 8, GETUTCDATE());

	SELECT @sYearMth = CONVERT(VARCHAR(6), FORMAT(GETDATE(), 'yyyyMM'))

	SELECT @slstYearMth = CONVERT(VARCHAR(6), FORMAT(DATEADD(MONTH, - 1, GETDATE()), 'yyyyMM'))

	SELECT @slst2YearMth = CONVERT(VARCHAR(6), FORMAT(DATEADD(MONTH, - 2, GETDATE()), 'yyyyMM'))

	SELECT @slst3YearMth = CONVERT(VARCHAR(6), FORMAT(DATEADD(MONTH, - 3, GETDATE()), 'yyyyMM'))

	/*
	SET @sYearMth = '201410'
	SET @slstYearMth = '201409'
	SET @slst2YearMth = '201408'
	SET @slst3YearMth = '201407'
	*/
	SELECT item AS wAgentCodeIn
	INTO #AgentLst
	FROM dbo.fnSplit(@pAgentCodeIns, ',');

	;With cteAllRollTran AS
	(
		Select wAgentCodeIn,wRollingKey, wRolling, wCustWinLoss, wFxRate, wPeriodCodeIn,wInDateTime, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select wAgentCodeIn,wRollingKey, wRolling, wCustWinLoss, wFxRate, wPeriodCodeIn,wInDateTime, wShowType from dbo.eRollTran WITH (nolock)
	),
	cteRolling
	AS (
		SELECT ert.wAgentCodeIn,
			wCheckInCapitalPast3MonthMax = MAX(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst3YearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalPast2MonthMax = MAX(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst2YearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalLastMonthMax = MAX(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slstYearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalThisMonthMax = MAX(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @sYearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalPast3MonthTtl = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst3YearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalPast2MonthTtl = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst2YearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalLastMonthTtl = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slstYearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCapitalThisMonthTtl =SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @sYearMth THEN ert.wRollingKey * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wCheckInCountPast3Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst3YearMth THEN 1 ELSE 0 END),
			wCheckInCountPast2Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst2YearMth THEN 1 ELSE 0 END),
			wCheckInCountLastMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slstYearMth THEN 1 ELSE 0 END),
			wCheckInCountThisMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @sYearMth THEN 1 ELSE 0 END),
			wLastCheckInDate = MAX(ert.wInDateTime),
			wRollingPast3Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst3YearMth THEN ert.wRolling * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wRollingPast2Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst2YearMth THEN ert.wRolling * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wRollingLastMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slstYearMth THEN ert.wRolling * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wRollingThisMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @sYearMth THEN ert.wRolling * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wWinlossPast3Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst3YearMth THEN ert.wCustWinLoss * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wWinlossPast2Month = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slst2YearMth THEN ert.wCustWinLoss * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wWinlossLastMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @slstYearMth THEN ert.wCustWinLoss * ISNULL(ert.wFxRate, 1) ELSE 0 END),
			wWinlossThisMonth = SUM(CASE WHEN CONCAT(sp.wYear, sp.wMonth) = @sYearMth THEN ert.wCustWinLoss * ISNULL(ert.wFxRate, 1) ELSE 0 END)
		FROM cteAllRollTran ert
		INNER JOIN
			dbo.mSettlePeriod sp ON ert.wPeriodCodeIn = sp.wPeriodCodeIn      
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = ert.wAgentCodeIn
		WHERE CONCAT(sp.wYear, sp.wMonth) >= @slst3YearMth
			AND CONCAT(sp.wYear, sp.wMonth) <= @sYearMth
			AND ISNULL(ert.wShowType,'') in ('','BX','E')
		GROUP BY ert.wAgentCodeIn
		),
	cteRollingCount
	AS (
		SELECT ert.wAgentCodeIn,
			wLastCheckInDate = MAX(ert.wInDateTime)
		FROM eRollTran ert
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = ert.wAgentCodeIn
		WHERE ISNULL(ert.wShowType,'') in ('','BX','E')
		GROUP BY ert.wAgentCodeIn
		),
	cteAgentBal
	AS (
		SELECT mab.wAgentCodeIn,
			wMthInterestAmt = SUM(ISNULL(mab.wMthInterestAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			wStoreCashChip = SUM(ISNULL(mab.wStoreCashChip, 0) * ISNULL(mcp.wFxRate, 1))
		FROM mAgentBal mab
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = mab.wAgentCodeIn
		LEFT JOIN (Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) mcp
			ON mab.wCurrCode = mcp.wCurr
		GROUP BY mab.wAgentCodeIn
		),
	cteAllCapitalTranFreezeDtl 
	AS (
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmtHKD, wSettleAmtHKD FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmtHKD, wSettleAmtHKD FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		),
	cteFreeze
	AS (
		SELECT wAgentCodeIn = ectfd.wIOUAgentCodeIn,
			wFreezeAmt = SUM(ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD)
		FROM cteAllCapitalTranFreezeDtl ectfd
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = ectfd.wIOUAgentCodeIn
		GROUP BY ectfd.wIOUAgentCodeIn
		),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wStatus
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wStatus 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteCredit
	AS (
		SELECT ect.wAgentCodeIn,
			ect.wCapitalAmt,
			ect.wCreditAmt,
			ect.wCreditCapitalAmt,
			ect.wCreditAmtYellow,
			ect.wCreditAmtForeign
		FROM cteAllCreditTran ect
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = ect.wAgentCodeIn
		WHERE ect.wStatus = 'O'
		),
    cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wTranType, wStatus, wIsVoid, wCreditDay, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wTranType, wStatus, wIsVoid, wCreditDay, wCurDateTime FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wTranType, wStatus, wIsVoid, wCreditDay FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wTranType, wStatus, wIsVoid, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOUDtl
	AS (
		SELECT IOU.wAgentCodeIn,
			wExpireOutStanding = SUM(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
			wMaxOverdueDay = MAX((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay)
		FROM cteAllSpecialIOUTran IOU
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = IOU.wAgentCodeIn
		WHERE RIGHT(iou.wTranType, 1) = 'O'
			AND (iou.wTranType NOT IN ('CWO', 'TSO'))
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay) > 0
		GROUP BY IOU.wAgentCodeIn
		
		UNION ALL
		
		SELECT IOU.wAgentCodeIn,
			wExpireOutStanding = SUM(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
			wMaxOverdueDay = MAX((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay)
		FROM cteAllIOUTran IOU
		INNER JOIN #AgentLst al
			ON al.wAgentCodeIn = IOU.wAgentCodeIn
		WHERE RIGHT(iou.wTranType, 1) = 'O'
			AND (iou.wTranType NOT IN ('CWO', 'TSO'))
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay) > 0
		GROUP BY IOU.wAgentCodeIn
		),
	cteIOU
	AS (
		SELECT ci.wAgentCodeIn,
			wExpireOutStanding = SUM(wExpireOutStanding),
			wMaxOverdueDay = SUM(wMaxOverdueDay)
		FROM cteIOUDtl ci
		GROUP BY ci.wAgentCodeIn
		)
	SELECT al.wAgentCodeIn,
		wCheckInCapitalPast3MonthMax = ISNULL(cr.wCheckInCapitalPast3MonthMax, 0),
		wCheckInCapitalPast2MonthMax = ISNULL(cr.wCheckInCapitalPast2MonthMax, 0),
		wCheckInCapitalLastMonthMax = ISNULL(cr.wCheckInCapitalLastMonthMax, 0),
		wCheckInCapitalThisMonthMax = ISNULL(cr.wCheckInCapitalThisMonthMax, 0),
		wCheckInCapitalPast3MonthTtl = ISNULL(cr.wCheckInCapitalPast3MonthTtl, 0),
		wCheckInCapitalPast2MonthTtl = ISNULL(cr.wCheckInCapitalPast2MonthTtl, 0),
		wCheckInCapitalLastMonthTtl = ISNULL(cr.wCheckInCapitalLastMonthTtl, 0),
		wCheckInCapitalThisMonthTtl = ISNULL(cr.wCheckInCapitalThisMonthTtl, 0),
		wCheckInCountPast3Month = ISNULL(cr.wCheckInCountPast3Month, 0),
		wCheckInCountPast2Month = ISNULL(cr.wCheckInCountPast2Month, 0),
		wCheckInCountLastMonth = ISNULL(cr.wCheckInCountLastMonth, 0),
		wCheckInCountThisMonth = ISNULL(cr.wCheckInCountThisMonth, 0),
		wLastCheckInDate = crc.wLastCheckInDate,
		wRollingPast3Month = ISNULL(cr.wRollingPast3Month, 0),
		wRollingPast2Month = ISNULL(cr.wRollingPast2Month, 0),
		wRollingLastMonth = ISNULL(cr.wRollingLastMonth, 0),
		wRollingThisMonth = ISNULL(cr.wRollingThisMonth, 0),
		wWinlossPast3Month = ISNULL(cr.wWinlossPast3Month, 0),
		wWinlossPast2Month = ISNULL(cr.wWinlossPast2Month, 0),
		wWinlossLastMonth = ISNULL(cr.wWinlossLastMonth, 0),
		wWinlossThisMonth = ISNULL(cr.wWinlossThisMonth, 0),
		wMonthlyInterest = ISNULL(cab.wMthInterestAmt, 0),
		wBookChip = ISNULL(cab.wStoreCashChip, 0),
		wFreezeCredit = ISNULL(cf.wFreezeAmt, 0),
		wCapital = ISNULL(cc.wCapitalAmt, 0),
		wCredit = ISNULL(cc.wCreditAmt, 0),
		wUCredit = ISNULL(cc.wCreditCapitalAmt, 0),
		wOperateCredit = ISNULL(cc.wCreditAmtYellow, 0),
		wForeignCredit = ISNULL(cc.wCreditAmtForeign, 0),
		wTotalOverdueIOU = ISNULL(ci.wExpireOutStanding, 0),
		wMaxOverdueDay = ISNULL(ci.wMaxOverdueDay, 0)
	FROM #AgentLst al
	LEFT JOIN cteRolling cr
		ON al.wAgentCodeIn = cr.wAgentCodeIn
	LEFT JOIN cteAgentBal cab
		ON al.wAgentCodeIn = cab.wAgentCodeIn
	LEFT JOIN cteCredit cc
		ON al.wAgentCodeIn = cc.wAgentCodeIn
	LEFT JOIN cteFreeze cf
		ON al.wAgentCodeIn = cf.wAgentCodeIn
	LEFT JOIN cteIOU ci
		ON al.wAgentCodeIn = ci.wAgentCodeIn
	LEFT JOIN cteRollingCount crc
		ON al.wAgentCodeIn = crc.wAgentCodeIn
END






GO
