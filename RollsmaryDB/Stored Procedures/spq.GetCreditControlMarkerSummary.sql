SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wCurrCode, wAmount,
		  wRateType, wFxRate, wPenaltyRtnAmount, wReturnType  
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wCurrCode, wAmount,
		  wRateType, wFxRate, wPenaltyRtnAmount, wReturnType   
		  FROM arch.vwIOUTran AS vit
	)
	,
	cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wSettleCurrCode, wAmount,
		wRateType, wFxRate, wPenaltyRtnAmount, wReturnType 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wSettleCurrCode, wAmount,
		wRateType, wFxRate, wPenaltyRtnAmount, wReturnType  
		FROM arch.vwSpecialIOUTran AS vsit
	)
	,cteIOUDueDateList AS (
		SELECT 
			DISTINCT
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, iou.wCurDateTime) AS wDueDate
		FROM 
			cteAllIOUTran iou
		WHERE 
			RIGHT(iou.wTranType,1)='O'
			AND iou.wAgentCodeIn = @pAgentCodeIn
	)
	,cteSpecialIOUDueDateList AS (
		SELECT 
			DISTINCT
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) AS wDueDate
		FROM 
			cteAllSpecialIOUTran iou
		WHERE 
			RIGHT(iou.wTranType,1)='O'
			AND iou.wAgentCodeIn = @pAgentCodeIn
	)
    ,cteIOU AS (
		SELECT 
			iou.wDate,
			iou.wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			cteAllIOUTran iou
		INNER JOIN cteIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.wCurrCode
		WHERE 
			RIGHT(iou.wTranType,1)='R' AND iou.wReturnType = @pReturnType
			AND iou.wAgentCodeIn = @pAgentCodeIn
		GROUP BY 
			iou.wDate,iou.wCurrCode
		UNION ALL
		SELECT  
			iou.wDate,
			iou.wSettleCurrCode AS wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.wFxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			cteAllSpecialIOUTran iou
		INNER JOIN cteSpecialIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wSettleCurrCode = cr.wCurrCode
		WHERE 
				RIGHT(iou.wTranType,1)='R' 
			AND iou.wReturnType = @pReturnType
			AND iou.wTranType NOT IN ('CWR','TSR')
			AND iou.wAgentCodeIn = @pAgentCodeIn
		GROUP BY 
			iou.wDate,iou.wSettleCurrCode
 )


	 SELECT 
		cteIOU.wDate,
		cteIOU.wCurrCode,
		SUM(cteIOU.wAmount) AS wAmount,
		SUM(cteIOU.wAmountHKD) AS wAmountHKD,
		SUM(cteIOU.wOverDueAmountHKD) AS wOverDueAmountHKD,
		SUM(cteIOU.wPenalty) AS wPenalty,
		SUM(cteIOU.wPenaltyHKD) AS wPenaltyHKD,
		SUM(cteIOU.wAmount) +SUM(cteIOU.wPenalty) AS wPaidAmt
		--CAST(@sTtlOutStanding AS NUMERIC(18,4)) AS wTtlOutStanding 
	FROM cteIOU 
	GROUP BY cteIOU.wDate,cteIOU.wCurrCode
	ORDER BY cteIOU.wDate DESC

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END







GO
