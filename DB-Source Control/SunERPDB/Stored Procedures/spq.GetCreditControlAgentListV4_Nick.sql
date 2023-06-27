SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentListV4_Nick] (
	/*
		版面: 信貸監控V4 Search List

		exec [spq].[GetCreditControlAgentListV4] 
		@pFilterJson = N'
		{
			"AgentCodeIn": "",
			"CountryRID": "",
			"CountryDtlRID": "",
			"ShowType": "",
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
			"Borrower": ""
		}',
		@pFilterTag = '',
		@pFilterTeam = '',
		@pUsrRID = 0,
		@pIsShowPhoto = 'N'
	*/	
	@pFilterJson					NVARCHAR(MAX)	= '',					-- 普通Filter Json
	@pFilterTag						VARCHAR(1000)	= '',					-- Filter標籤
	@pFilterTeam					VARCHAR(1000)	= '',					-- FilterTeamRID
	@pUsrRID						BIGINT			= 0,
	@pIsShowPhoto					VARCHAR(1)		= 'N'
)
AS
BEGIN


	/*
	DECLARE @RtnResult TABLE  (
		AgentCodeIn				VARCHAR(14),
		AgentCode_Display		NVARCHAR(30),		-- 戶口號碼
		AgentCName				NVARCHAR(100),		-- 戶口名稱
		LatestContactDT			DATETIME2(7),		-- 最後聯絡日期
		LatestNoticeDate		DATE,				-- 上次通報日期
		RecStatus				VARCHAR(1),			-- 跟進狀態 (待跟進 - W , 已跟進 - T , 跟進中 - P )
		OverdueHKD				NUMERIC(22,4),		-- 總過期欠款 (萬)
		ActualOverdueAmtHKD		NUMERIC(22, 4),
		DayPassed				INT,				-- 最長天期
		AmountHKD				NUMERIC(22,4),		-- 借貸 (萬)
		NextOverdueAmt			NUMERIC(22,4),		-- 到期數 (萬)
		PenaltyHKD				NUMERIC(22,4),		-- 罰息 (萬)
		IsFreezedAmtHKD			NUMERIC(22,4),		-- 凍結 (萬)
		ArrearageAmt			NUMERIC(22,4),		-- 欠消費 (萬)
		StoreAmt				NUMERIC(22,4),		-- 結存 (萬)
		ChipIAmt				NUMERIC(22,4),		-- 存卡 (萬)
		CreditAmt				NUMERIC(22,4),		-- 信貸額 (萬)
		CreditCapitalAmt		NUMERIC(22,4),		-- U 可簽額 (萬)
		CapitalAmt				NUMERIC(22,4),		-- 股本 (萬)
		MthInterestAmt			NUMERIC(22,4),		-- 月息 (萬)
		MasterCasinoCreditAmt	NUMERIC(22,4),		-- 娛樂場額 (萬)
		ToTalCreditAmt			NUMERIC(22,4),		-- 總信貸額 (萬)
		OutstandingStoreAmt		NUMERIC(22,4),      -- 暫存未取數 (萬) -- 
		HaveSolution			VARCHAR(1),			-- 方案
		HaveBoss				VARCHAR(1),			-- 有幕佬
		SolutionExpireDate		DATE,				-- 方案到期日
		AppointmentDate			DATE,				-- 約見日期
		CreditFollower			NVARCHAR(100),		-- 信貸跟進
		CreditTeamName			NVARCHAR(100),		-- 組別

		-- columns exclusively for report export in CreditControlV4
		-- added on 10/01/2020
		Response				NVARCHAR(1000),		--最新回應
		Solution				NVARCHAR(1000),		--最新方案
		Remark					NVARCHAR(1000),		--最新傭註
		AssetDate				DATE,				--資產日期
		AssetRemark				NVARCHAR(2000),		--最新資產內容
		LitigateDate			DATE,				--訴訟日期
		LitigateRemark			NVARCHAR(2000),		--最新訴訟內容
		

		LabelCount				INT,
		ShowBadDebt				VARCHAR(1),
		IncludeSubsidiary		VARCHAR(1),
		AgentNo					NVARCHAR(20), -- added on 23/10/2019
		AgentCode_Src			NVARCHAR(20),
		AgentCode_Old			NVARCHAR(20),
		AgentCode				NVARCHAR(20),
		Photo					VARBINARY(MAX),
		PendingCount			INT,
		FollowingCount			INT,
		FollowedCount			INT,
		ApprovalStatus			CHAR(1), -- 審批狀態 -- added on 28/02/2020
		NoticeTitle				NVARCHAR(50), -- 通報類型 -- added on 28/02/2020
		LastRtnDate				DATE, -- 最後回款日期 -- added on 28/02/2020
		IsStopMDisplay			NVARCHAR(10) -- 已停M -- added on 26/05/2020 

		-- ApprovalStatus counts
		WaitingCount			INT,
		ApprovedCount			INT,
		RejectedCount			INT,
		SupervisorSuggestionCount	INT,
		PresidentSuggestionCount	INT
	)
	--*/
	
	DECLARE
		@sFilterJson					NVARCHAR(MAX) = ISNULL(@pFilterJson, ''),		-- Filter
		@sFilterTag						VARCHAR(1000) = ISNULL(@pFilterTag, ''),		-- Filter標籤
		@sFilterTeam					VARCHAR(1000) = ISNULL(@pFilterTeam, ''),		-- Filter Team
		@sUsrRID						BIGINT = ISNULL(@pUsrRID, 0),											-- login user
		@sIsShowPhoto					VARCHAR(1) = ISNULL(@pIsShowPhoto, 'N'),
		@sNow							DATETIME2(7),
		@sToday							DATE,
		@sMaxTagDate					DATE, 
		@sCageRollYearMth				VARCHAR(6),
		@sTagFilterJson					VARCHAR(MAX) = '',
	
		
		
		-- filters
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sShowType						VARCHAR(2) = 'N',		-- 分類: N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線) / SD = 二級授信 (單一 但數字包括下線)
		@sShowIdentity					VARCHAR(1) = 'L',		-- 身份: L 全部 / A = 代理 / S = 股東線
		@sFreezeAmt						VARCHAR(1) = '',		-- 凍結數: '' 所有 / O 顯示只有凍結數 / D 扣除凍結數
		@sShowHoldComm					VARCHAR(1) = '',		-- HOLD佣: ' ' 所有 / Y HOLD佣出M / N 不顯示HOLD佣出M	
		@sShowShare						VARCHAR(1) = '',		-- 股本: ' ' 所有 / Y 顯示 / N 不顯示股本
		@sShowMthInterest				VARCHAR(1) = '',		-- 月息: ' ' 所有 / Y 顯示 / N 不顯示月息
		@sShowHoldStore					VARCHAR(1) = ''	,	    -- 凍卡: ' ' 所有 / Y 顯示 / N 不顯示凍卡
	    @sIsNoIOU						VARCHAR(1) = 'N'	        -- 顯示無簽碼戶口
	
	CREATE TABLE #sFilterJsonAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sFilterTagAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sFilterTeamAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sFilterAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sTmpFilterAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sTmpAgentFilterList (
		AgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
		AgentLevel			INT,
	)


	CREATE TABLE #RtnTable (
		AgentCName					NVARCHAR(100),
		AgentCode_Display			NVARCHAR(60),
		AgentCode					NVARCHAR(20),
		AgentCodeIn					VARCHAR(14),
		AmountHKD					NUMERIC(22,4),
		OverdueHKD					NUMERIC(22,4),
		ActualOverdueAmtHKD			NUMERIC(22,4),
		AlmostDueHKD				NUMERIC(22,4),
		DayPassed					INT,
		LatestContactDT				DATETIME2(7),
		LatestNoticeDate			DATE,
		PenaltyHKD					NUMERIC(22,4),		
		IsFreezedAmtHKD				NUMERIC(22,4),
		RecStatus					VARCHAR(1),
		AppointmentStatus			VARCHAR(10),
		HaveSolution				CHAR(1),
		ArrearageAmt				NUMERIC(22,4),		-- 欠消費数 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
		StoreAmt					NUMERIC(22,4),		-- 結存 (萬)
		ChipIAmt					NUMERIC(22,4),		-- 存卡 (萬)
		CreditAmt					NUMERIC(22,4),		-- 信貸額 (萬)
		CreditCapitalAmt			NUMERIC(22,4),		-- U 可簽額 (萬)
		CapitalAmt					NUMERIC(22,4),		-- 股本 (萬)
		MthInterestAmt				NUMERIC(22,4),		-- 月息 (萬)
		MasterCasinoCreditAmt		NUMERIC(22,4),		-- 娛樂場額 (萬)
		TotalCreditAmt				NUMERIC(22,4),		-- 總信貸額 (萬)
		OutstandingStoreAmt			NUMERIC(22,4),      -- 暫存未取數 (萬) -- added on 05/05/2020
		SolutionExpireDate			DATE,				-- 方案到期日
		AppointmentDate				DATE,				-- 約見日期
		CreditFollower				NVARCHAR(100),		-- 信貸跟進
		CreditTeamName				NVARCHAR(100),		-- 組別

		-- columns exclusively for report export in CreditControlV4
		-- added on 10/01/2020
		Response					NVARCHAR(1000),		--最新回應
		Solution					NVARCHAR(1000),		--最新方案
		Remark						NVARCHAR(1000),		--最新傭註
		AssetDate					DATE,				--資產日期
		AssetRemark					NVARCHAR(2000),		--最新資產內容
		LitigateDate				DATE,				--訴訟日期
		LitigateRemark				NVARCHAR(2000),		--最新訴訟內容


		HaveBoss					VARCHAR(1),
		LabelCount					INT,
		AgentNo						NVARCHAR(20),
		AgentCode_Src				NVARCHAR(20),
		AgentCode_Old				NVARCHAR(20),
		PhotoAgentCodeIn			BIGINT,
		ApprovalStatus				CHAR(1), -- 審批狀態 -- added on 28/02/2020
		NoticeTitle					NVARCHAR(50), -- 通報類型 -- added on 28/02/2020
		LastRtnDate					DATE, -- 最後回款日期 -- added on 28/02/2020
		IsStopMDisplay				NVARCHAR(10) -- 已停M  -- added on 26/05/2020 
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode VARCHAR(3),
		FxRate DECIMAL(18,6),
		ToCurrCode VARCHAR(3)
	)

	CREATE TABLE #sCurrRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);
	-- For Agent Grouping & Agent Scope
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL,
        wAgentLevel			INT
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    

	CREATE TABLE #sShareAgentList (
		wAgentCodeIn	varchar(14)
	)

	CREATE TABLE #sShareAgentFillList (
		wAgentCodeIn	varchar(14),
		wLvlAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sResult_IOU (
		wAgentCodeIn VARCHAR(14),
		wAmountHKD numeric(18,4),
		wOverdueHKD	numeric(18,4),
		wAlmostDueHKD numeric(18,4),
		wFreezeAmtHKD numeric(18,4),
        wActualOverdueAmtHKD NUMERIC(18, 4) DEFAULT 0, -- remove
		wDayPassed INT,
		wIOUCount INT,
		wOverdueCount INT, -- remove
		wIsHoldComm CHAR(1) NOT NULL DEFAULT 'N'	
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU(wAgentCodeIn)

	CREATE TABLE #sResult_Penalty (
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty	numeric(22,4),	
		wIOUPenaltyHKD numeric(22,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty(wAgentCodeIn)

	CREATE TABLE #sMaxNextOverdueDayPassed (
		wAgentCodeIn VARCHAR(14),
		wDayPassed	INT
	)

	CREATE TABLE #sTeamList (
		AgentCodeIn				VARCHAR(14),
		TeamRid					BIGINT,
		TeamName				NVARCHAR(100),
		UsrRid					BIGINT,
		UsrName					NVARCHAR(30),
		IsDownLine				CHAR(1) DEFAULT 'N'
	)
	
	CREATE TABLE #sCreditControlTagSnapshot (
		TagDate					DATE,
		FunctionFilterRid		BIGINT,
		AgentCodeIn				varchar(14),
		SeqNo					int
	)

	CREATE TABLE #sAgentPhotoList (
		PhotoAgentCodeIn		VARCHAR(14),
		FileData				VARBINARY(MAX)
	)

	CREATE TABLE #sAgentDayPassWithFreeze (
		AgentCodeIn				VARCHAR(14),
		DayPassed				INT
	)

	CREATE TABLE #sTmpFollowDnAgentList (
		AgentCodeIn			VARCHAR(14),
		LvlAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sTmpCreditNoticeFlowLvl (
		Title NVARCHAR(50), 
		NoticeFlowType VARCHAR(20)
	)

	

	-- added on 04/05/2020
	CREATE TABLE #sSpecialIOU (
		wAgentCodeIn	VARCHAR(14),
		wRefNo			VARCHAR(15),
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wOutstanding	NUMERIC(18, 4),
		wOutstandingHKD	NUMERIC(18, 4),
		wMType			VARCHAR(5),
		wTranType		VARCHAR(5),
		wRateType		CHAR(1),
		wSourceFxRate	NUMERIC(12,6),
		wIsSettle		CHAR(1),
		wCurrCode		VARCHAR(3),
		wSourceCurrCode	VARCHAR(3)

	)

	CREATE TABLE #sAgentOutstandingStore(
		wAgentCodeIn  VARCHAR(14),
		OutstandingStore NUMERIC(18, 4)
	)


	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)



	----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------
	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

    SET @sNow = dbo.fnUTC8Now()
	SET @sToday =  CAST(@sNow AS DATE)
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn,'')	
	SET @sCageRollYearMth = CONVERT(VARCHAR(6), DATEADD(DAY, 1, @sNow), 112);
	SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	/*
		Case Setting
		有tag唔睇Filter Json
	*/
	----------------------------------------------------------------------------------
	--集團的話, @sUsrRID 唔做filter
	--SELECT @sUsrRID = 0 WHERE @sFilterTeam != ''

	IF (@sUsrRID = 1000000124)
		SET @sUsrRID = 0

	-- Handle React俾空白時, GO會放左ver.入去既情況, 將@sFilterJson變返空白
	IF (SELECT ISNULL(ShowType, '') FROM OPENJSON(@sFilterJson) WITH ( ShowType VARCHAR(2) '$.ShowType')) = ''
	BEGIN
		SET @sFilterJson = ''
	END
	-- 有Tag唔睇@sFilterJson, 所以set返做空白
	IF (@sFilterTag <> '')
	BEGIN
		SET @sFilterJson = ''
	END

	-- 如果係集團 + 無入tag的話, 拎待跟進List	
	IF (@sUsrRID = 0 AND @sFilterTag = '')
	BEGIN
		IF (@sFilterJson = '' OR @sFilterTeam <> '')		
        BEGIN
			SELECT @sFilterTag = CAST(ff.RowID AS VARCHAR(1000)) FROM dbo.FunctionFilter ff WHERE ff.SeqNo = -2
		END
	END

	----------------------------------------------------------------------------------
	
	-- filter TEAM list
	IF (@sFilterTeam <> '')
	BEGIN
		/*
			先拎已選Team List
			如果無的, 有Agent List先再拎
		*/
		;WITH cteTeamList AS (
			SELECT 
				CAST(fs.item AS BIGINT) AS TeamRid
			FROM dbo.fnSplit(@sFilterTeam, ',') fs
		)
		INSERT INTO #sTeamList
		(
		    AgentCodeIn,
		    TeamRid,
		    TeamName,
		    UsrRid,
		    UsrName
		)		
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			ct.RowID,
			ct.TeamName,
			afd.UsrRid,
			mu.wCName
		FROM dbo.CreditTeam ct
		INNER JOIN cteTeamList ctl
			ON ctl.TeamRid = ct.RowID
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.TeamRID = ctl.TeamRid
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = ctm.UserRID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.UsrRid = ctm.UserRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN dbo.AgentFollow af
			ON afd.AgentFollowRid = af.OrgRID
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
			AND ct.RecStatus = 'A'
			AND ctm.RecStatus = 'A'

	
		INSERT INTO #sFilterTeamAgentList
		(
		    AgentCodeIn
		)
		SELECT 
			DISTINCT 
			stl.AgentCodeIn
		FROM #sTeamList stl
	END

	--Get Agent List by json
	IF (@sFilterJson <> '')
	BEGIN
		INSERT INTO #sFilterJsonAgentList
		(
			AgentCodeIn
		)
		EXEC [spq].[GetCreditControlAgentFilterList] @pFilterJson = @sFilterJson -- nvarchar(max)
	END

	-- Get Agent List bt tag

	IF (@sFilterTag <> '')
	BEGIN
		;WITH cteTagList AS (
			SELECT 
				fs.item AS FunctionFilterRid
			FROM dbo.fnSplit(@sFilterTag, ',') fs
		)
		INSERT INTO #sFilterTagAgentList
		(
			AgentCodeIn
		)
		SELECT 
			DISTINCT
			ccts.AgentCodeIn
		FROM dbo.CreditControlTagSnapshot ccts
		INNER JOIN cteTagList ctl
			ON ctl.FunctionFilterRid = ccts.FunctionFilterRid
		WHERE 
			ccts.TagDate = @sMaxTagDate

		-- Get Tag Json
		;WITH cteTagList AS (
			SELECT 
				fs.item AS FunctionFilterRid
			FROM dbo.fnSplit(@sFilterTag, ',') fs
		)
		SELECT 
			@sTagFilterJson = ff.FilterJson
		FROM dbo.FunctionFilter ff
		INNER JOIN cteTagList ctl
			ON ctl.FunctionFilterRid = ff.RowID
	END


	;WITH cteAgentList AS (
		SELECT 
			sfjal.AgentCodeIn 
		FROM #sFilterJsonAgentList sfjal

		UNION ALL
        
		SELECT 
			sftal.AgentCodeIn 
		FROM #sFilterTagAgentList sftal

		UNION ALL

		SELECT
			sftal.AgentCodeIn
		FROM #sFilterTeamAgentList sftal
	)
	INSERT INTO #sFilterAgentList
	(
	    AgentCodeIn
	)
	SELECT 
		DISTINCT
		cal.AgentCodeIn 
	FROM cteAgentList cal

	-- 如果無係Team Filter到拎Team的話, 係到拎
	IF (SELECT COUNT(*) FROM #sTeamList stl) = 0
	BEGIN
		;WITH cteCreditTeam AS (
			SELECT 
				ct.RowID AS TeamRid,
				ct.TeamName,
				ctm.UserRID
			FROM dbo.CreditTeam ct
			INNER JOIN dbo.CreditTeamMember ctm
				ON ctm.TeamRid = ct.RowID
			WHERE 
				ctm.RecStatus = 'A'
				AND ct.RecStatus = 'A'
		)
		INSERT INTO #sTeamList
		(
			AgentCodeIn,
			TeamRid,
			TeamName,
			UsrRid,
			UsrName
		)
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			ISNULL(ctm.TeamRid, 0),
			ISNULL(ctm.TeamName, ''),
			afd.UsrRid,
			mu.wCName AS UserName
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
		INNER JOIN RollsMary.dbo.mUsr mu
			ON afd.UsrRid = mu.RowID
		LEFT JOIN cteCreditTeam ctm
			ON ctm.UserRID = mu.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
	END
	ELSE BEGIN
		-- 姐係有Team Filter, 拎走Team以外既人		
		DELETE sfal
		FROM #sFilterAgentList sfal
		LEFT JOIN #sFilterTeamAgentList sftal
			ON sftal.AgentCodeIn = sfal.AgentCodeIn
		WHERE 
			sftal.AgentCodeIn IS NULL
	END

	IF (@sFilterTag <> '')
	BEGIN
		DELETE sfal
		FROM #sFilterAgentList sfal
		LEFT JOIN #sFilterTagAgentList sftal
			ON sftal.AgentCodeIn = sfal.AgentCodeIn
		WHERE 
			sftal.AgentCodeIn IS NULL
	END

	IF (@sFilterJson <> '')
	BEGIN
		DELETE sfal
		FROM #sFilterAgentList sfal
		LEFT JOIN #sFilterJsonAgentList sftal
			ON sftal.AgentCodeIn = sfal.AgentCodeIn
		WHERE 
			sftal.AgentCodeIn IS NULL
	END
	
	-- 睇返只係自己跟進既Agent加佢地既下線
	-- 拎自己跟進既Agent
	INSERT INTO #sTmpFilterAgentList
	(
		AgentCodeIn
	)
	SELECT 
		DISTINCT
		stl.AgentCodeIn					
	FROM #sTeamList stl
	WHERE 
		stl.UsrRid = @sUsrRID
		OR @sUsrRID = 0

	-- 拎佢地既下線
	INSERT INTO #sTmpFollowDnAgentList
	(
		AgentCodeIn,
		LvlAgentCodeIn
	)
	SELECT 
		mal.wAgentCodeIn,
		mal.wLvlAgentCodeIn
	FROM #sTmpFilterAgentList sfal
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
		INNER JOIN #sTmpFollowDnAgentList stfdal
			ON stfdal.AgentCodeIn = af.AgentCodeIn
	)			
	DELETE stfdal
	FROM #sTmpFollowDnAgentList stfdal
	INNER JOIN cteDnFollowedAgent cdf
		ON cdf.AgentCodeIn = stfdal.AgentCodeIn
	
	IF @sUsrRID != 0  BEGIN 
		IF (SELECT COUNT(*) FROM #sFilterAgentList sfal) > 0 --個人case 2,3,4
		BEGIN		
			DELETE sfl 
			FROM #sFilterAgentList sfl
			LEFT JOIN #sTmpFilterAgentList stfal
				ON sfl.AgentCodeIn = stfal.AgentCodeIn
			LEFT JOIN #sTmpFollowDnAgentList stfdal
				ON sfl.AgentCodeIn = stfdal.AgentCodeIn
			WHERE 
				stfal.AgentCodeIn IS NULL
				AND stfdal.AgentCodeIn IS NULL
		END 
		ELSE 
		BEGIN --個人case 1			         		     
			-- 加入自己跟進既線頭的下線
			INSERT INTO #sFilterAgentList
			(
			    AgentCodeIn
			)
			SELECT DISTINCT stfdal.AgentCodeIn
			FROM #sTmpFollowDnAgentList stfdal

			-- 加入自己跟進的線頭
			INSERT INTO #sFilterAgentList
			( 
				AgentCodeIn 
			)
			SELECT AgentCodeIn 
			FROM #sTmpFilterAgentList
		END
	END

	IF @sFilterTeam <> '' BEGIN
		-- 加入自己跟進既線頭的下線
		INSERT INTO #sFilterAgentList
		(
			AgentCodeIn
		)
		SELECT DISTINCT stfdal.AgentCodeIn
		FROM #sTmpFollowDnAgentList stfdal  
		LEFT JOIN #sFilterAgentList sfal
		ON sfal.AgentCodeIn = stfdal.AgentCodeIn
		WHERE sfal.AgentCodeIn IS NULL
	END

	-- OP #36058 預選增加不包壞帳
	IF (@sFilterJson = '')
	BEGIN
		;WITH cteBadDebtList AS (
			SELECT 
				DISTINCT
				safl.AgentCodeIn,
				als.LabelCode
			FROM #sFilterAgentList safl
			LEFT JOIN dbo.AgentLabelSnapshot als
				ON als.AgentCodeIn = safl.AgentCodeIn
				AND als.LabelCode = 'BADDEBT'
		)
		DELETE safl
		FROM #sFilterAgentList safl
		LEFT JOIN cteBadDebtList cta
			ON cta.AgentCodeIn = safl.AgentCodeIn
		WHERE
			cta.LabelCode IS NOT NULL
	END
	
	-- 加入跟進人名同Team
	INSERT INTO #sTeamList
	(
		AgentCodeIn,
		TeamRid,
		TeamName,
		UsrRid,
		UsrName,
		IsDownLine
	)
	SELECT 
		DISTINCT
		stfdal.AgentCodeIn,
        stl.TeamRid,
        stl.TeamName + '*',
        stl.UsrRid,
        stl.UsrName + '*',
		'Y'
	FROM #sTeamList stl
	INNER JOIN #sTmpFollowDnAgentList stfdal
		ON stfdal.LvlAgentCodeIn = stl.AgentCodeIn
	WHERE 
		stl.UsrRid = @sUsrRID
		OR @sUsrRID = 0
	


	-- 拎Tag入面既Agent List
	INSERT INTO #sCreditControlTagSnapshot
	(
	    TagDate,
	    FunctionFilterRid,
	    AgentCodeIn,
		SeqNo
	)	
	SELECT 
		ccs.TagDate ,
		ccs.FunctionFilterRid ,
		ccs.AgentCodeIn,
		ff.SeqNo
	FROM dbo.CreditControlTagSnapshot ccs
	INNER JOIN dbo.FunctionFilter ff
		ON ccs.FunctionFilterRid = ff.RowID
	INNER JOIN #sFilterAgentList sfal
		ON sfal.AgentCodeIn = ccs.AgentCodeIn
	WHERE 
		TagDate = @sMaxTagDate
		AND ff.IsGenTag = 'Y'


	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	-- CreditAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	INSERT INTO #sCurrRate
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)
	SELECT  
		wCurr AS wCurrCode,
        wToCurr AS wToCurrCode,
        wFxRate,
        'D' AS wRateType
    FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', RollsMary.dbo.fnUTC8Now())


	-- added on 05/05/2020
	INSERT INTO #tmpCurrRate
	(
	    wCurrCode,
	    wCName,
	    wEName,
	    wFxRate,
	    wFxRateDivide,
	    wFxRate_Mth,
	    wFxRateDivide_Mth,
	    wToCurrCode,
	    wCurrCodeAvailable
	)
	SELECT 
	wCurrCode,
    wCName,
    wEName,
    wFxRate,
    wFxRateDivide,
    wFxRate_Mth,
    wFxRateDivide_Mth,
    wToCurrCode,
    wCurrCodeAvailable
	FROM RollsMary.[dbo].[fnGetCurrList_All]('HKD', '', '', '')



	 
	--------------------------------------------------
	IF (@sTagFilterJson = '')
		SET @sTagFilterJson = @sFilterJson

	IF (@sTagFilterJson <> '')
	BEGIN
		SELECT 
			-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
			@sShowType = ISNULL(ShowType, 'N'),
			@sShowIdentity = ISNULL(ShowIdentity, 'L'),
			@sFreezeAmt = ISNULL(FreezeAmt, ''),
			@sShowHoldComm = ISNULL(ShowHoldComm, ''),
			@sShowShare = ISNULL(ShowShare, ''),
			@sShowMthInterest = ISNULL(ShowMthInterest, ''),
			@sShowHoldStore = ISNULL(ShowHoldStore, ''),
			@sIsNoIOU = CASE WHEN ISNULL(IsNoIOU, '') = '' THEN 'N' ELSE IsNoIOU END
		FROM OPENJSON(@sTagFilterJson) 
		WITH (			 	  
			-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			ShowType				VARCHAR(2)		'$.ShowType',
			ShowIdentity			VARCHAR(1)		'$.ShowIdentity', 	
			FreezeAmt				VARCHAR(1)		'$.FreezeAmt',
			ShowHoldComm			VARCHAR(1)		'$.ShowHoldComm', 
			ShowShare				VARCHAR(1)		'$.ShowShare', 
			ShowMthInterest			VARCHAR(1)		'$.ShowMthInterest', 
			ShowHoldStore			VARCHAR(1)		'$.ShowHoldStore',
			IsNoIOU					VARCHAR(1)		'$.IsNoIOU'
		);
	END
	--------------------------------------------------------------
	INSERT INTO #sTmpAgentFilterList
	(
	    AgentCodeIn,
	    AgentLevel
	)
	SELECT 
		fal.AgentCodeIn,
		ma.wAgentLevel AS AgentLevel
	FROM #sFilterAgentList fal 
	INNER JOIN RollsMary.dbo.mAgent ma
		ON fal.AgentCodeIn = ma.wAgentCodeIn

	INSERT INTO #sShareAgentList
	(
		wAgentCodeIn
	)
	SELECT 
		DISTINCT 
		mab.wAgentCodeIn 
	FROM RollsMary.dbo.mAgentBal mab
	INNER JOIN #sFilterAgentList fil
		ON fil.AgentCodeIn = mab.wAgentCodeIn
	WHERE 
		(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)

	INSERT INTO #sShareAgentFillList
	(
	    wAgentCodeIn,
	    wLvlAgentCodeIn
	)
	SELECT 
		mal.wAgentCodeIn, 
		mal.wLvlAgentCodeIn
	FROM RollsMary.dbo.mAgentLevel mal
	INNER JOIN #sShareAgentList csal
		ON csal.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE 
		mal.wExpireYearMth = '';


	-- 1.直接信貸 + 代理/股東線/全部  [有戶口/沒戶口] 
	IF @sShowType IN ('D', 'SD') BEGIN
		----直接授信 = 自己加非直接授信下線 ----------------------------------------		
		IF @sAgentCodeIn = '' BEGIN
			-- 1.1 直接信貸 + 代理/股東線/全部  【沒戶口】			
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
			SELECT 
				f.wAgentCodeIn,
                f.wLvlAgentCodeIn,
                f.wAgentLevel 
			FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList('', 'Y') f WHERE f.wAgentLevel >= 3
		END
		ELSE 
		BEGIN  		
			--- 1.2 直接信貸 + 代理/股東線/全部 + 戶口
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
			SELECT 
				f.wAgentCodeIn,
                f.wLvlAgentCodeIn,
                f.wAgentLevel 
			FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn, 'Y') f WHERE f.wLvlAgentCodeIn = @sAgentCodeIn
		END 

		IF (@sShowIdentity = 'A')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping sagf
			LEFT JOIN #sShareAgentFillList ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NOT NULL
		END
		ELSE IF (@sShowIdentity = 'S')
		BEGIN
			DELETE sagf
			FROM #sAgentGrouping sagf
			LEFT JOIN #sShareAgentFillList ssavf
				ON ssavf.wLvlAgentCodeIn = sagf.wLvlAgentCodeIn
			WHERE ssavf.wAgentCodeIn IS NULL
		END
	END
	-- 2. 全部 + 單一/包下線, 戶口 + 代理/股東線/全部 + 單一/包下線  
	---即，A.查詢"全部"; B.當填寫戶口時, 身份按"全部"查詢;  
	ELSE IF @sShowIdentity = 'L' OR LEN(@sAgentCodeIn) > 0  
	BEGIN	
		--- 2.1 全部 + 單一,  戶口 + 代理/股東線/全部 + 單一
		--  (即  單一(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則不包含下線) )
		IF @sShowType IN ('N', 'Y') --全部+單一
		BEGIN
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				sfal.AgentCodeIn, 
				sfal.AgentCodeIn
			FROM #sFilterAgentList sfal
			GROUP BY
				sfal.AgentCodeIn
			ORDER BY
				sfal.AgentCodeIn
		END
	END
	--3. 代理/股東 + 單一/包下線 [沒填戶口]
	ELSE BEGIN
		/*備註:以下情況為"不查詢戶口":
		  -- 代理+單一 = 代理+包下線
		  -- 股東+單一 = 股東+包下線
		*/	
		---	3.1 代理 + 單一/包下線-------------------------------------------------------------
		IF (@sShowIdentity = 'A' AND @sShowType IN ('N', 'Y'))  --代理+單一(有戶口顯示單個代理,沒戶口:顯示所有代理)
		BEGIN
			;WITH cteShareAgentListAll AS (
			SELECT 
				DISTINCT
				mal.wAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel mal
			INNER JOIN #sShareAgentList ca
				ON ca.wAgentCodeIn = mal.wLvlAgentCodeIn
			WHERE 
				ca.wAgentCodeIn IS NOT NULL
				AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCageRollYearMth)
			)
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel mal
			INNER JOIN #sFilterAgentList fil
				ON mal.wAgentCodeIn = fil.AgentCodeIn		
			LEFT JOIN cteShareAgentListAll sala
				ON sala.wAgentCodeIn = mal.wAgentCodeIn
			WHERE 
				sala.wAgentCodeIn IS NULL
				AND mal.wExpireYearMth = ''
		END
																								
		-----3.2 股東線 + 單一/包下線--------------------------------------------------------------
		ELSE IF (@sShowIdentity = 'S' AND @sShowType IN ('N', 'Y')) --股東+單一:有戶口顯示單個股東,沒戶口顯示所有股東
		BEGIN
			-- 股東線 = 尚有股本的股東線+連下線戶口
			-- 股東+包含下線:有戶口顯示該股東及其下線,沒戶口顯示所有股東
			INSERT INTO	#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel mal
			INNER JOIN #sShareAgentList sal
				ON sal.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN #sFilterAgentList sfal
				ON mal.wAgentCodeIn = sfal.AgentCodeIn
			WHERE 
				mal.wExpireYearMth = ''
				AND mal.wAgentLevel != 1			
		END
	END
	-------------------

	----------------------------------------------------------------------------
	CREATE TABLE #sIOUTran(
		wAgentCodeIn	VARCHAR(14),
		wCurDateTime	DATETIME2(7),
		wDayPassed		INT
	);
	;WITH cteAgentGrouping AS (  ---此處過濾重複的股東單號	
		SELECT DISTINCT wAgentCodeIn,
			wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	)
	INSERT INTO #sIOUTran (
		wAgentCodeIn,
		wCurDateTime,
		wDayPassed
	)	
	SELECT  
		-- ROW_NUMBER() OVER (PARTITION BY iou.wAgentCodeIn ORDER BY  iou.wCurDateTime ) AS RowNum,
		fil.wAgentCodeIn,
		iou.wCurDateTime,
		wDayPassed = DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS DATE))),
					CASE WHEN iou.wStatus = 'O' THEN dbo.fnUTC8Now() ELSE iou.wDate END)
	FROM cteAgentGrouping fil
	INNER JOIN RollsMary.dbo.eIOUTran iou 
		ON iou.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
		iou.wStatus = 'O' 
		AND iou.wTranType LIKE '%O'  
	
		
	-- #sMaxNextOverdueDayPassed
	;with cteeIOUTranNextOverdueDayPassed AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY eiout.wAgentCodeIn ORDER BY  eiout.wCurDateTime DESC ) AS RowNum,
			eiout.wAgentCodeIn,
			eiout.wDayPassed
		FROM #sIOUTran eiout
		WHERE 
			eiout.wDayPassed >= -2 
			AND eiout.wDayPassed <= 0
	)
	INSERT INTO #sMaxNextOverdueDayPassed
	(
	    wAgentCodeIn,
	    wDayPassed
	)
	SELECT
		wAgentCodeIn,
		wDayPassed
	FROM cteeIOUTranNextOverdueDayPassed emnodp 
	WHERE RowNum = 1

	
	;WITH cteAgentGrouping AS (  ---此處過濾重複的股東單號	
		SELECT 
			DISTINCT wAgentCodeIn,
			wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	), 
	cteIOUList AS (
		SELECT 
			--wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			wAgentCodeIn = CASE WHEN @sShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, miou.wCreditDay, CAST(ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0  THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed =CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END
			,miou.wOverdue
			,miou.wRollSource,
			miou.wMType
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN cteAgentGrouping fil -- updated on 26/09/2019
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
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
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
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
			,wIOUCount = COUNT(cil.wAgentCodeIn) 
			,wOverdueCount = COUNT(case when cil.wOverdue = 'Y' then 1 else null end)
			,wHoldCommRMCount = SUM(CASE WHEN cil.wRollSource = 'HOLD_COMM' THEN 1 ELSE 0 end)
		FROM 
			cteIOUList cil		
		GROUP BY 
			cil.wAgentCodeIn		
	)
	INSERT INTO #sResult_IOU
	( 
		wAgentCodeIn ,
	    wAmountHKD ,
	    wOverdueHKD ,
	    wAlmostDueHKD ,
		wFreezeAmtHKD ,
        wActualOverdueAmtHKD, 
	    wDayPassed ,
	    wIOUCount ,
	    wOverdueCount,
		wIsHoldComm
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
		wIsHoldComm				= MAX(CASE WHEN wHoldCommRMCount > 0 THEN 'Y' ELSE 'N' END)
	FROM 
    	cteIOUALL iou
	GROUP BY iou.wAgentCodeIn
	ORDER BY iou.wAgentCodeIn

	----------------------------------------------------------------------------
    -- for filter out agent for display, example, agent has no outstanding nor almost ourstanding
    ----------------------------------------------------------------------------
	;WITH cteAgent AS (
		SELECT 
			fil.AgentCodeIn AS wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma
		INNER JOIN
			#sFilterAgentList fil ON ma.wAgentCodeIn = fil.AgentCodeIn 
		GROUP BY 
			fil.AgentCodeIn
	)	
	DELETE iou FROM #sResult_IOU iou LEFT JOIN cteAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn WHERE a.wAgentCodeIn IS NULL

	IF (@sFreezeAmt = 'D')
	BEGIN
		;WITH cteCapitalTranFreezeDtl AS (
			SELECT ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
			FROM Rollsmary.dbo.eCapitalTranFreezeDtl ectfd
			INNER JOIN #sAgentGrouping stgll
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
								WHEN miou.wMType IN (
										'Y'
										,'F'
										)
									THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								END
							) DESC
					) AS wSeq,
				CASE WHEN miou.wMType IN ('Y','F')
				THEN  
					DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				ELSE
					DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				END AS wDayPassed
			FROM Rollsmary.dbo.mAgentIOU miou
			LEFT JOIN cteCapitalTranFreezeDtl ectfd
				ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
				AND miou.wRefNo = ectfd.wIOURefNo	
			INNER JOIN #sAgentGrouping stgll
				ON stgll.wAgentCodeIn = miou.wAgentCodeIn
			WHERE 
				(stgll.wLvlAgentCodeIn = @sAgentCodeIn OR @sShowType <> 'N' OR @sAgentCodeIn = '')
				AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
				AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
				AND miou.wMType <> 'CH'
		)
		-- 扣除凍結數後的最長天期
		INSERT INTO #sAgentDayPassWithFreeze
		(
			AgentCodeIn,
			DayPassed
		)
		SELECT 
			DISTINCT 
			cdp.wAgentCodeIn,
			cdp.wDayPassed 
		FROM cteDayPassed cdp
		WHERE wSeq = 1
	END


	------
	-- added on 05/05/2020
	INSERT INTO #sSpecialIOU
	(
	    wAgentCodeIn,
	    wRefNo,
	    wCompNo,
	    wCageCodeIn,
	    wOutstanding,
	    wOutstandingHKD,
	    wMType,
	    wTranType,
	    wRateType,
	    wSourceFxRate,
	    wIsSettle,
	    wCurrCode,
	    wSourceCurrCode
	)
	SELECT
    iou.wAgentCodeIn,
    iou.wRefNo,
    iou.wCompNo,
    iou.wCageCodeIn,
    iou.wAmount AS wOutstanding,
    iou.wAmountHKD AS wOutstandingHKD,
    iou.wType AS wMType,
    iou.wTranType,
    iou.wRateType,
    iou.wSourceFxRate,
    CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle,
    iou.wCurrCode,
    iou.wSourceCurrCode
	FROM #sFilterAgentList al
		INNER JOIN RollsMary.dbo.eSpecialIOUTran iou
		on al.AgentCodeIn = iou.wAgentCodeIn
		WHERE iou.wStatus = 'O'
		AND iou.wTranType IN ('CWO','TSO')	


   -- added on 05/05/2020
   INSERT INTO #sAgentOutstandingStore
   (
       wAgentCodeIn,
       OutstandingStore
   )
   SELECT
   iou.wAgentCodeIn,
   SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS OutstandingStore
   FROM #sSpecialIOU iou
   LEFT JOIN #tmpCurrRate curr
		ON curr.wToCurrCode = iou.wCurrCode
   LEFT JOIN #tmpCurrRate currSrc
		ON currSrc.wToCurrCode = iou.wSourceCurrCode
   GROUP BY iou.wAgentCodeIn

	----------------------------------------------------------------------------
    -- END filter out agent
    ----------------------------------------------------------------------------

	;WITH cteAgentGrouping AS (    --此處過濾重複的股東單號
		SELECT DISTINCT wAgentCodeIn,
			wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	),
	cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(eip.wCurPenalty,0)- ISNULL(eip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(eip.wCurPenaltyHKD,0)- ISNULL(eip.wTotSettleAmtHKD,0))
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
		INNER JOIN cteAgentGrouping fil 
			ON eip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1 
			AND eip.wStatus = 'O'
			AND 
			(
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) > 1
				OR ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0) < 0)
        GROUP BY
        	fil.wLvlAgentCodeIn
    )
	INSERT INTO #sResult_Penalty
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

	INSERT INTO #sTmpCreditNoticeFlowLvl
	(
	    Title,
	    NoticeFlowType
	)
	EXEC spq.GetCreditControlNoticeTitleList

	;WITH cteLatestNoticeDate AS (
		SELECT DISTINCT
			ccn.AgentCodeIn,
			MAX(ccn.NoticeDate) AS LatestNoticeDate
		FROM dbo.CreditControlNotice ccn
		INNER JOIN #sFilterAgentList fil 
			ON ccn.AgentCodeIn = fil.AgentCodeIn
		GROUP BY ccn.AgentCodeIn
	),
	cteAgentBoss AS(
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY fil.AgentCodeIn ORDER BY ab.wCreateDate )AS RowNum,
			fil.AgentCodeIn AS AgentCodeIn,
			ab.wAgentCodeIn AS BossAgentCodeIn
		FROM #sFilterAgentList fil
		INNER JOIN RollsMary.dbo.mAgent ab
			ON fil.AgentCodeIn = ab.wUpLvlAgentCodeIn 
			AND ab.wAuthIdentity = 'BOSS'
			AND ab.wStatus = 'A'	
	),
	cteChipStoreAmt AS (
		SELECT 
			fil.AgentCodeIn AS wAgentCodeIn,
			SUM(mab.wStoreCashChip * er.FxRate) AS ChipStoreAmt,
			SUM(mab.wStoreChip * er.FxRate) AS ChipIAmt 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN #sFilterAgentList fil 
			ON fil.AgentCodeIn = mab.wAgentCodeIn 
		INNER JOIN #sCurrRate er 
			ON mab.wCurrCode = er.CurrCode
		GROUP BY fil.AgentCodeIn
	), 
	cteCreditAmt AS (
		--  change to use #CurrRate_CreditAmt 30/10/2019
		SELECT
			fil.AgentCodeIn AS wAgentCodeIn,
			SUM(ect.wCreditAmt * 1/scrca.FxRate) AS CreditAmt,
			SUM(ect.wCreditCapitalAmt * 1/scrca.FxRate) AS CreditCapitalAmt,
			SUM(ect.wCapitalAmt * 1/scrca.FxRate) AS CapitalAmt,
			SUM(ect.wMthInterestAmt * 1/scrca.FxRate) AS MthInterestAmt,
			SUM(ect.wMasterCasinoCreditAmt * 1/scrca.FxRate) AS MasterCasinoCreditAmt,
			SUM((ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCapitalAmt + ect.wMthInterestAmt + ect.wMasterCasinoCreditAmt) * 1/scrca.FxRate) AS TotalCreditAmt
		FROM  
		RollsMary.dbo.eCreditTran ect
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ect.wAgentCodeIn
		INNER JOIN #sCurrRate_CreditAmt scrca 
			ON scrca.CurrCode = 'HKD'
			AND ect.wCurrCode = scrca.ToCurrCode
		WHERE ect.wStatus = 'O'
		GROUP BY fil.AgentCodeIn
	),  
	cteAgentFreeze AS (	
		-- 凍結借貸存款卡
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wFreezeAmtHKD = SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.FxRate END ELSE 0 END),
            wFreezeAmtLineHKD = SUM(ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.FxRate END)
		FROM 
        	RollsMary.dbo.mAgentBal ab
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ab.wAgentCodeIn = al.wAgentCodeIn
        LEFT JOIN #sCurrRate_IOU scr 
			ON ab.wCurrCode = scr.CurrCode
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	), 
	cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END), --OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致,參考是[RollsMary].[spq].[GetAgentSummaryCredit_FreezeDtl]和[RollsMary].[spq].[GetAgentSummaryCredit_UpLvl_V3],區別是:這裡是被上線凍結的數，GetAgentSummaryCredit_FreezeDtl裡面是凍結下線的數
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END)
		FROM RollsMary.dbo.eCapitalTranFreezeDtl ectd WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
			ON ectd.wIOURefNo = iou.wRefNo 
			AND ectd.wIOURid = iou.RowID 
		LEFT JOIN RollsMary.dbo.eSpecialIOUTran spiou 
			ON ectd.wIOURefNo = spiou.wRefNo 
			AND ectd.wIOURid = spiou.RowID 
		LEFT JOIN #sCurrRate_IOU curr 
			ON curr.CurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_IOU spcurr 
			ON spcurr.CurrCode = spiou.wCurrCode 
		LEFT JOIN #sCurrRate_IOU currSrc 
			ON currSrc.CurrCode = iou.wSourceCurrCode
	    LEFT JOIN #sCurrRate_IOU spcurrSrc 
			ON spcurrSrc.CurrCode = spiou.wSourceCurrCode 
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	),
	cteAllBFTranSum AS (  
		--欠消費數
		SELECT 
			wAgentCodeIn,SUM(ISNULL(wInAmtHKD,0) - ISNULL(wTotSetAmtHKD,0)) AS wOutstandAmt
		FROM RollsMary.dbo.eBFTran ebt WITH (NOLOCK) 
		INNER JOIN #sFilterAgentList sfal
			ON sfal.AgentCodeIn = ebt.wAgentCodeIn
		WHERE wItemGrp = 'BFEXP' AND wActionType = ''
		GROUP BY wAgentCodeIn
	),	
	cteLabelCount AS (
		SELECT
			ccts.AgentCodeIn,
			COUNT(ccts.AgentCodeIn) AS LabelCount
		FROM #sCreditControlTagSnapshot ccts
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ccts.AgentCodeIn
		GROUP BY ccts.AgentCodeIn
	),
	cteFollowingStatus AS ( --added on 30/10/2019 
		SELECT 
			ccts.AgentCodeIn, 
			CASE WHEN ccc.NextFollowDate > @sToday THEN 'T'
				WHEN CONVERT(DATE, ccc.UpdDT) >= @sToday THEN 'P' 
				ELSE 'W' 
			END AS RecStatus
		FROM #sCreditControlTagSnapshot ccts
		LEFT JOIN #sResult_IOU iou
			ON ccts.AgentCodeIn = iou.wAgentCodeIn		
		LEFT JOIN dbo.CreditControlContact ccc
			ON ccc.AgentCodeIn = ccts.AgentCodeIn
			AND ccc.RecStatus = 'A'
		WHERE
			ccts.SeqNo = -1
	),
	--  notice status + title
	cteCreditControlNotice AS (
		SELECT
		ROW_NUMBER() OVER (PARTITION BY ccn.AgentCodeIn ORDER BY ccn.CrtTimestamp DESC) AS RowNum,
		ccn.AgentCodeIn,
		ccn.ApprovalStatus,
		ccn.NoticeTitle
		FROM #sFilterAgentList fil
		INNER JOIN dbo.CreditControlNotice ccn
			ON fil.AgentCodeIn = ccn.AgentCodeIn
		WHERE ccn.NoticeDate = @sToday
	),
	cteLatestCreditControlNotice AS (
		SELECT 
		cccn.AgentCodeIn,
		cccn.ApprovalStatus,
		cccn.NoticeTitle
		FROM cteCreditControlNotice cccn
		WHERE RowNum = 1
	),
	cteRtnOverDueIOU  AS (
		SELECT 
			eiou.wAgentCodeIn,
			eiou.wDate,
			eiou.wCurDateTime,
			eiou.wCheckOutDateTime,
			eiou.wLastSettleDate,
			eiou.wCreditDay
		FROM RollsMary.dbo.eIOUTran eiou
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = eiou.wAgentCodeIn
		Where
			(eiou.wCheckOutDateTime IS NOT NULL)
			AND (eiou.wLastSettleDate IS NOT NULL)
			AND RIGHT(eiou.wTranType, 1) = 'O'
			AND	DATEDIFF(DAY, CAST(eiou.wCheckOutDateTime AS DATE) , eiou.wLastSettleDate) - eiou.wCreditDay  > 0			
			AND (@sShowHoldComm = '' OR (CASE WHEN eiou.wRollSource = 'HOLD_COMM' THEN 'Y' ELSE 'N' END = @sShowHoldComm)) -- HOLD佣
			AND (@sShowShare = '' OR (CASE WHEN eiou.wRollSource IN ('CAPITAL', 'CAPITAL_M') THEN 'Y' ELSE 'N' END = @sShowShare)) -- 股本
			AND (@sShowMthInterest = '' OR (CASE WHEN eiou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'Y' ELSE 'N' END = @sShowMthInterest)) -- 月息
			AND (@sShowHoldStore = '' OR (CASE WHEN eiou.wRollSource = 'HOLD_STORE' THEN 'Y' ELSE 'N' END = @sShowHoldStore)) -- 凍卡
		
		UNION ALL

		SELECT 
			esiou.wAgentCodeIn,
			esiou.wDate,
			esiou.wCurDateTime,
			esiou.wCheckOutDateTime,
			esiou.wLastSettleDate,
			esiou.wCreditDay
		FROM RollsMary.dbo.eSpecialIOUTran esiou
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = esiou.wAgentCodeIn
		where
			(esiou.wCheckOutDateTime IS NOT NULL)
			AND (esiou.wLastSettleDate IS NOT NULL)
			AND RIGHT(esiou.wTranType, 1) = 'O'
			AND	DATEDIFF(DAY, CAST(esiou.wCheckOutDateTime AS DATE) , esiou.wLastSettleDate) - esiou.wCreditDay  > 0			
			AND (@sShowHoldComm = '' OR (CASE WHEN esiou.wRollSource = 'HOLD_COMM' THEN 'Y' ELSE 'N' END = @sShowHoldComm)) -- HOLD佣
			AND (@sShowShare = '' OR (CASE WHEN esiou.wRollSource IN ('CAPITAL', 'CAPITAL_M') THEN 'Y' ELSE 'N' END = @sShowShare)) -- 股本
			AND (@sShowMthInterest = '' OR (CASE WHEN esiou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'Y' ELSE 'N' END = @sShowMthInterest)) -- 月息
			AND (@sShowHoldStore = '' OR (CASE WHEN esiou.wRollSource = 'HOLD_STORE' THEN 'Y' ELSE 'N' END = @sShowHoldStore)) -- 凍卡
	),	
	cteLastRtnDate AS (
		SELECT
			crodi.wAgentCodeIn AS AgentCodeIn,
			MAX(crodi.wLastSettleDate) AS LastRtnDate
		FROM cteRtnOverDueIOU crodi
		GROUP BY crodi.wAgentCodeIn
	),
	cteLitigate AS ( --出最早果個開始訴訟日期 (個條有結束日期就吾睇) --OP38413
	SELECT ROW_NUMBER() OVER (PARTITION BY ccl.AgentCodeIn ORDER BY ccl.LitigateStartDate, ccld.RecDate DESC) AS RowNum, 
	ccl.AgentCodeIn,
	ccl.RowID, 
	ccl.LitigateStartDate, 
	ccl.LitigateEndDate,
	ccld.RecDate, 
	ccld.RecRemark 
	FROM #sFilterAgentList AS fil
	INNER JOIN dbo.CreditControlLitigate AS ccl
	ON fil.AgentCodeIn = ccl.AgentCodeIn
	LEFT JOIN dbo.CreditControlLitigateDtl AS ccld
	ON ccld.CreditLitigateRID = ccl.RowID
	AND ccld.RecStatus = 'A'
	WHERE 
	 ccl.LitigateEndDate IS NULL
	 AND ccl.RecStatus = 'A'

	)

	INSERT INTO #RtnTable
	(
	    AgentCName,
	    AgentCode_Display,
	    AgentCode,
	    AgentCodeIn,
	    AmountHKD,
	    OverdueHKD,
	    AlmostDueHKD,
		ActualOverdueAmtHKD,
	    DayPassed,
	    LatestContactDT,
	    LatestNoticeDate,
	    PenaltyHKD,
	    IsFreezedAmtHKD,
	    RecStatus,
	    AppointmentStatus,
	    HaveSolution,
	    ArrearageAmt,
	    StoreAmt,
	    ChipIAmt,
	    CreditAmt,
		CreditCapitalAmt,
		CapitalAmt,
		MthInterestAmt,
		MasterCasinoCreditAmt,
		TotalCreditAmt,
		OutstandingStoreAmt, -- added on 05/05/2020
	    SolutionExpireDate,
	    AppointmentDate,
	    CreditFollower,
	    CreditTeamName,

		-- added on 10/01/2020
		Response,
		Solution,
		Remark,
		AssetDate,
		AssetRemark,
		LitigateDate,
		LitigateRemark,

	    HaveBoss,
	    LabelCount,
	    AgentNo,
	    AgentCode_Src,
	    AgentCode_Old,
	    PhotoAgentCodeIn,
		ApprovalStatus, -- 審批狀態 -- added on 28/02/2020
		NoticeTitle, -- 通報類型 -- added on 28/02/2020
		LastRtnDate, -- 最後回款日期 -- added on 28/02/2020
		IsStopMDisplay -- 已停M -- added on 26/05/2020 
	)
    SELECT
    	wAgentCName = ISNULL(a.wCName, '') + CASE WHEN ISNULL(a.wNickName,'') = '' THEN '' ELSE ' (' + a.wNickName + ')' END, 
		a.wAgentCode_Display,
		a.wAgentCode,
    	sfal.AgentCodeIn, 
		ISNULL(iou.wAmountHKD, 0), 
		ISNULL(iou.wOverdueHKD, 0), 
		ISNULL(iou.wAlmostDueHKD, 0),
		ISNULL(iou.wActualOverdueAmtHKD, 0),
		ISNULL(iou.wDayPassed, 0),

		ccc.ContactDate AS LatestContactDT,
		clnd.LatestNoticeDate,
        ISNULL(ioup.wIOUPenaltyHKD, 0) AS wPenaltyHKD,
		CASE WHEN @sShowType = 'D' THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0) ELSE ISNULL(aif.wIsFreezedAmtHKD, 0) END AS wIsFreezedAmtHKD,	--CHANGE FOR Task R#22422 OP#4233 
		ISNULL(cfs.RecStatus, 'N') ,
		ccc.AppointmentStatus AS wAppointmentStatus,
		CASE WHEN ISNULL(iou.wOverdueHKD, 0) > 0 THEN
			CASE WHEN ccs.SolutionExpDate >= @sToday THEN 'Y' ELSE 'N' END 
			ELSE '' END AS wHasPlan,
		ISNULL(abf.wOutstandAmt, 0),
		ISNULL(cssa.ChipStoreAmt, 0) AS StoreAmt,
		ISNULL(cssa.ChipIAmt, 0) AS ChipIAmt,
		ISNULL(cca.CreditAmt, 0) AS CreditAmt,
		ISNULL(cca.CreditCapitalAmt, 0) AS CreditCapitalAmt,
		ISNULL(cca.CapitalAmt, 0) AS CapitalAmt,
		ISNULL(cca.MthInterestAmt, 0) AS MthInterestAmt,
		ISNULL(cca.MasterCasinoCreditAmt, 0) AS MasterCasinoCreditAmt,
		ISNULL(cca.TotalCreditAmt, 0) AS TotalCreditAmt,
		ISNULL(saos.OutstandingStore, 0) AS OutstandingStoreAmt, -- added on 05/05/2020
		--

		ccs.SolutionExpDate AS SolutionExpireDate,
		ccc.AppointmentDate,
		ISNULL(tl.UsrName, '') AS CreditFollower,
		ISNULL(tl.TeamName, '') AS CreditTeamName,

		-- 
		ISNULL(ccc.Response, N'') AS Response,
		ISNULL(ccs.Solution,N'') AS Solution,
		ISNULL(ccc.Remark,N'') AS Remark,
		cccd.RecStartDate AS AssetDate,
		ISNULL(cccd.RecRemark, '') AS AssetRemark, 
		cl.LitigateStartDate AS LitigateDate, 
		ISNULL(cl.RecRemark, '') AS LitigateRemark, 		
		CASE WHEN aboss.BossAgentCodeIn IS NOT NULL THEN 'Y' ELSE 'N' END AS HaveBoss,
		ISNULL(clc.LabelCount, 0) AS LabelCount,
		a.wAgentNo AS AgentNo,
		a.WAgentCode_Src AS AgentCode_Src,
		a.wAgentCode_Old AS AgentCode_Old,
		CASE WHEN aboss.BossAgentCodeIn IS NOT NULL THEN CAST(aboss.BossAgentCodeIn AS BIGINT) ELSE CAST(sfal.AgentCodeIn AS BIGINT) END,
		ISNULL(clccn.ApprovalStatus, '') AS ApprovalStatus,
		ISNULL(clccn.NoticeTitle, '') AS NoticeTitle,
		clrd.LastRtnDate,
		CASE WHEN mae.wStopM = 'Y' THEN N'停M' ELSE N'' END AS IsStopMDisplay -- added on 26/05/2020
    FROM #sFilterAgentList sfal
	INNER JOIN RollsMary.dbo.mAgent a 
		ON sfal.AgentCodeIn = a.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgentExt AS mae
		ON mae.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN #sResult_IOU iou
		ON iou.wAgentCodeIn = sfal.AgentCodeIn    
	LEFT JOIN cteAgentBoss aboss 
		ON sfal.AgentCodeIn = aboss.AgentCodeIn
		AND aboss.RowNum = 1
	LEFT JOIN cteChipStoreAmt cssa 
		ON sfal.AgentCodeIn = cssa.wAgentCodeIn
	LEFT JOIN cteCreditAmt cca 
		ON sfal.AgentCodeIn = cca.wAgentCodeIn
    LEFT JOIN dbo.CreditControlContact ccc 
		ON ccc.AgentCodeIn = sfal.AgentCodeIn
		AND ccc.RecStatus = 'A'
	LEFT JOIN dbo.CreditControlSolution ccs
		ON ccc.SolutionRID = ccs.RowID 
		AND ccs.RecStatus = 'A'
	LEFT JOIN cteLatestNoticeDate clnd 
		ON clnd.AgentCodeIn = sfal.AgentCodeIn
    LEFT JOIN #sResult_Penalty ioup 
		ON sfal.AgentCodeIn = ioup.wAgentCodeIn
	LEFT JOIN cteAgentIsFreezed aif 
		ON aif.wAgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN cteAllBFTranSum abf 
		ON abf.wAgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN #sTeamList tl 
		ON tl.AgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN cteLabelCount clc 
		ON clc.AgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN cteFollowingStatus cfs 
		ON cfs.AgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN  dbo.CreditControlContactDtl cccd
		ON cccd.ContactRID = ccc.RowID AND cccd.RecType = 'ASSET'
	--LEFT JOIN dbo.CreditControlContactDtl cccd2
	--	ON cccd2.ContactRID = ccc.RowID AND cccd2.RecType = 'LITIGATE'
	LEFT JOIN cteLitigate cl 
		ON sfal.AgentCodeIn = cl.AgentCodeIn AND cl.RowNum = 1
	LEFT JOIN cteLatestCreditControlNotice clccn
		ON clccn.AgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN cteLastRtnDate clrd
		ON clrd.AgentCodeIn = sfal.AgentCodeIn
	LEFT JOIN #sAgentOutstandingStore AS saos -- added on 05/05/2020
		ON saos.wAgentCodeIn = sfal.AgentCodeIn
	WHERE 
		a.wStatus <> 'T'
		AND a.wAgentLevel >= 3
		--AND (
		--	ISNULL(tl.IsDownLine, 'N') = 'N' 
		--	OR (tl.IsDownLine = 'Y' AND ISNULL(iou.wOverdueHKD, 0) <> 0))

	 ------------------------------------------- Final Filter ---------------------------------------------------
	 IF (@sIsShowPhoto = 'Y') BEGIN
		 ;WITH cteAgentPhoto AS (
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY doc.wRefRID ORDER BY doc.wUpdDt DESC)AS RowNum,
				rtn.PhotoAgentCodeIn,
				doc.wFileData AS FileData
			FROM RollsMary_Doc.dbo.eDocument doc
			INNER JOIN #RtnTable rtn 
				ON rtn.PhotoAgentCodeIn = doc.wRefRID
			WHERE
				doc.wCategory = 'AGENT'
				AND doc.wType = 'PHOTO'
				AND doc.wStatus = 'A'
				AND (doc.wSizeType = 'S' OR doc.wGuid is null OR doc.wGuid = '')
		 )
		 INSERT INTO #sAgentPhotoList
		 (
			 PhotoAgentCodeIn,
			 FileData
		 )
		 SELECT 		
			cap.PhotoAgentCodeIn,
			cap.FileData 
		 FROM cteAgentPhoto cap
		 WHERE cap.RowNum = 1
	 END 

	 ;WITH cteResult AS(
		 SELECT
			rtn.AgentCode_Display,
			rtn.AgentCName,
			rtn.AgentCodeIn,
			rtn.LatestContactDT,
			rtn.LatestNoticeDate,
			rtn.RecStatus,
			CASE WHEN @sFreezeAmt = 'D' THEN rtn.OverdueHKD - rtn.IsFreezedAmtHKD ELSE rtn.OverdueHKD END AS OverdueHKD,
			rtn.ActualOverdueAmtHKD,
			CASE WHEN @sFreezeAmt = 'D' THEN ISNULL(sadpwf.DayPassed, 0) ELSE rtn.DayPassed END AS DayPassed,
			CASE WHEN @sFreezeAmt = 'D' THEN rtn.AmountHKD - rtn.IsFreezedAmtHKD ELSE rtn.AmountHKD END AS AmountHKD,
			rtn.AlmostDueHKD AS NextOverdueAmt ,  -- 到期數 (萬)
			rtn.PenaltyHKD,
			rtn.IsFreezedAmtHKD,
			rtn.ArrearageAmt,
			rtn.StoreAmt,
			rtn.ChipIAmt,
			rtn.CreditAmt,
			rtn.CreditCapitalAmt,
			rtn.CapitalAmt,
			rtn.MthInterestAmt,
			rtn.MasterCasinoCreditAmt,
			rtn.TotalCreditAmt,
			rtn.OutstandingStoreAmt, -- added on 05/05/2020

			rtn.HaveSolution,
			rtn.Response,
			rtn.Solution,
			rtn.Remark,
			rtn.AssetDate,
			rtn.AssetRemark,
			rtn.LitigateDate,
			rtn.LitigateRemark,
			rtn.HaveBoss,
			rtn.SolutionExpireDate,
			rtn.AppointmentDate,		
			rtn.CreditFollower,
			rtn.CreditTeamName,
			rtn.LabelCount,
			CASE WHEN @sShowType IN ('D', 'SD') THEN 'Y' ELSE CASE WHEN @sShowIdentity = 'S' THEN 'Y' ELSE 'N' END END AS IncludeSubsidiary,
			rtn.AgentNo,
			rtn.AgentCode_Src,
			rtn.AgentCode_Old,
			rtn.AgentCode,
			cap.FileData AS Photo,
			rtn.ApprovalStatus, -- 審批狀態 -- added on 28/02/2020
			rtn.NoticeTitle, -- 通報類型 -- added on 28/02/2020
			rtn.LastRtnDate, -- 最後回款日期 -- added on 28/02/2020
			rtn.IsStopMDisplay,  -- 已停M -- added on 26/05/2020 
			lui2.SeqNo AS RowNum -- added on 6/03/2020 --按通報類型的等級排序
		FROM #RtnTable rtn
		LEFT JOIN #sAgentPhotoList cap
			ON cap.PhotoAgentCodeIn = rtn.PhotoAgentCodeIn
		LEFT JOIN #sMaxNextOverdueDayPassed cmnodp 
			ON cmnodp.wAgentCodeIn = rtn.AgentCodeIn	
		LEFT JOIN #sAgentDayPassWithFreeze sadpwf
			ON sadpwf.AgentCodeIn = rtn.AgentCodeIn
		LEFT JOIN dbo.LookUpItem lui
			ON rtn.NoticeTitle = lui.RecCode AND lui.RecStatus = 'A' AND lui.RecType = 'CREDIT_NOTICE_TITLE'
		LEFT JOIN #sTmpCreditNoticeFlowLvl stcnfl
			ON lui.Title = stcnfl.Title
		LEFT JOIN dbo.LookUpItem lui2
			ON stcnfl.NoticeFlowType = lui2.RecCode AND lui2.RecStatus = 'A' AND lui2.RecType = 'CREDIT_NOTICE_FLOW'
	),
	cteFilterResult AS (
		SELECT 
			cr.AgentCode_Display,
			cr.AgentCName,
			cr.AgentCodeIn,
			cr.LatestContactDT,
			cr.LatestNoticeDate,
			cr.RecStatus,
			cr.OverdueHKD,
			cr.ActualOverdueAmtHKD,
			cr.DayPassed,
			cr.AmountHKD,
			cr.NextOverdueAmt,
			cr.PenaltyHKD,
			cr.IsFreezedAmtHKD,
			cr.ArrearageAmt,
			cr.StoreAmt,
			cr.ChipIAmt,
			cr.CreditAmt,
			cr.CreditCapitalAmt,
			cr.CapitalAmt,
			cr.MthInterestAmt,
			cr.MasterCasinoCreditAmt,
			cr.TotalCreditAmt,
			cr.OutstandingStoreAmt, -- added on 05/05/2020
			cr.HaveSolution,
			cr.Response,
			cr.Solution,
			cr.Remark,
			cr.AssetDate,
			cr.AssetRemark,
			cr.LitigateDate,
			cr.LitigateRemark,
			cr.HaveBoss,
			cr.SolutionExpireDate,
			cr.AppointmentDate,
			cr.CreditFollower,
			cr.CreditTeamName,
			cr.LabelCount,
			'' AS ShowBadDebt,
			cr.IncludeSubsidiary,
			cr.AgentNo,
			cr.AgentCode_Src,
			cr.AgentCode_Old,
			cr.AgentCode,
			cr.Photo,
			cr.ApprovalStatus, -- 審批狀態 -- added on 28/02/2020
			cr.NoticeTitle, -- 通報類型 -- added on 28/02/2020
			cr.LastRtnDate, -- 最後回款日期 -- added on 28/02/2020
			cr.IsStopMDisplay,  -- 已停M -- added on 26/05/2020 
			cr.RowNum 
		FROM cteResult cr
		WHERE 
			(@sFreezeAmt <> 'D'
			OR (@sFreezeAmt = 'D' AND cr.AmountHKD > 0))
			AND (@sIsNoIOU = 'Y' OR (OverdueHKD != 0 OR DayPassed != 0 OR cr.AmountHKD != 0 OR cr.NextOverdueAmt != 0 OR cr.PenaltyHKD != 0 OR IsFreezedAmtHKD != 0))
	),
	cteRecordCount AS (
		SELECT
			-- 跟進狀態count
			SUM(CASE WHEN cr.RecStatus = 'W' THEN 1 ELSE 0 END) AS PendingCount,
			SUM(CASE WHEN cr.RecStatus = 'P' THEN 1 ELSE 0 END) AS FollowingCount,
			SUM(CASE WHEN cr.RecStatus = 'T' THEN 1 ELSE 0 END) AS FollowedCount,
			SUM(CASE WHEN cr.RecStatus = 'N' THEN 1 ELSE 0 END) AS NonFollowUpCount,
			-- 審批狀態 count
			SUM(CASE WHEN cr.ApprovalStatus = 'P' THEN 1 ELSE 0 END) AS WaitingCount,
			SUM(CASE WHEN cr.ApprovalStatus = 'A' THEN 1 ELSE 0 END) AS ApprovedCount,
			SUM(CASE WHEN cr.ApprovalStatus = 'R' THEN 1 ELSE 0 END) AS RejectedCount,
			SUM(CASE WHEN cr.ApprovalStatus = 'S' THEN 1 ELSE 0 END) AS SupervisorSuggestionCount,
			SUM(CASE WHEN cr.ApprovalStatus = 'C' THEN 1 ELSE 0 END) AS PresidentSuggestionCount
		FROM cteFilterResult cr
	)
	SELECT 
		cr.AgentCode_Display,
        cr.AgentCName,
        cr.AgentCodeIn,
        cr.LatestContactDT,
        cr.LatestNoticeDate,
        cr.RecStatus,
        cr.OverdueHKD,
		cr.ActualOverdueAmtHKD,
        cr.DayPassed,
        cr.AmountHKD,
        cr.NextOverdueAmt,
        cr.PenaltyHKD,
        cr.IsFreezedAmtHKD,
        cr.ArrearageAmt,
        cr.StoreAmt,
        cr.ChipIAmt,
        cr.CreditAmt,
		cr.CreditCapitalAmt,
		cr.CapitalAmt,
		cr.MthInterestAmt,
		cr.MasterCasinoCreditAmt,
		cr.TotalCreditAmt,
		cr.OutstandingStoreAmt, -- added on 05/05/2020
        cr.HaveSolution,
		cr.Response,
		cr.Solution,
		cr.Remark,
		cr.AssetDate,
		cr.AssetRemark,
		cr.LitigateDate,
		cr.LitigateRemark,
        cr.HaveBoss,
        cr.SolutionExpireDate,
        cr.AppointmentDate,
        cr.CreditFollower,
        cr.CreditTeamName,
        cr.LabelCount,
        '' AS ShowBadDebt,
        cr.IncludeSubsidiary,
		cr.AgentNo,
		cr.AgentCode_Src,
		cr.AgentCode_Old,
		cr.AgentCode,
		cr.Photo,
        crc.PendingCount,
        crc.FollowingCount,
        crc.FollowedCount,
		crc.NonFollowUpCount,
		cr.ApprovalStatus, -- 審批狀態 -- added on 28/02/2020
		cr.NoticeTitle, -- 通報類型 -- added on 28/02/2020
		cr.LastRtnDate, -- 最後回款日期 -- added on 28/02/2020
		cr.IsStopMDisplay,  -- 已停M -- added on 26/05/2020 
		crc.WaitingCount,
		crc.ApprovedCount,
		crc.RejectedCount,
		crc.SupervisorSuggestionCount,
		crc.PresidentSuggestionCount
	FROM cteFilterResult cr, cteRecordCount crc	
	ORDER BY cr.RowNum DESC, cr.AgentCodeIn




	IF OBJECT_ID('tempdb..#sFilterJsonAgentList') IS NOT NULL
		DROP TABLE #sFilterJsonAgentList
	IF OBJECT_ID('tempdb..#sFilterTagAgentList') IS NOT NULL
		DROP TABLE #sFilterTagAgentList
	IF OBJECT_ID('tempdb..#sFilterAgentList') IS NOT NULL
		DROP TABLE #sFilterAgentList
	IF OBJECT_ID('tempdb..#sFilterTeamAgentList') IS NOT NULL
		DROP TABLE #sFilterTeamAgentList
	IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
		DROP TABLE #RtnTable
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL
		DROP TABLE #sCurrRate_CreditAmt
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	
	IF OBJECT_ID('tempdb..#sTmpAgentFilterList') IS NOT NULL
		DROP TABLE #sTmpAgentFilterList
	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping
	IF OBJECT_ID('tempdb..#sShareAgentList') IS NOT NULL
		DROP TABLE #sShareAgentList
	IF OBJECT_ID('tempdb..#sShareAgentFillList') IS NOT NULL
		DROP TABLE #sShareAgentFillList
	IF OBJECT_ID('tempdb..#sResult_IOU') IS NOT NULL
		DROP TABLE #sResult_IOU
	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty
	IF OBJECT_ID('tempdb..#sMaxNextOverdueDayPassed') IS NOT NULL
		DROP TABLE #sMaxNextOverdueDayPassed
	IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran
	IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
		DROP TABLE #sTeamList
	IF OBJECT_ID('tempdb..#sCreditControlTagSnapshot') IS NOT NULL
		DROP TABLE #sCreditControlTagSnapshot
	IF OBJECT_ID('tempdb..#sAgentPhotoList') IS NOT NULL
		DROP TABLE #sAgentPhotoList
	IF OBJECT_ID('tempdb..#sAgentDayPassWithFreeze') IS NOT NULL
		DROP TABLE #sAgentDayPassWithFreeze
	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp
	IF OBJECT_ID('tempdb..#sTmpFollowDnAgentList') IS NOT NULL
		DROP TABLE #sTmpFollowDnAgentList
	IF OBJECT_ID('tempdb..#sTmpFilterAgentList') IS NOT NULL
		DROP TABLE #sTmpFilterAgentList
	IF OBJECT_ID('tempdb..#sTmpCreditNoticeFlowLvl') IS NOT NULL
		DROP TABLE #sTmpCreditNoticeFlowLvl		

	-- added on 05/05/2020
	

	IF OBJECT_ID('tempdb..#sSpecialIOU') IS NOT NULL
		DROP TABLE #sSpecialIOU

	IF OBJECT_ID('tempdb..#sAgentOutstandingStore') IS NOT NULL
		DROP TABLE #sAgentOutstandingStore
	
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

		
END
  

GO
