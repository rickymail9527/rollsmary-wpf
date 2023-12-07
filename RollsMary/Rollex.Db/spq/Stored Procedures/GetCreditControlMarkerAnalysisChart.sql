
CREATE PROCEDURE [spq].[GetCreditControlMarkerAnalysisChart]
(
	/*
		exec spq.GetCreditControlMarkerAnalysisChart '1000010180','2014'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pYear				VARCHAR(4)
	
)
AS
BEGIN
	SET NOCOUNT ON	

	/*
    DECLARE @sRtnLst TABLE
    (
		wYearMth					VARCHAR(6),
    	wAmount						NUMERIC (18,4) DEFAULT 0
        
	);
	SELECT * FROM @sRtnLst
	*/
	 CREATE TABLE #sRtnLst 
    (
		wYearMth					VARCHAR(6),
    	wAmount						NUMERIC (18,4) DEFAULT 0,
        
	);
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
	
	INSERT INTO #sRtnLst
	SELECT  
			wYear + wMonth AS wYearMth ,
			SUM(wAmount  * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wAmount
			
		FROM 
			dbo.eIOUTran iou (NOLOCK)
		LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		
	WHERE 
		RIGHT(wTranType,1)='O' 
		AND wTranType NOT IN ('CWO','TSO')
		AND msp.wYear = @pYear
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	GROUP BY wYear + wMonth
	INSERT INTO #sRtnLst
	SELECT  
			wYear + wMonth AS wYearMth ,
			SUM(wAmount  * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wAmount
			
		FROM 
			dbo.eSpecialIOUTran iou (NOLOCK)
		LEFT JOIN #sCurrRate cr ON iou.wSettleCurrCode = cr.wCurrCode 
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
	WHERE 
		RIGHT(wTranType,1)='O' 
		AND wTranType NOT IN ('CWO','TSO')
		AND msp.wYear = @pYear
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	GROUP BY wYear + wMonth

	SELECT 
		wYearMth, 
		CAST(SUM(wAmount) / 10000 AS NUMERIC(18,4)) AS wAmount
	FROM #sRtnLst 
	GROUP BY wYearMth

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END