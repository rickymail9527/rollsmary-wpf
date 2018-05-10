
CREATE PROCEDURE [CRMspq].[GetAgentRollingFlow]
(
	@pAgentCodeIn varchar(14),
	@pEndMonth varchar(2) = '',
	@pEndYear varchar(4),
	@pNumOfMonth int = 6
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wRollingHKD numeric(22,4),
		wYear varchar(4),
		wMonth varchar(2),
		wYearMonth varchar(10)
	)
	SELECT * FROM @sRtn sr RETURN
	*/

	CREATE TABLE #tmpPeriodList(
		wYear varchar(4),
		wMonth varchar(2)
	)

	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)

	Insert into #sTmpLevelList
	Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	From dbo.fnGetLevelListWithFilter(null, @pEndYear + @pEndMonth, 'N', 'N','',@pAgentCodeIn,'0','Y')
	WHERE
		wLvlAgentCodeIn = @pAgentCodeIn
		--((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
		--(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))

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

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH etcRollTran as (
		SELECT ert.wAgentCodeIn, SUM(ert.wRolling) AS wRolling, ert.wCurrCode, msp.wYear, msp.wMonth
		FROM #tmpPeriodList tpl
		INNER JOIN dbo.mSettlePeriod msp ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		LEFT JOIN eRollTran ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		--FROM dbo.eRollTran ert
		--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		--INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
		WHERE --ert.wAgentCodeIn = @pAgentCodeIn
		     (/*@pAgentCodeIn = '' or */ert.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
		GROUP BY ert.wAgentCodeIn, ert.wCurrCode, msp.wYear, msp.wMonth
	)
	SELECT ISNULL(SUM(wRolling * scr.wFxRate),0)/10000 AS wRollingHKD, tpl.wYear, tpl.wMonth, tpl.wMonth + '/' + tpl.wYear AS wYearMonth
	FROM #tmpPeriodList tpl
	LEFT JOIN etcRollTran ert ON tpl.wYear = ert.wYear AND tpl.wMonth = ert.wMonth
	LEFT JOIN #sCurrRate scr ON ert.wCurrCode = scr.wCurrCode
	WHERE --ert.wAgentCodeIn = @pAgentCodeIn
		     (/*@pAgentCodeIn = '' or */ert.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) OR ert.wAgentCodeIn IS NULL)
	GROUP BY tpl.wYear,tpl.wMonth
	ORDER BY tpl.wYear, tpl.wMonth

	IF OBJECT_ID('tempdb..#tmpPeriodList') IS NOT NULL
	DROP TABLE #tmpPeriodList

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	DROP TABLE #sTmpLevelList

END