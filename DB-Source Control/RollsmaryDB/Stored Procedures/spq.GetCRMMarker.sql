SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMMarker] 
(
	/*		
		exec spqGetCRMMarker '2100029757'
		exec [spq].[GetCRMMarker]  '1000010180'
		exec spqGetCRMMarker '1000010209'
		exec spqGetCRMMarker '1600010270'
		;
	*/
	@pAgentCodeIn AS NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sOutstanding AS NUMERIC(18, 4),
		@sExpireOutstanding AS NUMERIC(18, 4),
		@sExpireOutstanding30Day AS NUMERIC(18, 4), --目前過期超過30天金額 
		@sLstOverDueDay AS INT,
		@sLstOverDueDayAmt AS NUMERIC(18, 4),
		@sCHOutstanding AS NUMERIC(18, 4),
		@sExpireCHOutstanding AS NUMERIC(18, 4),
		@sLstCHOverDueDay AS INT,
		@sLstCHOverDueDayAmt AS NUMERIC(18, 4),
		@sYOutstanding AS NUMERIC(18, 4),
		@sExpireYOutstanding AS NUMERIC(18, 4),
		@sLstYOverDueDay AS INT,
		@sLstYOverDueDayAmt AS NUMERIC(18, 4),
		@sFOutstanding AS NUMERIC(18, 4),
		@sExpireFOutstanding AS NUMERIC(18, 4),
		@sLstFOverDueDay AS INT,
		@sLstFOverDueDayAmt AS NUMERIC(18, 4),
		@sPaymentMethod AS NVARCHAR(500) = '',
		@sOutTtlStandingCount AS NUMERIC(18, 4) = 0,
		@sExpireOutStandingCount AS NUMERIC(18, 4) = 0,
		@sRtnTtlCount AS NUMERIC(18, 4) = 0,
		@sRtnExpireCount AS NUMERIC(18, 4) = 0,
		@sRtnTtlAmt AS NUMERIC(18, 4) = 0,
		@sRtnExpireAmt AS NUMERIC(18, 4) = 0,
		@sTtlReturnDay AS INT = 0, --歷來還單日期
		@sTtlReturnCount AS INT = 0, --歷來還單數量
		@sTtlAmt AS NUMERIC(18, 4) = 0, --歷來已簽金額 with Marker Status = C
		@sMaxLstOverDueDay AS INT, --歷來最長過期還款天數 with Marker Status = C count with wLastSettleDate
		@sTtlRtnAmt AS NUMERIC(18, 4) = 0, --歷來還款金額 
		@sTtlOnTimeRtnAmt AS NUMERIC(18, 4) = 0, --歷來"如期"還款金額 
		@sTtlExpireRtnAmt AS NUMERIC(18, 4) = 0, --歷來"過期"還款金額
		@sTtlExpireAmt30Day AS NUMERIC(18, 4) = 0, --歷來"過期"超過30天金額
		@wGetUTCDate AS DATE = DATEADD(HOUR, 8, GETUTCDATE());

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType 
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM arch.vwIOUTran AS vit
	),
	cteIOU
	AS (
		SELECT wOutStanding = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
			wExpireOutStanding = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			wExpireOutStanding30Day = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 30 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN 1 ELSE 0 END
		FROM cteAllIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wIOUType = 'IOU'
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		)
	SELECT @sOutTtlStandingCount = @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount = @sExpireOutStandingCount + SUM(wCount),
		@sOutstanding = SUM(wOutStanding),
		@sExpireOutstanding = SUM(wExpireOutStanding),
		@sExpireOutstanding30Day = SUM(wExpireOutStanding30Day)
	FROM cteIOU;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM arch.vwIOUTran AS vit
	)
	SELECT TOP 1 @sLstOverDueDayAmt = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
		@sLstOverDueDay = ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay)
	FROM cteAllIOUTran IOU
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wIOUType = 'IOU'
		AND RIGHT(iou.wTranType, 1) = 'O'
		AND iou.wStatus = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
	ORDER BY ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) DESC,
		iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM arch.vwIOUTran AS vit
	),
	cteIOU
	AS (
		SELECT wOutStanding = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
			wExpireOutStanding = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			wExpireOutStanding30Day = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 30 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN 1 ELSE 0 END
		FROM cteAllIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wIOUType = 'CH'
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		)
	SELECT @sOutTtlStandingCount = @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount = @sExpireOutStandingCount + SUM(wCount),
		@sCHOutstanding = SUM(wOutStanding),
		@sExpireCHOutstanding = SUM(wExpireOutStanding),
		@sExpireOutstanding30Day = SUM(wExpireOutStanding30Day) + @sExpireOutstanding30Day
	FROM cteIOU;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wTranType, wStatus, wIsVoid, wCreditDay, 
		  wCurDateTime, wIOUType  
		  FROM arch.vwIOUTran AS vit
	)
	SELECT TOP 1 @sLstCHOverDueDayAmt = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
		@sLstCHOverDueDay = ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay)
	FROM cteAllIOUTran IOU
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wIOUType = 'CH'
		AND RIGHT(iou.wTranType, 1) = 'O'
		AND iou.wStatus = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
	ORDER BY ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) DESC,
		iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC;

	WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
	),cteIOU
	AS (
		SELECT wOutStanding = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
			wExpireOutStanding = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			wExpireOutStanding30Day = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate))) - iou.wCreditDay) > 30 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN 1 ELSE 0 END
		FROM cteAllSpecialIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wType = 'F'
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND (iou.wTranType NOT IN ('CWO', 'TSO'))
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		)
	SELECT @sOutTtlStandingCount = @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount = @sExpireOutStandingCount + SUM(wCount),
		@sFOutstanding = SUM(wOutStanding),
		@sExpireFOutstanding = SUM(wExpireOutStanding),
		@sExpireOutstanding30Day = SUM(wExpireOutStanding30Day) + @sExpireOutstanding30Day
	FROM cteIOU

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT TOP 1 @sLstFOverDueDayAmt = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
		@sLstFOverDueDay = ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay)
	FROM cteAllSpecialIOUTran IOU
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wType = 'F'
		AND RIGHT(iou.wTranType, 1) = 'O'
		AND (iou.wTranType NOT IN ('CWO', 'TSO'))
		AND iou.wStatus = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
	ORDER BY ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) DESC,
		iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC;

	WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
	),	cteIOU
	AS (
		SELECT wOutStanding = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
			wExpireOutStanding = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			wExpireOutStanding30Day = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 30 THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount = CASE WHEN ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) > 0 THEN 1 ELSE 0 END
		FROM cteAllSpecialIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wType = 'Y'
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND (iou.wTranType NOT IN ('CWO', 'TSO'))
			AND iou.wStatus = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		)
	SELECT @sOutTtlStandingCount = @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount = @sExpireOutStandingCount + SUM(wCount),
		@sYOutstanding = SUM(wOutStanding),
		@sExpireYOutstanding = SUM(wExpireOutStanding),
		@sExpireOutstanding30Day = SUM(wExpireOutStanding30Day) + @sExpireOutstanding30Day
	FROM cteIOU

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wAgentCodeIn, wType, wTranType, wStatus, wIsVoid, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT TOP 1 @sLstYOverDueDayAmt = iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0),
		@sLstYOverDueDay = ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay)
	FROM cteAllSpecialIOUTran IOU
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wType = 'Y'
		AND RIGHT(iou.wTranType, 1) = 'O'
		AND (iou.wTranType NOT IN ('CWO', 'TSO'))
		AND iou.wStatus = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
	ORDER BY ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - iou.wCreditDay) DESC,
		iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC

	;With cteAllCreditControl AS (
		SELECT RowID, wAgentCodeIn, wUpdDt, wPaymentMethod FROM dbo.eCreditControl AS ecc WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wUpdDt, wPaymentMethod FROM arch.vwCreditControl AS vcc WITH (nolock)
	)
	SELECT TOP 1 @sPaymentMethod = ISNULL(wPaymentMethod, '')
	FROM cteAllCreditControl
	WHERE wAgentCodeIn = @pAgentCodeIn
	ORDER BY wUpdDt DESC
		--該單曾過期還款的單
		;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wTranType, wIsVoid, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wStatus 
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wTranType, wIsVoid, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wStatus 
		  FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wTranType, wIsVoid, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wStatus
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wTranType, wIsVoid, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wCreditDay, wAmountHKD, wStatus 
		FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOURtn
	AS (
		SELECT wRefNo = ec.wRefNo
		FROM cteAllIOUTran e
		INNER JOIN cteAllIOUTran ec
			ON ec.wRefNo = e.wRefNo
		WHERE e.wTranType IN ('CIR', 'IR', 'SR','PR')
			AND ISNULL(e.wIsVoid, '') != 'Y'
			AND RIGHT(ec.wTranType, 1) = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime, ec.wCurDateTime)), CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) ) - ec.wCreditDay) > 0
		GROUP BY ec.wRefNo
		
		UNION
		
		SELECT wRefNo = ec.wRefNo
		FROM cteAllSpecialIOUTran e
		INNER JOIN cteAllSpecialIOUTran ec
			ON ec.wRefNo = e.wRefNo
		WHERE e.wTranType IN ('CIR', 'IR', 'SR')
			AND ISNULL(e.wIsVoid, '') != 'Y'
			AND RIGHT(ec.wTranType, 1) = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, e.wCurDateTime)) ) - ec.wCreditDay) > 0
		GROUP BY ec.wRefNo
		),
		--該單曾過期還款的金額
	cteIOURtnDetail
	AS (
		SELECT wRefNo = e.wRefNo,
			wRtnExpireAmt = SUM(e.wAmountHKD)
		FROM cteAllIOUTran e
		LEFT JOIN cteIOURtn ecr
			ON e.wRefNo = ecr.wRefNo
		WHERE e.wTranType IN ('CIR', 'IR', 'SR','PR')
			AND ISNULL(e.wIsVoid, '') != 'Y'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND ecr.wRefNo IS NOT NULL
		GROUP BY e.wRefNo
		
		UNION
		
		SELECT wRefNo = e.wRefNo,
			wRtnExpireAmt = SUM(e.wAmountHKD)
		FROM cteAllSpecialIOUTran e
		LEFT JOIN cteIOURtn ecr
			ON e.wRefNo = ecr.wRefNo
		WHERE e.wTranType IN ('CIR', 'IR', 'SR')
			AND ISNULL(e.wIsVoid, '') != 'Y'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND ecr.wRefNo IS NOT NULL
		GROUP BY e.wRefNo
		),
		--該單過期未還款的金額
	cteIOURtnNeverDetail
	AS (
		SELECT wRefNo = ec.wRefNo,
			wRtnExpireAmt = SUM(ec.wAmountHKD)
		FROM cteAllIOUTran ec
		LEFT JOIN cteIOURtn ecr
			ON ec.wRefNo = ecr.wRefNo
		WHERE RIGHT(ec.wTranType, 1) = 'O'
			AND ec.wStatus = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime, ec.wCurDateTime)), CONVERT(DATE, @wGetUTCDate)) ) - ec.wCreditDay) > 0
			AND ecr.wRefNo IS NULL
		GROUP BY ec.wRefNo
		
		UNION
		
		SELECT wRefNo = ec.wRefNo,
			wRtnExpireAmt = SUM(ec.wAmountHKD)
		FROM cteAllSpecialIOUTran ec
		LEFT JOIN cteIOURtn ecr
			ON ec.wRefNo = ecr.wRefNo
		WHERE RIGHT(ec.wTranType, 1) = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND ec.wStatus = 'O'
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime, @wGetUTCDate)), CONVERT(DATE, @wGetUTCDate)) ) - ec.wCreditDay) > 0
			AND ecr.wRefNo IS NULL
		GROUP BY ec.wRefNo
		),
	cteIOURtnExpire
	AS (
		SELECT wRefNo,
			wRtnExpireAmt,
			wIsExpire = 'Y'
		FROM cteIOURtnDetail
		
		UNION
		
		SELECT wRefNo,
			wRtnExpireAmt,
			wIsExpire = 'Y'
		FROM cteIOURtnNeverDetail
		)
		--沒有延期還款的單及金額
		,
	cteIOURtnNonExpire
	AS (
		SELECT wRefNo = ec.wRefNo,
			wRtnExpireAmt = ec.wAmountHKD,
			wIsExpire = 'N'
		FROM cteAllIOUTran ec
		LEFT JOIN cteIOURtnExpire ecr
			ON ec.wRefNo = ecr.wRefNo
		WHERE RIGHT(ec.wTranType, 1) = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ecr.wRefNo IS NULL
		
		UNION
		
		SELECT wRefNo = ec.wRefNo,
			wRtnExpireAmt = ec.wAmountHKD,
			wIsExpire = 'N'
		FROM cteAllSpecialIOUTran ec
		LEFT JOIN cteIOURtnExpire ecr
			ON ec.wRefNo = ecr.wRefNo
		WHERE RIGHT(ec.wTranType, 1) = 'O'
			AND ISNULL(ec.wIsVoid, '') != 'Y'
			AND ec.wAgentCodeIn = @pAgentCodeIn
			AND ecr.wRefNo IS NULL
		),
	cteIOURtnAll
	AS (
		SELECT wRefNo,
			wRtnExpireAmt,
			wIsExpire
		FROM cteIOURtnExpire
		
		UNION
		
		SELECT wRefNo,
			wRtnExpireAmt,
			wIsExpire
		FROM cteIOURtnNonExpire
		)
	SELECT @sRtnTtlCount = COUNT(*),
		@sRtnExpireCount = SUM(CASE WHEN wIsExpire = 'Y' THEN 1 ELSE 0 END),
		@sRtnTtlAmt = SUM(wRtnExpireAmt),
		@sRtnExpireAmt = SUM(CASE WHEN wIsExpire = 'Y' THEN wRtnExpireAmt ELSE 0 END)
	FROM cteIOURtnAll
		--歷來已簽金額 with Marker Status = C
		--歷來最長過期還款天數 with Marker Status = C count with wLastSettleDate
		;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wTranType, wIsVoid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wTranType, wIsVoid FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wTranType, wIsVoid FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wTranType, wIsVoid FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOUTTL
	AS (
		SELECT wAmountHKD = SUM(iou.wAmountHKD),
			wTotSetAmtHKD = SUM(iou.wTotSetAmtHKD)
		--wMaxLstOverDueDay		=  MAX(CASE WHEN iou.wLastSettleDate IS NULL THEN 0 ELSE DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)), iou.wLastSettleDate + 1) - iou.wCreditDay END)
		FROM cteAllIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			--And
			--	wIOUType = 'IOU'
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		
		UNION
		
		SELECT wAmountHKD = SUM(iou.wAmountHKD),
			wTotSetAmtHKD = SUM(iou.wTotSetAmtHKD)
		--wMaxLstOverDueDay		=  MAX(CASE WHEN iou.wLastSettleDate IS NULL THEN 0 ELSE DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), iou.wLastSettleDate + 1) - iou.wCreditDay END)
		FROM cteAllSpecialIOUTran IOU
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND RIGHT(iou.wTranType, 1) = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
			--And
			--	iou.wCheckOutDateTime IS NOT NULL
		)
	SELECT @sTtlAmt = SUM(wAmountHKD),
		--@sMaxLstOverDueDay			=  MAX(wMaxLstOverDueDay),
		@sTtlRtnAmt = SUM(wTotSetAmtHKD)
	FROM cteIOUTTL;

	--歷來"如期"還款金額 
	--歷來"過期"還款金額
	--歷來最長過期還款天數 include Marker Status = C -- Count last return marker, because WHEN void marker will update wrong date to wLastSettleDate
	WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wCurDateTime, wCreditDay, wTranType, wIsVoid, wAmountHKD FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wCurDateTime, wCreditDay, wTranType, wIsVoid, wAmountHKD FROM arch.vwIOUTran AS vit
	)
	SELECT @sTtlOnTimeRtnAmt = @sTtlOnTimeRtnAmt + SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime)) <= 0 THEN wAmountHKD ELSE 0 END),
		@sTtlExpireRtnAmt = @sTtlExpireRtnAmt + SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime)) > 0 THEN wAmountHKD ELSE 0 END),
		@sMaxLstOverDueDay = MAX(DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))),
		@sTtlReturnDay = @sTtlReturnDay + SUM(DATEDIFF(DAY, iou1.wCheckOutDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))),
		@sTtlReturnCount = @sTtlReturnCount + COUNT(*)
	FROM (
		SELECT wAgentCodeIn,
			wRefNo,
			isnull(wCheckOutDateTime, wCurDateTime) AS wCheckOutDateTime,
			wCreditDay,
			Dateadd(day, wCreditDay, isnull(wCheckOutDateTime, wCurDateTime)) wExpireDateTime
		FROM cteAllIOUTran
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND RIGHT(wTranType, 1) = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
		) AS iou1
	LEFT JOIN cteAllIOUTran AS iou2
		ON iou1.wAgentCodeIn = iou2.wAgentCodeIn
			AND iou1.wRefNo = iou2.wRefNo
	WHERE RIGHT(wTranType, 1) = 'R'
		AND ISNULL(wIsVoid, '') != 'Y'
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wCurDateTime, wCreditDay, wTranType, wIsVoid, wAmountHKD FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wCurDateTime, wCreditDay, wTranType, wIsVoid, wAmountHKD FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT @sTtlOnTimeRtnAmt = @sTtlOnTimeRtnAmt + SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime)) <= 0 THEN wAmountHKD ELSE 0 END),
		@sTtlExpireRtnAmt = @sTtlExpireRtnAmt + SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime)) > 0 THEN wAmountHKD ELSE 0 END),
		@sMaxLstOverDueDay = CASE WHEN @sMaxLstOverDueDay > MAX(DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))) THEN @sMaxLstOverDueDay ELSE MAX(DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))) END,
		@sTtlReturnDay = @sTtlReturnDay + SUM(DATEDIFF(DAY, iou1.wCheckOutDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))),
		@sTtlReturnCount = @sTtlReturnCount + COUNT(*)
	FROM (
		SELECT wAgentCodeIn,
			wRefNo,
			isnull(wCheckOutDateTime, wCurDateTime) AS wCheckOutDateTime,
			wCreditDay,
			Dateadd(day, wCreditDay, isnull(wCheckOutDateTime, wCurDateTime)) wExpireDateTime
		FROM cteAllSpecialIOUTran
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND RIGHT(wTranType, 1) = 'O'
			AND ISNULL(wIsVoid, '') != 'Y'
			AND (wTranType NOT IN ('CWO', 'TSO'))
		) AS iou1
	LEFT JOIN cteAllSpecialIOUTran AS iou2
		ON iou1.wAgentCodeIn = iou2.wAgentCodeIn
			AND iou1.wRefNo = iou2.wRefNo
	WHERE RIGHT(wTranType, 1) = 'R'
		AND ISNULL(wIsVoid, '') != 'Y';

	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCreditDay, wTranType, wIsVoid, wStatus, wAmountHKD  
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCreditDay, wTranType, wIsVoid, wStatus, wAmountHKD  
		  FROM arch.vwIOUTran AS vit
	),
	cteRtnExpire30Day
	AS (
		SELECT iou1.wRefNo,
			wExpireReturnAmt = SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))  <= 30 THEN wAmountHKD ELSE 0 END)
		FROM (
			SELECT wAgentCodeIn,
				wRefNo,
				isnull(wCheckOutDateTime, wCurDateTime) AS wCheckOutDateTime,
				wCreditDay,
				Dateadd(day, wCreditDay, isnull(wCheckOutDateTime, wCurDateTime)) wExpireDateTime
			FROM cteAllIOUTran
			WHERE wAgentCodeIn = @pAgentCodeIn
				AND RIGHT(wTranType, 1) = 'O'
				AND ISNULL(wIsVoid, '') != 'Y'
				AND wStatus = 'C'
			) AS iou1
		LEFT JOIN cteAllIOUTran AS iou2
			ON iou1.wAgentCodeIn = iou2.wAgentCodeIn
				AND iou1.wRefNo = iou2.wRefNo
		WHERE RIGHT(wTranType, 1) = 'R'
			AND ISNULL(wIsVoid, '') != 'Y'
		GROUP BY iou1.wRefNo
		)
	SELECT @sTtlExpireAmt30Day = @sTtlExpireAmt30Day + SUM(iou.wAmountHKD - ISNULL(cred.wExpireReturnAmt,0))
	FROM cteAllIOUTran iou
	LEFT JOIN cteRtnExpire30Day cred
		ON cred.wRefNo = iou.wRefNo
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND RIGHT(wTranType, 1) = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
		AND wStatus = 'C'
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCreditDay, wTranType, wIsVoid, wStatus, wAmountHKD 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCreditDay, wTranType, wIsVoid, wStatus, wAmountHKD 
		FROM arch.vwSpecialIOUTran AS vsit
	), cteRtnExpire30DaySpecial
	AS (
		SELECT iou1.wRefNo,
			wExpireReturnAmt = SUM(CASE WHEN DATEDIFF(DAY, iou1.wExpireDateTime, isnull(iou2.wCheckOutDateTime, iou2.wCurDateTime))  <= 30 THEN wAmountHKD ELSE 0 END)
		FROM (
			SELECT wAgentCodeIn,
				wRefNo,
				isnull(wCheckOutDateTime, wCurDateTime) AS wCheckOutDateTime,
				wCreditDay,
				Dateadd(day, wCreditDay, isnull(wCheckOutDateTime, wCurDateTime)) wExpireDateTime
			FROM cteAllSpecialIOUTran
			WHERE wAgentCodeIn = @pAgentCodeIn
				AND RIGHT(wTranType, 1) = 'O'
				AND ISNULL(wIsVoid, '') != 'Y'
				AND (wTranType NOT IN ('CWO', 'TSO'))
				AND wStatus = 'C'
			) AS iou1
		LEFT JOIN cteAllSpecialIOUTran AS iou2
			ON iou1.wAgentCodeIn = iou2.wAgentCodeIn
				AND iou1.wRefNo = iou2.wRefNo
		WHERE RIGHT(wTranType, 1) = 'R'
			AND ISNULL(wIsVoid, '') != 'Y'
		GROUP BY iou1.wRefNo
		)
	SELECT @sTtlExpireAmt30Day = @sTtlExpireAmt30Day + SUM(iou.wAmountHKD - ISNULL(cred.wExpireReturnAmt,0))
	FROM cteAllSpecialIOUTran iou
	LEFT JOIN cteRtnExpire30DaySpecial cred
		ON cred.wRefNo = iou.wRefNo
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND RIGHT(wTranType, 1) = 'O'
		AND ISNULL(wIsVoid, '') != 'Y'
		AND (wTranType NOT IN ('CWO', 'TSO'))
		AND wStatus = 'C'
	
	SELECT wOutStanding = ISNULL(@sOutstanding, 0),
		wExpireOutStanding = ISNULL(@sExpireOutstanding, 0),
		wLstOverDueDay = ISNULL(@sLstOverDueDay, 0),
		wLstOverDueDayAmt = ISNULL(@sLstOverDueDayAmt, 0),
		wCHOutstanding = ISNULL(@sCHOutstanding, 0),
		wCHExpireOutstanding = ISNULL(@sExpireCHOutstanding, 0),
		wCHLstOverDueDay = ISNULL(@sLstCHOverDueDay, 0),
		wCHLstOverDueDayAmt = ISNULL(@sLstCHOverDueDayAmt, 0),
		wYOutstanding = ISNULL(@sYOutstanding, 0),
		wYExpireOutstanding = ISNULL(@sExpireYOutstanding, 0),
		wYLstOverDueDay = ISNULL(@sLstYOverDueDay, 0),
		wYLstOverDueDayAmt = ISNULL(@sLstYOverDueDayAmt, 0),
		wFOutstanding = ISNULL(@sFOutstanding, 0),
		wFExpireOutstanding = ISNULL(@sExpireFOutstanding, 0),
		wFLstOverDueDay = ISNULL(@sLstFOverDueDay, 0),
		wFLstOverDueDayAmt = ISNULL(@sLstFOverDueDayAmt, 0),
		wPaymentMethod = @sPaymentMethod,
		wOutTtlStandingCount = ISNULL(@sOutTtlStandingCount, 0),
		wExpireOutStandingCount = ISNULL(@sExpireOutStandingCount, 0),
		wTtlOutStandingAmt = ISNULL(@sOutstanding, 0) + ISNULL(@sCHOutstanding, 0) + ISNULL(@sYOutstanding, 0) + ISNULL(@sFOutstanding, 0),
		wTtlExpireOutStandingAmt = ISNULL(@sExpireOutstanding, 0) + ISNULL(@sExpireCHOutstanding, 0) + ISNULL(@sExpireYOutstanding, 0) + ISNULL(@sExpireFOutstanding, 0),
		wRtnTtlCount = ISNULL(@sRtnTtlCount, 0),
		wRtnExpireCount = ISNULL(@sRtnExpireCount, 0),
		wRtnTtlAmt = ISNULL(@sRtnTtlAmt, 0),
		wRtnExpireAmt = ISNULL(@sRtnExpireAmt, 0),
		wTtlAmt = ISNULL(@sTtlAmt, 0), --歷來已簽金額 with Marker Status = C
		wTtlRtnAmt = ISNULL(@sTtlRtnAmt, 0), --歷來還款金額
		wTtlOnTimeRtnAmt = ISNULL(@sTtlOnTimeRtnAmt, 0), --歷來"如期"還款金額
		wTtlExpireRtnAmt = ISNULL(@sTtlExpireRtnAmt, 0), --歷來"過期"還款金額
		wMaxLstOverDueDay = CASE WHEN ISNULL(@sMaxLstOverDueDay, 0) < 0 THEN 0 ELSE ISNULL(@sMaxLstOverDueDay, 0) END, --歷來最長過期還款天數 include Marker Status = C -- Count last return marker, because WHEN void marker will update wrong date to wLastSettleDate
		wExpireOutstanding30Day = ISNULL(@sExpireOutstanding30Day,0),
		wTtlExpireOutstanding30Day = ISNULL(@sTtlExpireAmt30Day,0),
		wReturnDay = ISNULL(@sTtlReturnDay,0),
		wReturnCount = ISNULL(@sTtlReturnCount,0)

END




GO
