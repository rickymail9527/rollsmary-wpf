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
		@pFilterTeam = ''
	*/	
	@pFilterJson					NVARCHAR(MAX)	= '',					-- 普通Filter Json
	@pFilterTag						VARCHAR(1000)	= '',					-- Filter標籤
	@pFilterTeam					VARCHAR(1000)	= ''					-- FilterTeamRID
)
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @RtnResult TABLE  (
		AgentCodeIn				VARCHAR(14),
		AgentCode_Display		NVARCHAR(30),		-- 戶口號碼
		AgentCName				NVARCHAR(100),		-- 戶口名稱
		LatestContactDT			DATETIME2(7),		-- 最後聯絡日期
		LatestNoticeDate		DATE,				-- 上次通報日期
		RecStatus				VARCHAR(1),			-- 狀態
		OverdueHKD				NUMERIC(22,4),		-- 總過期欠款 (萬)
		DayPassed				INT,				-- 最長天期
		AmountHKD				NUMERIC(22,4),		-- 借貸 (萬)
		NextOverdueAmt			NUMERIC(22,4),		-- 到期數 (萬)
		PenaltyHKD				NUMERIC(22,4),		-- 罰息 (萬)
		IsFreezedAmtHKD			NUMERIC(22,4),		-- 凍結 (萬)
		ArrearageAmt			NUMERIC(22,4),		-- 欠消費 (萬)
		StoreAmt				NUMERIC(22,4),		-- 結存 (萬)
		ChipIAmt				NUMERIC(22,4),		-- 存卡 (萬)
		CreditAmt				NUMERIC(22,4),		-- 信貸額 (萬)
		HaveSolution			VARCHAR(1),			-- 方案
		HaveBoss				VARCHAR(1),			-- 有幕佬
		SolutionExpireDate		DATE,				-- 方案到期日
		AppointmentDate			DATE,				-- 約見日期
		CreditFollower			NVARCHAR(100),		-- 信貸跟進
		CreditTeamName			NVARCHAR(100),		-- 組別
		LabelCount				INT,
		ShowBadDebt				VARCHAR(1),
		IncludeSubsidiary		VARCHAR(1)
	)
	--*/

	DECLARE
		@sFilterJson					NVARCHAR(MAX) = ISNULL(@pFilterJson, ''),		-- Filter
		@sFilterTag						VARCHAR(1000) = ISNULL(@pFilterTag, ''),		-- Filter標籤
		@sFilterTeam					VARCHAR(1000) = ISNULL(@pFilterTeam, ''),		-- Filter Team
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
		@sShowBadDebt					VARCHAR(1) = ''			-- 壊賬: '' 顯示所有 / Y 包壞賬 / N 不包壞賬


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
		SolutionExpireDate			DATE,				-- 方案到期日
		AppointmentDate				DATE,				-- 約見日期
		CreditFollower				NVARCHAR(100),		-- 信貸跟進
		CreditTeamName				NVARCHAR(100),		-- 組別
		HaveBoss					VARCHAR(1),
		LabelCount					INT
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sCurrRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);
	-- For Agent Grouping & Agent Scope
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    

	CREATE TABLE #sShareAgentList (
		wAgentCodeIn	varchar(14)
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
		UsrName					NVARCHAR(30)
	)
	    
    SET @sNow = dbo.fnUTC8Now()
	SET @sToday =  CAST(@sNow AS DATE)
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn,'')	
	SET @sCageRollYearMth = CONVERT(VARCHAR(6), DATEADD(DAY, 1, @sNow), 112);
	SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts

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
	INSERT INTO #sFilterJsonAgentList
	(
	    AgentCodeIn
	)
	EXEC [spq].[GetCreditControlAgentFilterList] @pFilterJson = @sFilterJson -- nvarchar(max)
	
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
		1/ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())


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
		

	-- TO TEST: insertinto #sFilterAgentList will remove later
	--------------------------------------------------
	TRUNCATE TABLE #sFilterAgentList
	INSERT INTO #sFilterAgentList (
		AgentCodeIn
	)VALUES
		('1000010317'),
		('1000010332'),
		('1000010347'),
		('1000016079'),
		('1000040033'),
		('1600031678'),
		('1600032133'),
		('1600032163'),
		('2100031658'),
		('2500030538')-- ,
		-- ('1000010318')
	 
	--------------------------------------------------

	IF (@sTagFilterJson = '')
		SET @sTagFilterJson = @sFilterJson

	SELECT 
		-- ***基本
		@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
		@sShowType = ISNULL(ShowType, 'N'),
		@sShowIdentity = ISNULL(ShowIdentity, 'L'),
		@sFreezeAmt = ISNULL(FreezeAmt, ''),
		@sShowBadDebt = ISNULL(ShowBadDebt, '')
	FROM OPENJSON(@sTagFilterJson) 
	WITH (			 	  
		-- ***基本
		AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
		ShowType				VARCHAR(2)		'$.ShowType',
		ShowIdentity			VARCHAR(1)		'$.ShowIdentity', 	
		FreezeAmt				VARCHAR(1)		'$.FreezeAmt',
		ShowBadDebt				VARCHAR(1)		'$.ShowBadDebt'
	);


	IF (SELECT COUNT(*) FROM #sTeamList stl) = 0
	BEGIN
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
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.UserRID = mu.RowID
		INNER JOIN dbo.CreditTeam ct
			ON ctm.TeamRid = ct.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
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

	-- 1.直接信貸 + 代理/股東線/全部  [有戶口/沒戶口] 
	IF @sShowType IN ('D', 'SD') BEGIN
		----直接授信 = 自己加非直接授信下線 ----------------------------------------		
		IF @sAgentCodeIn = '' BEGIN
		-- 1.1 直接信貸 + 代理/股東線/全部  【沒戶口】
			;WITH cteDirectAgent AS (
				SELECT
					a.wAgentCodeIn, 
					a.wAgentLevel
				FROM RollsMary.dbo.mAgent a
				INNER JOIN #sFilterAgentList sfal
					ON a.wAgentCodeIn = sfal.AgentCodeIn 
				WHERE
					ISNULL(a.wIsShareGrp, 'N') != 'Y' 
					AND a.wAgentLevel > 2 
					AND a.wType = 'AGENT' 
					AND a.wStatus = 'A'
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
			INSERT INTO	#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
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
			--- 1.2 直接信貸 + 代理/股東線/全部 + 戶口   															   
			;WITH cteDirectAgent AS (
				SELECT
					al.wAgentCodeIn, 
					MAX(filDirectCredit.AgentLevel) AS wAgentLevel
				FROM RollsMary.dbo.mAgentLevel al
				INNER JOIN #sTmpAgentFilterList filDirectCredit 
					ON al.wAgentCodeIn = filDirectCredit.AgentCodeIn 
				WHERE
					al.wExpireYearMth = '' 
					AND	al.wLvlAgentCodeIn = @sAgentCodeIn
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
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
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
	;WITH 
	cteAgentGrouping AS (  ---此處過濾重複的股東單號	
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
	INNER JOIN RollsMary.dbo.eIOUTran iou ON iou.wAgentCodeIn = fil.wAgentCodeIn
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
		WHERE eiout.wDayPassed >= -2 AND eiout.wDayPassed <= 0
	)
	INSERT INTO #sMaxNextOverdueDayPassed
	(
	    wAgentCodeIn,
	    wDayPassed
	)
	SELECT
		wAgentCodeIn,
		wDayPassed
		FROM cteeIOUTranNextOverdueDayPassed emnodp WHERE RowNum = 1
	
	;WITH cteAgentGrouping AS (  ---此處過濾重複的股東單號	
		SELECT DISTINCT wAgentCodeIn,
		 wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	),
	 cteBadDebtAgent AS (
		SELECT 
		DISTINCT 
		wAgentCodeIn, wBadDebt
		FROM RollsMary.dbo.mAgentIOU maiou
		INNER JOIN #sFilterAgentList sfal
		ON maiou.wAgentCodeIn = sfal.AgentCodeIn
		WHERE maiou.wBadDebt = 'Y'
	), 
	cteIOUList AS (
		SELECT 
			--wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			wAgentCodeIn = CASE WHEN @sShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(0, 0) - 2
							AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(0, 0) THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed =CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END
			,miou.wOverdue
			,miou.wRollSource
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN cteAgentGrouping fil -- updated on 26/09/2019
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN cteBadDebtAgent bd
			ON ma.wAgentCodeIn = bd.wAgentCodeIn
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
			,wHoldCommRMCount = SUM(CASE WHEN cil.wRollSource = 'HOLD_COMM' THEN 1 ELSE 0 end)
		FROM 
			cteIOUList cil		
		GROUP BY 
			cil.wAgentCodeIn		
	)
	INSERT INTO #sResult_IOU
	        ( wAgentCodeIn ,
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
		FROM 
			RollsMary.dbo.mAgent ma
		INNER JOIN
			#sFilterAgentList fil ON ma.wAgentCodeIn = fil.AgentCodeIn 
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn
		GROUP BY 
			fil.AgentCodeIn
	)	
	DELETE iou FROM #sResult_IOU iou LEFT JOIN cteAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn WHERE a.wAgentCodeIn IS NULL


	----------------------------------------------------------------------------
    -- END filter out agent
    ----------------------------------------------------------------------------

	;WITH cteAllIOUPenalty AS 
	(
		SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
		INNER JOIN #sFilterAgentList sfal
			ON eip.wAgentCodeIn = sfal.AgentCodeIn
		UNION ALL
		SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus 
		FROM RollsMary.arch.vwIOUPenalty AS vip WITH (NOLOCK)
		INNER JOIN #sFilterAgentList sfal
			ON vip.wAgentCodeIn = sfal.AgentCodeIn
     ),
	cteAgentGrouping AS (    --此處過濾重複的股東單號
		SELECT DISTINCT wAgentCodeIn,
		 wLvlAgentCodeIn = CASE WHEN @sShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	),
	cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	cteAllIOUPenalty ip 
		INNER JOIN
			cteAgentGrouping fil ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	fil.wLvlAgentCodeIn
    )
	INSERT INTO #sResult_Penalty
	        ( wAgentCodeIn ,
	          wIOUPenalty ,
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


	;WITH cteLatestNoticeDate AS (
		SELECT DISTINCT
			ccn.AgentCodeIn,
			MAX(ccn.NoticeDate) AS LatestNoticeDate
		FROM dbo.CreditControlNotice ccn
		INNER JOIN #sFilterAgentList fil 
			ON ccn.AgentCodeIn = fil.AgentCodeIn		 
		 GROUP BY  ccn.AgentCodeIn
	), 
	cteAgentBoss AS(		
		SELECT
			fil.AgentCodeIn AS wAgentCodeIn,
			COUNT(ab.RowID) AS wCount
		FROM #sFilterAgentList fil
		INNER JOIN RollsMary.dbo.mAgent ab
			ON fil.AgentCodeIn = ab.wUpLvlAgentCodeIn 
			AND ab.wAuthIdentity = 'BOSS'
			AND ab.wStatus = 'A'
		GROUP BY fil.AgentCodeIn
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
		SELECT
			fil.AgentCodeIn AS wAgentCodeIn,
			SUM(ect.wCreditAmt * er.FxRate) AS CreditAmt
		FROM  
		RollsMary.dbo.eCreditTran ect
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ect.wAgentCodeIn
		INNER JOIN #sCurrRate er 
			ON ect.wCurrCode = er.CurrCode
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
	cteAllCapitalTranFreezeDtl AS (
		SELECT
			RowID,
			wIOUAgentCodeIn,
			wFreezeAmt,
			wSettleAmt,
			ectfd.wIOURefNo,
			ectfd.wIOURid,
			wCurrCode
		FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT 
			RowID,
			wIOUAgentCodeIn,
			wFreezeAmt,
			wSettleAmt,
			vctfd.wIOURefNo,
			vctfd.wIOURid,
			wCurrCode
		FROM RollsMary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	), 
	cteAllIOUTran AS(
		SELECT
			eit.RowID,
			eit.wRateType,
			eit.wFxRate,
			eit.wRefNo,
			eit.wCurrCode,
			eit.wSourceCurrCode,
			eit.wSourceFxRate
		FROM RollsMary.dbo.eIOUTran AS eit
		UNION ALL
		SELECT
			vit.RowID,
			vit.wRateType,
			vit.wFxRate,
			vit.wRefNo,
			vit.wCurrCode,
			vit.wSourceCurrCode,
			vit.wSourceFxRate
		FROM RollsMary.arch.vwIOUTran AS vit
	), 
	cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END), --OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致,參考是[RollsMary].[spq].[GetAgentSummaryCredit_FreezeDtl]和[RollsMary].[spq].[GetAgentSummaryCredit_UpLvl_V3],區別是:這裡是被上線凍結的數，GetAgentSummaryCredit_FreezeDtl裡面是凍結下線的數
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END)
		FROM cteAllCapitalTranFreezeDtl ectd
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN cteAllIOUTran iou 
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
	cteAllBFTran AS ( 
		SELECT
			wAgentCodeIn,
			wInAmtHKD,
			wTotSetAmtHKD,
			wItemGrp,
			wActionType
		FROM RollsMary.dbo.eBFTran ebt WITH (NOLOCK)
		INNER JOIN #sFilterAgentList sfal
			ON sfal.AgentCodeIn = ebt.wAgentCodeIn

		UNION ALL

		SELECT
			wAgentCodeIn,
			wInAmtHKD,
			wTotSetAmtHKD,
			wItemGrp,
			wActionType
		FROM RollsMary.arch.vwBFTran vbt WITH (NOLOCK)
		INNER JOIN #sFilterAgentList sfal
			ON sfal.AgentCodeIn = vbt.wAgentCodeIn
	),cteAllBFTranSum AS (  
		--欠消費數
	  SELECT 
			wAgentCodeIn,SUM(ISNULL(wInAmtHKD,0) - ISNULL(wTotSetAmtHKD,0)) AS wOutstandAmt
	   FROM cteAllBFTran 
	   WHERE wItemGrp = 'BFEXP' AND wActionType = ''
	   GROUP BY wAgentCodeIn
	),	
	cteLabelCount AS (
		SELECT
		ccts.AgentCodeIn,
		COUNT(ccts.AgentCodeIn) AS LabelCount
		FROM dbo.CreditControlTagSnapshot ccts
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ccts.AgentCodeIn
			WHERE ccts.TagDate = @sMaxTagDate
		GROUP BY ccts.AgentCodeIn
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
	    SolutionExpireDate,
	    AppointmentDate,
	    CreditFollower,
	    CreditTeamName,
	    HaveBoss,
	    LabelCount
	)
    SELECT
    	wAgentCName = ISNULL(a.wCName, '') + CASE WHEN ISNULL(a.wNickName,'') = '' THEN '' ELSE ' (' + a.wNickName + ')' END, 
		a.wAgentCode_Display,
		a.wAgentCode,
    	iou.wAgentCodeIn, 
		iou.wAmountHKD, 
		iou.wOverdueHKD, 
		iou.wAlmostDueHKD,
		ISNULL(iou.wDayPassed, 0),

		ccc.ContactDate AS LatestContactDT,
		clnd.LatestNoticeDate,
        ISNULL(ioup.wIOUPenaltyHKD, 0) AS wPenaltyHKD,
		CASE WHEN @sShowType='D' THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0)  ELSE  ISNULL(aif.wIsFreezedAmtHKD, 0) END  AS wIsFreezedAmtHKD,	--CHANGE FOR Task R#22422 OP#4233 
		CASE WHEN (ccc.NextFollowDate <= @sToday AND ccc.UpdDT < @sToday ) THEN 'W'  -- added on 03/10/2019
			WHEN ccc.NextFollowDate > @sToday THEN 'T'
			WHEN ccc.UpdDT >= ccc.NextFollowDate THEN 'P'
			ELSE 'W' END AS RecStatus,
		ccc.AppointmentStatus AS wAppointmentStatus,
		CASE WHEN LEN(ccc.Solution) > 1 THEN 'Y' ELSE 'N' END AS wHasPlan,
		ISNULL(abf.wOutstandAmt, 0),
		ISNULL(cssa.ChipStoreAmt, 0) AS StoreAmt,
		ISNULL(cssa.ChipIAmt, 0) AS ChipIAmt,
		ISNULL(cca.CreditAmt, 0) AS CreditAmt,
		ccc.SolutionExpDate AS SolutionExpireDate,
		ccc.AppointmentDate,
		ISNULL(tl.UsrName, '') AS CreditFollower,
		ISNULL(tl.TeamName, '') AS CreditTeamName,
		CASE WHEN aboss.wCount > 0 THEN 'Y' ELSE 'N' END AS HaveBoss,
		ISNULL(clc.LabelCount, 0) AS LabelCount
    FROM
    	#sResult_IOU iou
    INNER JOIN RollsMary.dbo.mAgent a 
		ON iou.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteAgentBoss aboss 
		ON iou.wAgentCodeIn = aboss.wAgentCodeIn
	LEFT JOIN cteChipStoreAmt cssa 
		ON iou.wAgentCodeIn = cssa.wAgentCodeIn
	LEFT JOIN cteCreditAmt cca 
		ON iou.wAgentCodeIn = cca.wAgentCodeIn
    LEFT JOIN dbo.CreditControlContact ccc 
		ON ccc.AgentCodeIn = iou.wAgentCodeIn
		AND ccc.RecStatus = 'A'
	LEFT JOIN cteLatestNoticeDate clnd 
		ON clnd.AgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN #sResult_Penalty ioup 
		ON iou.wAgentCodeIn = ioup.wAgentCodeIn
	LEFT JOIN cteAgentIsFreezed aif 
		ON aif.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAllBFTranSum abf 
		ON abf.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sTeamList tl 
		ON tl.AgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteLabelCount clc 
		ON clc.AgentCodeIn = iou.wAgentCodeIn

	 ------------------------------------------- Final Filter ---------------------------------------------------

	 SELECT
		rtn.AgentCode_Display,
	    rtn.AgentCName,
		rtn.AgentCodeIn,
		rtn.LatestContactDT,
		rtn.LatestNoticeDate,
		rtn.RecStatus,
		CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.OverdueHKD - rtn.IsFreezedAmtHKD ELSE rtn.OverdueHKD END AS OverdueHKD,
		rtn.DayPassed,
		CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.AmountHKD - rtn.IsFreezedAmtHKD ELSE rtn.AmountHKD END AS AmountHKD,
		CASE WHEN cmnodp.wDayPassed IS NOT NULL THEN
			CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.AmountHKD - rtn.IsFreezedAmtHKD ELSE rtn.AmountHKD END		
		 ELSE 0 END AS NextOverdueAmt ,  -- 到期數 (萬)
		rtn.PenaltyHKD,
		rtn.IsFreezedAmtHKD,
        rtn.ArrearageAmt,
		rtn.StoreAmt,
		rtn.ChipIAmt,
		rtn.CreditAmt,
        rtn.HaveSolution,
		rtn.HaveBoss,
        rtn.SolutionExpireDate,
		rtn.AppointmentDate,		
		rtn.CreditFollower,
		rtn.CreditTeamName,
		rtn.LabelCount,
		CASE WHEN @sShowBadDebt = 'Y' THEN '' ELSE @sShowBadDebt END AS ShowBadDebt,
		CASE WHEN @sShowType IN ('D', 'SD') THEN 'Y' ELSE CASE WHEN @sShowIdentity = 'S' THEN 'Y' ELSE 'N' END END AS IncludeSubsidiary
	FROM 
    	#RtnTable rtn
	LEFT JOIN #sMaxNextOverdueDayPassed cmnodp 
		ON cmnodp.wAgentCodeIn = rtn.AgentCodeIn
	ORDER BY
		rtn.AgentCodeIn
		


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
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	
	IF OBJECT_ID('tempdb..#sTmpAgentFilterList') IS NOT NULL
		DROP TABLE #sTmpAgentFilterList
	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping
	IF OBJECT_ID('tempdb..#sShareAgentList') IS NOT NULL
		DROP TABLE #sShareAgentList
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
END
GO
