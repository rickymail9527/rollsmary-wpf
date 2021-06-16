
CREATE PROCEDURE [CRMspq].[GetAgentRollRank]
(
	@pAgentCodeIn varchar(14),
	@pEndMonth varchar(2) = '',
	@pEndYear varchar(4),
	@pNumOfMonth int = 1
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wRollRank int,
		wRollTotalCount int,
		wCustRank int,
		wCustTotalCount int,
		wTopCapitalAmt numeric(18,4),
		wAvgCapitalAmt numeric(18,4),
		wAvgStayTimeInt int,
		wAvgStayDateTime datetime,
		wRollingA numeric(22,4),
		wRollingB numeric(22,4),
		wRollingTelB numeric(22,4),
		wOperateRollingHKD numeric(22,4), 
		wOperateCount int, 
		wForeignRolling numeric(22,4), 
		wForeignCount int
	)
	SELECT * FROM @sRtn sr RETURN
	*/

	CREATE TABLE #tmpPeriodList(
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

		INSERT INTO #tmpPeriodList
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

	CREATE TABLE #tmpRollTran(
		wTranRowID bigint,
		wTranNo varchar(14),
		wAgentCodeIn varchar(14),
		wRolling numeric(22,4),
		wRollChipType char(1),
		wRollPlayType varchar(10),
		wTelbSessionID bigint,
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wPeriodCodeIn varchar(14)
	)
	
	CREATE TABLE #tmpRollResult(
		wRowID bigint,
		wAgentCodeIn varchar(14),
		wCount int,
		wRank int,
		wTotCount int
	)

	CREATE TABLE #tmpCustWinLossResult(
		wRowID bigint,
		wAgentCodeIn varchar(14),
		wCount int,
		wRank int,
		wTotCount int,
		wTopCapitalAmt numeric(18,4),
		wAvgCapitalAmt numeric(18,4),
		wAvgStayTimeInt int,
		wAvgStayDateTime datetime
	)

	CREATE TABLE #tmpCustWinLossSammary(
		wCustWLRowID bigint,
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCapitalAmount numeric(18,4),
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wRealStartTime datetime2(7),
		wRealEndTime datetime2(7),
		wTimeDiffInt int
	)

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	INSERT INTO #tmpRollTran
	(
	    wTranRowID, wTranNo, wAgentCodeIn, wRolling, wRollChipType, wRollPlayType, wTelbSessionID, wCurrCode, wFxRate, wPeriodCodeIn
	)
	SELECT  ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wRolling, CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN 'A' ELSE 'B' END , ert.wPlayType, ert.wTelbSessionID, ert.wCurrCode, ert.wFxRate, ert.wPeriodCodeIn
	FROM dbo.eRollTran ert
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	--WHERE msp.wMonth = @pEndMonth AND msp.wYear = @pEndYear
	
	--入場次數
	INSERT INTO #tmpRollResult
	(
	    wRowID, wAgentCodeIn, wCount, wRank
	)
	SELECT (row_number() OVER (ORDER BY COUNT(1) DESC)) AS wRowId, ert.wAgentCodeIn, COUNT(1), 0
	FROM #tmpRollTran ert
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	WHERE msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	GROUP BY ert.wAgentCodeIn

	DECLARE @sTotRollCount int
	SET @sTotRollCount = (SELECT count(1) FROM #tmpRollResult)

	UPDATE trr 
	SET wRank = (SELECT MIN(strr.wRowID) FROM #tmpRollResult strr WHERE strr.wCount = trr.wCount),
		trr.wTotCount = @sTotRollCount
	FROM #tmpRollResult trr

	--場面數
	;WITH cteCustWinLossTran AS (
		SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate
		FROM dbo.eCustWinLossTran ecwlt
		--WHERE wRollTranNo = @pRollTranNo
	)
	,tmpCustWinLossTran AS (
		SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID
		FROM cteCustWinLossTran cte
		GROUP BY cte.wRelateCustWLTranRID
	)

	INSERT INTO #tmpCustWinLossSammary
	(
	    wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate, wRealStartTime, wRealEndTime, wTimeDiffInt
	)
	SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate,
	ecwlt.wRealStartTime, ecwlt.wRealEndTime, DATEDIFF(mi, ecwlt.wRealStartTime, ISNULL(ecwlt.wRealEndTime,dbo.fnUTC8Now()))
	FROM #tmpRollTran ert
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	INNER JOIN dbo.eCustWinLossTran ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN tmpCustWinLossTran tcwlt ON ecwlt.wDate = tcwlt.wMaxDate AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
	WHERE msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear

	UPDATE tcwls SET 
		tcwls.wCapitalAmount = 
		(SELECT SUM(ecwlr.wAmt * stcwls.wFxRate) FROM #tmpCustWinLossSammary stcwls
		INNER JOIN dbo.eCustWinLossRemark ecwlr ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID
		WHERE ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
		AND stcwls.wCustWLRowID = tcwls.wCustWLRowID)
	FROM #tmpCustWinLossSammary tcwls 
	WHERE tcwls.wAgentCodeIn = @pAgentCodeIn

	INSERT INTO #tmpCustWinLossResult
	(
	    wRowID,wAgentCodeIn,wCount,wRank,wTotCount,wTopCapitalAmt,wAvgCapitalAmt,wAvgStayTimeInt,wAvgStayDateTime
	)
	SELECT (row_number() OVER (ORDER BY COUNT(1) DESC)) AS wRowId, tcwls.wAgentCodeIn, COUNT(1), 0, 0,
		MAX(tcwls.wCapitalAmount), SUM(tcwls.wCapitalAmount) / count(1), SUM(tcwls.wTimeDiffInt) / count(1),
		DATEADD(mi, (SUM(tcwls.wTimeDiffInt) / count(1)), '2000-01-01')
	FROM #tmpCustWinLossSammary tcwls 
	GROUP BY tcwls.wAgentCodeIn

	DECLARE @sTotCustWLCount int
	SET @sTotCustWLCount = (SELECT count(1)  FROM #tmpCustWinLossResult)

	UPDATE tcwlr 
	SET wRank = (SELECT MIN(stcwlr.wRowID) FROM #tmpCustWinLossResult stcwlr WHERE stcwlr.wCount = tcwlr.wCount),
		tcwlr.wTotCount = @sTotCustWLCount
	FROM #tmpCustWinLossResult tcwlr

	;WITH etcSumRollTran AS (
		SELECT trt.wAgentCodeIn, SUM(CASE WHEN trt.wRollChipType = 'A' AND ISNULL(trt.wTelbSessionID,'') = '' THEN trt.wRolling * scr.wFxRate ELSE 0 END) AS wRollingA,
		  SUM(CASE WHEN trt.wRollChipType = 'B' AND ISNULL(trt.wTelbSessionID,'') = '' THEN trt.wRolling * scr.wFxRate ELSE 0 END) AS wRollingB,
		  SUM(CASE WHEN ISNULL(trt.wTelbSessionID,'') <> '' THEN trt.wRolling * scr.wFxRate ELSE 0 END) AS wRollingTelB
		FROM #tmpRollTran trt
		LEFT JOIN #sCurrRate scr ON trt.wCurrCode = scr.wCurrCode
		WHERE trt.wAgentCodeIn = @pAgentCodeIn
		GROUP BY trt.wAgentCodeIn
	), etcOperateTran AS (
		SELECT eot.wAgentCodeIn, SUM(eot.wRollingHKD) AS wOperateRollingHKD, COUNT(1) AS wOperateCount 
		FROM dbo.eOperateTran eot  
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eot.wPeriodCodeIn
		INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		WHERE eot.wAgentCodeIn = @pAgentCodeIn AND msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		GROUP BY eot.wAgentCodeIn
	), etcForeignTran AS (
		SELECT eft.wAgentCodeIn, SUM(eft.wRolling) AS wForeignRolling, COUNT(1) AS wForeignCount 
		FROM dbo.eForeignTran eft 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eft.wPeriodCodeIn
		INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		WHERE eft.wAgentCodeIn = @pAgentCodeIn AND msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		GROUP BY eft.wAgentCodeIn
	)
	SELECT trr.wAgentCodeIn, trr.wRank AS wRollRank, trr.wTotCount AS wRollTotalCount, 
	tcwlr.wRank AS wCustRank, tcwlr.wTotCount AS wCustTotalCount, tcwlr.wTopCapitalAmt, tcwlr.wAvgCapitalAmt, tcwlr.wAvgStayTimeInt, tcwlr.wAvgStayDateTime,
	esrt.wRollingA, esrt.wRollingB, esrt.wRollingTelB, wOperateRollingHKD, wOperateCount, wForeignRolling, wForeignCount
	FROM #tmpRollResult trr
	LEFT JOIN #tmpCustWinLossResult tcwlr ON trr.wAgentCodeIn = tcwlr.wAgentCodeIn
	LEFT JOIN etcSumRollTran esrt ON esrt.wAgentCodeIn = trr.wAgentCodeIn
	LEFT JOIN etcOperateTran eot ON eot.wAgentCodeIn = trr.wAgentCodeIn
	LEFT JOIN etcForeignTran eft ON eft.wAgentCodeIn = trr.wAgentCodeIn 
	WHERE trr.wAgentCodeIn = @pAgentCodeIn

	IF OBJECT_ID('tempdb..#tmpCustWinLossResult') IS NOT NULL
	DROP TABLE #tmpCustWinLossResult

	IF OBJECT_ID('tempdb..#tmpRollResult') IS NOT NULL
	DROP TABLE #tmpRollResult

	IF OBJECT_ID('tempdb..#tmpCustWinLossSammary') IS NOT NULL
	DROP TABLE #tmpCustWinLossSammary

	IF OBJECT_ID('tempdb..#tmpPeriodList') IS NOT NULL
	DROP TABLE #tmpPeriodList

	IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
	DROP TABLE #tmpRollTran

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate


END