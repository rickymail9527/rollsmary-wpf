SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlMarkerReturnExpireDtlProportionChart]
(
	/*
		exec spq.GetCreditControlMarkerReturnExpireDtlProportionChart '1000010180','201510','All'
		exec spq.GetCreditControlMarkerReturnProportionChart '1000010180','201512','All'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pYearMth			VARCHAR(6),
	@pType				VARCHAR(3)
	
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime =CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	/*
    DECLARE @sRtnLst TABLE
    (
		wOneToThirty		INT,
		wThirtyoneToSixty	INT,
		wSixtyoneToNinety	INT,
        wNinety				INT
        
	);
	SELECT * FROM @sRtnLst
	*/
	 CREATE TABLE #sRtnLst 
    (
		wOneToThirty		INT DEFAULT 0,
		wThirtyoneToSixty	INT DEFAULT 0,
		wSixtyoneToNinety	INT DEFAULT 0,
        wNinety				INT DEFAULT 0
	);
	
	
	IF @pType = 'IOU' OR @pType = 'All' BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid 
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid 
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
		)
		INSERT INTO #sRtnLst
		SELECT 
			
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) <= 30 THEN 1  ELSE 0 END) AS wOneToThirty,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) BETWEEN 31 AND 60 THEN 1 ELSE 0 END ) AS wThirtyoneToSixty,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) BETWEEN 61 AND 90 THEN 1 ELSE 0 END ) AS wSixtyoneToNinety,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) > 90 THEN 1  ELSE 0 END) AS wNinety
		FROM 
			cteAllIOUTran iou
		
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM cteAllIOUTran WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE
		RIGHT(wTranType,1)='R' 
		AND wReturnType = 'C' 
		AND msp.wYear  + wMonth= @pYearMth
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
		AND  DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime
	--GROUP BY wYear + wMonth
	


	END 
	IF @pType != 'IOU'  BEGIN
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wPeriodCodeIn, wRefNo, wTranType, wAgentCodeIn, wReturnType, wIsVoid 
		FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT INTO #sRtnLst
	SELECT  
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) <= 30 THEN 1  ELSE 0 END) AS wOneToThirty,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) BETWEEN 31 AND 60 THEN 1 ELSE 0 END ) AS wThirtyoneToSixty,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) BETWEEN 61 AND 90 THEN 1 ELSE 0 END ) AS wSixtyoneToNinety,
			SUM(CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ious.wCreditDay -1 , CAST(ious.wCheckOutDateTime AS DATE)) , CAST( iou.wCurDateTime AS DATE)) > 90 THEN 1  ELSE 0 END) AS wNinetyireCount
		FROM 
			cteAllSpecialIOUTran iou (NOLOCK)
		INNER JOIN mSettlePeriod msp (NOLOCK) ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM cteAllSpecialIOUTran WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType = 'C'
		AND wTranType NOT IN ('CWR','TSR')
		AND msp.wYear  + wMonth= @pYearMth
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
		AND  DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime
	--GROUP BY wYear + wMonth
END 
	
	IF (SELECT COUNT(*) FROM #sRtnLst  ) > 0 BEGIN

	SELECT 
		ISNULL(SUM(wOneToThirty),0)		AS wOneToThirty,
		ISNULL(SUM(wThirtyoneToSixty),0)	AS wThirtyoneToSixty,
		ISNULL(SUM(wSixtyoneToNinety),0)	AS wSixtyoneToNinety,
		ISNULL(SUM(wNinety),0)			AS wNinety
	FROM #sRtnLst 
	
	END 

	ELSE BEGIN

		SELECT 
		0		AS wOneToThirty,
		0	AS wThirtyoneToSixty,
		0	AS wSixtyoneToNinety,
		0			AS wNinety
	END 
	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END







GO
