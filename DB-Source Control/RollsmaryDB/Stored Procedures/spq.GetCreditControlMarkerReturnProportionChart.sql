SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
		WITH cteAllIOUTran AS (
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wRefNo, wPeriodCodeIn, wTranType, wAgentCodeIn, wReturnType,
		  wIsVoid  
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wRefNo, wPeriodCodeIn, wTranType, wAgentCodeIn, wReturnType,
		  wIsVoid  
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
		)
		INSERT INTO #sRtnLst
		SELECT 
			
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 1  ELSE 0 END) AS wExpireCount,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  1 END) AS wNonExpireCount
		FROM 
			cteAllIOUTran iou (NOLOCK)
		
		INNER JOIN mSettlePeriod msp ON iou.wPeriodCodeIn = msp.wPeriodCodeIn
		INNER JOIN (SELECT wCheckOutDateTime,wCreditDay,wRefNo FROM cteAllIOUTran WHERE RIGHT(wTranType,1)='O' AND wAgentCodeIn = @pAgentCodeIn ) ious ON iou.wRefNo = ious.wRefNo
	WHERE 
		RIGHT(wTranType,1)='R' 
		AND wReturnType = 'C' 
		AND msp.wYear  + wMonth= @pYearMth
		AND ISNULL(wIsVoid,'N')!= 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
	
	END 
	IF @pType != 'IOU'  BEGIN
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wRefNo, wPeriodCodeIn, wTranType, wAgentCodeIn, wReturnType,
		wIsVoid
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wRefNo, wPeriodCodeIn, wTranType, wAgentCodeIn, wReturnType,
		wIsVoid 
		FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT INTO #sRtnLst
	SELECT  
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 1  ELSE 0 END) AS wExpireCount,
			SUM(CASE WHEN DATEADD(DAY, ious.wCreditDay, CAST(ious.wCheckOutDateTime AS DATE)) < iou.wCurDateTime THEN 0  ELSE  1 END) AS wNonExpireCount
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








GO
