SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanMarkerSummary_ByRefNo]
(
	/*		
		現金借貸 -> 還款記錄

		exec spq.GetCashLoanMarkerSummary_ByRefNo 'H138373', 1 , 10

	*/
	
	@pRefNo	    VARCHAR(15),
	@pPageNum	INT,
	@pPageSize	INT

)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE 	
	@sRefNo	    varchar(15) = @pRefNo,
	@sPageSize	INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum	INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
		
	/*
    DECLARE @sRtnLst TABLE
    (
    	IOUDate						DATE,
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4) DEFAULT 0,
		AmountHKD					NUMERIC (18,4) DEFAULT 0,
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
	INSERT INTO #sCurrRate ( 
	CurrCode ,
	CName ,
	EName ,
	FxRate ,
	FxRateDivide ,
	ToCurr )
	EXEC spq.GetCurrListByDate @pCurrCode = '' ,     -- varchar(3)
	                           @pToCurrCode = 'HKD' ,   -- varchar(3)
	                           @pDate = @sNow -- date


	;WITH tResult AS (
		SELECT 
			iou.wDate AS IOUDate,
			ISNULL(iou.wCurrCode, '') AS CurrCode,
			ISNULL(SUM(iou.wAmount), 0) AS Amount,
			ISNULL(SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END), 0) AS AmountHKD,
			ISNULL(SUM(iou.wPenaltyRtnAmount),0) AS Penalty,
			ISNULL(SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END), 0) AS PenaltyHKD,
			ISNULL(SUM(iou.wAmount),0) +ISNULL(SUM(iou.wPenaltyRtnAmount), 0) AS PaidAmt
		FROM 
			RollsMary.dbo.eIOUTran AS iou
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.CurrCode
		WHERE 
			RIGHT(iou.wTranType,1)='R' 
			AND 
			ISNULL(wIsVoid,'N')!= 'Y'
			AND
			iou.wIOUType = 'CH'
			AND 
			iou.wRefNo = @sRefNo
		GROUP BY 
			iou.wDate,iou.wCurrCode
	),tCount AS (
			SELECT COUNT(*) AS RecordCount FROM tResult
		)
		SELECT 
		tr.IOUDate,
        tr.CurrCode,
        tr.Amount,
        tr.AmountHKD,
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
