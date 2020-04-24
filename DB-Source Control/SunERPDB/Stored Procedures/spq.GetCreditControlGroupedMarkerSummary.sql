SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlGroupedMarkerSummary]
(
	/*		
		版面: CreditControl V4 還款紀錄 - 現碼還M, 匯款還M,  WIN C 還M combined

		-- 還款記錄 可睇(還本/還息)(一個月,三個月,半年 SUM數)

		exec spq.GetCreditControlGroupedMarkerSummary '1000010180' 

	*/
	
	@pAgentCodeIn	    varchar(14) = NULL
	-- ,
	-- @pReturnType		VARCHAR(10), --現碼還M (C)/匯款還M (T)/WIN C還M (W)
	--@pPageNum INT,
	--@pPageSize INT

)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE 	
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sNow DATETIME2(7) = dbo.fnUTC8Now();
	--@sNow DATETIME2(7) = '2015-10-29 00:00:00.0000000';
		
	/*
    DECLARE @sRtnLst TABLE
    (
    	RecType						NVARCHAR(20), -- 本月, 三個月, 六個月, 普通
		IOUDate						DATE,
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4) DEFAULT 0,
		AmountHKD					NUMERIC (18,4) DEFAULT 0,
		OverDueAmountHKD			NUMERIC (18,4) DEFAULT 0,
		Penalty						NUMERIC (18,4) DEFAULT 0,
		PenaltyHKD					NUMERIC (18,4) DEFAULT 0,
		PaidAmt						NUMERIC (18,4) DEFAULT 0
        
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

	CREATE TABLE #sGroupedMarkerSummary (
		GroupSeqNo					INT,
		RecType						NVARCHAR(20), -- 本月, 三個月, 六個月, 普通
		IOUDate						DATE,
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4) DEFAULT 0,
		AmountHKD					NUMERIC (18,4) DEFAULT 0,
		OverDueAmountHKD			NUMERIC (18,4) DEFAULT 0,
		Penalty						NUMERIC (18,4) DEFAULT 0,
		PenaltyHKD					NUMERIC (18,4) DEFAULT 0,
		PaidAmt						NUMERIC (18,4) DEFAULT 0
	)


	CREATE TABLE #sIOU(
		RowID				BIGINT,
		TableName			VARCHAR(30), -- eIOUTran, eSpecialIOUTran
		wRefNo				VARCHAR(15),
		wCreditDay			INT,
		wCheckOutDateTime	DATETIME2(7),
		wCurDateTime		DATETIME2(7),
		wTranType			VARCHAR(5),
		wAgentCodeIn		VARCHAR(14),
		wDate				DATE,
		wCurrCode			VARCHAR(3),
		wAmount				NUMERIC(18,4),
		wRateType			CHAR(1),
		wFxRate				NUMERIC(12,6),
		wPenaltyRtnAmount	NUMERIC(18,4),
		wReturnType			VARCHAR(10),
		wIsVoid				CHAR(1)
	)
	
	INSERT INTO #sCurrRate ( CurrCode ,
	                         CName ,
	                         EName ,
	                         FxRate ,
	                         FxRateDivide ,
	                         ToCurr )
	EXEC spq.GetCurrListByDate @pCurrCode = '' ,     -- varchar(3)
	                           @pToCurrCode = 'HKD' ,   -- varchar(3)
	                           @pDate = @sNow -- date
	


	INSERT INTO #sIOU
	(
	    RowID,
	    TableName,
	    wRefNo,
	    wCreditDay,
	    wCheckOutDateTime,
	    wCurDateTime,
	    wTranType,
	    wAgentCodeIn,
	    wDate,
	    wCurrCode,
	    wAmount,
	    wRateType,
	    wFxRate,
	    wPenaltyRtnAmount,
	    wReturnType,
	    wIsVoid
	)
	SELECT 
	RowID, 'eIOUTran', wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wCurrCode, wAmount,
	wRateType, wFxRate, wPenaltyRtnAmount, wReturnType , wIsVoid
	FROM RollsMary.dbo.eIOUTran iou
	WHERE iou.wAgentCodeIn = @sAgentCodeIn
	UNION ALL
	SELECT 
	RowID, 'eSpecialIOUTran', wRefNo, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wAgentCodeIn, wDate, wSettleCurrCode, wAmount,
	wRateType, wFxRate, wPenaltyRtnAmount, wReturnType , wIsVoid
	FROM RollsMary.dbo.eSpecialIOUTran siou
	WHERE siou.wAgentCodeIn = @sAgentCodeIn



	;WITH 
	cteIOUDueDateList AS (
		SELECT 
			DISTINCT
			iou.TableName,
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, iou.wCurDateTime) AS wDueDate
		FROM 
			#sIOU iou
		WHERE 
			RIGHT(iou.wTranType,1)='O'
			AND iou.wAgentCodeIn = @sAgentCodeIn
			AND iou.TableName = 'eIOUTran'
		UNION ALL 
		SELECT 
			DISTINCT
			iou.TableName,
			iou.wRefNo,
			DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) AS wDueDate
		FROM 
			#sIOU iou
		WHERE 
			RIGHT(iou.wTranType,1)='O'
			AND iou.wAgentCodeIn = @sAgentCodeIn
			AND iou.TableName = 'eSpecialIOUTran'

	),
	cteIOU AS (
		SELECT 
			iou.wDate,
			ISNULL(iou.wCurrCode, '') AS wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			#sIOU iou
		INNER JOIN cteIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo AND cid.TableName = iou.TableName
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.CurrCode
		WHERE 
			RIGHT(iou.wTranType,1)='R' AND iou.wReturnType IN ('C','T','W')
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND iou.wAgentCodeIn = @sAgentCodeIn
			AND iou.TableName = 'eIOUTran'
		GROUP BY 
			iou.wDate,iou.wCurrCode
		UNION ALL
		SELECT  
			iou.wDate,
			iou.wCurrCode AS wCurrCode,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wAmountHKD,
			SUM(CASE WHEN iou.wCheckOutDateTime > cid.wDueDate THEN iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END ELSE 0 END) AS wOverDueAmountHKD,
			SUM(iou.wPenaltyRtnAmount) AS wPenalty,
			SUM(ISNULL(iou.wPenaltyRtnAmount, 0) * CASE WHEN iou.wRateType = 'D' THEN  ISNULL(cr.FxRate, 1) ELSE iou.wFxRate END) AS wPenaltyHKD
		FROM 
			#sIOU iou
		INNER JOIN cteIOUDueDateList cid
			ON cid.wRefNo = iou.wRefNo AND cid.TableName = iou.TableName
		LEFT JOIN #sCurrRate cr 
			ON iou.wCurrCode = cr.CurrCode
		WHERE 
				RIGHT(iou.wTranType,1)='R' 
			AND iou.wReturnType IN ('C','T','W')
			AND iou.wTranType NOT IN ('CWR','TSR')
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND iou.wAgentCodeIn = @sAgentCodeIn
			AND iou.TableName = 'eSpecialIOUTran'
		GROUP BY 
			iou.wDate,iou.wCurrCode
 )
	, tResult AS (

	 SELECT 
		4 AS GroupSeqNo,
		N'普通' AS RecType,
		cteIOU.wDate AS IOUDate,
		cteIOU.wCurrCode AS CurrCode,
		ISNULL(SUM(cteIOU.wAmount), 0) AS Amount,
		ISNULL(SUM(cteIOU.wAmountHKD), 0) AS AmountHKD,
		ISNULL(SUM(cteIOU.wOverDueAmountHKD), 0) AS OverDueAmountHKD,
		ISNULL(SUM(cteIOU.wPenalty), 0) AS Penalty,
		ISNULL(SUM(cteIOU.wPenaltyHKD), 0) AS PenaltyHKD,
		ISNULL(SUM(cteIOU.wAmount),0) +ISNULL(SUM(cteIOU.wPenalty), 0) AS PaidAmt
	FROM cteIOU 
	GROUP BY cteIOU.wDate,cteIOU.wCurrCode
	),
	cteMonthIOU AS (
		SELECT
		1 AS GroupSeqNo,
        N'本月' AS RecType,
		ISNULL(SUM(cteIOU.wAmountHKD), 0) AS AmountHKD,
		ISNULL(SUM(cteIOU.wOverDueAmountHKD), 0) AS OverDueAmountHKD,
		ISNULL(SUM(cteIOU.wPenaltyHKD), 0) AS PenaltyHKD,
		ISNULL(SUM(cteIOU.wAmount),0) +ISNULL(SUM(cteIOU.wPenalty), 0) AS PaidAmt
		FROM cteIOU 
		WHERE cteIOU.wDate 
		BETWEEN  CAST(DATEADD(MONTH, -1, CAST(@sNow AS DATE)) AS DATE) AND CAST(@sNow AS DATE) 
	),
	cteThreeMonthIOU AS (
		SELECT
		2 AS GroupSeqNo,
        N'三個月' AS RecType,
		ISNULL(SUM(cteIOU.wAmountHKD), 0) AS AmountHKD,
		ISNULL(SUM(cteIOU.wOverDueAmountHKD), 0) AS OverDueAmountHKD,
		ISNULL(SUM(cteIOU.wPenaltyHKD), 0) AS PenaltyHKD,
		ISNULL(SUM(cteIOU.wAmount),0) +ISNULL(SUM(cteIOU.wPenalty), 0) AS PaidAmt
		FROM cteIOU 
		WHERE cteIOU.wDate 
		BETWEEN  CAST(DATEADD(MONTH, -3, CAST(@sNow AS DATE)) AS DATE) AND CAST(@sNow AS DATE) 
	),
	cteSixMonthIOU AS (
		SELECT
		2 AS GroupSeqNo,
        N'六個月' AS RecType,
		ISNULL(SUM(cteIOU.wAmountHKD), 0) AS AmountHKD,
		ISNULL(SUM(cteIOU.wOverDueAmountHKD), 0) AS OverDueAmountHKD,
		ISNULL(SUM(cteIOU.wPenaltyHKD), 0) AS PenaltyHKD,
		ISNULL(SUM(cteIOU.wAmount),0) +ISNULL(SUM(cteIOU.wPenalty), 0) AS PaidAmt
		FROM cteIOU 
		WHERE cteIOU.wDate 
		BETWEEN  CAST(DATEADD(MONTH, -6, CAST(@sNow AS DATE)) AS DATE) AND CAST(@sNow AS DATE) 
	)
	INSERT INTO #sGroupedMarkerSummary
	(
	    GroupSeqNo,
		RecType,
	    IOUDate,
	    CurrCode,
	    Amount,
	    AmountHKD,
	    OverDueAmountHKD,
	    Penalty,
	    PenaltyHKD,
	    PaidAmt
	)
	SELECT 
		cmiou.GroupSeqNo,
		cmiou.RecType,
		NULL,
		'',
		0,
		cmiou.AmountHKD,
		cmiou.OverDueAmountHKD,
		0,
		cmiou.PenaltyHKD,
		cmiou.PaidAmt
	FROM cteMonthIOU cmiou
	UNION ALL
	SELECT 
		ctmiou.GroupSeqNo,
		ctmiou.RecType,
		NULL,
		'',
		0,
		ctmiou.AmountHKD,
		ctmiou.OverDueAmountHKD,
		0,
		ctmiou.PenaltyHKD,
		ctmiou.PaidAmt
	FROM cteThreeMonthIOU ctmiou
	UNION ALL
	SELECT 
		csmiou.GroupSeqNo,
		csmiou.RecType,
		NULL,
		'',
		0,
		csmiou.AmountHKD,
		csmiou.OverDueAmountHKD,
		0,
		csmiou.PenaltyHKD,
		csmiou.PaidAmt
	FROM cteSixMonthIOU csmiou
	UNION ALL
	SELECT
		tr.GroupSeqNo,
		tr.RecType,
		tr.IOUDate,
		tr.CurrCode,
		tr.Amount,
		tr.AmountHKD,
		tr.OverDueAmountHKD,
		tr.Penalty,
		tr.PenaltyHKD,
		tr.PaidAmt 
	FROM tResult tr
	
	


	SELECT 
	sgms.RecType,
    sgms.IOUDate,
    sgms.CurrCode,
    sgms.Amount,
    sgms.AmountHKD,
    sgms.OverDueAmountHKD,
    sgms.Penalty,
    sgms.PenaltyHKD,
    sgms.PaidAmt 
	FROM #sGroupedMarkerSummary sgms
	ORDER BY GroupSeqNo,IOUDate DESC


	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#sGroupedMarkerSummary') IS NOT NULL
		DROP TABLE #sGroupedMarkerSummary

	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU
		
	
END












GO
