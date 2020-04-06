SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[GetCreditControlAgentListV4] (
	/*
		版面: 信貸監控V4 Search List

		exec [test].[GetCreditControlAgentListV4] 
		@pFilterJson = N'
		{
			"AgentCodeIn": "",
			"CountryRID": 0,
			"CountryDtlRID": 0,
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
			"ContactDateFm": "",
			"ContactDateTo": "",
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

	DECLARE
		@sFilterJson					NVARCHAR(MAX) = ISNULL(@pFilterJson, ''),		-- Filter
		@sFilterTag						VARCHAR(1000) = ISNULL(@pFilterTag, ''),		-- Filter標籤
		@sFilterTeam					VARCHAR(1000) = ISNULL(@pFilterTeam, ''),		-- Filter Team
		
		
		-- filters
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sShowType						VARCHAR(2) = 'N',		-- 分類: N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線) / SD = 二級授信 (單一 但數字包括下線)
		@sShowIdentity					VARCHAR(1) = 'L',				-- 身份: L 全部 / A = 代理 / S = 股東線
		@sFreezeAmt						VARCHAR(1) = ''		-- 凍結數: ' ' 所有 / O 顯示只有凍結數 / D 扣除凍結數



	SELECT 
		-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
			@sShowType = ISNULL(ShowType, 'N'),
			@sShowIdentity = ISNULL(ShowIdentity, 'L'),
			@sFreezeAmt = ISNULL(FreezeAmt, '')

	FROM OPENJSON(@pFilterJson) 
	WITH (			 	  
		-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			ShowType				VARCHAR(2)		'$.ShowType',
			ShowIdentity			VARCHAR(1)		'$.ShowIdentity', 	
			FreezeAmt				VARCHAR(1)		'$.FreezeAmt'

	);
		

	--/*-  
	-- dbml	
	--DECLARE  @RtnResult TABLE  (
	--  AgentCodeIn				VARCHAR(14),
	--	AgentCode_Display		NVARCHAR(30),		-- 戶口號碼
	--	AgentCName				NVARCHAR(100),		-- 戶口名稱
	--	LatestContactDT			DATETIME2(7),		-- 最後聯絡日期
	--  LatestNoticeDate		DATE				-- 上次通報日期
	--	RecStatus				VARCHAR(1),			-- 狀態
	--	OverdueHKD				NUMERIC(18,4),		-- 總過期欠款 (萬)
	--	DayPassed				INT,				-- 最長天期
	--	AmountHKD				NUMERIC(18,4),		-- 借貸 (萬)
	--	NextOverdueAmt			NUMERIC(18,4),		-- 到期數 (萬)
	--	PenaltyHKD				NUMERIC(18,4),		-- 罰息 (萬)
	--	IsFreezedAmtHKD			NUMERIC(18,4),		-- 凍結 (萬)
	--	ArrearageAmt			NUMERIC(18,4),		-- 欠消費 (萬)
	--	StoreAmt				NUMERIC(18,4),		-- 結存 (萬)
	--	CreditAmt				NUMERIC(18,4),		-- 信貸額 (萬)
	--	HaveSolution			VARCHAR(1),			-- 方案
	--	HaveBoss				VARCHAR(1),			-- 有幕佬
	--	SolutionExpireDate		DATE,				-- 方案到期日
	--	AppointmentDate			DATE,				-- 約見日期
	--	CreditFollower			NVARCHAR(100),		-- 信貸跟進
	--	CreditTeamName			NVARCHAR(100)		-- 組別
	--	LabelCount					INT,
    --	AgentPhoto					VARBINARY(MAX)
	--)

	--SELECT * FROM @RtnResult
 --   RETURN
	--*/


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

		wAgentCName nvarchar(50)
		,wAgentCode_Display nvarchar(60)
		,wAgentCode nvarchar(20)
		,wAgentCodeIn varchar(14)
		,wAmountHKD numeric(18,4)
		,wOverdueHKD numeric(18,4)
		,wAlmostDueHKD numeric(18,4)
		,wDayPassed int
		,wLatestContactDT datetime2(7)
		,wLatestNoticeDate DATE
		,wPenaltyHKD numeric(18,4)
		
		,wIsFreezedAmtHKD numeric(18,4)
		,wStatus  varchar(1)
		,wAppointmentStatus varchar(10)
		,wHasPlan CHAR(1)
		,wArrearageAmount  NUMERIC(18,4),    --欠消費数 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
		StoreAmt				NUMERIC(18,4),		-- 結存 (萬)
		CreditAmt				NUMERIC(18,4),		-- 信貸額 (萬)
		SolutionExpireDate		DATE,				-- 方案到期日
		AppointmentDate			DATE,				-- 約見日期
		CreditFollower			NVARCHAR(100),		-- 信貸跟進
		CreditTeamName			NVARCHAR(100),		-- 組別
		HaveBoss					VARCHAR(1),
		LabelCount					INT,
		AgentPhoto					VARBINARY(MAX)
	)

	CREATE TABLE #sCurrRate (
		wCurrCode	VARCHAR(3),
		wToCurrCode	VARCHAR(3),
		wFxRate		NUMERIC(12,6),
		wRateType	CHAR(1)
	);


	-- For Agent Grouping & Agent Scope
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    
	
	--用於查找代理的過濾條件 用於替代cteCapitalAgentListAll
	CREATE TABLE #sCapitalAgentView (
		wAgentCodeIn varchar(14)
	)

	--用於查詢股東
	CREATE TABLE #sShareAgentView (
		wAgentCodeIn VARCHAR(14),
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
		wIsHoldComm CHAR(1) NOT NULL DEFAULT 'N',
        wIsDisplay CHAR(1) NOT NULL DEFAULT 'N'		
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU(wAgentCodeIn)

	CREATE TABLE #sResult_Penalty (
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty	numeric(18,4),	
		wIOUPenaltyHKD numeric(18,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty(wAgentCodeIn)

	CREATE TABLE #sMaxNextOverdueDayPassed (
		wAgentCodeIn VARCHAR(14),
		wDayPassed	INT
	)


	DECLARE 
    	@sNow			DATETIME2(7),
		@sMaxTagDate	DATE,
		@sToday			DATE
    DECLARE @sCurYearMth VARCHAR(6)='', @sCageRollYearMth VARCHAR(6);
	    
    SET @sNow = dbo.fnUTC8Now()
	SET @sToday = '2019-10-02' -- CAST(@sNow AS DATE)
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn,'')
	SET @sCurYearMth = CONVERT(VARCHAR(6), @sNow, 112);
	SET @sCageRollYearMth = CONVERT(VARCHAR(6), DATEADD(DAY, 1, @sNow), 112);


	 --Get Agent List by json
	INSERT INTO #sFilterJsonAgentList
	(
	    AgentCodeIn
	)
	EXEC [spq].[GetCreditControlAgentFilterList] @pFilterJson = @sFilterJson -- nvarchar(max)
	
	-- Get Agent List bt tag
	IF (@sFilterTag <> '')
	BEGIN
		SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts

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
	END

	-- filter TEAM list
	IF (@sFilterTeam <> '')
	BEGIN
		 -- 
		;WITH cteTeamList AS (
			SELECT 
				CAST(fs.item AS BIGINT) AS TeamRid
			FROM dbo.fnSplit(@sFilterTeam, ',') fs
		)
		INSERT INTO #sFilterTeamAgentList
			(
				AgentCodeIn
			)
			SELECT 
			DISTINCT
				af.AgentCodeIn
			FROM SUNERP.dbo.AgentFollow af
			INNER JOIN cteTeamList ctl ON ctl.TeamRid = af.TeamRid
			WHERE 
				af.YearMth = ''
				AND af.[Status] = 'A'
	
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
			sfteamal.AgentCodeIn
		FROM #sFilterTeamAgentList sfteamal
	)
	INSERT INTO #sFilterAgentList
	(
	    AgentCodeIn
	)
	SELECT 
		DISTINCT
		cal.AgentCodeIn 
	FROM cteAgentList cal


	--2018-05-21 OP#18507, 信貸監控V2匯率問題，Marker和Credit 都要用HKD兌其他貨幣的匯率
	INSERT INTO #sCurrRate
	(
	    wCurrCode,
	    wToCurrCode,
	    wFxRate,
	    wRateType
	)	
	SELECT 
	wToCurr AS wCurrCode,
	wCurr AS wToCurrCode,
	1/ISNULL(wFxRate,1) AS wFxRate,
	'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', RollsMary.dbo.fnUTC8Now())


	-- TO TEST: insertinto #sFilterAgentList will remove later
	--------------------------------------------------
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

	-- TODO: add back logic for agentgrouping

	;WITH cteCapitalAgent AS ( 
		SELECT 
			DISTINCT 
			mab.wAgentCodeIn 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = mab.wAgentCodeIn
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
	INSERT INTO	#sCapitalAgentView
	SELECT wAgentCodeIn 
	FROM cteCapitalAgentListAll;


	;WITH cteShareAgentLst AS (
		SELECT 
			DISTINCT mab.wAgentCodeIn 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
	)			
	INSERT INTO #sShareAgentView (wAgentCodeIn, wLvlAgentCodeIn)
	SELECT 
		mal.wAgentCodeIn, 
		mal.wLvlAgentCodeIn
	FROM RollsMary.dbo.mAgentLevel mal
	INNER JOIN cteShareAgentLst csal
		ON csal.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE 
		mal.wExpireYearMth = '';
	
	--------------------------------------------------------------
	INSERT INTO #sTmpAgentFilterList
	(
	    AgentCodeIn,
	    AgentLevel
	)
	SELECT 
		fal.AgentCodeIn,
		ma.wAgentLevel AS AgentLevel
	FROM #sFilterAgentList fal INNER JOIN RollsMary.dbo.mAgent ma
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
			INNER JOIN #sTmpAgentFilterList fil 
				ON a.wAgentCodeIn = fil.AgentCodeIn 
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
		IF @sShowType='N' --全部+單一
		BEGIN
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				al.wAgentCodeIn, 
				al.wAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel al
			LEFT JOIN #sTmpAgentFilterList filDirectCredit 
				ON al.wLvlAgentCodeIn = filDirectCredit.AgentCodeIn
			WHERE
				al.wExpireYearMth = ''
				AND filDirectCredit.AgentCodeIn IS NOT NULL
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
				INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					a.wAgentCodeIn, 
					a.wAgentCodeIn
				FROM RollsMary.dbo.mAgent a
				INNER JOIN #sTmpAgentFilterList fil 
					ON a.wAgentCodeIn = fil.AgentCodeIn
				WHERE
					ISNULL(a.wIsShareGrp, 'N') != 'Y' 
					AND a.wAgentLevel > 2 
					AND a.wType = 'AGENT' 
					AND a.wStatus = 'A'

			END
			ELSE 
			BEGIN 
				-- 2.2.2戶口 + 包下線		
				INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					al.wAgentCodeIn, al.wAgentCodeIn
				FROM RollsMary.dbo.mAgentLevel al
				INNER JOIN #sTmpAgentFilterList filDirectCredit 
					ON al.wAgentCodeIn = filDirectCredit.AgentCodeIn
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
		/*備註:以下情況為"不查詢戶口":
		  -- 代理+單一 = 代理+包下線
		  -- 股東+單一 = 股東+包下線
		*/	
		---	3.1 代理 + 單一/包下線-------------------------------------------------------------
		IF (@sShowIdentity = 'A' AND @sShowType IN ('N', 'Y'))  --代理+單一(有戶口顯示單個代理,沒戶口:顯示所有代理)
		BEGIN
			INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM RollsMary.dbo.mAgentLevel mal
			INNER JOIN #sTmpAgentFilterList filDirectCredit 
				ON mal.wAgentCodeIn = filDirectCredit.AgentCodeIn		
			LEFT JOIN #sCapitalAgentView ca
				ON ca.wAgentCodeIn = mal.wAgentCodeIn
			WHERE 
				ca.wAgentCodeIn IS NULL
				AND mal.wExpireYearMth = ''
		END
																								
		-----3.2 股東線 + 單一/包下線--------------------------------------------------------------
		ELSE IF (@sShowIdentity = 'S' AND @sShowType IN ('N', 'Y')) --股東+單一:有戶口顯示單個股東,沒戶口顯示所有股東
		BEGIN
			-- 股東線 = 尚有股本的股東線+連下線戶口
			-- 股東+包含下線:有戶口顯示該股東及其下線,沒戶口顯示所有股東		
			INSERT INTO	#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM #sShareAgentView mal
			INNER JOIN #sTmpAgentFilterList filDirectCredit 
				ON mal.wAgentCodeIn = filDirectCredit.AgentCodeIn
		END												
	END

	-------------------

	----------------------------------------------------------------------------


	DECLARE @sIOUTran TABLE(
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
	INSERT INTO @sIOUTran (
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
		FROM @sIOUTran eiout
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
	
	;WITH 
	cteAgentGrouping AS (  ---此處過濾重複的股東單號	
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
	--cteeIOUTran AS (
	--	SELECT 
	--	-- ROW_NUMBER() OVER (PARTITION BY iou.wAgentCodeIn ORDER BY  iou.wCurDateTime ) AS RowNum,
	--	fil.wAgentCodeIn,
	--	iou.wCurDateTime,
	--	wDayPassed = DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS DATE))),
	--				CASE WHEN iou.wStatus = 'O' THEN dbo.fnUTC8Now() ELSE iou.wDate END)
	--	FROM cteAgentGrouping fil
	--	INNER JOIN RollsMary.dbo.eIOUTran iou ON iou.wAgentCodeIn = fil.wAgentCodeIn
	--	WHERE 
	--	iou.wStatus = 'O' 
	--	AND iou.wTranType LIKE '%O'  
	
	--),
	cteMaxDayPassed AS (
		SELECT 
		ceiout.wAgentCodeIn,
		MAX(ceiout.wDayPassed) AS wDayPassed
		FROM 
		@sIOUTran ceiout
		GROUP BY ceiout.wAgentCodeIn
	),
	cteIOUList AS (
		SELECT 
			--wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			wAgentCodeIn = CASE WHEN @sShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(0, 0) - 2
							AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(0, 0) THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END, 1)
			-- daypassed get from IOUTran
			,ioudaypassed.wDayPassed
			--,wDayPassed = DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS DATE))),
			--				CASE WHEN iou.wStatus = 'O' THEN dbo.fnUTC8Now() ELSE iou.wDate END)
			,miou.wOverdue
			,miou.wRollSource
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN cteAgentGrouping fil -- updated on 26/09/2019
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN cteMaxDayPassed ioudaypassed  
			ON ioudaypassed.wAgentCodeIn =  fil.wAgentCodeIn
		LEFT JOIN #sCurrRate scr 
			ON miou.wCurrCode = scr.wCurrCode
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
			  wIsHoldComm,
              wIsDisplay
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
		wIsHoldComm				= MAX(CASE WHEN wHoldCommRMCount > 0 THEN 'Y' ELSE 'N' END),
        wIsDisplay				= 'Y'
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
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	   wDisable_Permanent, wStatus
	   FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   INNER JOIN #sFilterAgentList sfal
		ON eip.wAgentCodeIn = sfal.AgentCodeIn
	   UNION ALL
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	   wDisable_Permanent, wStatus 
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


	---------------------------------------------------------------------------------
	;WITH cteFilterOutAgent AS (
		SELECT 
			miou.wAgentCodeIn
		FROM 
			RollsMary.dbo.mAgentIOU miou
		WHERE 
			(miou.wBadDebt = 'Y' OR miou.wFreezeAmtHKD > 0) 
		GROUP BY 
			miou.wAgentCodeIn
	)



	-- Insert Agent has panelty without iou
	INSERT INTO #sResult_IOU
	        ( wAgentCodeIn ,
	          wAmountHKD ,
	          wOverdueHKD ,
	          wAlmostDueHKD,
			  wFreezeAmtHKD,
              wActualOverdueAmtHKD,
	          wDayPassed ,
	          wIOUCount ,
	          wOverdueCount,
			  wIsHoldComm, 
              wIsDisplay
	        )
	SELECT 
		wAgentCodeIn = ioup.wAgentCodeIn,
	    wAmountHKD		= 0,
	    wOverdueHKD		= 0,
	    wAlmostDueHKD	= 0,
		wFreezeAmtHKD	= 0,
        wActualOverdueAmtHKD = 0,
	    wDayPassed		= 0,
	    wIOUCount		= 0,
	    wOverdueCount	= 0,
		'N',
        'Y'
	FROM 
		(SELECT ioup.* 
		 FROM 
			#sResult_Penalty ioup
		 LEFT JOIN 
			cteFilterOutAgent ag
		 ON  
			ioup.wAgentCodeIn = ag.wAgentCodeIn
		 WHERE 
			ag.wAgentCodeIn IS NULL
		) ioup
	LEFT JOIN 
		#sResult_IOU iou 
	ON 
		ioup.wAgentCodeIn = iou.wAgentCodeIn 
	WHERE 
		iou.wAgentCodeIn IS NULL
	AND
		ioup.wIOUPenaltyHKD > 0   

	-- TODO: remove unwanted Cols
	;WITH cteContact AS (
		SELECT 

		ccc.AgentCodeIn,
		ContactDate,
		Solution,
		ccc.NextFollowDate,
		RecStatus,
		AppointmentStatus,
		AppointmentDate,
		SolutionExpDate,
		ccc.CrtTimestamp,
		ccc.UpdDT
		FROM SUNERP.dbo.CreditControlContact ccc
		INNER JOIN
			#sFilterAgentList fil ON ccc.AgentCodeIn = fil.AgentCodeIn
		WHERE ccc.RecStatus = 'A'
	),  
	cteLastContactDT AS (
		SELECT 
		cc.AgentCodeIn,
		MAX(ContactDate) AS LatestContactDT
		FROM cteContact cc
		 INNER JOIN
			#sFilterAgentList fil ON cc.AgentCodeIn = fil.AgentCodeIn
		 GROUP BY  cc.AgentCodeIn
	),
	cteLatestNoticeDate AS (
		SELECT DISTINCT
		ccn.AgentCodeIn,
		MAX(ccn.NoticeDate) AS LatestNoticeDate
		FROM dbo.CreditControlNotice ccn
		INNER JOIN
			#sFilterAgentList fil ON ccn.AgentCodeIn = fil.AgentCodeIn
		 -- WHERE cc.RecStatus = 'A'
		 GROUP BY  ccn.AgentCodeIn
	),
	cteAgentBoss AS(
		
		SELECT
		fil.AgentCodeIn AS wAgentCodeIn,
		COUNT (*) AS wCount
		FROM #sFilterAgentList fil
		INNER join
		RollsMary.dbo.mAgent ab
		ON fil.AgentCodeIn = ab.wUpLvlAgentCodeIn AND ab.wAuthIdentity = 'BOSS'
		GROUP BY fil.AgentCodeIn
	),
	cteShipStoreAmt AS (
		SELECT 
		fil.AgentCodeIn AS wAgentCodeIn,
		SUM(mab.wStoreCashChip * er.wFxRate) AS ChipStoreAmt
 
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN #sFilterAgentList fil 
			ON fil.AgentCodeIn = mab.wAgentCodeIn 
		INNER JOIN #sCurrRate er 
			ON mab.wCurrCode = er.wCurrCode
		GROUP BY fil.AgentCodeIn
	),
	cteCreditAmt AS (
		SELECT
		fil.AgentCodeIn AS wAgentCodeIn,
		ect.wCreditAmt * er.wFxRate AS CreditAmt
		FROM  
		RollsMary.dbo.eCreditTran ect
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ect.wAgentCodeIn
		INNER JOIN #sCurrRate er 
			ON ect.wCurrCode = er.wCurrCode
		WHERE ect.wStatus = 'O'
	),
	cteAgentFreeze AS (	
		-- 凍結借貸存款卡
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wFreezeAmtHKD = SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END ELSE 0 END),
            wFreezeAmtLineHKD = SUM(ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM 
        	RollsMary.dbo.mAgentBal ab
        INNER JOIN
        	RollsMary.dbo.mAgentLevel al 
		ON ab.wAgentCodeIn = al.wAgentCodeIn
        LEFT JOIN 
			#sCurrRate scr 
		ON ab.wCurrCode = scr.wCurrCode
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	), cteAllCapitalTranFreezeDtl AS (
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
	), cteAllIOUTran AS(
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
	), cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.wFxRate,spcurr.wFxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END ELSE 0 END), --OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致,參考是[RollsMary].[spq].[GetAgentSummaryCredit_FreezeDtl]和[RollsMary].[spq].[GetAgentSummaryCredit_UpLvl_V3],區別是:這裡是被上線凍結的數，GetAgentSummaryCredit_FreezeDtl裡面是凍結下線的數
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.wFxRate,spcurr.wFxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END)
		FROM 
        	cteAllCapitalTranFreezeDtl ectd
        INNER JOIN
        	RollsMary.dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN cteAllIOUTran iou ON ectd.wIOURefNo = iou.wRefNo AND ectd.wIOURid = iou.RowID 
		LEFT JOIN RollsMary.dbo.eSpecialIOUTran spiou ON ectd.wIOURefNo = spiou.wRefNo AND ectd.wIOURid = spiou.RowID 
		LEFT JOIN #sCurrRate curr ON curr.wCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate spcurr ON spcurr.wCurrCode = spiou.wCurrCode 
		LEFT JOIN #sCurrRate currSrc ON currSrc.wCurrCode = iou.wSourceCurrCode
	    LEFT JOIN #sCurrRate spcurrSrc ON spcurrSrc.wCurrCode = spiou.wSourceCurrCode 
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 

	), 
	--cteCapitalTranFreezeDtl AS (
	--	SELECT
	--	ectfd.wIOUAgentCodeIn,
	--	ectfd.wIOURefNo,
	--	SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
	--	FROM RollsMary.dbo.eCapitalTranFreezeDtl ectfd
	--	INNER JOIN #sAgentGrouping stgll
	--		ON stgll.wAgentCodeIn = ectfd.wIOUAgentCodeIn
	--	WHERE
	--		ectfd.wEndDate IS NULL
	--	GROUP BY
	--		ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo
	--),
	--cteDayPassed AS (
	--	SELECT 
	--		stgll.wLvlAgentCodeIn AS wAgentCodeIn,
	--		ROW_NUMBER() OVER (
	--			PARTITION BY stgll.wLvlAgentCodeIn ORDER BY (
	--					CASE 
	--						WHEN miou.wMType IN (
	--								'Y'
	--								,'F'
	--								)
	--							THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
	--						ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
	--						END
	--					) DESC
	--			) AS wSeq,
	--		CASE WHEN miou.wMType IN ('Y','F')
	--		THEN  
	--			DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
	--		ELSE
	--			DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
	--		END AS wDayPassed
	--	FROM RollsMary.dbo.mAgentIOU miou
	--	LEFT JOIN cteCapitalTranFreezeDtl ectfd
	--		ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
	--		AND miou.wRefNo = ectfd.wIOURefNo	
	--	INNER JOIN #sAgentGrouping stgll
	--		ON stgll.wAgentCodeIn = miou.wAgentCodeIn
	--	WHERE 
	--		(stgll.wLvlAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	--		AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
	--		AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
	--		AND miou.wMType <> 'CH'
	--),
	--cteDayPassedWithFreeze AS (
	--	-- 扣除凍結數後的最長天期
	--	SELECT DISTINCT 
	--	cdp.wAgentCodeIn,
 --       cdp.wSeq,
 --       cdp.wDayPassed FROM cteDayPassed cdp
	--	WHERE wSeq = 1
	--),
	cteAllBFTran AS ( 
		SELECT
		wAgentCodeIn,
		wInAmtHKD,
		wTotSetAmtHKD,
		wItemGrp,
		wActionType
		FROM RollsMary.dbo.eBFTran AS ebt WITH (nolock)
		UNION ALL
		SELECT
		wAgentCodeIn, --
		wInAmtHKD, --
		wTotSetAmtHKD, --
		wItemGrp, --
		wActionType --
		FROM RollsMary.arch.vwBFTran AS vbt WITH (nolock)
	),cteAllBFTranSum AS (  --欠消費數  OP#18519, 信用監控V2及報表加顯示消費數
	   SELECT wAgentCodeIn,SUM(ISNULL(wInAmtHKD,0) - ISNULL(wTotSetAmtHKD,0)) AS wOutstandAmt
	   FROM cteAllBFTran 
	   WHERE wItemGrp = 'BFEXP' AND wActionType = ''
	   GROUP BY wAgentCodeIn
	),
	 cteAgentFollow AS (
	 -- logic with dbo.CreditTeam
		SELECT 
			DISTINCT
			af.TeamRid AS TeamRid,
			ct.TeamName AS wTeamName,
			af.AgentCodeIn,
			CAST(af.CrtDt AS DATE) AS FollowDate,
			afd.UsrRid,
			mu.wCName AS wUserName
		FROM SUNERP.dbo.AgentFollow af		
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.AgentFollowRid = af.OrgRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN SUNERP.dbo.CreditTeam ct
			ON af.TeamRid = ct.RowID
		INNER JOIN RollsMary.dbo.mUsr mu
			ON afd.UsrRid = mu.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'

	), 
	cteAgentFollowLevel AS (
		SELECT DISTINCT(mal.wAgentCodeIn) AS AgentCodeIn
		FROM cteAgentFollow caf
		INNER JOIN RollsMary.dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = caf.AgentCodeIn AND mal.wExpireYearMth = ''
	),
	cteLabelCount AS (
		SELECT
		ccts.AgentCodeIn,
		COUNT(ccts.AgentCodeIn) AS LabelCount
		FROM dbo.CreditControlTagSnapshot ccts
		INNER JOIN #sFilterAgentList fil
			ON fil.AgentCodeIn = ccts.AgentCodeIn
			WHERE ccts.TagDate = @sToday
		GROUP BY ccts.AgentCodeIn
	)
	-- i was here
	--cteAgentPhoto AS (

	--	SELECT 
	--	fil.AgentCodeIn,
	--	ed.wFileData
	--	FROM #sFilterAgentList fil
	--	INNER JOIN
	--	RollsMary_Doc.dbo.eDocument ed ON CAST(fil.AgentCodeIn AS BIGINT) = ed.wRefRID
	--	WHERE 
	--	ed.wCategory = 'AGENT'
	--	ed.wType = ''
	--	/*
	--	INNER join
	--	RollsMary.dbo.mAgent ab
	--	ON fil.AgentCodeIn = ab.wUpLvlAgentCodeIn AND ab.wAuthIdentity = 'BOSS'
	--	*/
	--)
	INSERT INTO #RtnTable (		
		wAgentCName
		,wAgentCode_Display
		,wAgentCode
		,wAgentCodeIn
		,wAmountHKD
		,wOverdueHKD
		,wAlmostDueHKD
		,wDayPassed
		,wLatestContactDT
		,wLatestNoticeDate
		,wPenaltyHKD
		,wIsFreezedAmtHKD
		,wStatus
		,wAppointmentStatus
		,wHasPlan
		,wArrearageAmount,
		StoreAmt,
		CreditAmt,
		SolutionExpireDate,	-- 方案到期日
		AppointmentDate,	-- 約見日期
		CreditFollower,		-- 信貸跟進
		CreditTeamName,
		HaveBoss,
		LabelCount,
		AgentPhoto
		)
    SELECT -- TOP(20)
    	wAgentCName = ISNULL (a.wCName, '') + ' ('+ ISNULL(a.wNickName,'') + ')', 
		a.wAgentCode_Display,
		a.wAgentCode,
    	iou.wAgentCodeIn, 
		iou.wAmountHKD, 
		iou.wOverdueHKD, 
		iou.wAlmostDueHKD,
		iou.wDayPassed,

		clcd.LatestContactDT AS wLatestContactDT,
		clnd.LatestNoticeDate AS wLatestNoticeDate,
        ISNULL(ioup.wIOUPenaltyHKD, 0) AS wPenaltyHKD,
		CASE WHEN @sShowType='D' THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0)  ELSE  ISNULL(aif.wIsFreezedAmtHKD, 0) END  AS wIsFreezedAmtHKD,	--CHANGE FOR Task R#22422 OP#4233 
		CASE WHEN (c.NextFollowDate <= @sToday AND c.UpdDT < @sToday ) THEN 'W'  -- added on 03/10/2019
			WHEN c.NextFollowDate > @sToday THEN 'T'
			WHEN c.UpdDT >= c.NextFollowDate THEN 'P'
			ELSE '' END AS wStatus,
		-- c.RecStatus AS wStatus,
		c.AppointmentStatus AS wAppointmentStatus,
		CASE WHEN LEN(c.Solution) > 1 THEN 'Y' ELSE 'N' END AS wHasPlan,
		wArrearageAmount = ISNULL(abf.wOutstandAmt,0),
		cssa.ChipStoreAmt AS StoreAmt,
		cca.CreditAmt AS CreditAmt,
		c.SolutionExpDate AS SolutionExpireDate,
		c.AppointmentDate AS AppointmentDate,
		ISNULL(agf.wUserName, '') AS CreditFollower,
		ISNULL(agf.wTeamName, '') AS CreditTeamName,
		CASE WHEN aboss.wCount > 0 THEN  'Y' ELSE 'N' END AS HaveBoss,
		ISNULL(clc.LabelCount, 0) AS LabelCount,
		CAST(0 AS VARBINARY(1)) AS AgentPhoto
		
    FROM
    	#sResult_IOU iou
    INNER JOIN
    	RollsMary.dbo.mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteAgentBoss aboss ON  iou.wAgentCodeIn = aboss.wAgentCodeIn
	LEFT JOIN 
		cteShipStoreAmt cssa ON iou.wAgentCodeIn = cssa.wAgentCodeIn
	LEFT JOIN 
		cteCreditAmt cca ON iou.wAgentCodeIn = cca.wAgentCodeIn
    LEFT JOIN
    	cteContact c ON c.AgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN 
		cteLastContactDT clcd ON clcd.AgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN 
		cteLatestNoticeDate clnd ON clnd.AgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN
    	#sResult_Penalty ioup ON iou.wAgentCodeIn = ioup.wAgentCodeIn
	LEFT JOIN
		cteAgentIsFreezed aif ON aif.wAgentCodeIn = iou.wAgentCodeIn
	--LEFT JOIN 
	--	cteDayPassedWithFreeze cdwf ON cdwf.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN 
	    cteAllBFTranSum abf ON abf.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		 cteAgentFollow agf ON agf.AgentCodeIn=iou.wAgentCodeIn
	LEFT JOIN
		cteLabelCount clc ON clc.AgentCodeIn = iou.wAgentCodeIn
    WHERE
    	iou.wIsDisplay = 'Y'
	AND a.wLineGrp = 'D'
	
	ORDER BY
		c.CrtTimestamp DESC,
		a.wAgentCode_Display 

	-- i was here

	 ------------------------------------------- Final Filter ---------------------------------------------------

	 SELECT TOP(11)
		rtn.wAgentCode_Display AS AgentCode_Display,
	    rtn.wAgentCName AS AgentCName,
		rtn.wAgentCodeIn AS AgentCodeIn,
		rtn.wLatestContactDT AS LatestContactDT,
		rtn.wLatestNoticeDate AS LatestNoticeDate,
		ISNULL(rtn.wStatus, '') AS RecStatus,
		CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.wOverdueHKD - rtn.wIsFreezedAmtHKD ELSE rtn.wOverdueHKD END AS OverdueHKD,
		ISNULL(rtn.wDayPassed,0) AS DayPassed,
		CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.wAmountHKD - rtn.wIsFreezedAmtHKD ELSE rtn.wAmountHKD END AS AmountHKD,
		CASE WHEN cmnodp.wDayPassed IS NOT NULL THEN
			CASE WHEN @sFreezeAmt = 'D' AND @sShowType = 'D' THEN rtn.wAmountHKD - rtn.wIsFreezedAmtHKD ELSE rtn.wAmountHKD END		
		 ELSE 0 END AS NextOverdueAmt ,  -- 到期數 (萬)
		rtn.wPenaltyHKD AS PenaltyHKD,
		rtn.wIsFreezedAmtHKD AS IsFreezedAmtHKD,
        rtn.wArrearageAmount AS ArrearageAmt,
		ISNULL(rtn.StoreAmt, 0 ) AS StoreAmt,
		ISNULL(rtn.CreditAmt, 0 )AS CreditAmt,
        rtn.wHasPlan AS HaveSolution,
		rtn.HaveBoss AS HaveBoss,
        rtn.SolutionExpireDate,
		AppointmentDate,		
		CreditFollower,
		CreditTeamName,
		rtn.LabelCount,
		rtn.AgentPhoto

		
	FROM 
    	#RtnTable rtn
	LEFT JOIN
		#sMaxNextOverdueDayPassed cmnodp 
			ON cmnodp.wAgentCodeIn = rtn.wAgentCodeIn
		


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
	IF OBJECT_ID('tempdb..#sTmpLstMarkerAgent') IS NOT NULL
		DROP TABLE #sTmpLstMarkerAgent
	IF OBJECT_ID('tempdb..#sTmpLstFirstCreditMarkerExpireAgent') IS NOT NULL
		DROP TABLE #sTmpLstFirstCreditMarkerExpireAgent
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sTmpAgentFilterList') IS NOT NULL
		DROP TABLE #sTmpAgentFilterList
	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping
	IF OBJECT_ID('tempdb..#sCapitalAgentView') IS NOT NULL
		DROP TABLE #sCapitalAgentView
	IF OBJECT_ID('tempdb..#sShareAgentView') IS NOT NULL
		DROP TABLE #sShareAgentView
	IF OBJECT_ID('tempdb..#sResult_IOU') IS NOT NULL
		DROP TABLE #sResult_IOU
	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty
	IF OBJECT_ID('tempdb..#sMaxNextOverdueDayPassed') IS NOT NULL
		DROP TABLE #sMaxNextOverdueDayPassed
	
	
	


 END
GO
