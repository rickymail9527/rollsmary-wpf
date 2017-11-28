
CREATE PROCEDURE [CRMspq].[GetAgentTypeCRMDash]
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
		wAgentType varchar(15),
		wCount int,
		wCapital numeric(22,4)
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
		wAgentType varchar(15)
	)

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	INSERT INTO #tmpRollTran
	(
	    wTranRowID,wTranNo, wAgentCodeIn, wCurrCode, wFxRate, wPeriodCodeIn
	)
	SELECT  ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCurrCode, ert.wFxRate, ert.wPeriodCodeIn
	FROM dbo.eRollTran ert
	INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	INNER JOIN #tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	--WHERE msp.wMonth = @pEndMonth AND msp.wYear = @pEndYear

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
	    wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate,wAgentType
	)
	SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate, ISNULL(ecwlt.wAgentType,'AGENT')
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

	SELECT tcwls.wAgentCodeIn, tcwls.wAgentType,  ISNULL(COUNT(1),0) AS wCount, ISNULL(SUM(tcwls.wCapitalAmount),0) AS wCapital
	FROM #tmpCustWinLossSammary tcwls
	GROUP BY wAgentCodeIn,wAgentType

	IF OBJECT_ID('tempdb..#tmpCustWinLossResult') IS NOT NULL
	DROP TABLE #tmpCustWinLossResult

	IF OBJECT_ID('tempdb..#tmpCustWinLossSammary') IS NOT NULL
	DROP TABLE #tmpCustWinLossSammary

	IF OBJECT_ID('tempdb..#tmpPeriodList') IS NOT NULL
	DROP TABLE #tmpPeriodList

	IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
	DROP TABLE #tmpRollTran

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate


END