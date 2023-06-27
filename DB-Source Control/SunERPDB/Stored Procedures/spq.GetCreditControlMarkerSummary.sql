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
		版面: 借貸還款 - 現碼還M, 匯款還M,  WIN C 還M

		
		remarks:
		===============
		OP# 38417
		借貸還款中的還款總數使用HKD
		還款總數(HKD)=還本(HKD)+還息(HKD)

		exec spq.GetCreditControlMarkerSummary '1000010180', 'R'



	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10), --現碼還M (C)/匯款還M (T)/WIN C還M (W)
	@pPageNum INT,
	@pPageSize INT

)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE 	
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sReturnType		VARCHAR(10) = @pReturnType,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
		
	/*
    DECLARE @sRtnLst TABLE
    (
    	IOUDate						DATE,
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4) DEFAULT 0,
		AmountHKD					NUMERIC (18,4) DEFAULT 0,
		OverDueAmountHKD			NUMERIC (18,4) DEFAULT 0,
		Penalty						NUMERIC (18,4) DEFAULT 0,
		PenaltyHKD					NUMERIC (18,4) DEFAULT 0,
		PaidAmt						NUMERIC (18,4) DEFAULT 0,
		RecordCount					INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	
	CREATE TABLE #sCurrRate (
	CurrCode VARCHAR(3),
	CName nvarchar(20),
	EName  nvarchar(20),
	FxRate numeric(12, 6),
	FxRateDivide numeric(12, 6),
	ToCurr VARCHAR(3)
	)

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	INSERT INTO #sCurrRate ( CurrCode ,
	                         CName ,
	                         EName ,
	                         FxRate ,
	                         FxRateDivide ,
	                         ToCurr )
	EXEC spq.GetCurrListByDate @pCurrCode = '' ,     -- varchar(3)
	                           @pToCurrCode = 'HKD' ,   -- varchar(3)
	                           @pDate = @sNow -- date
	


	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wCurrCode, wAmount,
		  wRateType, wFxRate, wPenaltyRtnAmount, wReturnType , wIsVoid
		  FROM RollsMary.dbo.eIOUTran AS eit
	)
	,
	cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wSettleCurrCode, wAmount,
		wRateType, wFxRate, wPenaltyRtnAmount, wReturnType , wIsVoid
		FROM RollsMary.dbo.eSpecialIOUTran AS esit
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
			AND iou.wAgentCodeIn = @sAgentCodeIn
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
			AND iou.wAgentCodeIn = @sAgentCodeIn
	)
    ,cteIOU AS (
		SELECT 
			iou.wDate,
			ISNULL(iou.wCurrCode, '') AS wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			cteAllIOUTran iou
		INNER JOIN cteIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.CurrCode
		WHERE 
			RIGHT(iou.wTranType,1)='R' AND iou.wReturnType = @sReturnType
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND iou.wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			iou.wDate,iou.wCurrCode
		UNION ALL
		SELECT  
			iou.wDate,
			iou.wSettleCurrCode AS wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			cteAllSpecialIOUTran iou
		INNER JOIN cteSpecialIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo
		LEFT JOIN #sCurrRate cr 
			ON iou.wSettleCurrCode = cr.CurrCode
		WHERE 
				RIGHT(iou.wTranType,1)='R' 
			AND iou.wReturnType = @sReturnType
			AND iou.wTranType NOT IN ('CWR','TSR')
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND iou.wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			iou.wDate,iou.wSettleCurrCode
 )
	, tResult AS (

	 SELECT 
		cteIOU.wDate AS IOUDate,
		cteIOU.wCurrCode AS CurrCode,
		ISNULL(SUM(cteIOU.wAmount), 0) AS Amount,
		ISNULL(SUM(cteIOU.wAmountHKD), 0) AS AmountHKD,
		ISNULL(SUM(cteIOU.wOverDueAmountHKD), 0) AS OverDueAmountHKD,
		ISNULL(SUM(cteIOU.wPenalty), 0) AS Penalty,
		ISNULL(SUM(cteIOU.wPenaltyHKD), 0) AS PenaltyHKD,
		SUM(ISNULL(cteIOU.wAmountHKD,0)) + SUM(ISNULL(cteIOU.wPenaltyHKD, 0) ) AS PaidAmt -- updated on 24/11/2020
		--CAST(@sTtlOutStanding AS NUMERIC(18,4)) AS wTtlOutStanding 
	FROM cteIOU 
	GROUP BY cteIOU.wDate,cteIOU.wCurrCode
	),tCount AS (
			SELECT COUNT(*) AS RecordCount FROM tResult
		)
		SELECT 
		tr.IOUDate,
        tr.CurrCode,
        tr.Amount,
        tr.AmountHKD,
        tr.OverDueAmountHKD,
        tr.Penalty,
        tr.PenaltyHKD,
        tr.PaidAmt,
        tcnt.RecordCount 
		FROM tResult tr, tCount tcnt
		ORDER BY IOUDate DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END












GO
