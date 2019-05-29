/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetCreditControlMarkerSummary]
(
	/*		
		版面: 信貸監控v2, 信貸監控v3 Popup

		exec spq.GetCreditControlMarkerSummary '1000010180'

	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10)
	
)
AS
BEGIN
	SET NOCOUNT ON	

	/*
    DECLARE @sRtnLst TABLE
    (
		wAgentCodeIn				VARCHAR(14),
    	wDate						DATE,
        wCurrCode					VARCHAR(3),
		wAmount						NUMERIC (18,4) DEFAULT 0,
		wAmountHKD					NUMERIC (18,4) DEFAULT 0,
		wOverDueAmountHKD			NUMERIC (18,4) DEFAULT 0,
		wPenalty					NUMERIC (18,4) DEFAULT 0,
		wPenaltyHKD					NUMERIC (18,4) DEFAULT 0,
		wPaidAmt					NUMERIC (18,4) DEFAULT 0
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	
	SELECT 
		wCurr AS wCurrCode, 
		wToCurr AS wToCurrCode, 
		wFxRate, 'D' AS wRateType 
	INTO #sCurrRate 
	FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH cteIOUDueDateList AS (
		SELECT 
			DISTINCT
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, iou.wCurDateTime) AS wDueDate
		FROM 
			dbo.eIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='O'
			AND iou.wAgentCodeIn = @pAgentCodeIn
	)
	,cteSpecialIOUDueDateList AS (
		SELECT 
			DISTINCT
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) AS wDueDate
		FROM 
			dbo.eSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='O'
			AND iou.wAgentCodeIn = @pAgentCodeIn
	)
    ,cteIOU AS (
		SELECT 
			wDate,
			iou.wCurrCode,
			SUM(wAmount) AS wAmount,
			SUM(wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			dbo.eIOUTran iou
		INNER JOIN cteIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.wCurrCode
		WHERE 
			RIGHT(wTranType,1)='R' AND wReturnType = @pReturnType
			AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY 
			wDate,iou.wCurrCode
		UNION ALL
		SELECT  
			wDate,
			iou.wSettleCurrCode AS wCurrCode,
			SUM(wAmount) AS wAmount,
			SUM(wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			dbo.eSpecialIOUTran iou
		INNER JOIN cteSpecialIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wSettleCurrCode = cr.wCurrCode
		WHERE 
				RIGHT(wTranType,1)='R' 
			AND wReturnType = @pReturnType
			AND wTranType NOT IN ('CWR','TSR')
			AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY 
			wDate,iou.wSettleCurrCode
 )


	 SELECT 
		wDate,
		wCurrCode,
		SUM(wAmount) AS wAmount,
		SUM(wAmountHKD) AS wAmountHKD,
		SUM(wOverDueAmountHKD) AS wOverDueAmountHKD,
		SUM(wPenalty) AS wPenalty,
		SUM(wPenaltyHKD) AS wPenaltyHKD,
		SUM(wAmount) +SUM(wPenalty) AS wPaidAmt
		--CAST(@sTtlOutStanding AS NUMERIC(18,4)) AS wTtlOutStanding 
	FROM cteIOU 
	GROUP BY wDate,wCurrCode
	ORDER BY wDate DESC

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END