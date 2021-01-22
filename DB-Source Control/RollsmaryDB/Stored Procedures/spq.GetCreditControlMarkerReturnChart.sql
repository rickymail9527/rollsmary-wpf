SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlMarkerReturnChart]
(
	/*
		exec spq.GetCreditControlMarkerReturnChart '1000010180','2014','All'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pYear				VARCHAR(4),
	@pType				VARCHAR(3)
	
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, '0101'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime =CONCAT(@pYear, '0101');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;
	/*
    DECLARE @sRtnLst TABLE
    (
		wYearMth					VARCHAR(6),
		wPenalty					NUMERIC (18,4) DEFAULT 0,
    	wOutStanding				NUMERIC (18,4) DEFAULT 0,
		wExpireOutStanding			NUMERIC (18,4) DEFAULT 0,
		wNonExpireOutStanding		NUMERIC (18,4) DEFAULT 0
        
	);
	SELECT * FROM @sRtnLst
	*/
	 CREATE TABLE #sRtnLst 
    (
		wYearMth					VARCHAR(6),
    	wOutStanding				NUMERIC (18,4) DEFAULT 0,
		wPenalty					NUMERIC (18,4) DEFAULT 0,
		wExpireOutStanding			NUMERIC (18,4) DEFAULT 0,
		wNonExpireOutStanding		NUMERIC (18,4) DEFAULT 0,
        
	);
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
	
	IF @pType = 'IOU' OR @pType = 'All' BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wRateType, wFxRate, wPenaltyRtnAmount, wCreditDay, wCheckOutDateTime, wCurDateTime,
		  wCurrCode, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid 
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAmount, wRateType, wFxRate, wPenaltyRtnAmount, wCreditDay, wCheckOutDateTime, wCurDateTime,
		  wCurrCode, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid  
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
		)
		INSERT INTO #sRtnLst
		SELECT 
			wYear + wMonth  AS wYearMth,
			SUM((wAmount + ISNULL(wPenaltyRtnAmount,0)) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wOutStanding,
			SUM(ISNULL(wPenaltyRtnAmount,0) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wPenalty,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN wAmount * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END  ELSE 0 END) AS wExpireOutStanding,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  wAmount * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END END) AS wNonExpireOutStanding
		FROM 
			cteAllIOUTran iou
		LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM cteAllIOUTran WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType IN ('C','T')
		AND msp.wYear = @pYear
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	GROUP BY wYear + wMonth

	END 
	IF @pType != ''  BEGIN
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmount, wRateType, wFxRate, wPenaltyRtnAmount, wCreditDay, wCheckOutDateTime, wCurDateTime,
		wSettleCurrCode, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmount, wRateType, wFxRate, wPenaltyRtnAmount, wCreditDay, wCheckOutDateTime, wCurDateTime,
		wSettleCurrCode, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid 
		FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT INTO #sRtnLst
	SELECT  
			wYear + wMonth AS wYearMth ,
			SUM((wAmount + ISNULL(wPenaltyRtnAmount,0)) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wOutStanding,
			SUM(ISNULL(wPenaltyRtnAmount,0) *  CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END) AS wPenalty,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN wAmount * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END  ELSE 0 END) AS wExpireOutStanding,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  wAmount *CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END END) AS wNonExpireOutStanding
		FROM 
			cteAllSpecialIOUTran iou (NOLOCK)
		LEFT JOIN #sCurrRate cr ON iou.wSettleCurrCode = cr.wCurrCode 
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM cteAllSpecialIOUTran WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType IN ('C','T')
		AND wTranType NOT IN ('CWR','TSR')
		AND msp.wYear = @pYear
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	GROUP BY wYear + wMonth
END 
	
	SELECT 
		wYearMth, 
		SUM(wPenalty) AS wPenalty,
		SUM(wOutStanding) AS wOutStanding,
		SUM(wExpireOutStanding) AS wExpireOutStanding,
		SUM(wNonExpireOutStanding) AS wNonExpireOutStanding
	FROM #sRtnLst 
	GROUP BY wYearMth

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END








GO
