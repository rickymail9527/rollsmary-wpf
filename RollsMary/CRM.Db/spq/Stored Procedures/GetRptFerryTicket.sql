CREATE PROCEDURE [spq].[GetRptFerryTicket]
	@pAgentCodeIn		VARCHAR(14),
	@pTicketType		NVARCHAR(50), 
	@pTicketNo			VARCHAR(50),
	@pTicketClassCd		VARCHAR(30),
	@pTicketStatus		VARCHAR(1),
	@pFromDt			DATETIME2(7),
	@pToDt				DATETIME2(7),
	@pLangCd			VARCHAR(20) = 'zh-TW',
	@pErrorMsg			VARCHAR(200) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	IF @@trancount = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SET @pAgentCodeIn	= ISNULL(@pAgentCodeIn, '');
	SET @pTicketType	= ISNULL(@pTicketType, '');
	SET @pTicketNo		= ISNULL(@pTicketNo, '');
	SET @pTicketClassCd = ISNULL(@pTicketClassCd, '');
	SET @pTicketStatus	= ISNULL(@pTicketStatus, '');
	SET @pLangCd		= ISNULL(@pLangCd, 'zh-TW');
	--開始、截止日期要麼都是空，要麼都不為空（空時用默認值）
	SET @pFromDt		= CASE WHEN @pFromDt IS NULL AND @pToDt IS NULL THEN NULL			-- 開始日期、與截止日期都為空
						  WHEN @pFromDt IS NULL AND @pToDt IS NOT NULL THEN '1990-01-01'	-- 開始日期為空，截止日期不為空，使用默認值：'1990-01-01'
						  ELSE FORMAT(@pFromDt, 'yyyy-MM-dd 00:00:00') END;					-- 開始日期不為空，只取日期，不要時間
	SET @pToDt			= CASE WHEN @pFromDt IS NULL AND @pToDt IS NULL THEN NULL			-- 開始日期、與截止日期都為空
						  WHEN @pFromDt IS NOT NULL AND @pToDt IS NULL THEN FORMAT(GETDATE(), 'yyyy-MM-dd 23:59:59') -- 開始日期不為空，截止日期為空，使用默認值：當前系統時間
						  ELSE FORMAT(@pToDt, 'yyyy-MM-dd 23:59:59') END;					-- 截止時間不為空， 只取日期，不要時間

	SELECT 
		wBookingRefNo = eb.wRefNo,		-- 預訂編號
		wDebitDt = eb.wDebitDt,			-- 扣數日期
		wDebitCounterName = dsc.wName,	-- 扣數櫃檯
		wDebitAgentCode = debit.wAgentCode_Display, --扣數戶口
		wDebitAgentName = CASE WHEN @pLangCd = 'en-GB' THEN debit.wEName ELSE debit.wCName END, -- 扣數戶口
		wTicketType = ftType.wTitle,	-- 船票種類
		eat.wTicketNo,					-- 船票編號
		wTicketClass = clsType.wTitle,	-- 艙等
		wTicketStatus = ftsType.wTitle	-- 船票狀態
	FROM dbo.eAllotmentTicket AS eat
    LEFT JOIN dbo.eBooking AS eb ON eb.RowID = eat.wBookingRid
	LEFT JOIN RollsMary.dbo.mAgent AS debit ON debit.wAgentCodeIn = eb.wDebitAgentCodeIn
	LEFT JOIN dbo.mServiceCounter AS dsc ON dsc.RowID = eb.wDebitCounterRid
	LEFT JOIN (SELECT * FROM dbo.mLookUp WHERE wType = 'FERRY_TICKET_TYPE' AND wLangCd = @pLangCd) AS ftType ON ftType.wCode = eat.wTicketType
	LEFT JOIN (SELECT * FROM dbo.mLookUp WHERE wType = 'FERRY_CLASS' AND wLangCd = @pLangCd) AS clsType ON clsType.wCode = eat.wClassCd
	LEFT JOIN (SELECT * FROM dbo.mLookUp WHERE wType = 'FERRY_TICKET_STATUS' AND wLangCd = @pLangCd) AS ftsType ON ftsType.wCode = eat.wAllotmentStatus
	WHERE eat.wStatus = 'A' 
		AND (@pAgentCodeIn = '' OR @pAgentCodeIn = eb.wDebitAgentCodeIn)
		AND (@pTicketType = '' OR @pTicketType = eat.wTicketType)
		AND (@pTicketNo = '' OR @pTicketNo = eat.wTicketNo)
		AND (@pTicketClassCd = '' OR @pTicketClassCd = eat.wClassCd)
		AND (@pTicketStatus = '' OR @pTicketStatus = eat.wAllotmentStatus)
		AND ((@pFromDt IS NULL AND @pToDt IS NULL) OR eb.wDebitDt BETWEEN @pFromDt AND @pToDt) -- 時間Filter都為空，返回所有數據
END;