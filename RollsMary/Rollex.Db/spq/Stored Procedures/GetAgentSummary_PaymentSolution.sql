
CREATE PROCEDURE [spq].[GetAgentSummary_PaymentSolution] (
	@pAgentCodeIn VARCHAR(14) 	
	)
	/*
	exec spq.GetAgentSummary_PaymentSolution '1000010180'
	*/
AS
BEGIN
	SET NOCOUNT ON;
	--DECLARE @RESULT TABLE(
	--	wAgentCodeIn varchar(14),
	--	wIOUNonOutstandingExpire NUMERIC(18, 4),
	--	wIOUOutstandingExpire NUMERIC(18, 4),
	--	wOperationNonOutstandingExpire NUMERIC(18, 4),
	--	wOperationOutstandingExpire NUMERIC(18, 4),
	--	wForeignNonOutstandingExpire NUMERIC(18, 4),
	--	wForeignOutstandingExpire NUMERIC(18, 4),
	--	wDayPassed INT,
	--	wRemark nvarchar(1000),
	--	wSolution nvarchar(1000),
	--	wDate DATE,
	--	wAgentCode_Display nvarchar(30),
	--	wAgentCName nvarchar(30)
	
	--)
	--select * from @RESULT
	 DECLARE 
    	@sNow		DATETIME2
    SET @sNow = dbo.fnUTC8Now();

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
	;WITH cteAgent AS (
		SELECT wAgentCodeIn FROM dbo.mAgentLevel WHERE wExpireYearMth ='' AND wLvlAgentCodeIn = @pAgentCodeIn
	),cteAgentIOU AS (
	SELECT 
		iou.wAgentCodeIn
		,SUM(CASE WHEN (wMType = 'IOU' OR wMType = 'CH') AND wOverdue = 'N' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wIOUNonOutstandingExpire
		,SUM(CASE WHEN (wMType = 'IOU' OR wMType = 'CH') AND wOverdue = 'Y' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wIOUOutstandingExpire
		,SUM(CASE WHEN wMType = 'Y' AND wOverdue = 'N' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wOperationNonOutstandingExpire
		,SUM(CASE WHEN wMType = 'Y' AND wOverdue = 'Y' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wOperationOutstandingExpire
		,SUM(CASE WHEN wMType = 'F' AND wOverdue = 'N' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wForeignNonOutstandingExpire
		,SUM(CASE WHEN wMType = 'F' AND wOverdue = 'Y' THEN wOutstanding *   scr.wFxRate ELSE 0 END) AS wForeignOutstandingExpire
		,wDayPassed = MAX(CASE WHEN iou.wCheckOutDateTime IS NOT NULL THEN 
								DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1
						  END)

	FROM dbo.mAgentIOU iou
	INNER JOIN cteAgent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN #sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
	GROUP BY iou.wAgentCodeIn),
	cteCreditControlSeq AS (
		SELECT cc.wAgentCodeIn,MAX(wSeq) AS wSeq 
		FROM dbo.eCreditControlContact cc
		INNER JOIN cteAgent ag  
		ON cc.wAgentCodeIn = ag.wAgentCodeIn
		GROUP BY cc.wAgentCodeIn
	),
	cteCreditControl AS (
		SELECT ccc.* FROM dbo.eCreditControlContact ccc INNER JOIN cteCreditControlSeq ccs
		ON ccc.wseq = ccs.wSeq AND ccc.wAgentCodeIn = ccs.wAgentCodeIn
	)

	SELECT iou.*
	,cc.wResponse AS wRemark
	,cc.wSolution
	,cc.wDate 
	,ag.wAgentCode_Display AS wAgentCode_Display
	,ag.wCName AS wAgentCName
	FROM cteAgentIOU iou 
	LEFT JOIN cteCreditControl cc 
	ON iou.wAgentCodeIn = cc.wAgentCodeIn
	INNER JOIN dbo.mAgent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn

END