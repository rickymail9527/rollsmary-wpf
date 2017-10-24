CREATE PROCEDURE [spq].[GetRptHotelCheckIn]
	@pAgentCodeIn VARCHAR(14),
	@pDebitCounter NVARCHAR(MAX),
	@pVoucherType NVARCHAR(50), 
	@pVoucherRefNo VARCHAR(64),
	@pVoucherStatus VARCHAR(1),
	@pFromDt DATETIME2(7),
	@pToDt DATETIME2(7),
	@pLangCd VARCHAR(20) = 'zh-TW',
	@pErrorMsg VARCHAR(200) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	IF @@trancount = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SET @pAgentCodeIn	= ISNULL(@pAgentCodeIn, '');
	SET @pDebitCounter	= ISNULL(@pDebitCounter, '');
	SET @pVoucherType	= ISNULL(@pVoucherType, '');
	SET @pVoucherRefNo  = ISNULL(@pVoucherRefNo, '');
	SET @pVoucherStatus = ISNULL(@pVoucherStatus, '');
	SET @pLangCd		= ISNULL(@pLangCd, 'zh-TW');
	SET @pFromDt		= CASE WHEN @pFromDt IS NULL AND @pToDt IS NULL THEN NULL			-- 開始日期、與截止日期都為空
						  WHEN @pFromDt IS NULL AND @pToDt IS NOT NULL THEN '1990-01-01'	-- 開始日期為空，截止日期不為空，使用默認值：'1990-01-01'
						  ELSE FORMAT(@pFromDt, 'yyyy-MM-dd 00:00:00') END;					-- 開始日期不為空，只取日期，不要時間
	SET @pToDt			= CASE WHEN @pFromDt IS NULL AND @pToDt IS NULL THEN NULL			-- 開始日期、與截止日期都為空
						  WHEN @pFromDt IS NOT NULL AND @pToDt IS NULL THEN FORMAT(GETDATE(), 'yyyy-MM-dd 23:59:59') -- 開始日期不為空，截止日期為空，使用默認值：當前系統時間
						  ELSE FORMAT(@pToDt, 'yyyy-MM-dd 23:59:59') END;					-- 截止時間不為空， 只取日期，不要時間

	--扣數櫃台
	DECLARE @tmpFilterDebitCounter AS TABLE ( wCounterRid BIGINT );
	IF @pDebitCounter != '' BEGIN
		INSERT INTO @tmpFilterDebitCounter(wCounterRid) SELECT CAST(item AS BIGINT) FROM dbo.fnSplit(@pDebitCounter, ',');
	END;

	WITH tResult AS (
		SELECT
			wBookingRefNo = eb.wRefNo,
			eb.wBookingType,
			eb.wDebitDt,
			eb.wDebitCounterRid,
			eb.wDebitAgentCodeIn,
			mv.wVoucherRefNo,
			mv.wVoucherType,
			mv.wVoucherValue,
			mv.wVoucherStatus	 
		FROM dbo.mVoucher AS mv
		LEFT JOIN dbo.eVoucher AS ev ON mv.RowID = ev.wVoucherRid
		LEFT JOIN dbo.eBooking AS eb ON eb.RowID = ev.wBookingRid
		LEFT JOIN @tmpFilterDebitCounter AS fil ON eb.wDebitCounterRid = fil.wCounterRid
		WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		  AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		  AND ((@pFromDt IS NULL AND @pToDt IS NULL) OR eb.wDebitDt BETWEEN @pFromDt AND @pToDt) -- 時間Filter都為空，返回所有數據，
		  AND (@pVoucherType = '' OR @pVoucherType = mv.wVoucherType)
		  AND (@pVoucherRefNo = '' OR @pVoucherRefNo = mv.wVoucherRefNo)
		  AND (@pVoucherStatus = '' OR @pVoucherStatus = mv.wVoucherStatus)
		  AND mv.wStatus = 'A'
	)

	SELECT * FROM tResult;
END;