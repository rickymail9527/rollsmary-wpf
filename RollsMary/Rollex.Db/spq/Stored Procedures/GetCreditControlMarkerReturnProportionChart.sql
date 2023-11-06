
CREATE PROCEDURE [spq].[GetCreditControlMarkerReturnProportionChart]
(
	/*
		exec spq.GetCreditControlMarkerReturnProportionChart '1000010180','201410',''
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pYearMth			VARCHAR(6),
	@pType				VARCHAR(3)
	
)
AS
BEGIN
	SET NOCOUNT ON	

	/*
    DECLARE @sRtnLst TABLE
    (
		wExpireCount		INT,
		wNonExpireCount		INT
        
	);
	SELECT * FROM @sRtnLst
	*/
	 CREATE TABLE #sRtnLst 
    (
		wExpireCount		INT DEFAULT 0,
		wNonExpireCount		INT DEFAULT 0,
        
	);
	
	
	IF @pType = 'IOU' OR @pType = 'All' BEGIN
		INSERT INTO #sRtnLst
		SELECT 
			
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 1  ELSE 0 END) AS wExpireCount,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  1 END) AS wNonExpireCount
		FROM 
			dbo.eIOUTran iou (NOLOCK)
		
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM dbo.eIOUTran (NOLOCK) WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType = 'C' 
		AND msp.wYear  + wMonth= @pYearMth
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	
	END 
	IF @pType != 'IOU'  BEGIN
	INSERT INTO #sRtnLst
	SELECT  
				SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 1  ELSE 0 END) AS wExpireCount,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  1 END) AS wNonExpireCount
		FROM 
			dbo.eSpecialIOUTran iou (NOLOCK)
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM dbo.eSpecialIOUTran (NOLOCK) WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType = 'C'
		AND wTranType NOT IN ('CWR','TSR')
		AND msp.wYear  + wMonth= @pYearMth
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	
END 

IF (SELECT COUNT(*) FROM #sRtnLst  ) > 0 BEGIN
	SELECT 
		SUM(wExpireCount) AS wExpireCount,
		SUM(wNonExpireCount) AS wNonExpireCount
	FROM #sRtnLst 
END

ELSE BEGIN
	SELECT 
		0 AS wExpireCount,
		0 AS wNonExpireCount
END 	

	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END