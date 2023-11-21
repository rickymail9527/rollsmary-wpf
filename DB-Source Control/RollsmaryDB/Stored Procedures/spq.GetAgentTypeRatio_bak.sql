SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTypeRatio_bak]
(
	@pAgentCodeIn varchar(14),
	@pEndMonth varchar(2) = '',
	@pEndYear varchar(4),
	@pNumOfMonth int = 3
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wYearMonth varchar(6)
	)
	SELECT * FROM @sRtn sr RETURN
	--*/

	DECLARE @tmpPeriodList TABLE(
		wYear varchar(4),
		wMonth varchar(2)
	)

	DECLARE @sYear int, @sMonth int, @sNumOfMonth int
	DECLARE @sMonthDigits INT = 2
	DECLARE @sYearDigits INT = 4

	SET @sYear = CONVERT(INT, @pEndYear);
	SET @sMonth = CONVERT(INT, @pEndMonth);
	SET @sNumOfMonth = @pNumOfMonth

	WHILE(@sNumOfMonth > 0) BEGIN
		IF @sMonth < 1 BEGIN
			Set @sYear = @sYear -1
			SET @sMonth = 12
		END

		INSERT INTO @tmpPeriodList
		(
		    wYear,
		    wMonth
		)
		VALUES
		(
		    RIGHT(REPLICATE('0', @sYearDigits) + CAST(@sYear as VARCHAR), @sYearDigits), -- wYear - varchar
		    RIGHT(REPLICATE('0', @sMonthDigits) + CAST(@sMonth as VARCHAR), @sMonthDigits) -- wMonth - varchar
		)
			
		SET @sNumOfMonth = @sNumOfMonth - 1
		SET @sMonth = @sMonth -1
	END

		CREATE TABLE  #tmpRtn(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wYearMonth varchar(6)
	)

	CREATE TABLE #tmpRollTran(
		wTranRowID bigint,
		wTranNo varchar(14),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wPeriodCodeIn varchar(14)
	)

	CREATE TABLE #tmpCustWinLossSammary(
		wCustWLRowID bigint,
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCapitalAmount numeric(18,4),
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wAgentType varchar(15),
		wYear varchar(4),
		wMonth varchar(2),
		wCompNo int,
		wCageCodeIn Varchar(14),
		wMaxDate date
	)

	CREATE TABLE #tmpCustWinLossCapital(
		wCustWLRowID bigint,
		wCapitalAmount numeric(18,4),
		wAgentType varchar(15),
		wYear varchar(4),
		wMonth varchar(2)
	)

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
	/*
	SELECT * FROM @tmpPeriodList
	SELECT * FROM dbo.eRollTran ert 
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	WHERE ert.wAgentCodeIn = @pAgentCodeIn AND  msp.wYear + msp.wMonth IN ('201512', '201601', '201602')

	SELECT  ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCurrCode, ert.wFxRate, ert.wPeriodCodeIn
	FROM dbo.eRollTran ert
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	--INNER JOIN @tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	AND  msp.wYear + msp.wMonth IN ( SELECT t.wYear+ t.wMonth FROM @tmpPeriodList t)

	RETURN;
	*/

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode, wFxRate, wPeriodCodeIn from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode, wFxRate, wPeriodCodeIn from dbo.eRollTran WITH (nolock)
	)
	INSERT INTO #tmpRollTran
	(
	    wTranRowID,wTranNo, wAgentCodeIn, wCurrCode, wFxRate, wPeriodCodeIn
	)
	SELECT  ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCurrCode, ert.wFxRate, ert.wPeriodCodeIn
	FROM cteAllRollTran ert WITH (nolock)
	--INNER JOIN dbo.eRollTranDtl ertd ON w
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	INNER JOIN @tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	--AND  msp.wYear + msp.wMonth IN ( SELECT t.wYear+ t.wMonth FROM @tmpPeriodList t)
	--WHERE msp.wMonth = @pEndMonth AND msp.wYear = @pEndYear

	--場面數
	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wDate, wCompNo, wCageCodeIn, wCustomerRid, wCurrCode, wFxRate, wAgentType
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wDate, wCompNo, wCageCodeIn, wCustomerRid, wCurrCode, wFxRate, wAgentType 
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	), cteCustWinLossTran AS (
		SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate
		FROM #tmpRollTran trt 
		INNER JOIN cteAllCustWinLossTran ecwlt ON ecwlt.wRollTranNo = trt.wTranNo
		--FROM dbo.eCustWinLossTran ecwlt
		--INNER JOIN #tmpRollTran trt ON ecwlt.wRollTranNo = trt.wTranNo
		--WHERE wRollTranNo = @pRollTranNo
	)
	,tmpCustWinLossTran AS (
		SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID
		FROM cteCustWinLossTran cte
		GROUP BY cte.wRelateCustWLTranRID
	)
	INSERT INTO #tmpCustWinLossSammary
	(
	    wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate,wAgentType, wYear, wMonth, wCompNo, wCageCodeIn, wMaxDate
	)
	SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate, ISNULL(ecwlt.wAgentType,'AGENT'),
			msp.wYear, msp.wMonth, ecwlt.wCompNo, ecwlt.wCageCodeIn, tcwlt.wMaxDate
	FROM @tmpPeriodList tpl
	INNER JOIN mSettlePeriod msp ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	INNER JOIN #tmpRollTran ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	--FROM #tmpRollTran ert
	--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	--INNER JOIN @tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	INNER JOIN cteAllCustWinLossTran ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN tmpCustWinLossTran tcwlt ON ecwlt.wDate = tcwlt.wMaxDate AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
	WHERE msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear

	--UPDATE tcwls SET 
	--	tcwls.wCapitalAmount = 
	--	(SELECT SUM(ecwlr.wAmt * stcwls.wFxRate) FROM #tmpCustWinLossSammary stcwls
	--	INNER JOIN dbo.eCustWinLossRemark ecwlr ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID
	--	WHERE ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
	--	AND stcwls.wCustWLRowID = tcwls.wCustWLRowID)
	--FROM #tmpCustWinLossSammary tcwls 
	--WHERE tcwls.wAgentCodeIn = @pAgentCodeIn

	;WITH cteAllCustWinLossRemark AS (
		SELECT RowID, wCustWinLossTranRID, wAmt, wRemarkType, wDate, wIsAddCapital, wInputType
		FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wAmt, wRemarkType, wDate, wIsAddCapital, wInputType 
		FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
	)
	INSERT INTO #tmpCustWinLossCapital 
		( wCustWLRowID, wCapitalAmount,wAgentType, wYear, wMonth)
	SELECT ecwlr.wCustWinLossTranRID, SUM(ecwlr.wAmt * stcwls.wFxRate), stcwls.wAgentType, p.wYear, p.wMonth
	FROM #tmpCustWinLossSammary stcwls
	INNER JOIN cteAllCustWinLossRemark ecwlr ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID AND ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y' AND ecwlr.wInputType = ''
	INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=stcwls.wCompNo 
	AND p.wCageCodeIn = stcwls.wCageCodeIn
	AND isnull(ecwlr.wDate,stcwls.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
	WHERE ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
	GROUP BY ecwlr.wCustWinLossTranRID, stcwls.wAgentType, p.wYear, p.wMonth


	--SELECT tcwls.wAgentCodeIn, tcwls.wAgentType,  ISNULL(COUNT(1),0) AS wCount, ISNULL(SUM(tcwls.wCapitalAmount),0) AS wCapital, tcwls.wYear, tcwls.wMonth
	--FROM #tmpCustWinLossSammary tcwls
	--GROUP BY wAgentCodeIn,wAgentType, tcwls.wYear, tcwls.wMonth

	INSERT INTO #tmpRtn
	(
	    wAgentCodeIn,wAgentCount,wGamblersCount,wAgentCapital,wGamblersCapital,wYearMonth
	)
	SELECT tcwls.wAgentCodeIn, 
		ISNULL(SUM(CASE WHEN tcwls.wAgentType = 'AGENT' THEN 1 ELSE 0 END),0) AS wAgentCount, 
		ISNULL(SUM(CASE WHEN tcwls.wAgentType = 'GAMBLERS' THEN 1 ELSE 0 END),0) AS wGamblersCount, 
		--ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'AGENT' THEN tcwlc.wCapitalAmount ELSE 0 END),0) AS wAgentCapital, 
		--ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'GAMBLERS' THEN tcwlc.wCapitalAmount ELSE 0 END),0) AS wGamblersCapital,
		0,
		0, 
		tpl.wYear + tpl.wMonth AS wYearMonth
	FROM @tmpPeriodList tpl
	LEFT JOIN #tmpCustWinLossSammary tcwls ON tcwls.wYear = tpl.wYear AND tcwls.wMonth = tpl.wMonth
	--LEFT JOIN #tmpCustWinLossCapital tcwlc ON tpl.wYear = tcwlc.wYear AND tpl.wMonth = tcwlc.wMonth
	GROUP BY tcwls.wAgentCodeIn, tpl.wYear, tpl.wMonth
	ORDER BY tpl.wYear DESC, tpl.wMonth DESC 

	UPDATE tr SET
		tr.wAgentCapital = (SELECT ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'AGENT' THEN tcwlc.wCapitalAmount ELSE 0 END),0) FROM #tmpCustWinLossCapital tcwlc WHERE tr.wYearMonth = tcwlc.wYear + tcwlc.wMonth), 
		tr.wGamblersCapital = (SELECT ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'GAMBLERS' THEN tcwlc.wCapitalAmount ELSE 0 END),0) FROM #tmpCustWinLossCapital tcwlc WHERE tr.wYearMonth = tcwlc.wYear + tcwlc.wMonth)
	FROM #tmpRtn tr

	SELECT wAgentCodeIn,wAgentCount,wGamblersCount,wAgentCapital,wGamblersCapital,wYearMonth 
	FROM #tmpRtn
	ORDER BY wYearMonth DESC 

	IF OBJECT_ID('tempdb..#tmpCustWinLossResult') IS NOT NULL
	DROP TABLE #tmpCustWinLossResult

	IF OBJECT_ID('tempdb..#tmpCustWinLossSammary') IS NOT NULL
	DROP TABLE #tmpCustWinLossSammary

	IF OBJECT_ID('tempdb..#tmpCustWinLossCapital') IS NOT NULL
	DROP TABLE #tmpCustWinLossCapital

	--IF OBJECT_ID('tempdb..@tmpPeriodList') IS NOT NULL
	--DROP TABLE @tmpPeriodList

	IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
	DROP TABLE #tmpRollTran

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#tmpRtn') IS NOT NULL
	DROP TABLE #tmpRtn



END
GO
