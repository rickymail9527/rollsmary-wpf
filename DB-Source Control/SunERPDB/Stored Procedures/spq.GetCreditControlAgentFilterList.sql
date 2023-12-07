SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentFilterList] (
	/*
		版面: 信貸監控V4 filter 

		exec [spq].[GetCreditControlAgentFilterList] 
		@pFilterJson = N'
		{
			"AgentCodeIn": "",
			"CountryRID": "",
			"CountryDtlRID": "",
			"ShowType": "N",
			"ShowIdentity": "L",
			"AgentType": "",
			"HaveFollower": "",
			"ShowBadDebt": "",
			"FreezeAmt": "",
			"ShowHoldComm": "",
			"ShowShare": "",
			"ShowMthInterest": "",
			"ShowHoldStore": "",
			"ShowInterestOnly": "",
			"IsNoIOU": "",
			"Label": "",
			"ContactDateFm": null,
			"ContactDateTo": null,
			"ContactType": "",
			"ResponseStatus": "",
			"FollowDateFm": null,
			"FollowDateTo": null,
			"NoFollowDaysFm": 0,
			"NoFollowDaysTo": 0,
			"NoticeDateFm": null,
			"NoticeDateTo": null,
			"NoNoticeDaysFm": 0,
			"NoNoticeDaysTo": 0,
			"AppointmentStatus": "",
			"AppointmentDateFm": null,
			"AppointmentDateTo": null,
			"AppointmentCountFm": 0,
			"AppointmentCountTo": 0,
			"HavePlan": "",
			"SolutionExpDateFm": null,
			"SolutionExpDateTo": null,
			"SolutionStatus": "",
			"SolutionFailCountFm": 0,
			"SolutionFailCountTo": 0,
			"IOUDateFm": null,
			"IOUDateTo": null,
			"OverdueDateFm": null,
			"OverdueDateTo": null,
			"CreditAmountFm": 0,
			"CreditAmountTo": 0,
			"CreditDateFm": null,
			"CreditDateTo": null,
			"NoReturnDaysFm": 0,
			"NoReturnDaysTo": 0,
			"DisconnectDaysFm": 0,
			"DisconnectDaysTo": 0,
			"OverdueAmtFm": 0,
			"OverdueAmtTo": 0,
			"DayPassedFm": 0,
			"DayPassedTo": 0,
			"LitigateDateFm": null,
			"LitigateDateTo": null,
			"AssetDateFm": null,
			"AssetDateTo": null,
			"HavePenaltyRecord": "",
			"HaveSpecCommRecord": "",
			"HaveBoss": "",
			"IsUploadAsset": "",
			"IsUploadContract": "",
			"IsUploadFile": "",
			"Borrower": "",
			"FollowStatus": "",
			"CustName":""
		}'
	*/	
	@pFilterJson					NVARCHAR(MAX) = ''
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE
		@sFilterTag						VARCHAR(1000),			-- Filter標籤
		-- ***基本
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sCountryRID					VARCHAR(14) = '',		-- 地區: '' = 所有
		@sCountryDtlRID					VARCHAR(14) = '',		-- 省份: '' = 所有 
		@sShowType						VARCHAR(2) = 'N',		-- 分類: N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線) / SD = 二級授信 (單一 但數字包括下線)
		@sShowIdentity					VARCHAR(1) = 'L',		-- 身份: L 全部 / A = 代理 / S = 股東線
		@sAgentType						VARCHAR(15) = '',		-- 戶口類型: ' ' 所有 / AGENT 代理 / GAMBLERS 玩家 
		@sHaveFollower					VARCHAR(20) = '',		-- 跟進人: ' ' 所有 / Y 有跟進人 / N 沒有跟進人

		-- ***進階
		@sShowBadDebt					VARCHAR(1) = '',		-- 壊賬: ' ' 不包壞帳,呆賬 / Y 包壞賬 / C 包呆賬 / A 包壊賬,呆賬
		@sFreezeAmt						VARCHAR(1) = '',		-- 凍結數: ' ' 所有 / O 顯示只有凍結數 / D 扣除凍結數
		@sShowHoldComm					VARCHAR(1) = '',		-- HOLD佣: ' ' 所有 / Y HOLD佣出M / N 不顯示HOLD佣出M	
		@sShowShare						VARCHAR(1) = '',		-- 股本: ' ' 所有 / Y 顯示 / N 不顯示股本
		@sShowMthInterest				VARCHAR(1) = '',		-- 月息: ' ' 所有 / Y 顯示 / N 不顯示月息
		@sShowHoldStore					VARCHAR(1) = '',		-- 凍卡: ' ' 所有 / Y 顯示 / N 不顯示凍卡
		@sShowInterestOnly				VARCHAR(1) = '',		-- 只有利息戶口: ' ' 所有 / Y 顯示 / N 不顯示
		@sIsNoIOU						VARCHAR(1) = '',		-- 無簽碼戶口: ' ' 所有 / N 顯示無簽碼戶口
		@sLabel							VARCHAR(1000) = '',		-- 標籤
		@sContactDateFm					DATE = NULL,			-- 聯絡日期
		@sContactDateTo					DATE = NULL,			-- 聯絡日期
		@sContactType					VARCHAR(30) = '',		-- 聯絡方式 (LookUpItem - CREIDT_CONTACT_TYPE)
		@sResponseStatus				VARCHAR(30) = '',		-- 接聽狀態 (LookUpItem - CREIDT_RESPONSE_STATUS)
		@sFollowDateFm					DATE = NULL,			-- 需跟進日期
		@sFollowDateTo					DATE = NULL,			-- 需跟進日期
		@sNoFollowDaysFm				INT = 0,				-- 無跟進天數
		@sNoFollowDaysTo				INT = 0,				-- 無跟進天數
		-- 通報
		@sNoticeDateFm					DATE = NULL,			-- 通報日期
		@sNoticeDateTo					DATE = NULL,			-- 通報日期
		@sNoNoticeDaysFm				INT = 0,				-- 無通報天數
		@sNoNoticeDaysTo				INT = 0,				-- 無通報天數
		-- 約見
		@sAppointmentStatus				VARCHAR(30) = '',		-- 約見狀態 (LookUpItem - CREIDT_APPOINT_STATUS)
		@sAppointmentDateFm				DATE = NULL,			-- 約見日期
		@sAppointmentDateTo				DATE = NULL,			-- 約見日期
		@sAppointmentCountFm			INT = 0,				-- 約見次數
		@sAppointmentCountTo			INT = 0,				-- 約見次數
		-- 方案
		@sHavePlan						VARCHAR(1) = '',		-- 方案: ' ' 所有 / Y 有 / N 無
		@sSolutionExpDateFm				DATE = NULL,			-- 方案到期
		@sSolutionExpDateTo				DATE = NULL,			-- 方案到期
		@sSolutionStatus				VARCHAR(30) = '',		-- 方案逹標情況 (LookUpItem - CREIDT_SOLUTION_STATUS)
		@sSolutionFailCountFm			INT = 0,				-- 方案不逹標次數 
		@sSolutionFailCountTo			INT = 0,				-- 方案不逹標次數
		@sIOUDateFm						DATE = NULL,			-- 借貸日期(過期) -- added on 17/11/2020
		@sIOUDateTo						DATE = NULL,			-- 借貸日期(過期) -- added on 17/11/2020
		@sOverdueDateFm					DATE = NULL,			-- 過期日期	-- added on 17/11/2020
		@sOverdueDateTo					DATE = NULL,			-- 過期日期	-- added on 17/11/2020

		-- 批額
		@sCreditAmountFm				NUMERIC(18,4) = 0,		-- 批額金額
		@sCreditAmountTo				NUMERIC(18,4) = 0,		-- 批額金額
		@sCreditDateFm					DATE = NULL,			-- 批額日期
		@sCreditDateTo					DATE = NULL,			-- 批額日期
		@sNoReturnDaysFm				INT = 0,				-- 無還款天數
		@sNoReturnDaysTo				INT = 0,				-- 無還款天數
		@sDisconnectDaysFm				INT = 0,				-- 失聯天數 
		@sDisconnectDaysTo				INT = 0,				-- 失聯天數
		-- 過期
		@sOverdueAmtFm					NUMERIC(18,4) = 0,		-- 過期金額數
		@sOverdueAmtTo					NUMERIC(18,4) = 0,		-- 過期金額數
		@sDayPassedFm					INT = 0,				-- 過期天數
		@sDayPassedTo					INT = 0,				-- 過期天數
		@sLitigateDateFm				DATE = NULL,			-- 訴訟日期
		@sLitigateDateTo				DATE = NULL,			-- 訴訟日期
		@sAssetDateFm					DATE = NULL,			-- 資產處置日期
		@sAssetDateTo					DATE = NULL,			-- 資產處置日期
		@sHavePenaltyRecord				VARCHAR(1) = '',		-- 免息記錄: ' ' 所有 / Y 有 / N 無
		@sHaveSpecCommRecord			VARCHAR(1) = '',		-- 特批佣金差記錄: ' ' 所有 / Y 有 / N 無
		@sHaveBoss						VARCHAR(1) = '',		-- 幕後老闆: ' ' 所有 / Y 有 / N 無
		@sIsUploadAsset					VARCHAR(1) = '',		-- 已上載資產: ' ' 所有 / Y 有 / N 無
		@sIsUploadContract				VARCHAR(1) = '',		-- 已上載合同: ' ' 所有 / Y 有 / N 無
		@sIsUploadFile					VARCHAR(1) = '',		-- 已上載文件: ' ' 所有 / Y 有 / N 無
		@sBorrower						NVARCHAR(100) = '',		-- 搜尋借款人
		@sFollowStatus					CHAR(1), 				-- 待跟進狀態 'W' 待跟進 / '' 無
		@sCustName						NVARCHAR(50) = ''		-- 搜尋場面客人 -- added on 17/11/2020

	DECLARE
		@sFilterJson			NVARCHAR(MAX) = ISNULL(@pFilterJson, ''),
		@sNow					DATETIME2(7),
		@sCageRollYearMth		VARCHAR(6),
		@sAgentCount			INT,
		@sShowLog				CHAR(1) = 'N'


	/*
		Step
		1.  Agent List
		2.  跟進人
		3.  地區, 省份, 戶口類型		
		4.  幕後老闆
		5.  IOU + Penalty
		6.  無簽碼戶口		
		7.  只有利息戶口
		8.  壊賬, HOLD佣, 股本, 月息, 凍卡, 過期天數, 過期金額數, 凍結數
		9.  標籤
		10. 聯絡方式, 接聽狀態, 約見狀態, 約見狀態, 聯絡日期, 需跟進日期, 無跟進天數, 約見日期, 方案, 方案到期, 訴訟日期, 資產處置日期
		11. 約見次數
		12. 免息記錄, 特批佣金差記錄
		13. 通報日期
		14. 無通報天數
		15. 方案不逹標次數, 失聯天數
		16. 無還款天數
		17. 批額日期, 批額金額
		18. 已上載資產, 已上載合同, 已上載文件
		19. 搜尋借款人
		20. 待跟進狀態
		21. 搜尋場面客人
		22. 借貸日期, 過期日期
	*/


	IF (@sFilterJson <> '') BEGIN
		SELECT 
			-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
			@sCountryRID = ISNULL(CountryRID, ''),
			@sCountryDtlRID = ISNULL(CountryDtlRID, ''),
			@sShowType = ISNULL(ShowType, 'N'),
			@sShowIdentity = ISNULL(ShowIdentity, 'L'),
			@sAgentType = ISNULL(AgentType, ''),
			@sHaveFollower = ISNULL(HaveFollower, ''),

			-- ***進階
			@sShowBadDebt = ISNULL(ShowBadDebt, ''),
			@sFreezeAmt = ISNULL(FreezeAmt, ''),
			@sShowHoldComm = ISNULL(ShowHoldComm, ''),
			@sShowShare = ISNULL(ShowShare, ''),
			@sShowMthInterest = ISNULL(ShowMthInterest, ''),
			@sShowHoldStore = ISNULL(ShowHoldStore, ''),
			@sShowInterestOnly = ISNULL(ShowInterestOnly, ''),
			@sIsNoIOU = ISNULL(IsNoIOU, ''),
			@sLabel = ISNULL(Label, ''),
			@sContactDateFm = ContactDateFm,
			@sContactDateTo = ContactDateTo,
			@sContactType = ISNULL(ContactType, ''),
			@sResponseStatus = ISNULL(ResponseStatus, ''),
			@sFollowDateFm = FollowDateFm,
			@sFollowDateTo = FollowDateTo,
			@sNoFollowDaysFm = ISNULL(NoFollowDaysFm, 0),
			@sNoFollowDaysTo = ISNULL(NoFollowDaysTo, 0),
			-- 通報
			@sNoticeDateFm = NoticeDateFm,
			@sNoticeDateTo = NoticeDateTo,
			@sNoNoticeDaysFm = ISNULL(NoNoticeDaysFm, 0),
			@sNoNoticeDaysTo = ISNULL(NoNoticeDaysTo, 0),
			-- 約見
			@sAppointmentStatus = ISNULL(AppointmentStatus, ''),
			@sAppointmentDateFm = AppointmentDateFm,
			@sAppointmentDateTo = AppointmentDateTo,
			@sAppointmentCountFm = ISNULL(AppointmentCountFm, 0),
			@sAppointmentCountTo = ISNULL(AppointmentCountTo, 0),
			-- 方案
			@sHavePlan = ISNULL(HavePlan, ''),
			@sSolutionExpDateFm = SolutionExpDateFm,
			@sSolutionExpDateTo = SolutionExpDateTo,
			@sSolutionStatus = ISNULL(SolutionStatus, ''),
			@sSolutionFailCountFm = ISNULL(SolutionFailCountFm, 0),
			@sSolutionFailCountTo = ISNULL(SolutionFailCountTo, 0),
			@sIOUDateFm		= IOUDateFm,  -- added on 17/11/2020
			@sIOUDateTo		= IOUDateTo,  -- added on 17/11/2020
			@sOverdueDateFm	= OverdueDateFm,  -- added on 17/11/2020
			@sOverdueDateTo = OverdueDateTo,  -- added on 17/11/2020

			-- 批額
			@sCreditAmountFm = ISNULL(CreditAmountFm, 0),
			@sCreditAmountTo = ISNULL(CreditAmountTo, 0),
			@sCreditDateFm = CreditDateFm,
			@sCreditDateTo = CreditDateTo,
			@sNoReturnDaysFm = ISNULL(NoReturnDaysFm, 0),
			@sNoReturnDaysTo = ISNULL(NoReturnDaysTo, 0),
			@sDisconnectDaysFm = ISNULL(DisconnectDaysFm, 0),
			@sDisconnectDaysTo = ISNULL(DisconnectDaysTo, 0),
			-- 過期
			@sOverdueAmtFm = ISNULL(OverdueAmtFm, 0),
			@sOverdueAmtTo = ISNULL(OverdueAmtTo, 0),
			@sDayPassedFm = ISNULL(DayPassedFm, 0),
			@sDayPassedTo = ISNULL(DayPassedTo, 0),
			@sLitigateDateFm = LitigateDateFm,
			@sLitigateDateTo = LitigateDateTo,
			@sAssetDateFm = AssetDateFm,
			@sAssetDateTo = AssetDateTo,
			@sHavePenaltyRecord = ISNULL(HavePenaltyRecord, ''),
			@sHaveSpecCommRecord = ISNULL(HaveSpecCommRecord, ''),
			@sHaveBoss = ISNULL(HaveBoss, ''),
			@sIsUploadAsset = ISNULL(IsUploadAsset, ''),
			@sIsUploadContract = ISNULL(IsUploadContract, ''),
			@sIsUploadFile = ISNULL(IsUploadFile, ''),
			@sBorrower = ISNULL(Borrower, ''),
			@sFollowStatus = ISNULL(FollowStatus, ''),
			@sCustName = ISNULL(CustName, ''),  -- added on 17/11/2020
			@sShowLog = ISNULL(ShowLog, @sShowLog)
		FROM OPENJSON(@sFilterJson) 
		WITH (			 	  
			-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			CountryRID				VARCHAR(14)		'$.CountryRID', 	
			CountryDtlRID			VARCHAR(14)		'$.CountryDtlRID', 	
			ShowType				VARCHAR(2)		'$.ShowType', 	
			ShowIdentity			VARCHAR(1)		'$.ShowIdentity', 	
			AgentType				VARCHAR(15)		'$.AgentType', 	
			HaveFollower			VARCHAR(20)		'$.HaveFollower',
		
			-- ***進階
			ShowBadDebt				VARCHAR(1)		'$.ShowBadDebt', 
			FreezeAmt				VARCHAR(1)		'$.FreezeAmt', 
			ShowHoldComm			VARCHAR(1)		'$.ShowHoldComm', 
			ShowShare				VARCHAR(1)		'$.ShowShare', 
			ShowMthInterest			VARCHAR(1)		'$.ShowMthInterest', 
			ShowHoldStore			VARCHAR(1)		'$.ShowHoldStore', 
			ShowInterestOnly		VARCHAR(1)		'$.ShowInterestOnly', 
			IsNoIOU					VARCHAR(1)		'$.IsNoIOU', 
			Label					VARCHAR(1000)	'$.Label', 
			ContactDateFm			DATE			'$.ContactDateFm', 
			ContactDateTo			DATE			'$.ContactDateTo', 
			ContactType				VARCHAR(30)		'$.ContactType', 
			ResponseStatus			VARCHAR(30)		'$.ResponseStatus', 
			FollowDateFm			DATE			'$.FollowDateFm', 
			FollowDateTo			DATE			'$.FollowDateTo', 
			NoFollowDaysFm			INT				'$.NoFollowDaysFm', 
			NoFollowDaysTo			INT				'$.NoFollowDaysTo', 
		
			-- 通報
			NoticeDateFm			DATE			'$.NoticeDateFm', 
			NoticeDateTo			DATE			'$.NoticeDateTo', 
			NoNoticeDaysFm			INT				'$.NoNoticeDaysFm', 
			NoNoticeDaysTo			INT				'$.NoNoticeDaysTo', 
		
			-- 約見
			AppointmentStatus		VARCHAR(30)		'$.AppointmentStatus', 
			AppointmentDateFm		DATE			'$.AppointmentDateFm', 
			AppointmentDateTo		DATE			'$.AppointmentDateTo', 
			AppointmentCountFm		INT				'$.AppointmentCountFm', 
			AppointmentCountTo		INT				'$.AppointmentCountTo', 
		
			-- 方案
			HavePlan				VARCHAR(1)		'$.HavePlan', 
			SolutionExpDateFm		DATE			'$.SolutionExpDateFm', 
			SolutionExpDateTo		DATE			'$.SolutionExpDateTo', 
			SolutionStatus			VARCHAR(30)		'$.SolutionStatus', 
			SolutionFailCountFm		INT				'$.SolutionFailCountFm', 
			SolutionFailCountTo		INT				'$.SolutionFailCountTo', 
			IOUDateFm				DATE			'$.IOUDateFm', -- added on 17/11/2020
			IOUDateTo				DATE			'$.IOUDateTo',	-- added on 17/11/2020
			OverdueDateFm			DATE			'$.OverdueDateFm',	-- added on 17/11/2020
			OverdueDateTo			DATE			'$.OverdueDateTo',	-- added on 17/11/2020
		
			-- 批額
			CreditAmountFm			NUMERIC(18,4)	'$.CreditAmountFm', 
			CreditAmountTo			NUMERIC(18,4)	'$.CreditAmountTo', 
			CreditDateFm			DATE			'$.CreditDateFm', 
			CreditDateTo			DATE			'$.CreditDateTo', 
		
			NoReturnDaysFm			INT				'$.NoReturnDaysFm', 
			NoReturnDaysTo			INT				'$.NoReturnDaysTo', 
			DisconnectDaysFm		INT				'$.DisconnectDaysFm', 
			DisconnectDaysTo		INT				'$.DisconnectDaysTo', 
		
			-- 過期
			OverdueAmtFm			NUMERIC(18,4)	'$.OverdueAmtFm', 
			OverdueAmtTo			NUMERIC(18,4)	'$.OverdueAmtTo', 
			DayPassedFm				INT				'$.DayPassedFm', 
			DayPassedTo				INT				'$.DayPassedTo', 
		
			LitigateDateFm			DATE			'$.LitigateDateFm', 
			LitigateDateTo			DATE			'$.LitigateDateTo', 
			AssetDateFm				DATE			'$.AssetDateFm', 
			AssetDateTo				DATE			'$.AssetDateTo', 
		
			HavePenaltyRecord		VARCHAR(1)		'$.HavePenaltyRecord', 
			HaveSpecCommRecord		VARCHAR(1)		'$.HaveSpecCommRecord', 
			HaveBoss				VARCHAR(1)		'$.HaveBoss', 
			IsUploadAsset			VARCHAR(1)		'$.IsUploadAsset', 
			IsUploadContract		VARCHAR(1)		'$.IsUploadContract', 
			IsUploadFile			VARCHAR(1)		'$.IsUploadFile', 
			Borrower				NVARCHAR(100)	'$.Borrower',
			FollowStatus			VARCHAR(1)		'$.FollowStatus',
			CustName				NVARCHAR(50)	'$.CustName',  -- added on 17/11/2020
			ShowLog					VARCHAR(1)		'$.ShowLog'
		);
	END
	
	SET @sNow = dbo.fnUTC8Now();
	SET @sCageRollYearMth = CONVERT(VARCHAR(6), DATEADD(DAY, 1, @sNow), 112);

	----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------
	CREATE TABLE #sExcludeLineGrp_Filter (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	CREATE TABLE #sAgentGrouping_Filter (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL,
		wAgentLevel			INT
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping_Filter(wAgentCodeIn)
		
	CREATE TABLE #sTmpAgentFilterList_Filter (
		wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
		wAgentLevel			INT,
		wIsShareGrp			CHAR(1),
		wType				VARCHAR(50),
	)

	CREATE TABLE #sAgentFilterList_Filter (
		AgentCodeIn			VARCHAR(14) PRIMARY KEY NOT NULL
	)

	CREATE TABLE #sTmpCurrRate_Filter (
		CurrCode			VARCHAR(3),
		ToCurrCode			VARCHAR(3),
		FxRate				NUMERIC(12, 6),
		RateType			VARCHAR(1)
	)

	--用於查找代理的過濾條件 用於替代cteCapitalAgentListAll
	CREATE TABLE #sCapitalAgentView_Filter (
		wAgentCodeIn varchar(14)
	)

	--用於查詢股東
	CREATE TABLE #sShareAgentView_Filter (
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sResult_IOU_Filter (
		wAgentCodeIn			VARCHAR(14),
		wAmountHKD				NUMERIC(18,4),
		wOverdueHKD				NUMERIC(18,4),
		wAlmostDueHKD			NUMERIC(18,4),
		wFreezeAmtHKD			NUMERIC(18,4),
        wActualOverdueAmtHKD	NUMERIC(18, 4) DEFAULT 0,
		wDayPassed				INT,
		wIOUCount				INT,
		wOverdueCount			INT,
		wIsHoldComm				CHAR(1) NOT NULL DEFAULT 'N',
		wIsShare				CHAR(1) NOT NULL DEFAULT 'N',
		wIsMthInterest			CHAR(1) NOT NULL DEFAULT 'N',
		wIsHoldStore			CHAR(1) NOT NULL DEFAULT 'N'
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU_Filter(wAgentCodeIn)

	CREATE TABLE #sResult_Penalty_Filter (
		wAgentCodeIn			VARCHAR(14),
		wIOUPenalty				NUMERIC(18,4),	
		wIOUPenaltyHKD			NUMERIC(18,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty_Filter(wAgentCodeIn)

	CREATE TABLE #sTmpFollowDnAgentList_Filter (
		AgentCodeIn			VARCHAR(14),
		LvlAgentCodeIn		VARCHAR(14)
	)
	
	IF (@sShowLog = 'Y')
	BEGIN
		PRINT 'Start ' +CAST (sysdatetime() AS VARCHAR)
	END

	--2018-05-21 OP#18507, 信貸監控V2匯率問題，Marker和Credit 都要用HKD兌其他貨幣的匯率
	INSERT INTO #sTmpCurrRate_Filter (CurrCode, ToCurrCode, FxRate, RateType)
	SELECT 
		wToCurr,
		wCurr,           
        1/ ISNULL(wFxRate, 1),
        'D'            
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sNow)

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp_Filter(wLineGrp)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	IF (@sShowLog = 'Y')
	BEGIN		
		PRINT '1 Start. ' + CAST(sysdatetime() AS VARCHAR)
	END

	-- 先用戶口號碼, 分類, 身份去Filter Agent
	INSERT INTO #sTmpAgentFilterList_Filter(wAgentCodeIn, wAgentLevel, wIsShareGrp, wType) 
	SELECT 
		ma.wAgentCodeIn, 
		ma.wAgentLevel,
		ma.wIsShareGrp,
		ma.wType
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN #sExcludeLineGrp_Filter lg 
		ON ma.wLineGrp = lg.wLineGrp
	WHERE 
		ma.wAgentLevel != 1		
		AND (lg.wLineGrp IS NULL
			OR (ma.wLineGrp = 'O' AND ma.wShareGrp = 'OJ'))
		AND ma.wType = 'AGENT'
		AND 
		(
			@sShowType != 'D' 
			OR (@sShowType = 'D' AND ISNULL(wIsDirectCreditAcc, 'N') = 'Y')
			OR (@sShowType = 'SD' AND ISNULL(ma.wLvl2CreditContractNo, '') <> '')
			)


	;WITH cteCapitalAgent AS ( 
		SELECT 
			DISTINCT 
			mab.wAgentCodeIn 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
		)
	,cteCapitalAgentListAll AS (
		SELECT 
			DISTINCT
			mal.wAgentCodeIn
		FROM RollsMary.dbo.mAgentLevel mal
		INNER JOIN cteCapitalAgent ca
			ON ca.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE 
			ca.wAgentCodeIn IS NOT NULL
			AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCageRollYearMth)
		)	
	INSERT INTO	#sCapitalAgentView_Filter
	SELECT wAgentCodeIn 
	FROM cteCapitalAgentListAll;


	;WITH cteShareAgentLst AS (
		SELECT 
			DISTINCT mab.wAgentCodeIn 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
	)			
	INSERT INTO #sShareAgentView_Filter (wAgentCodeIn, wLvlAgentCodeIn)
	SELECT 
		mal.wAgentCodeIn, 
		mal.wLvlAgentCodeIn
	FROM RollsMary.dbo.mAgentLevel mal
	INNER JOIN cteShareAgentLst csal
		ON csal.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE 
		mal.wExpireYearMth = '';


	-- 1.直接信貸 + 代理/股東線/全部  [有戶口/沒戶口] 
	IF @sShowType = 'D' BEGIN
		----直接授信 = 自己加非直接授信下線 ----------------------------------------		
		IF @sAgentCodeIn = '' BEGIN
		-- 1.1 直接信貸 + 代理/股東線/全部  【沒戶口】
			INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
			SELECT * FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList('', 'Y') f WHERE f.wAgentLevel >= 3
		END
		ELSE 
		BEGIN 
			INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
			SELECT * FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn, 'Y') f WHERE f.wLvlAgentCodeIn = @sAgentCodeIn
		END 

		IF (@sShowIdentity = 'A')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping_Filter sagf
			LEFT JOIN #sShareAgentView_Filter ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NOT NULL
		END
		ELSE IF (@sShowIdentity = 'S')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping_Filter sagf
			LEFT JOIN #sShareAgentView_Filter ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NULL
		END
	END
	ELSE -- 1.二級授信 + 代理/股東線/全部  [有戶口/沒戶口] 
	IF @sShowType = 'SD' BEGIN
		----二級授信 = 自己加非直接授信下線 ----------------------------------------		
		IF @sAgentCodeIn = '' BEGIN
		-- 1.1 二級授信 + 代理/股東線/全部  【沒戶口】
			;WITH cteDirectAgent AS (
			SELECT
				a.wAgentCodeIn, 
				a.wAgentLevel
			FROM RollsMary.dbo.mAgent a
			INNER JOIN #sTmpAgentFilterList_Filter fil 
				ON a.wAgentCodeIn = fil.wAgentCodeIn 
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' 
				AND a.wAgentLevel > 2 
				AND a.wType = 'AGENT' 
				AND ISNULL(a.wLvl2CreditContractNo, '') <> ''
				AND a.wStatus <> 'T'
			),
			cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, 
					MAX(dc.wAgentLevel) AS wDirectCreditAgentLevel
				FROM RollsMary.dbo.mAgentLevel al 
				INNER JOIN cteDirectAgent dc 
					ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)
			INSERT INTO	#sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				DISTINCT
				dcal.wAgentCodeIn, 
				al.wLvlAgentCodeIn
			FROM cteDirectCreditLevel dcal
			INNER JOIN RollsMary.dbo.mAgentLevel al 
				ON al.wAgentCodeIn = dcal.wAgentCodeIn 
				AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
			WHERE
				al.wExpireYearMth = ''
			GROUP BY
				dcal.wAgentCodeIn, 
				al.wLvlAgentCodeIn
		END
		ELSE 
		BEGIN
			--- 1.2 二級授信 + 代理/股東線/全部 + 戶口   															   
			;WITH cteDirectAgent AS (
				SELECT
					al.wAgentCodeIn, 
					MAX(filDirectCredit.wAgentLevel) AS wAgentLevel
				FROM RollsMary.dbo.mAgentLevel al
				INNER JOIN #sTmpAgentFilterList_Filter filDirectCredit 
					ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
				INNER JOIN Rollsmary.dbo.mAgent ma
					ON ma.wAgentCodeIn = al.wAgentCodeIn
				WHERE
					al.wExpireYearMth = '' 
					AND	al.wLvlAgentCodeIn = @sAgentCodeIn
					AND ISNULL(ma.wLvl2CreditContractNo, '') <> ''
					AND ma.wStatus <> 'T'
				GROUP BY
					al.wAgentCodeIn
			), cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, 
					MAX(dc.wAgentLevel) AS wDirectCreditAgentLevel
				FROM RollsMary.dbo.mAgentLevel al 
				INNER JOIN cteDirectAgent dc 
					ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)
			INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				DISTINCT
				dcal.wAgentCodeIn, 
				al.wLvlAgentCodeIn AS wLvlDirectCreditAgentCodeIn
			FROM cteDirectCreditLevel dcal			
			INNER JOIN RollsMary.dbo.mAgentLevel al 
				ON al.wAgentCodeIn = dcal.wAgentCodeIn 
				AND al.wAgentLevel = dcal.wDirectCreditAgentLevel		
			WHERE
				al.wExpireYearMth = ''
			GROUP BY
				dcal.wAgentCodeIn, 
				al.wLvlAgentCodeIn
		END
		
		IF (@sShowIdentity = 'A')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping_Filter sagf
			LEFT JOIN #sShareAgentView_Filter ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NOT NULL
		END
		ELSE IF (@sShowIdentity = 'S')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping_Filter sagf
			LEFT JOIN #sShareAgentView_Filter ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NULL
		END 
	END
	-- 2. 全部 + 單一/包下線, 戶口 + 代理/股東線/全部 + 單一/包下線  
	---即，A.查詢"全部"; B.當填寫戶口時, 身份按"全部"查詢;  
	ELSE IF @sShowIdentity = 'L'
	BEGIN	
		--- 2.1 全部 + 單一,  戶口 + 代理/股東線/全部 + 單一
		--  (即  單一(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則不包含下線) )
		IF @sShowType='N' --全部+單一
		BEGIN
			INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				DISTINCT
				al.wAgentCodeIn, 
				al.wAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel al
			LEFT JOIN #sTmpAgentFilterList_Filter filDirectCredit 
				ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
				AND filDirectCredit.wAgentCodeIn IS NOT NULL
				AND (@sAgentCodeIn = '' OR al.wAgentCodeIn = @sAgentCodeIn)
			GROUP BY
				al.wAgentCodeIn, 
				al.wAgentCodeIn
			ORDER BY
				al.wAgentCodeIn
		END				
		------ 2.2 全部 + 包下線, 戶口 + 包下線 ----------------------------------------
		ELSE IF @sShowType='Y' --包下線			--全部+下線(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則包含下線) 
		BEGIN 
			-- When 'Y', @pAgentCodeIn Exists => mAgentLevel, else => All Agent
		    ----2.2.1 全部 + 包下線   = 自己連下線獨立顯示
			IF @sAgentCodeIn = '' 
			BEGIN
				INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					DISTINCT
					a.wAgentCodeIn, 
					a.wAgentCodeIn
				FROM RollsMary.dbo.mAgent a
				INNER JOIN #sTmpAgentFilterList_Filter fil 
					ON a.wAgentCodeIn = fil.wAgentCodeIn
				WHERE
					ISNULL(a.wIsShareGrp, 'N') != 'Y' 
					AND a.wAgentLevel > 2 
					AND a.wType = 'AGENT' 
					AND a.wStatus = 'A'

			END
			ELSE 
			BEGIN 
				-- 2.2.2戶口 + 包下線		
				INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					DISTINCT
					al.wAgentCodeIn, al.wAgentCodeIn
				FROM RollsMary.dbo.mAgentLevel al
				INNER JOIN #sTmpAgentFilterList_Filter filDirectCredit 
					ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
				WHERE
					al.wExpireYearMth = '' 
					AND	al.wLvlAgentCodeIn = @sAgentCodeIn
				GROUP BY
					al.wAgentCodeIn
			END			
		END
	END
	--3. 代理/股東 + 單一/包下線 [沒填戶口]
	ELSE BEGIN
		/*
		  備註:以下情況為"不查詢戶口":
		  -- 代理+單一 = 代理+包下線
		  -- 股東+單一 = 股東+包下線
		*/
		---	3.1 代理 + 單一/包下線-------------------------------------------------------------
		IF (@sShowIdentity = 'A' AND @sShowType IN ('N', 'Y'))  --代理+單一(有戶口顯示單個代理,沒戶口:顯示所有代理)
		BEGIN
			INSERT INTO #sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel mal
			INNER JOIN #sTmpAgentFilterList_Filter filDirectCredit 
				ON mal.wAgentCodeIn = filDirectCredit.wAgentCodeIn		
			LEFT JOIN #sCapitalAgentView_Filter ca
				ON ca.wAgentCodeIn = mal.wAgentCodeIn
			WHERE 
				ca.wAgentCodeIn IS NULL
				AND mal.wExpireYearMth = ''
				AND (@sAgentCodeIn = ''
					OR (mal.wAgentCodeIn = @sAgentCodeIn AND @sShowType = 'N')
					OR (mal.wLvlAgentCodeIn = @sAgentCodeIn AND @sShowType = 'Y'))
		END
																								
		-----3.2 股東線 + 單一/包下線--------------------------------------------------------------
		ELSE IF (@sShowIdentity = 'S' AND @sShowType IN ('N', 'Y')) --股東+單一:有戶口顯示單個股東,沒戶口顯示所有股東
		BEGIN
			-- 股東線 = 尚有股本的股東線+連下線戶口
			-- 股東+包含下線:有戶口顯示該股東及其下線,沒戶口顯示所有股東		
			INSERT INTO	#sAgentGrouping_Filter (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM #sShareAgentView_Filter mal
			INNER JOIN #sTmpAgentFilterList_Filter filDirectCredit 
				ON mal.wAgentCodeIn = filDirectCredit.wAgentCodeIn
			WHERE 
				(@sAgentCodeIn = ''
				OR (mal.wAgentCodeIn = @sAgentCodeIn AND @sShowType = 'N')
				OR (mal.wLvlAgentCodeIn = @sAgentCodeIn AND @sShowType = 'Y'))
		END												
	END


	IF @sShowType IN ('D', 'SD') BEGIN
		INSERT INTO #sAgentFilterList_Filter
		SELECT DISTINCT wLvlAgentCodeIn FROM #sAgentGrouping_Filter 
	END
	ELSE
	BEGIN
		INSERT INTO #sAgentFilterList_Filter
		SELECT DISTINCT wAgentCodeIn FROM #sAgentGrouping_Filter
	END


	IF (@sShowLog = 'Y')
	BEGIN
		SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
		PRINT '1 End. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
	END


	-- step 2 跟進人
	IF @sHaveFollower <> '' 
	BEGIN
		;WITH cteCreditFollowList AS (
			SELECT 
				DISTINCT
				af.AgentCodeIn,
				afd.UsrRid
			FROM dbo.AgentFollow af		
			INNER JOIN RollsMary.dbo.mDepartment md
				ON md.wUserLineGrp = ''
				AND md.wCode = 'CENTRALCREDIT'
				AND af.DeptRid = md.RowID
			INNER JOIN dbo.AgentFollowDtl afd
				ON afd.AgentFollowRid = af.OrgRID
				AND afd.YearMth = ''
				AND afd.[Status] = 'A'
				AND afd.IsMainInCharge = 'Y'	
			WHERE 
				af.YearMth = ''
				AND af.[Status] = 'A'
		),
		cteTmpAgentLst AS (
			SELECT 
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN cteCreditFollowList ccf
				ON safl.AgentCodeIn = ccf.AgentCodeIn
			WHERE
				(@sHaveFollower = ''
				OR (@sHaveFollower = 'N' AND ccf.AgentCodeIn IS NULL)
				OR @sHaveFollower = CAST(ccf.UsrRid AS VARCHAR(14)))
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sHaveFollower <> '' AND @sHaveFollower <> 'N' AND @sHaveFollower <> 'N') BEGIN
			-- 拎佢地既下線
			INSERT INTO #sTmpFollowDnAgentList_Filter
			(
			    AgentCodeIn,
			    LvlAgentCodeIn
			)
			SELECT 
				mal.wAgentCodeIn,
				mal.wLvlAgentCodeIn
			FROM #sAgentFilterList_Filter sfal
			INNER JOIN Rollsmary.dbo.mAgentLevel mal
				ON sfal.AgentCodeIn = mal.wLvlAgentCodeIn
				AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
				AND mal.wExpireYearMth = ''

			-- Del有跟進人既Agent
			;WITH cteDnFollowedAgent AS (
				SELECT af.AgentCodeIn
				FROM dbo.AgentFollow af	
				INNER JOIN RollsMary.dbo.mDepartment md
					ON md.wUserLineGrp = ''
					AND md.wCode = 'CENTRALCREDIT'
					AND af.DeptRid = md.RowID
				INNER JOIN dbo.AgentFollowDtl afd
					ON afd.AgentFollowRid = af.OrgRID
					AND afd.YearMth = ''
					AND afd.[Status] = 'A'
					AND afd.IsMainInCharge = 'Y'
				INNER JOIN #sTmpFollowDnAgentList_Filter stfdal
					ON stfdal.AgentCodeIn = af.AgentCodeIn
			)			
			DELETE stfdal
			FROM #sTmpFollowDnAgentList_Filter stfdal
			INNER JOIN cteDnFollowedAgent cdf
				ON cdf.AgentCodeIn = stfdal.AgentCodeIn

			-- 加入自己跟進既線頭的下線
			INSERT INTO #sAgentFilterList_Filter
			(
			    AgentCodeIn
			)
			SELECT DISTINCT stfdal.AgentCodeIn
			FROM #sTmpFollowDnAgentList_Filter stfdal
		END

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '2. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END  

	-- step 3 地區, 省份, 戶口類型
	IF 
		@sCountryRID <> ''
		OR @sCountryDtlRID <> ''
		OR @sAgentType <> ''
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn 
			FROM #sAgentFilterList_Filter safl
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = safl.AgentCodeIn
			INNER JOIN RollsMary.dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mCountry mc
				ON ma.wNationality = mc.wCountryCode
			WHERE 
				(CAST(mc.RowID AS VARCHAR(14)) = @sCountryRID OR @sCountryRID = '') -- 地區
				AND (mae.wProvinceCode = @sCountryDtlRID OR @sCountryDtlRID = '') -- 省份
				AND (@sAgentType = '' OR ma.wType = @sAgentType) -- 戶口類型
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '3. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END
		

	-- step 4 幕後老闆
	IF @sHaveBoss <> ''
	BEGIN		
		;WITH cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN RollsMary.dbo.mAgent ma
				ON safl.AgentCodeIn = ma.wUpLvlAgentCodeIn
				AND ma.wStatus = 'A'
				AND ma.wType = 'AUTH'
				AND ma.wAuthIdentity = 'BOSS'
			WHERE
				(@sHaveBoss = 'Y' AND ma.wAgentCodeIn IS NOT NULL)
				OR (@sHaveBoss = 'N' AND ma.wAgentCodeIn IS NULL)
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '4. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END

	-- step 5 IOU + Penalty
	IF (@sShowLog = 'Y')
	BEGIN
		SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
		PRINT '5 Start. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
	END
	----------------------------------------------------------------------------

	;WITH cteAgentGrouping AS (  ---此處過濾重複的股東單號	
		SELECT 
			DISTINCT 
			wAgentCodeIn,
			CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END AS wLvlAgentCodeIn
		FROM #sAgentGrouping_Filter fil			
	), cteIOUList AS (
		SELECT 
			wAgentCodeIn = CASE WHEN @sShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(0, 0) - 2
							AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(0, 0) THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed = CASE WHEN miou.wMType IN ('Y','F')
							THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							END
			,miou.wOverdue
			,miou.wRollSource
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN #sExcludeLineGrp_Filter filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN cteAgentGrouping fil 
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sTmpCurrRate_Filter scr 
			ON miou.wCurrCode = scr.CurrCode		
		WHERE 
			miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R'))
				OR (ma.wLineGrp = 'O' AND ma.wShareGrp = 'OJ'))
			AND miou.wMType <> 'CH'
			AND (@sShowHoldComm = '' OR (CASE WHEN miou.wRollSource = 'HOLD_COMM' THEN 'Y' ELSE 'N' END = @sShowHoldComm)) -- HOLD佣
			AND (@sShowShare = '' OR (CASE WHEN miou.wRollSource IN ('CAPITAL', 'CAPITAL_M') THEN 'Y' ELSE 'N' END = @sShowShare)) -- 股本
			AND (@sShowMthInterest = '' OR (CASE WHEN miou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'Y' ELSE 'N' END = @sShowMthInterest)) -- 月息
			AND (@sShowHoldStore = '' OR (CASE WHEN miou.wRollSource = 'HOLD_STORE' THEN 'Y' ELSE 'N' END = @sShowHoldStore)) -- 凍卡
	),
	cteIOUALL AS (			
		SELECT 
			cil.wAgentCodeIn
			,wAmountHKD = SUM(cil.wAmountHKD)
			,wOverdueHKD = SUM(cil.wOverdueHKD)
			,wAlmostDueHKD = SUM(cil.wAlmostDueHKD)
			,wFreezeAmtHKD = SUM(cil.wFreezeAmtHKD)
			,wDayPassed = MAX(cil.wDayPassed)
			,wIOUCount = COUNT(*) 
			,wOverdueCount = COUNT(case when cil.wOverdue = 'Y' then 1 else null end)
			,wHoldCommCount = SUM(CASE WHEN cil.wRollSource = 'HOLD_COMM' THEN 1 ELSE 0 end)
			,wShareCount = SUM(CASE WHEN cil.wRollSource IN ('CAPITAL', 'CAPITAL_M') THEN 1 ELSE 0 end)
			,wMthInterestCount = SUM(CASE WHEN cil.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 1 ELSE 0 end)
			,wHoldStoreCount = SUM(CASE WHEN cil.wRollSource = 'HOLD_STORE' THEN 1 ELSE 0 end)
		FROM 
			cteIOUList cil
		GROUP BY 
			cil.wAgentCodeIn		
	)
	INSERT INTO #sResult_IOU_Filter
	( 
		wAgentCodeIn,
		wAmountHKD,
		wOverdueHKD,
		wAlmostDueHKD,
		wFreezeAmtHKD,
		wActualOverdueAmtHKD, 
		wDayPassed,
		wIOUCount,
		wOverdueCount,
		wIsHoldComm,
		wIsShare,
		wIsMthInterest,
		wIsHoldStore
	)
	SELECT  
		iou.wAgentCodeIn,
		wAmountHKD				= SUM(wAmountHKD),
		wOverdueHKD				= SUM(wOverdueHKD),
		wAlmostDueHKD			= SUM(wAlmostDueHKD),
		wFreezeAmtHKD			= SUM(wFreezeAmtHKD),
		wActualOverdueAmtHKD	= SUM(wOverdueHKD - wFreezeAmtHKD),
		wDayPassed				= MAX(wDayPassed),
		wIOUCount				= SUM(wIOUCount),
		wOverdueCount			= SUM(wOverdueCount),
		wIsHoldComm				= MAX(CASE WHEN wHoldCommCount > 0 THEN 'Y' ELSE 'N' END),			-- HOLD佣
		wIsShare				= MAX(CASE WHEN wShareCount > 0 THEN 'Y' ELSE 'N' END),			-- 股本
		wIsMthInterest			= MAX(CASE WHEN wMthInterestCount > 0 THEN 'Y' ELSE 'N' END),			-- 月息
		wIsHoldStore			= MAX(CASE WHEN wHoldStoreCount > 0 THEN 'Y' ELSE 'N' END)			-- 凍卡
	FROM cteIOUALL iou
	GROUP BY iou.wAgentCodeIn
	ORDER BY iou.wAgentCodeIn
	

	-- step 6 無簽碼戶口	
	;WITH cteOutstandingAgentList AS ( -- 有M未還List
		SELECT 
			DISTINCT
			srif.wAgentCodeIn
		FROM #sAgentFilterList_Filter safl
		INNER JOIN #sResult_IOU_Filter srif
			ON safl.AgentCodeIn = srif.wAgentCodeIn
		WHERE 
			srif.wAmountHKD <> 0
	),
	cteTmpAgentLst AS (
		SELECT 
			DISTINCT
			safl.AgentCodeIn 
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteOutstandingAgentList coal
			ON coal.wAgentCodeIn = safl.AgentCodeIn
		WHERE
			(@sIsNoIOU = 'Y' AND coal.wAgentCodeIn IS NULL)
			OR (@sIsNoIOU = '' AND coal.wAgentCodeIn IS NOT NULL)
	)
	DELETE safl
	FROM #sAgentFilterList_Filter safl
	LEFT JOIN cteTmpAgentLst cta
		ON cta.AgentCodeIn = safl.AgentCodeIn
	WHERE
		cta.AgentCodeIn IS NULL

	IF (@sShowLog = 'Y')
	BEGIN
		SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
		PRINT '6. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
	END

	-- Get Penalty
	IF @sShowInterestOnly <> ''
	BEGIN
		;WITH cteAgentGrouping AS (    --此處過濾重複的股東單號
			SELECT 
				DISTINCT wAgentCodeIn,
				wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
			FROM #sAgentGrouping_Filter AS fil	
		),
		cteIOUPenaltyALL AS (
			SELECT 
        		wAgentCodeIn = fil.wLvlAgentCodeIn,
				wIOUPenalty = SUM(ISNULL(cip.wCurPenalty,0) - ISNULL(cip.wTotSettleAmt,0)),
				wIOUPenaltyHKD = SUM(ISNULL(cip.wCurPenaltyHKD,0)- ISNULL(cip.wTotSettleAmtHKD,0))
			FROM RollsMary.dbo.eIOUPenalty cip WITH (NOLOCK)
			INNER JOIN cteAgentGrouping fil 
				ON cip.wAgentCodeIn = fil.wAgentCodeIn
			WHERE 
        		cip.wActionType = '' 
				AND cip.wDisable_Current != 1 
				AND cip.wDisable_Permanent != 1 
				AND cip.wStatus = 'O'
				AND 
				(
					(ISNULL(cip.wCurPenalty,0) - ISNULL(cip.wTotSettleAmt,0)) > 1
					OR ISNULL(cip.wCurPenalty,0) - ISNULL(cip.wTotSettleAmt,0) < 0)
			GROUP BY
        		fil.wLvlAgentCodeIn
		)
		INSERT INTO #sResult_Penalty_Filter
		( 
			wAgentCodeIn,
			wIOUPenalty,
			wIOUPenaltyHKD
		)
		SELECT
			wAgentCodeIn,
			wIOUPenalty		= SUM(wIOUPenalty),
			wIOUPenaltyHKD	= SUM(wIOUPenaltyHKD)
		FROM 
			cteIOUPenaltyALL 
		GROUP BY 
			wAgentCodeIn	
		ORDER BY 
			wAgentCodeIn
	END
	IF (@sShowLog = 'Y')
	BEGIN
		SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
		PRINT '6 End. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
	END


	-- step 7 只有利息戶口
	IF @sShowInterestOnly <> ''
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN #sResult_IOU_Filter sri
				ON sri.wAgentCodeIn = safl.AgentCodeIn
			LEFT JOIN #sResult_Penalty_Filter srp
				ON srp.wAgentCodeIn = safl.AgentCodeIn
			WHERE
				(@sShowInterestOnly = 'Y' AND ISNULL(sri.wAmountHKD, 0) = 0 AND ISNULL(srp.wIOUPenaltyHKD, 0) > 0)
				OR (@sShowInterestOnly = 'N' AND ISNULL(sri.wAmountHKD, 0) > 0 AND ISNULL(srp.wIOUPenaltyHKD, 0) >= 0)
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '7. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END

	-- step 8 壊賬 
	--IF @sShowBadDebt <> '' OP #36058 預選增加不包壞帳 commented by Joe on 03 Jan. 2020
	--BEGIN
		;WITH cteBadDebtList AS (
			SELECT 
				DISTINCT
				saflf.AgentCodeIn,
				als.LabelCode
			FROM #sAgentFilterList_Filter saflf
			LEFT JOIN dbo.AgentLabelSnapshot als
				ON als.AgentCodeIn = saflf.AgentCodeIn
				AND als.LabelCode IN ('BADDEBT', 'CREDITBADDEBT')
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteBadDebtList cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			(@sShowBadDebt = ''  AND cta.LabelCode IS NOT NULL)
			OR (@sShowBadDebt = 'Y' AND cta.LabelCode NOT IN ('BADDEBT'))
			OR (@sShowBadDebt = 'C' AND cta.LabelCode NOT IN ('CREDITBADDEBT'))
			OR (@sShowBadDebt = 'A' AND cta.LabelCode IS NULL)

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '8. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	--END

	-- step 8 HOLD佣, 股本, 月息, 凍卡, 過期天數, 過期金額數, 凍結數
	IF 
		@sShowHoldComm <> '' 
		OR @sShowShare <> '' 
		OR @sShowMthInterest <> '' 
		OR @sShowHoldStore <> '' 
		OR (@sDayPassedFm <> 0 OR @sDayPassedTo <> 0) 
		OR (@sOverdueAmtFm <> 0 OR @sOverdueAmtTo <> 0)
		OR @sFreezeAmt <> ''
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn 
			FROM #sAgentFilterList_Filter safl
			INNER JOIN #sResult_IOU_Filter iou
				ON iou.wAgentCodeIn = safl.AgentCodeIn
			WHERE
				(@sShowHoldComm = '' OR (iou.wIsHoldComm = @sShowHoldComm AND iou.wAmountHKD > 0)) -- HOLD佣
				AND (@sShowShare = '' OR (iou.wIsShare = @sShowShare AND iou.wAmountHKD > 0)) -- 股本
				AND (@sShowMthInterest = '' OR (iou.wIsMthInterest = @sShowMthInterest AND iou.wAmountHKD > 0)) -- 月息
				AND (@sShowHoldStore = '' OR (iou.wIsHoldStore = @sShowHoldStore AND iou.wAmountHKD > 0)) -- 凍卡
				AND 
				( -- 過期天數
					(@sDayPassedFm = 0 AND @sDayPassedTo = 0)
					OR iou.wDayPassed BETWEEN @sDayPassedFm AND @sDayPassedTo)
				AND 
				( -- 過期金額數
					(@sOverdueAmtFm = 0 AND @sOverdueAmtTo = 0)
					OR iou.wOverdueHKD BETWEEN @sOverdueAmtFm AND @sOverdueAmtTo)
				AND 
				( -- 凍結數
					@sFreezeAmt IN ('', 'D') 
					OR @sFreezeAmt = 'O' AND iou.wFreezeAmtHKD > 0)
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '8. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 9 標籤
	IF @sLabel <> ''
	BEGIN
		;WITH cteLabelList AS (
			SELECT 
				fs.item AS LabelCode
			FROM dbo.fnSplit(@sLabel, ',') fs
		),
		cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn 
			FROM #sAgentFilterList_Filter safl
			INNER JOIN dbo.AgentLabelSnapshot als
				ON safl.AgentCodeIn = als.AgentCodeIn
			INNER JOIN cteLabelList cll
				ON cll.LabelCode = als.LabelCode
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '9. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END
		

	-- step 10. 聯絡方式, 接聽狀態, 約見狀態, 約見狀態, 聯絡日期, 需跟進日期, 無跟進天數, 約見日期, 方案, 方案到期, 訴訟日期, 資產處置日期
	-- GetLastCreditControlContact + CreditControlContactDtl
	IF 
		@sContactType <> ''
		OR @sResponseStatus <> ''
		OR @sAppointmentStatus <> ''
		OR @sSolutionStatus <> ''
		OR (@sContactDateFm IS NOT NULL OR @sContactDateTo IS NOT NULL)
		OR (@sFollowDateFm IS NOT NULL OR @sFollowDateTo IS NOT NULL)
		OR (@sNoFollowDaysFm <> 0 OR @sNoFollowDaysTo <> 0)
		OR (@sAppointmentDateFm IS NOT NULL OR @sAppointmentDateTo IS NOT NULL)
		OR @sHavePlan <> ''
		OR (@sSolutionExpDateFm IS NOT NULL OR @sSolutionExpDateTo IS NOT NULL)
		OR (@sLitigateDateFm IS NOT NULL OR @sLitigateDateTo IS NOT NULL)
		OR (@sAssetDateFm IS NOT NULL OR @sAssetDateTo IS NOT NULL)
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				safl.AgentCodeIn,
				ccc.ContactDate,
				ccc.ContactType,
				ccc.ResponseStatus,
				ccc.NextFollowDate,
				ccc.AppointmentStatus,
				ccc.AppointmentDate,
				ccs.SolutionExpDate,
				ccs.SolutionStatus,
				ccl.LitigateStartDate AS LitigateDate,
				ccca.RecStartDate AS AssetDate
			FROM #sAgentFilterList_Filter safl
			INNER JOIN dbo.CreditControlContact ccc
				ON ccc.AgentCodeIn = safl.AgentCodeIn
			LEFT JOIN dbo.CreditControlLitigate AS ccl -- 訴訟 OP#38413
				ON ccl.AgentCodeIn = safl.AgentCodeIn
				AND ccl.RecStatus = 'A'
			LEFT JOIN dbo.CreditControlContactDtl ccca -- 資產
				ON ccc.RowID = ccca.ContactRID
				AND ccca.RecType = 'ASSET'
			LEFT JOIN SUNERP.dbo.CreditControlSolution ccs
			ON ccc.SolutionRID = ccs.RowID AND ccs.RecStatus = 'A'
			LEFT JOIN #sResult_IOU_Filter srif
				ON safl.AgentCodeIn = srif.wAgentCodeIn
			WHERE 
				ccc.RecStatus = 'A'
				AND (@sContactType = '' OR ccc.ContactType = @sContactType) -- 聯絡方式
				AND (@sResponseStatus = '' OR ccc.ResponseStatus = @sResponseStatus) -- 接聽狀態
				AND (@sAppointmentStatus = '' OR ccc.AppointmentStatus = @sAppointmentStatus) -- 約見狀態
				AND (@sSolutionStatus = '' OR ccs.SolutionStatus = @sSolutionStatus) -- 約見狀態
				AND 
				(-- 聯絡日期
					(@sContactDateFm IS NULL AND @sContactDateTo IS NULL)
					OR ccc.ContactDate BETWEEN @sContactDateFm AND @sContactDateTo)			
				AND
				(-- 需跟進日期 
					(@sFollowDateFm IS NULL AND @sFollowDateTo IS NULL)
					OR ccc.NextFollowDate BETWEEN @sFollowDateFm AND @sFollowDateTo)
				AND 
				(-- 無跟進天數
					(@sNoFollowDaysFm = 0 AND @sNoFollowDaysTo = 0)
					OR DATEDIFF(DAY, ccc.ContactDate, @sNow) BETWEEN @sNoFollowDaysFm AND @sNoFollowDaysTo)
				AND 
				(-- 約見日期
					(@sAppointmentDateFm IS NULL AND @sAppointmentDateTo IS NULL)
					OR ccc.AppointmentDate BETWEEN @sAppointmentDateFm AND @sAppointmentDateTo)
				AND 
				(-- 方案
					@sHavePlan = '' 
					OR (@sHavePlan = 'Y' AND ccs.SolutionExpDate >= @sNow AND srif.wOverdueHKD > 0)
					OR (@sHavePlan = 'N' AND ccs.SolutionExpDate < @sNow AND srif.wOverdueHKD > 0))
				AND 
				(-- 方案到期
					(@sSolutionExpDateFm IS NULL AND @sSolutionExpDateTo IS NULL)
					OR ccs.SolutionExpDate BETWEEN @sSolutionExpDateFm AND @sSolutionExpDateTo)
				AND 
				(-- 訴訟日期
					(@sLitigateDateFm IS NULL AND @sLitigateDateTo IS NULL)
					OR ccl.LitigateStartDate BETWEEN @sLitigateDateFm AND @sLitigateDateTo)
				AND 
				(-- 資產處置日期
					(@sAssetDateFm IS NULL AND @sAssetDateTo IS NULL)
					OR ccca.RecStartDate BETWEEN @sAssetDateFm AND @sAssetDateTo)
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '10. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 11 約見次數
	IF 
		@sAppointmentCountFm <> 0 
		OR @sAppointmentCountTo <> 0
	BEGIN
		;WITH cteAppointmentCount AS (
			SELECT 
				safl.AgentCodeIn,
				COUNT(cce.RowID) AS wAppointmentCount
			FROM #sAgentFilterList_Filter safl
			INNER JOIN dbo.CreditControlExt cce
				ON safl.AgentCodeIn = cce.AgentCodeIn
				AND cce.RecType = 'APPOINTMENT'
			WHERE
				cce.InputDate <= @sNow
			GROUP BY safl.AgentCodeIn
		)
		,cteTmpAgentLst AS (
			SELECT 
				cac.AgentCodeIn
			FROM cteAppointmentCount cac
			WHERE
				cac.wAppointmentCount BETWEEN @sAppointmentCountFm AND @sAppointmentCountTo
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '11. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END 


	-- step 12 免息記錄, 特批佣金差記錄
	IF 
		@sHavePenaltyRecord <> '' 
		OR @sHaveSpecCommRecord <> ''
	BEGIN
		;WITH cteTmpControlExtCount AS (
			SELECT 
				safl.AgentCodeIn,
				cce.RecType,
				COUNT(cce.RowID) AS RecCount	
			FROM dbo.CreditControlExt cce
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = cce.AgentCodeIn
			WHERE 
				cce.RecType IN ('SPECCOMM', 'PENALTY')
			GROUP BY 
				safl.AgentCodeIn,
				cce.RecType
		),
		cteControlExtCount AS (
			SELECT 
				cec.AgentCodeIn,
				SUM(CASE WHEN cec.RecType = 'SPECCOMM' THEN 1 ELSE 0 END) AS SpecCommCount,
				SUM(CASE WHEN cec.RecType = 'PENALTY' THEN 1 ELSE 0 END) AS PenaltyCount
			FROM cteTmpControlExtCount cec
			GROUP BY cec.AgentCodeIn
		)
		,cteTmpAgentLst AS (
			SELECT 
				safl.AgentCodeIn
			FROM cteControlExtCount cec
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = cec.AgentCodeIn
			WHERE 
				( -- 免息記錄
					@sHavePenaltyRecord = '' 
					OR (@sHavePenaltyRecord = 'Y' AND cec.PenaltyCount > 0)
					OR (@sHavePenaltyRecord = 'N' AND cec.PenaltyCount = 0))
				AND 
				( -- 特批佣金差記錄
					@sHaveSpecCommRecord = '' 
					OR (@sHaveSpecCommRecord = 'Y' AND cec.SpecCommCount > 0)
					OR (@sHaveSpecCommRecord = 'N' AND cec.SpecCommCount = 0))
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '12. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END
		

	-- step 13 通報日期
	IF @sNoticeDateFm IS NOT NULL OR @sNoticeDateTo IS NOT NULL
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl	
			INNER JOIN dbo.CreditControlNotice ccn
				ON safl.AgentCodeIn = ccn.AgentCodeIn
			WHERE
				ccn.ApprovalStatus IN ('P', 'A')
				AND ccn.RecType = 'CREDITCONTROL'
				AND ccn.NoticeDate BETWEEN @sNoticeDateFm AND @sNoticeDateTo
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '13. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 14 無通報天數
	IF @sNoNoticeDaysFm <> 0 OR @sNoNoticeDaysTo <> 0
	BEGIN
		;WITH cteNoticeDateList AS (
			SELECT 			
				safl.AgentCodeIn,
				MAX(ccn.NoticeDate) AS NoticeDate
			FROM #sAgentFilterList_Filter safl	
			INNER JOIN dbo.CreditControlNotice ccn
				ON safl.AgentCodeIn = ccn.AgentCodeIn
			WHERE
				ccn.ApprovalStatus IN ('P', 'A')
				AND ccn.RecType = 'CREDITCONTROL'
			GROUP BY safl.AgentCodeIn
		),
		cteTmpAgentLst AS (
			SELECT 
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN cteNoticeDateList cnd
				ON cnd.AgentCodeIn = safl.AgentCodeIn
			WHERE
				DATEDIFF(DAY, ISNULL(cnd.NoticeDate, @sNow), @sNow) BETWEEN @sNoNoticeDaysFm AND @sNoNoticeDaysTo
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '14. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END 


	-- step 15 方案不逹標次數, 失聯天數
	IF 
		(@sSolutionFailCountFm <> 0 OR @sSolutionFailCountTo <> 0) 
		OR (@sDisconnectDaysFm <> 0 OR @sDisconnectDaysTo <> 0)
	BEGIN
		;WITH cteLabelCount AS (
			SELECT 
				safl.AgentCodeIn,
				SUM(CASE WHEN ccs.SolutionStatus = 'FAILSOLUTION' THEN 1 ELSE 0 END) AS FailCount,
				SUM(CASE WHEN cccl.LabelCode = 'DISCONNECT' THEN 1 ELSE 0 END) AS DisconnectCount
			FROM #sAgentFilterList_Filter safl
			INNER JOIN dbo.CreditControlContact ccc
				ON safl.AgentCodeIn = ccc.AgentCodeIn
			INNER JOIN dbo.CreditControlContactLabel cccl
				ON ccc.RowID = cccl.ContactRID
			LEFT JOIN SUNERP.dbo.CreditControlSolution ccs
				ON ccc.SolutionRID = ccs.RowID
			WHERE 
				(cccl.LabelCode IN ('DISCONNECT')
				OR ccs.SolutionStatus = 'FAILSOLUTION')
			GROUP BY 
				safl.AgentCodeIn
		)
		,cteTmpAgentLst AS (
			SELECT 
				cfc.AgentCodeIn
			FROM cteLabelCount cfc
			WHERE
				( -- 方案不逹標次數
					(@sSolutionFailCountFm = 0 AND @sSolutionFailCountTo = 0)
					OR (cfc.FailCount BETWEEN @sSolutionFailCountFm AND @sSolutionFailCountTo))
				AND 
				( -- 失聯天數
					(@sDisconnectDaysFm = 0 AND @sDisconnectDaysTo = 0)
					OR (cfc.DisconnectCount BETWEEN @sDisconnectDaysFm AND @sDisconnectDaysTo))
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '15. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 16 無還款天數
	IF @sNoReturnDaysFm <> 0 OR @sNoReturnDaysTo <> 0
	BEGIN
		;WITH cteSettleDtList AS (
			SELECT 
				safl.AgentCodeIn,
				mae.wLastSettleDt 
			FROM RollsMary.dbo.mAgentExt mae
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = mae.wAgentCodeIn
		), 
		cteCapitalTranFreezeDtl AS (
			SELECT 
				ectfd.wIOUAgentCodeIn, 
				ectfd.wIOURefNo, 
				SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
			FROM RollsMary.dbo.eCapitalTranFreezeDtl ectfd
			INNER JOIN #sAgentGrouping_Filter stgll
				ON stgll.wAgentCodeIn = ectfd.wIOUAgentCodeIn
			WHERE
				ectfd.wEndDate IS NULL
			GROUP BY
				ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo
		),
		cteDayPassed AS (
			SELECT 
				stgll.wLvlAgentCodeIn AS wAgentCodeIn,
				ROW_NUMBER() OVER (
					PARTITION BY stgll.wLvlAgentCodeIn ORDER BY (
							CASE 
								WHEN miou.wMType IN ('Y', 'F') 
								THEN 
									DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								ELSE 
									DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								END
							) DESC
					) AS wSeq,
				CASE WHEN miou.wMType IN ('Y','F')
				THEN  
					DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				ELSE
					DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				END AS wDayPassed
			FROM RollsMary.dbo.mAgentIOU miou
			LEFT JOIN cteCapitalTranFreezeDtl ectfd
				ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
				AND miou.wRefNo = ectfd.wIOURefNo	
			INNER JOIN #sAgentGrouping_Filter stgll
				ON stgll.wAgentCodeIn = miou.wAgentCodeIn
			WHERE 
				(stgll.wLvlAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
				AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
				AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
				AND miou.wMType <> 'CH'
		),
		cteDayPassedWithFreeze AS (
			-- 扣除凍結數後的最長天期
			SELECT DISTINCT * FROM cteDayPassed cdp
			WHERE wSeq = 1
		),
		cteReturnList AS (
			SELECT 
				csd.AgentCodeIn,
				DATEDIFF(DAY, csd.wLastSettleDt, @sNow) AS wLastSettleDay,
				CASE WHEN @sFreezeAmt = 'D' AND @sShowType IN ('D', 'SD') THEN cdpwf.wDayPassed ELSE sri.wDayPassed END AS wDayPassed
			FROM cteSettleDtList csd
			INNER JOIN cteDayPassedWithFreeze cdpwf
				ON cdpwf.wAgentCodeIn = csd.AgentCodeIn
			INNER JOIN #sResult_IOU_Filter sri
				ON sri.wAgentCodeIn = csd.AgentCodeIn
		),
		cteTmpAgentLst AS (
			SELECT 
				crl.AgentCodeIn
			FROM cteReturnList crl
			WHERE
				ISNULL(crl.wLastSettleDay, crl.wDayPassed) BETWEEN @sNoReturnDaysFm AND @sNoReturnDaysTo
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '16. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 17 批額
	IF (@sCreditAmountFm <> 0 OR @sCreditAmountTo <> 0) OR (@sCreditDateFm IS NOT NULL OR @sCreditDateTo IS NOT NULL)
	BEGIN
		;WITH cteAgentCreditList AS (
			SELECT 
				ect.wAgentCodeIn,
				MAX(ect.wCreditExpiryDate) AS wCreditExpiryDate,
				SUM((ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCapitalAmt + ect.wMthInterestAmt + ect.wMasterCasinoCreditAmt) * ISNULL(scr.FxRate, 1)) AS wCreditAmtHKD
			FROM RollsMary.dbo.eCreditTran ect
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = ect.wAgentCodeIn 
			LEFT JOIN #sTmpCurrRate_Filter scr
				ON scr.CurrCode = ect.wCurrCode
			WHERE 
				ect.wStatus = 'O'
			GROUP BY ect.wAgentCodeIn
		),
		cteTmpAgentLst AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN cteAgentCreditList cacl
				ON cacl.wAgentCodeIn = safl.AgentCodeIn
			WHERE 
				(-- 批額日期
					@sCreditDateFm IS NULL AND @sCreditDateTo IS NULL
					OR (cacl.wCreditExpiryDate BETWEEN @sCreditDateFm AND @sCreditDateTo))
				AND cacl.wCreditAmtHKD BETWEEN @sCreditAmountFm AND @sCreditAmountTo -- 批額金額
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '17. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 18 已上載
	IF (@sIsUploadAsset <> '' OR @sIsUploadContract <> '' OR @sIsUploadFile <> 0)
	BEGIN
		;WITH cteDocCountList AS (
			SELECT 
				safl.AgentCodeIn,
				SUM(CASE WHEN ed.wType = 'ASSET' THEN 1 ELSE 0 END) AS AssetCount,
				SUM(CASE WHEN ed.wType = 'CONTRACT' THEN 1 ELSE 0 END) AS ContractCount,
				SUM(CASE WHEN ed.wType = 'CC_DOC' THEN 1 ELSE 0 END) AS DocCount
			FROM #sAgentFilterList_Filter safl
			INNER JOIN RollsMary_Doc.dbo.eDocument ed
				ON ed.wRefRID = safl.AgentCodeIn
			WHERE
				ed.wType IN ('CC_DOC', 'ASSET', 'CONTRACT')
			GROUP BY 
				safl.AgentCodeIn
		),
		cteTmpAgentLst AS (
			SELECT 
				cdc.AgentCodeIn
			FROM cteDocCountList cdc
			WHERE 
				( -- 已上載資產
					@sIsUploadAsset = ''
					OR (@sIsUploadAsset = 'Y' AND cdc.AssetCount > 0)
					OR (@sIsUploadAsset = 'N' AND cdc.AssetCount = 0))
				AND 
				( -- 已上載合同
					@sIsUploadContract = ''
					OR (@sIsUploadContract = 'Y' AND cdc.ContractCount > 0)
					OR (@sIsUploadContract = 'N' AND cdc.ContractCount = 0))
				AND 
				( -- 已上載文件
					@sIsUploadFile = ''
					OR (@sIsUploadFile = 'Y' OR cdc.DocCount > 0)
					OR (@sIsUploadFile = 'N' OR cdc.DocCount = 0))
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '18. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 19 搜尋借款人
	IF (@sBorrower <> '')
	BEGIN
		;WITH cteTmpAgentLst AS (
			SELECT 
				eit.wAgentCodeIn AS AgentCodeIn
			FROM RollsMary.dbo.eIOUTran eit
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = eit.wAgentCodeIn
			INNER JOIN Rollsmary.dbo.mCustomer mc
				ON eit.wCustomerRid = mc.RowID
			WHERE 
				mc.wCustCName LIKE '%' + @sBorrower + '%'

			UNION ALL
        
			SELECT 
				esit.wAgentCodeIn AS AgentCodeIn
			FROM RollsMary.dbo.eSpecialIOUTran esit
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = esit.wAgentCodeIn
			INNER JOIN Rollsmary.dbo.mCustomer mc
				ON esit.wCustomerRid = mc.RowID
			WHERE 
				mc.wCustCName LIKE '%' + @sBorrower + '%'
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '19. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END 
	
	--step 20 待跟進狀態
	IF @sFollowStatus = 'W'
	BEGIN
		/*
			1) 下次跟進日期 <= 當天
			2) (冇下次跟進日期 / 無狀態) && 最長期 >=-2 天  --> 温馨提示用
		*/
		DECLARE @sNowDate DATE = @sNow
		;WITH cteToBeFollowedStatus AS (
			SELECT safl.AgentCodeIn 
			FROM #sAgentFilterList_Filter safl
			LEFT JOIN dbo.CreditControlContact ccc 
				ON safl.AgentCodeIn = ccc.AgentCodeIn
				AND ccc.RecStatus = 'A'
			LEFT JOIN #sResult_IOU_Filter srif
				ON srif.wAgentCodeIn = safl.AgentCodeIn
			WHERE 
				(ccc.NextFollowDate <= @sNowDate OR ccc.NextFollowDate IS NULL)
				AND srif.wDayPassed >= -2		
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteToBeFollowedStatus ctbfs
			ON ctbfs.AgentCodeIn = safl.AgentCodeIn
		WHERE
			ctbfs.AgentCodeIn IS NULL

	
		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '20. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END


	-- step 21 搜尋場面客人
	IF @sCustName <> ''
	BEGIN
		/*
		OP# 41212
		信貸filter拆番開用 借款人 及 場面客人 名做搜尋
		-- added on 17/11/2020
		*/
		;WITH cteTmpAgentLst AS (
			SELECT 
				safl.AgentCodeIn
			FROM dbo.PitTran pt
			INNER JOIN #sAgentFilterList_Filter safl
				ON safl.AgentCodeIn = pt.AgentCodeIn
			INNER JOIN dbo.PitTranCust ptc
				ON ptc.PitTranRID = pt.RowID
				AND ptc.IsCust = 'Y'
			WHERE 
				pt.RecStatus <> 'D'
				AND ptc.CustName LIKE '%' + @sCustName + '%'
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '21. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END

	-- step 22 借貸日期(過期), 過期日期 added on 20/11/2020
	IF (@sIOUDateFm IS NOT NULL OR @sIOUDateTo IS NOT NULL) OR (@sOverdueDateFm IS NOT NULL OR @sOverdueDateTo IS NOT NULL)
	BEGIN 
		;WITH cteAgentGrouping AS (  	
			SELECT 
				DISTINCT 
				wAgentCodeIn,
				CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END AS wLvlAgentCodeIn
			FROM #sAgentGrouping_Filter fil			
		), cteTmpAgentLstWithDate AS (
			SELECT
				CASE WHEN @sShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END AS AgentCodeIn,
				(CASE WHEN mai.wMType IN ('Y','F') THEN mai.wCheckOutDateTime ELSE mai.wCurDateTime END) AS CheckOutDateTime,
				CAST(DATEADD(DAY, mai.wCreditDay, (CASE WHEN mai.wMType IN ('Y','F') THEN mai.wCheckOutDateTime ELSE mai.wCurDateTime END)) AS DATE) AS ExpDate
            FROM RollsMary.dbo.mAgent ma
			INNER JOIN RollsMary.dbo.mAgentIOU AS mai 
				ON mai.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN cteAgentGrouping fil 
				ON ma.wAgentCodeIn = fil.wAgentCodeIn 
			LEFT JOIN #sExcludeLineGrp_Filter filLineGrp 
				ON ma.wLineGrp = filLineGrp.wLineGrp
			WHERE
				mai.wCheckOutDateTime IS NOT NULL
				AND
					(
						(
						ma.wLineGrp = 'Q'
						AND mai.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
					OR (
						ma.wLineGrp = 'R'
						AND mai.wCompNo != 29)
					OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R'))
					OR (ma.wLineGrp = 'O' AND ma.wShareGrp = 'OJ'))
				AND mai.wMType <> 'CH'
				AND DATEDIFF(DAY, mai.wCheckOutDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1 > 0 -- Daypassed ref: GetCreditControlAgentListV4
				AND mai.wTotSetAmt - mai.wAmount < 0
		),
		cteTmpAgentLst AS (
			SELECT DISTINCT	
			ctalwd.AgentCodeIn
			FROM cteTmpAgentLstWithDate ctalwd
			WHERE 
			( 
				(@sIOUDateFm IS NULL AND @sIOUDateTo IS NULL)
				OR ctalwd.CheckOutDateTime BETWEEN @sIOUDateFm AND @sIOUDateTo
			)
			AND
			( 
				(@sOverdueDateFm IS NULL AND @sOverdueDateTo IS NULL)
				OR ctalwd.ExpDate BETWEEN @sOverdueDateFm AND @sOverdueDateTo				
			)
		)
		DELETE safl
		FROM #sAgentFilterList_Filter safl
		LEFT JOIN cteTmpAgentLst cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.AgentCodeIn IS NULL

		IF (@sShowLog = 'Y')
		BEGIN
			SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
			PRINT '22. ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
		END
	END

	IF (@sShowLog = 'Y')
	BEGIN
		SELECT @sAgentCount=COUNT(*) FROM #sAgentFilterList_Filter safl
		PRINT 'End ' + CAST(sysdatetime() AS VARCHAR) + ', count : ' + CAST(@sAgentCount AS VARCHAR)
	END


	SELECT DISTINCT safl.AgentCodeIn FROM #sAgentFilterList_Filter safl
	INNER JOIN RollsMary.dbo.mAgent a 
		ON safl.AgentCodeIn = a.wAgentCodeIn
	WHERE 
		a.wStatus <> 'T'
		AND a.wAgentLevel >= 3

	IF OBJECT_ID('tempdb..#sExcludeLineGrp_Filter') IS NOT NULL
		DROP TABLE #sExcludeLineGrp_Filter
	IF OBJECT_ID('tempdb..#sTmpAgentFilterList_Filter') IS NOT NULL
		DROP TABLE #sTmpAgentFilterList_Filter
	IF OBJECT_ID('tempdb..#sAgentFilterList_Filter') IS NOT NULL
		DROP TABLE #sAgentFilterList_Filter
	IF OBJECT_ID('tempdb..#sTmpCurrRate_Filter') IS NOT NULL
		DROP TABLE #sTmpCurrRate_Filter
	IF OBJECT_ID('tempdb..#sCapitalAgentView_Filter') IS NOT NULL
		DROP TABLE #sCapitalAgentView_Filter
	IF OBJECT_ID('tempdb..#sShareAgentView_Filter') IS NOT NULL
		DROP TABLE #sShareAgentView_Filter
	IF OBJECT_ID('tempdb..#sAgentGrouping_Filter') IS NOT NULL
		DROP TABLE #sAgentGrouping_Filter
	IF OBJECT_ID('tempdb..#sResult_IOU_Filter') IS NOT NULL
		DROP TABLE #sResult_IOU_Filter
	IF OBJECT_ID('tempdb..#sResult_Penalty_Filter') IS NOT NULL
		DROP TABLE #sResult_Penalty_Filter
	IF OBJECT_ID('tempdb..#sTmpFollowDnAgentList_Filter') IS NOT NULL
		DROP TABLE #sTmpFollowDnAgentList_Filter
 END
GO
