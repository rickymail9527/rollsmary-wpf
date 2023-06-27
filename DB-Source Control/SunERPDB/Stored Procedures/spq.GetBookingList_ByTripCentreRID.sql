SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingList_ByTripCentreRID]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程  訂務記錄  LIST

	Remarks: 
	********
	BookingContent FORMAT 要問 BA 


	Example Execution:
	******************
	EXEC [spq].[GetBookingList_ByTripCentreRID] 10000000010000 ,1 ,10
	
	*/
	@pTripCentreRID	BIGINT,
	@pPageNum		INT,
	@pPageSize		INT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE
	@sTripCentreRID BIGINT = @pTripCentreRID,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	


	/*
	DECLARE @sResult TABLE (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		BookingTypeDisplay		NVARCHAR(50),
		BookingContent			NVARCHAR(4000),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		Amt						NUMERIC(18,4),
		RecordDT				DATETIME2(7),
		RecStatusDisplay		NVARCHAR(30),
		RecordCount				INT
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	CREATE TABLE #sResult (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		BookingType				VARCHAR(30),
		-- BookingTypeDisplay		NVARCHAR(50),
		BookingContent			NVARCHAR(4000),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		Amt						NUMERIC(18,4),
		RecordDT			DATETIME2(7),
		RecStatus				VARCHAR(30),
		CrtTimestamp			DATETIME2(7)
		-- RecStatusDisplay		NVARCHAR(30)
	)
	
	
	-- 車務 
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
		CrtTimestamp  -- for order by at last select
	)
	SELECT
	tcd.RowID,
	elo.wOrderID AS RefNo,
	'eLimoOrder' AS RefTable,
	elo.RowID AS RefRID,
	'LIMO' AS BookingType,
	N'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	od.actualPaidTotal AS Amt,
	elo.wServiceTime AS RecordDT,
	CASE 
		WHEN elo.wStatus IN ('NEW','SCHEDULED') THEN 'PLANNING'
		WHEN elo.wStatus IN ('PROCESSING','STARTED') THEN 'INPROGRESS'
		WHEN elo.wStatus IN ('CANCELLED') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN RollsMary.dbo.eLimoOrder AS elo
		ON tcd.RefRID = elo.RowID
	INNER JOIN limoDb.limo.[Order] AS od  -- LIVE/ UAT -> LSLimo.limoDb.limo.Order
		ON elo.wOrderID=od.orderId
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = od.fxCd
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = od.paymentMethod AND mlu.wLangCd = 'zh-tw' AND mlu.wType = 'PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eLimoOrder'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID
	

	-- 酒店房間
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingRoom' AS RefTable,
	br.RowID AS RefRID,
	'ROOM' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	br.wTotalAmount AS Amt,
	CAST(br.wStartDate AS DATETIME2(7)) AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl tcd
	INNER JOIN CRM.dbo.eBookingRoom br
		ON tcd.RefRID = br.RowID
	INNER JOIN CRM.dbo.eBookingHotel ebh 
			ON ebh.RowID = br.wHotelBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = br.wCurrCode
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebh.wBookingRid
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = br.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE_HOTEL'
	WHERE
	tcd.RefTable = 'eBookingRoom'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID
	AND 
	br.wEndtDate != '0001-01-01'


	-- 渡輪服務
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingFerry' AS RefTable,
	ebf.RowID AS RefRID,
	'FERRY' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebf.wTotalAmt AS Amt,
	ebf.wDepartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingFerry ebf
		ON tcd.RefRID = ebf.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebf.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebf.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebf.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingFerry'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 機票
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingAirTicket' AS RefTable,
	bat.RowID AS RefRID,
	'TICKET' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	bat.wTotalAmt AS Amt,
	eatr.wTakeOffDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingAirTicket bat
		ON tcd.RefRID = bat.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = bat.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = bat.wCurrCode
	INNER JOIN CRM.dbo.eAirTicketRouteDtl eatr 
		ON eatr.wTypeRid = bat.RowID 
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		on mlu.wCode = bat.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingAirTicket'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 直昇機服務
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingHeli' AS RefTable,
	ebhi.RowID AS RefRID,
	'HELI' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebhi.wTotalAmt AS Amt,
	ebhi.wDepartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingHeli AS ebhi
		ON tcd.RefRID = ebhi.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebhi.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebhi.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebhi.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingHeli'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 門票
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
    tcd.RowID,
	eb.wRefNo,
	'eBookingShow' AS RefTable,
	ebs.RowID AS RefRID,
	'SHOWTICKET' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebs.wTotalAmt AS Amt,
	ebs.wShowDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingShow ebs
		ON tcd.RefRID = ebs.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebs.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebs.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		on mlu.wCode = ebs.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingShow'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID

	-- 餐廳
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
    tcd.RowID,
	eb.wRefNo,
	'eBookingRestaurant' AS RefTable,
	br.RowID AS RefRID,
	'RESTAURANT' AS BookingType,
	'' AS BookingContent,
	'' AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	'' AS CurrCodeDisplay,
	0 AS Amt,
	br.wBookingDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingRestaurant br
		ON tcd.RefRID = br.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = br.wBookingRid
	WHERE
	tcd.RefTable = 'eBookingRestaurant'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID

	-- 私人飛機
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingPrivatePlane' AS RefTable,
	ebpp.RowID AS RefRID,
	'PP' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebpp.wTotalAmt AS Amt,
	eppr.wTakeOffDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingPrivatePlane ebpp
		ON tcd.RefRID = ebpp.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebpp.wBookingRid
	INNER JOIN  CRM.dbo.ePrivatePlaneRouteDtl eppr 
		ON ebpp.RowID = eppr.wBookingPrivatePlaneRid 
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebpp.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebpp.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingPrivatePlane'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 流動登機
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingCheckInService' AS RefTable,
	ebcs.RowID AS RefRID,
	'CHK_IN_SVC' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebcs.wTotalAmt AS Amt,
	ebcs.wDepartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingCheckInService ebcs
		ON tcd.RefRID = ebcs.RowId
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebcs.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebcs.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebcs.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
    tcd.RefTable = 'eBookingCheckInService'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID

	-- 簽証
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingVisa' AS RefTable,
	visa.RowID AS RefRID,
	'VISA' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	visa.wTotalAmt AS Amt,
	visa.wApplyDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingVisa AS visa
		ON tcd.RefRID = visa.RowId
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = visa.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = visa.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = visa.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
    tcd.RefTable = 'eBookingVisa'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID

	
	-- 機場貴賓服務
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingPickUpService' AS RefTable,
	pu.RowID AS RefRID,
	'PICKUP_SERVICE' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	pu.wTotalAmt AS Amt,
	pu.wDepartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingPickUpService pu
		ON tcd.RefRID = pu.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = pu.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = pu.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = pu.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
    tcd.RefTable = 'eBookingPickUpService'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 警察開路
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingLeading' AS RefTable,
	ebl.RowID AS RefRID,
	'LEADING_SERVICE' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebl.wTotalAmt AS Amt,
	ebl.wStartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp

	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingLeading ebl
		ON tcd.RefRID = ebl.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebl.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebl.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebl.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingLeading'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID


	-- 導遊服務
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    BookingType,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatus,
	    CrtTimestamp
	)
	SELECT
	tcd.RowID,
	eb.wRefNo,
	'eBookingTourGuide' AS RefTable,
	ebtg.RowID AS RefRID,
	'TOUR' AS BookingType,
	'' AS BookingContent,
	ISNULL(mlu.wTitle, '') AS PaymentMethodDisplay,
	'N' AS IsBounsShare,
	mc.wCName AS CurrCodeDisplay,
	ebtg.wTotalAmt AS Amt,
	ebtg.wStartDt AS RecordDT,
	CASE 
		WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
		WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
		WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
		ELSE 'CLOSED' 
	END AS RecStatus,
	tcd.CrtTimestamp
	FROM dbo.TripCentreDtl AS tcd
	INNER JOIN CRM.dbo.eBookingTourGuide ebtg
		ON tcd.RefRID = ebtg.RowID
	INNER JOIN CRM.dbo.eBooking eb 
		ON eb.RowID = ebtg.wBookingRid
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = ebtg.wCurrCode
	LEFT JOIN CRM.dbo.mLookUp AS mlu 
		ON mlu.wCode = ebtg.wPaymentMethod AND mlu.wLangCd= 'zh-tw' AND mlu.wType='PAYMENT_TYPE'
	WHERE
	tcd.RefTable = 'eBookingTourGuide'
	AND 
	tcd.RecStatus = 'A'
	AND
    tcd.RecType = 'BOOKING'
	AND
    tcd.TripCentreRID = @sTripCentreRID

	;WITH cteResult AS (
		SELECT
		sr.RowID,
        sr.RefNo,
        sr.RefTable,
        sr.RefRID,
		ISNULL(lui.Title, N'') AS BookingTypeDisplay,
        sr.BookingContent,
        sr.PaymentMethodDisplay,
        sr.IsBonusShare,
        sr.CurrCodeDisplay,
        sr.Amt,
        sr.RecordDT,
        -- sr.RecStatus,
		ISNULL(lui2.Title, N'')  AS RecStatusDisplay,
        sr.CrtTimestamp 
		FROM #sResult AS sr
		LEFT JOIN dbo.LookUpItem AS lui 
			ON lui.RecType = 'TRIPCENTRE_BOOKINGTYPE' AND lui.RecCode = sr.BookingType AND lui.RecStatus = 'A'
		LEFT JOIN dbo.LookUpItem AS lui2 
			ON lui2.RecType = 'AGENT_ACTIVITY_BOOKING_STATUS' AND lui2.RecCode = sr.RecStatus AND lui2.RecStatus = 'A'
	
	), cteCount AS (
		SELECT
		COUNT(1) AS RecordCount
		FROM cteResult cr
	)
	SELECT
	cr.RowID,
    cr.RefNo,
    cr.RefTable,
    cr.RefRID,
    cr.BookingTypeDisplay,
    cr.BookingContent,
    cr.PaymentMethodDisplay,
    cr.IsBonusShare,
    cr.CurrCodeDisplay,
    cr.Amt,
    cr.RecordDT,
    cr.RecStatusDisplay,
	cc.RecordCount
	FROM cteResult cr, cteCount cc
	ORDER BY
    cr.CrtTimestamp DESC	
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;

	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

END
GO
