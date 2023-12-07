SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE  [spq].[GetCreditControlAgentListV2] (
	/*
		版面: 信貸監控V2 (左面Main Panel)

	*/							 
	@pType						VARCHAR(10) = 'ALL',		-- ALL/NEW/FOLLOW/BLACKLIST/BOOKMARK
    @pShowSubsidiary			CHAR(1) = '',				-- 	A = 代理 / S = 股東線  /L 全部
	@pShowType					CHAR(1)='',				-- N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線)
	@pAgentCodeIn				VARCHAR(14) = '',
    @pTeam						VARCHAR(1) = '',
	@pLabel						VARCHAR(1000) = '',	
	@pOnlyOverdue				CHAR(1) = 'N',				-- 只計算過期單 (顥示必為全部單...只用作 Filter 無還款天數時用)															-- 對應欄位 wOverdueDayPassed | wOverdueHKD
	@pIsBookmark				CHAR(1) = 'N',				-- 關注戶口
	@pNotShowHoldComm			CHAR(1) = 'N',				-- 不顯示HOLD 佣
	@pFailFm					INT	= -1,					-- 不逹標次數	Fm 
	@pFailTo					INT	= -1,					-- 不逹標次數	To
	@pDisConnectFm				INT	= -1,					-- 失聯次數		Fm 
	@pDisConnectTo				INT	= -1,					-- 失聯次數		To
	@pAppointmentFm				INT	= -1,					-- 約見次數		Fm (只計算已過去之日期)
	@pAppointmentTo				INT	= -1,					-- 約見次數		To
	@pDayPassedFm				INT = 0,					-- 過期天數		FM
	@pDayPassedTo				INT	= 0,					-- 過期天數		To
	@pNoReturnFm				INT = 0,					-- 無還款天數	FM
	@pNoReturnTo				INT	= 0,					-- 無還款天數	To
	@pOutStandingPenaltyFm		INT	= 0,					-- 倘欠利息		FM
	@pOutStandingPenaltyTo		INT	= 0,					-- 倘欠利息		To
	@pOverdueFm					NUMERIC(18,4) = 0,			-- 過期數		FM
	@pOverdueTo					NUMERIC(18,4) = 0,			-- 過期數		To
	@pOverdueOrderPc			NUMERIC(18,4) = 0,			-- 過期單比例
	@pOverdueAmtPc				NUMERIC(18,4) = 0,			-- 過期數比例
	@pCreditExpDay				INT = 0,					-- 批額過期日數	(預算幾多天內批額會過期)
	@pAppointmentDateFm			DATE = NULL,				-- 約見日期		Fm
	@pAppointmentDateTo			DATE = NULL,				-- 約見日期		To
	@pFollowDateFm				DATE = NULL,				-- 跟進日期		Fm
	@pFollowDateTo				DATE = NULL,				-- 跟進日期		To
	@pSolutionExpDateFm			DATE = NULL,				-- 方案到期日	Fm
	@pSolutionExpDateTo			DATE = NULL,				-- 方案到期日	To
    @pBadDebtOnly				CHAR(1) = 'N',				-- 只顯示壞帳
	@pInterestOnly				CHAR(1) = 'A',				-- 只有利息戶口顯示
	@pFreezeOnly				CHAR(1) = 'N',				-- 只顯示凍結
	@pShowALL					CHAR(1) = 'N',				-- 顯示所有 凍結 | 壞帳
	@pCheckPlan					CHAR(1) = 'A',				-- Y = 有方案 N = 冇方案 A = ALL
	@pAppointmentStatus			VARCHAR(10) = '',			-- 約見狀態
	-----
	@pHaveStoreNoInt			CHAR(1) = 'N',				-- 停息
	@pNonNotice					CHAR(1) = 'N',				-- 未通報戶口
	@pSmallAmount				CHAR(1) = 'N',				-- 小額
	@pAttention					CHAR(1) = 'N',				-- 專案戶口
	@pGroup						CHAR(1) = 'N',				-- 群組
	@pCreditFull				CHAR(1) = 'N',				-- 額度屆滿
	@pFirstCreditMarkerExpire	CHAR(1) = 'N',				-- 首次批額簽碼過期
	@pHoldComm					CHAR(1) = 'A',				-- HOLD佣出M
	@pWithoutFreezeAmt			CHAR(1) = 'N',				-- 扣除凍結數
	@pContactMethordType		VARCHAR(10) = '',			-- 聯絡方式
	@pResponseStatus			VARCHAR(15) ='',			-- 接聽狀態
	@pDayMissingContactFm		INT = 0,					-- 失聯天數 Fm
	@pDayMissingContactTo		INT = 0,					-- 失聯天數 To
	@pSuccessFm					INT	= -1,					-- 約見逹標次數	Fm 
	@pSuccessTo					INT	= -1,					-- 約見逹標次數	To
	@pLineGrp                   NVARCHAR(10),                -- 線組 --2017-05-18 R#30577 加上wLineGrp處理
	@pArrearage                 CHAR(1) = 'N',             --欠消費 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
	@pTeamRid					BIGINT	=0,					--跟進組別	
	@pUsrRID					BIGINT	=0					--跟進人  0=所有跟進人  1=沒有跟進人	>1=UsrRID
    ----------------------------------------------------------------------------
    -- Sample Call
    ----------------------------------------------------------------------------
    -- EXEC spq.GetCreditControlAgentListV2 @pType = 'ALL', @pShowSubsidiary = 'D', @pAgentCodeIn = '1000010180', @pLineGrp = N''
	--EXEC spq.GetCreditControlAgentListV2 @pType = 'ALL', @pShowSubsidiary = 'N', @pAgentCodeIn = '1000010180', @pLineGrp = N''
    --

    /*
	Change Remark
	--------------------------------------------------------------------------
	2015-09-01

	當有下列任何一個標籤, 則不視作為有方案, 即使方案有文字, 該戶口也不會被篩選出來

	1. 資產配置中
	2. 黑名單
	3. 方案不達標

	Default 不顯示黑名單戶口, 需揀選後才顯示

	Search 單一, 包下線, 直接授信, 均需扣起所有壞帳單 (不顯示壞帳單)

	2016-07-04
	@pInterestOnly -- 只有利息戶口顯示

	'A' 全選
	'Y' 只係出無借貸, 但有罰息既戶口
	'N' 唔出無借貸, 但有罰息既戶口

	2019-09-11 OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致
	--------------------------------------------------------------------------
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	----Tmp
	--SET @pHaveStoreNoInt		= 'N'
	--SET @pNonNotice				= 'N'				-- 未通報戶口
	--SET @pSmallAmount			= 'N'				-- 小額
	--SET @pAttention				= ''				-- 專案戶口
	--SET @pCreditFull			= 'N'				-- 額度屆滿/
	--SET @pFirstCreditMarkerExpire = 'N'				-- 首次批額簽碼過期/
	--SET @pContactMethordType	 = ''			-- 聯絡方式
	--SET @pResponseStatus		 =''			-- 接聽狀態
	--SET @pDayMissingContactFm	 = 0					-- 失聯天數 Fm
	--SET @pDayMissingContactTo	 = 0					-- 失聯天數 To
	--SET @pSuccessFm					= -1					-- 約見逹標次數	Fm 
	--SET @pSuccessTo					= -1					-- 約見逹標次數	To
	----


	/*-  
	-- dbml	
	DECLARE  @RtnResult TABLE  (
		wAgentCName nvarchar(50)
		,wAgentCode_Display nvarchar(60)
		,wAgentCode nvarchar(20)
		,wLineGrp nvarchar(10)
		,wIntroducerCredit nvarchar(40)
		,wOutsideCreditRemark nvarchar(200)
		,wAgentCodeIn varchar(14)
		,wAmountHKD numeric(18,4)
		,wOverdueHKD numeric(18,4)
		,wAlmostDueHKD numeric(18,4)
        ,wActualOverdueAmtHKD NUMERIC(18, 4)
		,wDayPassed int
		,wBookmarkTeam char(1)
		,wOverdueAmtPc numeric(12,6)
		,wOverdueOrderPc numeric(12,6)
		,wLatestContactDT datetime2(7)
		,wLatestReminderDt datetime2(7)
		,wFirstFollowDt datetime2(7)
		,wFirstAppointmentDt datetime2(7)
		,wFirstSolutionExpDt date
		,wPenalty numeric(18,4)
		,wPenaltyHKD numeric(18,4)
		,wIsFreezedAmtHKD numeric(18,4)
		,wFreezeStoreAmtHKD numeric(18,4)
        ,wFreezeStoreAmtLineHKD numeric(18,4)
		,wCreditExpDay int
		,wLastSettleDay int
		,wIOUCount int
		,wOverdueCount int
		,wAppointmentCount int
		,wFailCount int
		,wDisConnectCount int
		,wHoldCommCount int
		,wIsBlackList char(1)
		,wIsBookmark varchar(1)
		,wIsAttention VARCHAR(1)
		,wIsGroup VARCHAR(1)
		,wIsComing varchar(1)
		,wIsAppointmentExpire varchar(1)
		,wIsFollow varchar(1)
		,wIsSolutionExpire varchar(1)
		,wIsExprie varchar(1)
		,wStatus  varchar(1)
		,wAppointmentStatus varchar(10)
		,wHasPlan CHAR(1)
		,wShowSubsidiary CHAR(1)
		,wShowType CHAR(1)
		,wArrearageAmount  NUMERIC(18,4)    --欠消費数 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
	)

	SELECT * FROM @RtnResult
    RETURN
	--*/
  

	CREATE TABLE #RtnTable (
		wAgentCName nvarchar(50)
		,wAgentCode_Display nvarchar(60)
		,wAgentCode nvarchar(20)
		,wLineGrp nvarchar(10)
		,wViewGrp nvarchar(10)
		,wIntroducerCredit nvarchar(40)
		,wOutsideCreditRemark nvarchar(200)
		,wAgentCodeIn varchar(14)
		,wAmountHKD numeric(18,4)
		,wOverdueHKD numeric(18,4)
		,wAlmostDueHKD numeric(18,4)
        ,wActualOverdueAmtHKD NUMERIC (18, 4)
		,wDayPassed int
		,wBookmarkTeam char(1)
		,wOverdueAmtPc numeric(12,6)
		,wOverdueOrderPc numeric(12,6)
		,wLatestContactDT datetime2(7)
		,wLatestReminderDt datetime2(7)
		,wFirstFollowDt datetime2(7)
		,wFirstAppointmentDt datetime2(7)
		,wFirstSolutionExpDt date
		,wPenalty numeric(18,4)
		,wPenaltyHKD numeric(18,4)
		
		,wIsFreezedAmtHKD numeric(18,4)
		,wFreezeStoreAmtHKD numeric(18,4)
        ,wFreezeStoreAmtLineHKD NUMERIC(18, 4)
		,wCreditExpDay int
		,wLastSettleDay int
		,wIOUCount int
		,wOverdueCount int
		,wAppointmentCount int
		,wFailCount int
		,wDisConnectCount int
		,wHoldCommCount int
		,wIsBlackList char(1)
		,wIsBookmark varchar(1)
		,wIsAttention VARCHAR(1)
		,wIsGroup VARCHAR(1)
		,wIsComing varchar(1)
		,wIsAppointmentExpire varchar(1)
		,wIsFollow varchar(1)
		,wIsSolutionExpire varchar(1)
		,wIsExprie varchar(1)
		,wStatus  varchar(1)
		,wAppointmentStatus varchar(10)
		,wHasPlan CHAR(1)
		,wArrearageAmount  NUMERIC(18,4)    --欠消費数 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
	)


	CREATE TABLE  #sTmpLstMarkerAgent(
		
		wAgentCodeIn varchar(14)
		,wCurrDateTime datetime2(7)
		,wType CHAR(1)
	)
	CREATE CLUSTERED INDEX idx_sTmpLstMarkerAgent ON #sTmpLstMarkerAgent(wAgentCodeIn,wCurrDateTime)


	CREATE TABLE  #sTmpLstFirstCreditMarkerExpireAgent(
		
		wAgentCodeIn varchar(14)
		
	)
	CREATE CLUSTERED INDEX idx_sTmpLstFirstCreditMarkerExpireAgent ON #sTmpLstFirstCreditMarkerExpireAgent(wAgentCodeIn)

    DECLARE 
    	@sNow		DATETIME2
    DECLARE @sCurYearMth VARCHAR(6)='';
	    
    SET @sNow = dbo.fnUTC8Now()
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @sCurYearMth = CONVERT(VARCHAR(6), @sNow, 112);

	--2018-05-21 OP#18507, 信貸監控V2匯率問題，Marker和Credit 都要用HKD兌其他貨幣的匯率
	--SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
	SELECT wToCurr AS wCurrCode, wCurr AS wToCurrCode, 1/ISNULL(wFxRate,1) AS wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())
    ----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------
	DECLARE @sExcludeLineGrp AS TABLE (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )
    
    INSERT INTO @sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM mCompanyLineGrp clg WHERE (wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter IN (1,-2)) GROUP BY wLineGrp

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	DELETE FROM @sExcludeLineGrp WHERE wLineGrp In ('Q', 'R')	

	-- P當外線
	IF (SELECT COUNT(*) FROM @sExcludeLineGrp WHERE wLineGrp ='P') =0 BEGIN
		INSERT INTO @sExcludeLineGrp(wLineGrp) SELECT 'P'	
	END
    ----------------------------------------------------------------------------
    -- For Agent Grouping & Agent Scope
    ----------------------------------------------------------------------------
    CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    
	CREATE TABLE #sAgentFilter (
		wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
		wAgentLevel			INT,
		wIsShareGrp			CHAR(1),
		wType				varchar(50),
		wStatus				CHAR(1)
	)

		CREATE TABLE #sFinalAgentFilter (
		wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
		wAgentLevel			INT,
		wIsShareGrp			CHAR(1),
		wType				varchar(50),
		wStatus				CHAR(1)
	)
    
    -- Temp use, for filter out 直接授信 & LineGrp
   	INSERT INTO 
		#sAgentFilter(wAgentCodeIn, wAgentLevel,wIsShareGrp,wType,wStatus) 
	SELECT 
		wAgentCodeIn, a.wAgentLevel,a.wIsShareGrp,a.wType,a.wStatus
	FROM 
		mAgent a
	LEFT JOIN
		@sExcludeLineGrp filLineGrp ON a.wLineGrp = filLineGrp.wLineGrp
	WHERE 
		wAgentLevel != 1
	AND (@pShowType != 'D' OR ISNULL(wIsDirectCreditAcc, 'N') = 'Y')   -- WHEN 'D', only takes wIsDirectCreditAcc
	AND filLineGrp.wLineGrp IS NULL
    
	--用於查找代理的過濾條件 用於替代cteCapitalAgentListAll
	DECLARE  @sCapitalAgentView as TABLE(
		wAgentCodeIn varchar(14)
	)

	--用於查詢股東
	DECLARE @sShareAgentView as TABLE(
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
	)


	
;WITH cteCapitalAgent AS ( 
		SELECT 
			DISTINCT mab.wAgentCodeIn 
		FROM dbo.mAgentBal mab
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
		)
	,cteCapitalAgentListAll AS (
		SELECT 
			DISTINCT
			mal.wAgentCodeIn
		FROM dbo.mAgentLevel mal
		INNER JOIN cteCapitalAgent ca
			ON ca.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE 
			ca.wAgentCodeIn IS NOT NULL
			AND (mal.wExpireYearMth='' OR mal.wExpireYearMth>=@sCurYearMth)
		)	
	INSERT INTO
		@sCapitalAgentView
	SELECT wAgentCodeIn FROM cteCapitalAgentListAll;

	;WITH cteShareAgentLst AS (
		SELECT 
			DISTINCT mab.wAgentCodeIn 
		FROM dbo.mAgentBal mab
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0))
			--AND ma.wAgentLevel = 3) 
			
	INSERT INTO @sShareAgentView (wAgentCodeIn, wLvlAgentCodeIn)
	SELECT 
		mal.wAgentCodeIn, 
		mal.wLvlAgentCodeIn
	FROM dbo.mAgentLevel mal
	INNER JOIN cteShareAgentLst csal
		ON csal.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE  mal.wExpireYearMth = '';

	-- ★1.直接信貸 + 代理/股東線/全部  [有戶口/沒戶口] 
	IF @pShowType = 'D' BEGIN
		----直接授信 = 自己加非直接授信下線 ----------------------------------------						
		 -- ★1.1 直接信貸 + 代理/股東線/全部  【沒戶口】
		IF @pAgentCodeIn = '' BEGIN						
			WITH cteDirectAgent AS (
			SELECT
				wAgentCodeIn = a.wAgentCodeIn, a.wAgentLevel
			FROM
				mAgent a
			INNER JOIN
				#sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn 
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND a.wType = 'AGENT' AND a.wStatus = 'A'			
			),
			cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
				FROM 
					dbo.mAgentLevel al 
				INNER JOIN
					cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)


			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				dcal.wAgentCodeIn, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
			FROM
				cteDirectCreditLevel dcal
			INNER JOIN
				dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
			--INNER JOIN
			--	#sAgentFilter filDirectCredit ON dcal.wAgentCodeIn = filDirectCredit.wAgentCodeIn 	
			WHERE
				al.wExpireYearMth = ''
			GROUP BY
				dcal.wAgentCodeIn, al.wLvlAgentCodeIn
		END
		ELSE BEGIN  		
			    ---★1.2 直接信貸 + 代理/股東線/全部 + 戶口   															   
				;WITH cteDirectAgent AS (
				SELECT
					wAgentCodeIn = al.wAgentCodeIn, wAgentLevel = MAX(filDirectCredit.wAgentLevel)
				FROM
					mAgentLevel al
				INNER JOIN
					#sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn 
				WHERE
					al.wExpireYearMth = '' 
				AND
					al.wLvlAgentCodeIn = @pAgentCodeIn
				GROUP BY
					al.wAgentCodeIn
				), cteDirectCreditLevel AS (
					SELECT 
						al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
					FROM 
						dbo.mAgentLevel al 
					INNER JOIN
						cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
					WHERE
						al.wExpireYearMth = ''
					GROUP BY 
						al.wAgentCodeIn
				)

				--INSERT INTO
				--	@sDirectGrouping (wAgentCodeIn, wLvlAgentCodeIn)

				INSERT INTO
					#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					dcal.wAgentCodeIn, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
				FROM
					cteDirectCreditLevel dcal			
				INNER JOIN
					dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel		
				--INNER JOIN
				--	#sAgentFilter filDirectCredit ON dcal.wAgentCodeIn = filDirectCredit.wAgentCodeIn 	
				WHERE
					al.wExpireYearMth = ''
				GROUP BY
					dcal.wAgentCodeIn, al.wLvlAgentCodeIn;																																		
		END 
	END
	--★2.  全部 + 單一/包下線 , 戶口 + 代理/股東線/全部 + 單一/包下線  
	  ---即，A.查詢"全部"; B.當填寫戶口時, 身份按"全部"查詢;  
	ELSE IF  @pShowSubsidiary = 'L' OR  LEN(@pAgentCodeIn) > 0    BEGIN
	
		---★2.1 全部 + 單一,  戶口 + 代理/股東線/全部 + 單一
		   --  (即  單一(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則不包含下線) )
		IF @pShowType='N' BEGIN					--全部+單一
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				al.wAgentCodeIn, al.wAgentCodeIn
			FROM
				mAgentLevel al
			LEFT JOIN
				#sAgentFilter filDirectCredit ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			AND
				filDirectCredit.wAgentCodeIn IS NOT NULL
			AND 
				(@pAgentCodeIn = '' OR al.wAgentCodeIn = @pAgentCodeIn)
			GROUP BY
				al.wAgentCodeIn, al.wAgentCodeIn
			ORDER BY
				al.wAgentCodeIn
		END
								
		------★2.2 全部 + 包下線, 戶口 + 包下線----------------------------------------
		ELSE IF  @pShowType='Y' BEGIN --包下線			--全部+下線(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則包含下線) 
			-- When 'Y', @pAgentCodeIn Exists => mAgentLevel, else => All Agent
		    ----2.2.1 全部 + 包下線   = 自己連下線獨立顯示
			IF @pAgentCodeIn = '' BEGIN
				INSERT INTO
					#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					a.wAgentCodeIn, a.wAgentCodeIn
				FROM
					mAgent a
				INNER JOIN
					#sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
				WHERE
					ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND a.wType = 'AGENT' AND a.wStatus = 'A'

			END
			ELSE BEGIN 
				-- ★2.2.2戶口 + 包下線		
				INSERT INTO
					#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
				SELECT
					al.wAgentCodeIn, al.wAgentCodeIn
				FROM
					mAgentLevel al
				INNER JOIN
					#sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
				WHERE
					al.wExpireYearMth = '' 
				--AND ISNULL(al.wIsShareGrp, 'N') != 'Y'
				--AND al.wAgentLevel > 2
				AND
					al.wLvlAgentCodeIn = @pAgentCodeIn
				GROUP BY
					al.wAgentCodeIn

			END
			
		END  																
 
	END
	--★3. 代理/股東 + 單一/包下線 [沒填戶口]
	ELSE BEGIN
		/*備註:以下情況為"不查詢戶口":
		  -- 代理+單一 = 代理+包下線
		  -- 股東+單一 = 股東+包下線
	*/	
		---★3.1 代理 + 單一/包下線-------------------------------------------------------------
		IF (@pShowSubsidiary = 'A' AND @pShowType='N') OR (@pShowSubsidiary = 'A' AND @pShowType='Y') BEGIN							--代理+單一(有戶口顯示單個代理,沒戶口:顯示所有代理)							
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				DISTINCT
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM dbo.mAgentLevel mal
			INNER JOIN #sAgentFilter filDirectCredit ON mal.wAgentCodeIn = filDirectCredit.wAgentCodeIn		
			LEFT JOIN @sCapitalAgentView ca
				ON ca.wAgentCodeIn = mal.wAgentCodeIn
			WHERE 
			ca.wAgentCodeIn IS NULL
			-- AND (@pAgentCodeIn = '' OR mal.wAgentCodeIn = @pAgentCodeIn)
			AND mal.wExpireYearMth = ''

		END 	
																								
		-----★3.2 股東線 + 單一/包下線--------------------------------------------------------------
		ELSE IF (@pShowSubsidiary = 'S' AND @pShowType='N') OR (@pShowSubsidiary = 'S' AND @pShowType='Y') BEGIN 				  --股東+單一:有戶口顯示單個股東,沒戶口顯示所有股東
			-- 股東線 = 尚有股本的股東線+連下線戶口																				   --股東+包含下線:有戶口顯示該股東及其下線,沒戶口顯示所有股東		
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				mal.wAgentCodeIn, 
				mal.wLvlAgentCodeIn
			FROM @sShareAgentView mal
			INNER JOIN #sAgentFilter filDirectCredit ON mal.wAgentCodeIn = filDirectCredit.wAgentCodeIn
		END
												
	END 																	
	

	INSERT INTO #sFinalAgentFilter	       
	SELECT * FROM #sAgentFilter;


    TRUNCATE TABLE #sAgentFilter
   	INSERT 
    	#sAgentFilter (wAgentCodeIn)
    SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn ORDER BY wAgentCodeIn
    
    ----------------------------------------------------------------------------
    CREATE TABLE #sResult_IOU (
		wAgentCodeIn VARCHAR(14),
		wAmountHKD numeric(18,4),
		wOverdueHKD	numeric(18,4),
		wAlmostDueHKD numeric(18,4),
		wFreezeAmtHKD numeric(18,4),
        wActualOverdueAmtHKD NUMERIC(18, 4) DEFAULT 0,
		wDayPassed INT,
		wIOUCount INT,
		wOverdueCount INT,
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

	IF (@pFirstCreditMarkerExpire = 'Y') BEGIN 		
		WITH cteAllIOUTran AS (
			 SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType FROM arch.vwIOUTran AS vit
		),
		cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wUpdDt, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wUpdDt, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO #sTmpLstMarkerAgent
		SELECT 
			ISNULL(s.wAgentCodeIn,n.wAgentCodeIn) AS wAgentCodeIn, 
			CASE WHEN (ISNULL(s.wCurDateTime,@sNow)) > (ISNULL(n.wCurDateTime,@sNow)) THEN n.wCurDateTime ELSE s.wCurDateTime END AS wCurrDateTime ,
			CASE WHEN (ISNULL(s.wCurDateTime,@sNow)) > (ISNULL(n.wCurDateTime,@sNow)) THEN 'N' ELSE 'S' END AS wType
		FROM 
			(
			SELECT iou.wAgentCodeIn,MIN(wCurDateTime) AS wCurDateTime,'N' AS wType 
			FROM 
				cteAllIOUTran iou 
			INNER JOIN 
				(SELECT wAgentCodeIn,MIN(wUpdDt) AS wDateTime FROM cteAllCreditTran WHERE wCreditAmt != 0 GROUP BY wAgentCodeIn)
				ec ON iou.wAgentCodeIn = ec.wAgentCodeIn AND iou.wCurDateTime >=  ec.wDateTime
			WHERE 
				RIGHT(wTranType,1) = 'O' 
			GROUP BY iou.wAgentCodeIn) n
		FULL JOIN
			(
			SELECT 
				iou.wAgentCodeIn,MIN(iou.wCurDateTime) AS wCurDateTime,'S' AS wType 
			FROM 
				cteAllSpecialIOUTran iou 
			INNER JOIN 
				(SELECT wAgentCodeIn,MIN(wUpdDt) AS wDateTime FROM cteAllCreditTran WHERE wCreditAmt != 0 GROUP BY wAgentCodeIn)
				ec ON iou.wAgentCodeIn = ec.wAgentCodeIn AND iou.wCurDateTime >=  ec.wDateTime
			WHERE 
				  RIGHT(wTranType,1) = 'O' AND wTranType NOT IN ('CWO','TSO')  
			GROUP BY iou.wAgentCodeIn) 			
			s ON s.wAgentCodeIn = n.wAgentCodeIn
		
		;WITH cteAllIOUTran AS (
			 SELECT RowID, wAgentCodeIn, wCurDateTime, wRefNo, wTranType, wStatus, wCreditDay, wCheckOutDateTime FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT RowID, wAgentCodeIn, wCurDateTime, wRefNo, wTranType, wStatus, wCreditDay, wCheckOutDateTime FROM arch.vwIOUTran AS vit
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wRefNo, wTranType, wStatus, wCreditDay, wCheckOutDateTime FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wRefNo, wTranType, wStatus, wCreditDay, wCheckOutDateTime FROM arch.vwSpecialIOUTran AS vsit
		),
		cteAgent AS (
			SELECT 
				iou.wAgentCodeIn 
			FROM 
				cteAllIOUTran iou  
			INNER JOIN 
				#sTmpLstMarkerAgent ma ON iou.wAgentCodeIn = ma.wAgentCodeIn AND ma.wCurrDateTime = iou.wCurDateTime 
			LEFT JOIN 
				(SELECT wRefNo,MAX(wCurDateTime) AS wCurDateTime FROM cteAllIOUTran WHERE RIGHT(wTranType,1) = 'R' GROUP BY wRefNo) iour ON iour.wRefNo = iou.wRefNo
			WHERE 
				RIGHT(wTranType,1) = 'O' AND ma.wType = 'N'
			AND 
			(
				(iou.wStatus = 'O' AND  DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iou.wCurDateTime),@sNow) > 0)
			OR
				( DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iour.wCurDateTime),iou.wCurDateTime) > 0)
			)

			UNION ALL

			SELECT 
				iou.wAgentCodeIn 
			FROM 
				cteAllSpecialIOUTran iou  
			INNER JOIN 
				#sTmpLstMarkerAgent ma ON iou.wAgentCodeIn = ma.wAgentCodeIn AND ma.wCurrDateTime = iou.wCurDateTime
			LEFT JOIN 
				(SELECT wRefNo,MAX(wCurDateTime) AS wCurDateTime FROM cteAllSpecialIOUTran WHERE RIGHT(wTranType,1) = 'R' GROUP BY wRefNo) iour ON iour.wRefNo = iou.wRefNo
			WHERE 
				RIGHT(wTranType,1) = 'O' AND ma.wType = 'S'
			AND 
			(
				(iou.wStatus = 'O' AND  DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iou.wCurDateTime),@sNow) > 0)
			OR
				( DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iour.wCurDateTime),ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) > 0)
			)
		)

		INSERT INTO #sTmpLstFirstCreditMarkerExpireAgent
		SELECT 
			wAgentCodeIn
		FROM
			cteAgent
		GROUP BY wAgentCodeIn

	END 

	----------------------------------------------------------------------------
	;WITH cteAgentGrouping AS (  ---此處過濾重複的股東單號	
		SELECT DISTINCT wAgentCodeIn,
		 wLvlAgentCodeIn = CASE WHEN @pShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
		FROM #sAgentGrouping AS fil	
	), cteBadDebtAgent AS (
		SELECT DISTINCT wAgentCodeIn, wBadDebt FROM mAgentIOU WHERE wBadDebt = 'Y'
	), cteIOUList AS (
		SELECT 
			--wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			wAgentCodeIn = CASE WHEN @pShowType <> 'D'  THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(0, 0) - 2
							AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(0, 0) THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END, 1)
			,wDayPassed = CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END
			,miou.wOverdue
			,miou.wRollSource
		FROM 
			dbo.mAgent ma
		LEFT JOIN
			@sExcludeLineGrp filLineGrp ON ma.wLineGrp = filLineGrp.wLineGrp
		LEFT JOIN mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN cteAgentGrouping fil 
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sCurrRate scr 
			ON miou.wCurrCode = scr.wCurrCode
		LEFT JOIN cteBadDebtAgent bd
			ON ma.wAgentCodeIn = bd.wAgentCodeIn
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL OR miou.wAgentCodeIn IS NULL OR @pShowALL = 'Y')
			AND
				(ISNULL(bd.wBadDebt, 'N') = 'N' OR @pShowALL = 'Y' OR ISNULL(@pBadDebtOnly,'N') = 'Y')
			AND
				CASE WHEN ISNULL(@pBadDebtOnly,'N') = 'Y' THEN bd.wBadDebt ELSE 'N' END  = ISNULL(@pBadDebtOnly,'N')
			AND (
					(
						ma.wLineGrp = 'Q'
						AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
						)
					OR (
						ma.wLineGrp = 'R'
						AND miou.wCompNo != 29
						)
					OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R'))
					)
		   AND miou.wMType <> 'CH'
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
			fil.wAgentCodeIn,	
			fil.wLvlAgentCodeIn 
		FROM 
			dbo.mAgent ma
		INNER JOIN
			#sAgentGrouping fil ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL 
				OR miou.wAgentCodeIn IS NULL OR @pShowALL = 'Y')
			AND 
				(@pShowALL = 'Y' OR 
				CASE WHEN ISNULL(@pFreezeOnly,'N') = 'Y' THEN 
					CASE WHEN miou.wFreezeAmtHKD > 0 THEN 'Y' ELSE 'N' END ELSE 'N'	END 
					= ISNULL(@pFreezeOnly,'N'))
			AND 
				(@pShowALL = 'Y' OR miou.wBadDebt = ISNULL(@pBadDebtOnly,'N'))
		GROUP BY 
			fil.wAgentCodeIn,
			fil.wLvlAgentCodeIn
	)	
	DELETE iou FROM #sResult_IOU iou LEFT JOIN cteAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn OR iou.wAgentCodeIn = a.wLvlAgentCodeIn WHERE a.wAgentCodeIn IS NULL AND a.wLvlAgentCodeIn IS NULL
	----------------------------------------------------------------------------
    -- END filter out agent
    ----------------------------------------------------------------------------

	;WITH cteAllIOUPenalty AS 
	(
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	   wDisable_Permanent, wStatus
	   FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	   wDisable_Permanent, wStatus 
	   FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
     ),
	cteAgentGrouping AS (    --此處過濾重複的股東單號
	
		SELECT DISTINCT wAgentCodeIn,
		 wLvlAgentCodeIn = CASE WHEN @pShowType <> 'D' THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END	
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
			mAgentIOU miou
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
		 AND 
			ISNULL(@pBadDebtOnly,'N') = 'N'
		 AND  
			ISNULL(@pFreezeOnly,'N') = 'N' 
		) ioup
	LEFT JOIN 
		#sResult_IOU iou 
	ON 
		ioup.wAgentCodeIn = iou.wAgentCodeIn 
	WHERE 
		iou.wAgentCodeIn IS NULL
	AND
		ioup.wIOUPenaltyHKD > 0   
	AND 
		ISNULL(@pBadDebtOnly,'N') = 'N'
	AND  
		ISNULL(@pFreezeOnly,'N') = 'N'
	---------------------------------------------------------------------------------

	CREATE TABLE #sLabel (
		wAgentCodeIn VARCHAR(14)
		,wLabel NVARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
	)

    --DECLARE @sAgentFilterList XML;

    --SET @sAgentFilterList = ( SELECT    wAgentCodeIn
    --                          FROM      #sAgentFilter
    --                        FOR
    --                          XML RAW('Record') ,
    --                              ROOT('DataSet')
    --                        );
	
    --INSERT  INTO #sLabel
            --EXEC [spq].[GetAgentLabelByAgentFilter] '', 'ALL', 'zh-TW', @sAgentFilterList





	INSERT INTO #sLabel
		EXEC [spq].[GetAgentLabel] '', 'ALL', 'zh-TW'


	-- 轉換LABEL 用作 FILTER
	;WITH cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wUpdDt FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wUpdDt FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	),  cteLabel AS(
		SELECT * FROM dbo.fnSplit(ISNULL(@pLabel,''),',')
	), cteContactDtl AS (
		SELECT 
			dtla.wRefNo,
			wFailCount = SUM(CASE WHEN dtla.wLabel = 'FAILSOLUTION' THEN wCount ELSE 0 END),
			wDisConnectCount = SUM(CASE WHEN dtla.wLabel = 'DISCONNECT' THEN wCount ELSE 0 END),
			wSuccessCount = SUM(CASE WHEN dtla.wLabel = 'SOLUTION' THEN wCount ELSE 0 END)
		FROM 
			cteAllCreditControlContactDtl dtla
		INNER JOIN 
			(SELECT wLabel,wRefNo,MAX(wUpdDt) AS wUpdDt
		FROM cteAllCreditControlContactDtl
		GROUP BY wLabel	,wRefNo) dtlb
		ON dtla.wLabel = dtlb.wLabel
			AND dtla.wRefNo = dtlb.wRefNo
			AND dtla.wUpdDt = dtlb.wUpdDt
		GROUP BY dtla.wRefNo
		
	), cteAllCreditControlCase AS (
		SELECT RowID, wRefNo, wStatus FROM dbo.eCreditControlCase AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wStatus FROM arch.vwCreditControlCase AS vccc WITH (nolock)
	), cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wAppointmentDate, wSolutionExpDate, wRefNo, wStatus, wContactDate,
		wAppointmentStatus, wSolution, wType, wResponseStatus, wCannotContactDate
		FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wAppointmentDate, wSolutionExpDate, wRefNo, wStatus, wContactDate,
		wAppointmentStatus, wSolution, wType, wResponseStatus, wCannotContactDate
		FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	), cteLastContact AS (
		SELECT
        	ccc.wAgentCodeIn, 
			wSeq = MAX(ccc.wSeq),
			wLatestReminderDt = MAX(ccc.wFollowDateTime)		
		FROM
        	cteAllCreditControlContact ccc
		INNER JOIN 
			cteAllCreditControlCase cCase
		ON 
			ccc.wRefNo = cCase.wRefNo  
		WHERE
        	ccc.wStatus = 'A'
		AND
			cCase.wStatus = 'A'
		GROUP BY
        	ccc.wAgentCodeIn
	), cteLastContactDT AS (
		SELECT 
			cc.*,
			wLatestContactDT = ccc.wContactDate,
			wFirstFollowDt = ccc.wFollowDateTime,	
			wFirstAppointmentDt = ccc.wAppointmentDate,
			wFirstSolutionExpDt = ccc.wSolutionExpDate
		FROM 
			cteLastContact cc
		INNER JOIN 
			cteAllCreditControlContact ccc
		ON 
			ccc.wAgentCodeIn = cc.wAgentCodeIn
		AND 
			ccc.wSeq = cc.wSeq
 
	), cteContact AS (
		SELECT 
			ccc.wAgentCodeIn, cc.wLatestContactDT, cc.wLatestReminderDt, wFirstFollowDt,wFirstAppointmentDt,wFirstSolutionExpDt,
			wLabelCount = (SELECT COUNT(*) FROM #sLabel (nolock) cccd INNER JOIN cteLabel cl ON cccd.wLabel = cl.item WHERE cccd.wAgentCodeIn = ccc.wAgentCodeIn),			
			wAppointmentCount = (SELECT COUNT(*) FROM cteAllCreditControlContact Subccc WHERE Subccc.wRefNo = ccc.wRefNo AND wAppointmentDate <= @sNow),
			wFailCount = dtl.wFailCount,
			wDisConnectCount = dtl.wDisConnectCount,
			wSuccessCount = dtl.wSuccessCount,
			wHoldCommCount = 0,--(SELECT COUNT(*) FROM eCreditControlContactDtl (nolock) cccd WHERE cccd.wContactRID = ccc.RowID AND cccd.wLabel = 'HOLDCOMM'),
			ccc.wAppointmentStatus, 
			wHasPlan = CASE WHEN LEN(ccc.wSolution) > 1 
			AND (SELECT COUNT(*) FROM #sLabel WHERE wAgentCodeIn = fil.wAgentCodeIn AND wLabel IN ('FAILSOLUTION','REALLOCATE','BLACKLIST') ) = 0 
			THEN 'Y' ELSE 'N' END,
			wBlackList = (CASE WHEN (SELECT COUNT(*) FROM #sLabel WHERE wAgentCodeIn = fil.wAgentCodeIn AND wLabel IN ('BLACKLIST')) > 0 
			AND (SELECT COUNT(*) FROM cteLabel WHERE item = 'BLACKLIST') = 0
			THEN 'Y' ELSE 'N' END)	,
			ccc.wType,ccc.wResponseStatus,ccc.wCannotContactDate, ccc.wFollowDateTime AS wStatusCheckTime					

		FROM 
			cteAllCreditControlContact ccc
		INNER JOIN
			#sAgentFilter fil ON ccc.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN 
    		cteLastContactDT cc
		ON 
			ccc.wAgentCodeIn = cc.wAgentCodeIn 
		AND 
			ccc.wSeq = cc.wSeq	
		LEFT JOIN 
			cteContactDtl dtl
		ON
			ccc.wRefNo = dtl.wRefNo		
    ), cteCommALL AS (
		SELECT
			wAgentCodeIn = fil.wLvlAgentCodeIn,
			wOutStandingCommAmt = SUM(ISNULL(wCommissionCutoff,0) * cur.wFxRate)
		FROM
			eSettleTran (nolock) st
		INNER JOIN
			#sAgentGrouping fil ON st.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON st.wCurrCode = cur.wCurr
		WHERE
			wStatus = 'O'
		AND
			wCurDateTime > DATEADD(MONTH ,-6, @sNow)
		AND 
			ISNULL(wCommissionCutoff,0) * cur.wFxRate > 0
		GROUP BY
			fil.wLvlAgentCodeIn
    ), cteComm AS (
		SELECT TOP 1000000
			wAgentCodeIn, 
			wOutStandingCommAmt = SUM(wOutStandingCommAmt) 
		FROM 
			cteCommALL 
		GROUP BY 
			wAgentCodeIn
		ORDER BY wAgentCodeIn
	), cteAgentExt AS (
		SELECT TOP 1000000
			ae.wAgentCodeIn
			,wOutsideCreditRemark
			,wIntroducerCredit
			,wUpdBy
			,wUpdDt
			,wStopM
			,wStopSettleTran
			,wCreditBlackList
			,wLastSettleDt
			,wLastOverdueSettleDt
			,CASE WHEN ISNULL(@pOnlyOverdue,'N') = 'N' THEN DATEDIFF(DAY,wLastSettleDt,@sNow) ELSE DATEDIFF(DAY,wLastOverdueSettleDt,@sNow) END AS wLastSettleDay
			,wSmallAmount
		FROM
			mAgentExt ae
		INNER JOIN
			#sAgentFilter fil ON ae.wAgentCodeIn = fil.wAgentCodeIn
		ORDER BY 
        	ae.wAgentCodeIn
	), cteAgentFreeze AS (	
		-- 凍結借貸存款卡
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wFreezeAmtHKD = SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END ELSE 0 END),
            wFreezeAmtLineHKD = SUM(ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM 
        	dbo.mAgentBal ab
        INNER JOIN
        	dbo.mAgentLevel al ON ab.wAgentCodeIn = al.wAgentCodeIn
       LEFT JOIN #sCurrRate scr ON ab.wCurrCode = scr.wCurrCode
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	), cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, ectfd.wIOURefNo, ectfd.wIOURid, wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, vctfd.wIOURefNo, vctfd.wIOURid, wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	), cteAllIOUTran AS(
		SELECT eit.RowID, eit.wRateType, eit.wFxRate, eit.wRefNo, eit.wCurrCode, eit.wSourceCurrCode, eit.wSourceFxRate FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT vit.RowID, vit.wRateType, vit.wFxRate, vit.wRefNo, vit.wCurrCode, vit.wSourceCurrCode, vit.wSourceFxRate FROM arch.vwIOUTran AS vit
	), cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.wFxRate,spcurr.wFxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END ELSE 0 END), --OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致,參考是[RollsMary].[spq].[GetAgentSummaryCredit_FreezeDtl]和[RollsMary].[spq].[GetAgentSummaryCredit_UpLvl_V3],區別是:這裡是被上線凍結的數，GetAgentSummaryCredit_FreezeDtl裡面是凍結下線的數
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.wFxRate,spcurr.wFxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END)
		FROM 
        	cteAllCapitalTranFreezeDtl ectd
        INNER JOIN
        	dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN cteAllIOUTran iou ON ectd.wIOURefNo = iou.wRefNo AND ectd.wIOURid = iou.RowID 
		LEFT JOIN dbo.eSpecialIOUTran spiou ON ectd.wIOURefNo = spiou.wRefNo AND ectd.wIOURid = spiou.RowID 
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

	), cteAllCreditMarker  AS (
		SELECT RowID, wAgentCodeIn, wDate, wCreditAmt, wCheckedAmt FROM dbo.eCreditMarker  AS ectc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wDate, wCreditAmt, wCheckedAmt FROM arch.vwCreditMarker AS vctc WITH (nolock)
	), cteCreditMarker AS (
		SELECT wAgentCodeIn FROM cteAllCreditMarker
		WHERE wDate IN 
		(SELECT TOP 1 wDate FROM cteAllCreditMarker GROUP BY wDate  ORDER BY wDate DESC )
		AND cteAllCreditMarker.wCreditAmt = cteAllCreditMarker.wCheckedAmt

	), 
	cteCapitalTranFreezeDtl AS (
		SELECT ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
		FROM dbo.eCapitalTranFreezeDtl ectfd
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
		FROM dbo.mAgentIOU miou
		LEFT JOIN cteCapitalTranFreezeDtl ectfd
			ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
			AND miou.wRefNo = ectfd.wIOURefNo	
		INNER JOIN #sAgentGrouping stgll
			ON stgll.wAgentCodeIn = miou.wAgentCodeIn
		WHERE 
			(stgll.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
			AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
			AND miou.wMType <> 'CH'
	),
	cteDayPassedWithFreeze AS (
		-- 扣除凍結數後的最長天期
		SELECT DISTINCT * FROM cteDayPassed cdp
		WHERE wSeq = 1
	),
	cteAllCreditControlBookmark AS (
		SELECT RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM dbo.eCreditControlBookmark AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM arch.vwCreditControlBookmark AS vcb WITH (nolock)
	),cteAllBFTran AS ( 
				    SELECT RowID, wPeriodCodeIn, wCurDateTime, wAgentCodeIn, wCurrCode, wInAmtHKD, wTotSetAmtHKD, wPeriodCodeIn_Process,
					       wRemark, wOutAmt, wBFRID, wCageCodeIn, wItemGrp, wActionType, wExpirePeriod, wPointType, wIsTransfer, wCompNo,wUpdBy
					FROM dbo.eBFTran AS ebt WITH (nolock)
				    UNION ALL
				    SELECT RowID, wPeriodCodeIn, wCurDateTime, wAgentCodeIn, wCurrCode, wInAmtHKD, wTotSetAmtHKD, wPeriodCodeIn_Process,
                           wRemark, wOutAmt, wBFRID, wCageCodeIn, wItemGrp, wActionType, wExpirePeriod, wPointType, wIsTransfer, wCompNo,wUpdBy 
					FROM arch.vwBFTran AS vbt WITH (nolock)
	),cteAllBFTranSum AS (  --欠消費數  OP#18519, 信用監控V2及報表加顯示消費數
	   SELECT wAgentCodeIn,SUM(ISNULL(wInAmtHKD,0) - ISNULL(wTotSetAmtHKD,0)) AS wOutstandAmt
	   FROM cteAllBFTran 
	   WHERE wItemGrp = 'BFEXP' AND wActionType = ''
	   GROUP BY wAgentCodeIn
	), cteAgentFollow AS (
		SELECT DISTINCT af.AgentCodeIn FROM SUNERP.dbo.AgentFollow af 
		INNER JOIN sunerp.dbo.AgentFollowDtl afd ON afd.AgentFollowRid=af.OrgRID AND (afd.UsrRid=ISNULL(@pUsrRID,0) OR ISNULL(@pUsrRID,0)=0 OR ISNULL(@pUsrRID,0) = 1) AND afd.[Status] = 'A' AND afd.YearMth = ''
		INNER JOIN dbo.mDepartment dp ON dp.wCode='CENTRALCREDIT' AND dp.RowID=af.DeptRid
		WHERE (af.TeamRid=ISNULL(@pTeamRid,0) OR ISNULL(@pTeamRid,0)=0)
		 AND( af.AgentCodeIn=ISNULL(@pAgentCodeIn,'') OR ISNULL(@pAgentCodeIn,'')='') AND af.[Status] = 'A' AND af.YearMth = ''
	), cteAgentFollowLevel AS (
		SELECT DISTINCT(mal.wAgentCodeIn) AS AgentCodeIn
		FROM cteAgentFollow caf
		INNER JOIN dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = caf.AgentCodeIn AND mal.wExpireYearMth = ''
	)
	INSERT INTO #RtnTable (
		wAgentCName
		,wAgentCode_Display
		,wAgentCode
		,wLineGrp
		,wViewGrp
		,wIntroducerCredit
		,wOutsideCreditRemark
		,wAgentCodeIn
		,wAmountHKD
		,wOverdueHKD
		,wAlmostDueHKD
        ,wActualOverdueAmtHKD
		,wDayPassed
		,wBookmarkTeam
		,wOverdueAmtPc
		,wOverdueOrderPc
		,wLatestContactDT
		,wLatestReminderDt
		,wFirstFollowDt
		,wFirstAppointmentDt
		,wFirstSolutionExpDt
		,wPenalty
		,wPenaltyHKD
		,wIsFreezedAmtHKD 
		,wFreezeStoreAmtHKD
        ,wFreezeStoreAmtLineHKD
		,wCreditExpDay
		,wLastSettleDay
		,wIOUCount
		,wOverdueCount
		,wAppointmentCount
		,wFailCount
		,wDisConnectCount
		,wHoldCommCount
		,wIsBlackList
		,wIsBookmark
		,wIsAttention
		,wIsGroup
		,wIsComing
		,wIsAppointmentExpire
		,wIsFollow
		,wIsSolutionExpire
		,wIsExprie
		,wStatus
		,wAppointmentStatus
		,wHasPlan
		,wArrearageAmount)
    SELECT
    	wAgentCName = a.wCName, 
		a.wAgentCode_Display,
		a.wAgentCode,
		a.wLineGrp,
		a.wViewGrp,
        ae.wIntroducerCredit, 
		ae.wOutsideCreditRemark,
    	iou.wAgentCodeIn, 
		iou.wAmountHKD, 
		iou.wOverdueHKD, 
		iou.wAlmostDueHKD,
        iou.wActualOverdueAmtHKD,
		CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowType = 'D' THEN cdwf.wDayPassed ELSE iou.wDayPassed END AS wDayPassed,
		--iou.wDayPassed,
		bk.wBookmarkTeam,

		wOverdueAmtPc = CASE WHEN iou.wAmountHKD = 0 THEN 0 ELSE (iou.wOverdueHKD / CAST(iou.wAmountHKD AS FLOAT)) * 100 END ,
		wOverdueOrderPc = CASE WHEN iou.wIOUCount = 0 THEN 0 ELSE (iou.wOverdueCount / CAST(iou.wIOUCount AS FLOAT)) * 100 END,

		c.wLatestContactDT, 
		c.wLatestReminderDt,
		c.wFirstFollowDt,
		c.wFirstAppointmentDt,
		c.wFirstSolutionExpDt,

        wPenalty = ISNULL(ioup.wIOUPenalty, 0),
        wPenaltyHKD = ISNULL(ioup.wIOUPenaltyHKD, 0),
		--wIsFreezedAmtHKD = CASE WHEN @pShowSubsidiary in ('D', 'S') THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0)  ELSE  ISNULL(aif.wIsFreezedAmtHKD, 0) END ,	--CHANGE FOR Task R#22422  OP#4233 
		wIsFreezedAmtHKD = CASE WHEN @pShowType='D' THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0)  ELSE  ISNULL(aif.wIsFreezedAmtHKD, 0) END ,	--CHANGE FOR Task R#22422 OP#4233
		--wFreezeStoreAmtHKD = CASE WHEN @pShowSubsidiary in ('D', 'S') THEN ISNULL(af.wFreezeAmtLineHKD, 0)  ELSE  ISNULL(af.wFreezeAmtHKD, 0) END ,		--CHANGE FOR Task R#22422  OP#4233 
        wFreezeStoreAmtHKD = CASE WHEN @pShowType='D' THEN ISNULL(af.wFreezeAmtLineHKD, 0)  ELSE  ISNULL(af.wFreezeAmtHKD, 0) END ,			--CHANGE FOR Task R#22422 OP#4233
        wFreezeStoreAmtLineHKD = ISNULL(af.wFreezeAmtLineHKD, 0),
		0,
		ae.wLastSettleDay,

		iou.wIOUCount,
		iou.wOverdueCount,
				
		c.wAppointmentCount,		
		c.wFailCount,
		c.wDisConnectCount,
		c.wHoldCommCount,

		-- 次序 BlackList > Bookmark > Follow > New
		wIsBlackList = ISNULL(ae.wCreditBlackList,'N'),

		wIsBookmark = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
		wIsAttention = CASE WHEN bkb.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
		wIsGroup = CASE WHEN bkg.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
		wIsComing = CASE WHEN iou.wDayPassed < 0 THEN 'Y' ELSE 'N' END,		

		wIsAppointmentExpire = CASE WHEN DATEDIFF(DAY,@sNow,c.wFirstAppointmentDt) = 0 THEN 'Y' ELSE 'N' END,
		wIsFollow = CASE WHEN DATEDIFF(DAY,@sNow,c.wFirstFollowDt) = 0 AND (DATEDIFF(DAY,@sNow,c.wFirstSolutionExpDt) <> 0 OR c.wFirstSolutionExpDt IS NULL) THEN 'Y' ELSE 'N' END,
		wIsSolutionExpire = CASE WHEN DATEDIFF(DAY,@sNow,c.wFirstSolutionExpDt) = 0 THEN 'Y' ELSE 'N' END,

		wIsExprie = CASE WHEN iou.wDayPassed >= 0 
			AND (DATEDIFF(DAY,@sNow,c.wFirstFollowDt) <> 0 OR c.wFirstFollowDt IS NULL)
			AND (DATEDIFF(DAY,@sNow,c.wFirstAppointmentDt) <> 0 OR c.wFirstAppointmentDt IS NULL)
			AND (DATEDIFF(DAY,@sNow,c.wFirstSolutionExpDt) <> 0 OR c.wFirstSolutionExpDt IS NULL)
			THEN 'Y' ELSE 'N' END,	

		wStatus = CASE WHEN DATEDIFF(DAY,@sNow,c.wStatusCheckTime) > 0
		THEN 'T' ELSE 'A' END,
		c.wAppointmentStatus ,
		c.wHasPlan	,
		wArrearageAmount = ISNULL(abf.wOutstandAmt,0)
    FROM
    	#sResult_IOU iou
    INNER JOIN
    	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	cteAgentExt ae ON iou.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN
    	cteComm comm ON iou.wAgentCodeIn = comm.wAgentCodeIn
    LEFT JOIN
    	cteAllCreditControlBookmark bk ON bk.wAgentCodeIn = iou.wAgentCodeIn AND bk.wType = 'AGENT' AND bk.wActive = 'A' AND wBookmarkTeam = 'A'
	LEFT JOIN
    	cteAllCreditControlBookmark bkb ON bkb.wAgentCodeIn = iou.wAgentCodeIn AND bkb.wType = 'AGENT' AND bkb.wActive = 'A' AND bkb.wBookmarkTeam = 'B'
	LEFT JOIN
    	cteAllCreditControlBookmark bkg ON bkg.wAgentCodeIn = iou.wAgentCodeIn AND bkg.wType = 'AGENT' AND bkg.wActive = 'A' AND bkg.wBookmarkTeam = 'G'
    LEFT JOIN
    	cteContact c ON c.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN
    	#sResult_Penalty ioup ON iou.wAgentCodeIn = ioup.wAgentCodeIn
  	LEFT JOIN
		cteAgentFreeze af ON af.wAgentCodeIn = iou.wAgentCodeIn 
	LEFT JOIN
		cteAgentIsFreezed aif ON aif.wAgentCodeIn = iou.wAgentCodeIn 
	LEFT JOIN 
		cteCreditMarker cm ON iou.wAgentCodeIn  = cm.wAgentCodeIn
	LEFT JOIN 
		#sTmpLstFirstCreditMarkerExpireAgent cma ON iou.wAgentCodeIn = cma.wAgentCodeIn
	LEFT JOIN 
		cteDayPassedWithFreeze cdwf ON cdwf.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN 
	    cteAllBFTranSum  abf ON abf.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		 cteAgentFollow agf ON agf.AgentCodeIn=iou.wAgentCodeIn
	LEFT JOIN
		 cteAgentFollowLevel agfl ON agfl.AgentCodeIn=iou.wAgentCodeIn
    WHERE
    	iou.wIsDisplay = 'Y'
    AND
    	(@pTeam = '' OR bk.wBookmarkTeam = @pTeam)
	AND	
		((ISNULL(@pHaveStoreNoInt,'N') = 'N' OR ISNULL(@pHaveStoreNoInt,'N') = '') OR a.wStoreNoInt = 'Y')
	AND 
		((ISNULL(@pNonNotice,'N') = 'N' OR ISNULL(@pNonNotice,'N') = '') OR c.wAgentCodeIn IS NULL)
	AND 
		((ISNULL(@pSmallAmount,'N') = 'N' OR ISNULL(@pSmallAmount,'N') = '') OR ae.wSmallAmount = 'Y')
	AND 
		(ISNULL(@pContactMethordType,'') = '' OR c.wType = @pContactMethordType)
	AND 
		(ISNULL(@pResponseStatus,'') = '' OR c.wResponseStatus = @pResponseStatus)
	AND	
		(@pDayMissingContactFm = 0 OR (@pDayMissingContactFm >= (DATEDIFF(DAY,c.wCannotContactDate,@sNow)) AND (@pDayMissingContactTo <= (DATEDIFF(DAY,c.wCannotContactDate,@sNow)))))
	AND
		((ISNULL(@pSuccessFm,-1) <= ISNULL(wSuccessCount,0) AND ISNULL(@pSuccessTo,-1) >= ISNULL(wSuccessCount,0)) OR (ISNULL(@pSuccessFm,-1) = -1 AND ISNULL(@pSuccessTo,-1) = -1))	
	AND	
		((ISNULL(@pCreditFull,'N') = 'N' OR ISNULL(@pCreditFull,'N') = '') OR cm.wAgentCodeIn IS NOT NULL)
	AND 
		((ISNULL(@pFirstCreditMarkerExpire,'N') = 'N' OR ISNULL(@pFirstCreditMarkerExpire,'N') = '')  OR cma.wAgentCodeIn IS NOT NULL)
	AND 
		(@pHoldComm = 'A' OR iou.wIsHoldComm = @pHoldComm)

	--AND -- Filter Label
	--	(wLabelCount = (SELECT COUNT(*) FROM dbo.fnSplit(@pLabel,',')) OR ISNULL(@pLabel,'') = '')	
	AND 
		a.wAgentLevel > 2	
	AND
		ISNULL(c.wBlackList,'N') = 'N'  
	AND --欠消費 
	    (ISNULL(@pArrearage,'N')='N' OR (ISNULL(@pArrearage,'N')='Y' AND ISNULL(abf.wOutstandAmt,0) <> 0))
	--AND --跟進人
	--	((agfl.AgentCodeIn IS NOT NULL AND @pUsrRID>1) 
	--	OR	(@pShowType='Y' AND @pUsrRID>1 AND agf.AgentCodeIn IS NULL AND @pAgentCodeIn !='') 
	--	OR	(@pShowType='D' AND @pUsrRID>1 AND agf.AgentCodeIn IS NULL AND @pAgentCodeIn !='')   
	--	OR  (@pUsrRID=1 AND agfl.AgentCodeIn IS NULL) 
	--	OR (ISNULL(@pUsrRID,0)=0 ))
	AND (
		(@pShowType = 'N' AND ((@pUsrRID = 1 AND agf.AgentCodeIn IS NULL) OR (@pUsrRID > 1 AND agf.AgentCodeIn IS NOT NULL)))
		OR
		(@pShowType = 'Y' AND ((@pUsrRID = 1 AND agfl.AgentCodeIn IS NULL) OR (@pUsrRID > 1 AND agfl.AgentCodeIn IS NOT NULL)))
		OR
		(@pShowType = 'D' AND ((@pUsrRID = 1 AND agf.AgentCodeIn IS NULL) OR (@pUsrRID > 1 AND agf.AgentCodeIn IS NOT NULL)))
		OR 
		(ISNULL(@pUsrRID,0)=0 )
	)
	
	ORDER BY
    	CASE WHEN DATEDIFF(DAY,@sNow,c.wStatusCheckTime) > 0
		THEN 'T' ELSE 'A' END,
		wAgentCode_Display 

	----------------------------------------------------------------------------------------------
	--直接信貸 
	DECLARE  @sD_FilterAgentView as TABLE(
		wAgentCodeIn varchar(14)
	);
	 IF  @pShowType = 'D' BEGIN	  --直接信貸 

		IF @pShowSubsidiary = 'S' BEGIN  
		--股東線 +  直接信貸
			;WITH cteShareAgentLst AS (
				SELECT 
					DISTINCT mab.wAgentCodeIn 
				FROM dbo.mAgentBal mab
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = mab.wAgentCodeIn
				WHERE 
					(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
				),cteFilter AS(
				  SELECT  d.wAgentCodeIn FROM  #sFinalAgentFilter  AS d INNER JOIN
					cteShareAgentLst AS s ON d.wAgentCodeIn = s.wAgentCodeIn
				)
				INSERT INTO  @sD_FilterAgentView(wAgentCodeIn)
					SELECT f.wAgentCodeIn  FROM cteFilter AS f INNER JOIN
						#RtnTable AS r ON f.wAgentCodeIn = r.wAgentCodeIn;
									 	
		END        
		ELSE IF @pShowSubsidiary = 'A' BEGIN 
		 --代理 +  直接信貸
			;WITH cteShareAgentLst AS (
					SELECT 
						DISTINCT mab.wAgentCodeIn 
					FROM dbo.mAgentBal mab
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = mab.wAgentCodeIn
					WHERE 
						(mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
					),cteFilter AS(
					  SELECT  d.wAgentCodeIn FROM  #sFinalAgentFilter  AS d LEFT OUTER JOIN
						cteShareAgentLst AS s ON d.wAgentCodeIn = s.wAgentCodeIn
					 WHERE s.wAgentCodeIn IS NULL
					)
					INSERT INTO  @sD_FilterAgentView(wAgentCodeIn)
						SELECT f.wAgentCodeIn  FROM cteFilter AS f INNER JOIN
							#RtnTable AS r ON f.wAgentCodeIn = r.wAgentCodeIn;
	
		END
		ELSE
		BEGIN
		--All +  直接信貸
			INSERT INTO  @sD_FilterAgentView(wAgentCodeIn)
			  SELECT f.wAgentCodeIn
				FROM #sFinalAgentFilter AS f INNER JOIN
				#RtnTable AS r ON f.wAgentCodeIn = r.wAgentCodeIn
					-- SELECT *  FROM @sD_FilterAgentView
		END			
	 END

	------------------------------------------- Final Filter ---------------------------------------------------
	--SELECT 'before', * FROM #RtnTable;
	/*************************************************/
	
	 
	
	;WITH cteLabel AS (
		SELECT  
			lbl.wAgentCodeIn
		FROM 
			#sLabel lbl
		INNER JOIN 
			dbo.fnSplit(ISNULL(@pLabel,''),',') p ON p.item=lbl.wLabel
	)
	SELECT 
	    rtn.wAgentCName,
        rtn.wAgentCode_Display,
        rtn.wAgentCode,
        rtn.wLineGrp,
        rtn.wIntroducerCredit,
        rtn.wOutsideCreditRemark,
        rtn.wAgentCodeIn,
        CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowType = 'D' THEN rtn.wAmountHKD - rtn.wIsFreezedAmtHKD ELSE rtn.wAmountHKD END AS wAmountHKD,
        CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowType = 'D' THEN rtn.wOverdueHKD - rtn.wIsFreezedAmtHKD ELSE rtn.wOverdueHKD END AS wOverdueHKD,
        rtn.wAlmostDueHKD,
        rtn.wActualOverdueAmtHKD,
        rtn.wDayPassed,
        rtn.wBookmarkTeam,
        rtn.wOverdueAmtPc,
        rtn.wOverdueOrderPc,
        rtn.wLatestContactDT,
        rtn.wLatestReminderDt,
        rtn.wFirstFollowDt,
        rtn.wFirstAppointmentDt,
        rtn.wFirstSolutionExpDt,
        rtn.wPenalty,
        rtn.wPenaltyHKD,
        rtn.wIsFreezedAmtHKD,
        rtn.wFreezeStoreAmtHKD,
        rtn.wFreezeStoreAmtLineHKD,
        rtn.wCreditExpDay,
        rtn.wLastSettleDay,
        rtn.wIOUCount,
        rtn.wOverdueCount,
        rtn.wAppointmentCount,
        rtn.wFailCount,
        rtn.wDisConnectCount,
        rtn.wHoldCommCount,
        rtn.wIsBlackList,
        rtn.wIsBookmark,
        rtn.wIsAttention,
        rtn.wIsGroup,
        rtn.wIsComing,
        rtn.wIsAppointmentExpire,
        rtn.wIsFollow,
        rtn.wIsSolutionExpire,
        rtn.wIsExprie,
        rtn.wStatus,
        rtn.wAppointmentStatus,
        rtn.wHasPlan, 
		@pShowSubsidiary AS wShowSubsidiary,@pShowType AS wShowType,
		rtn.wArrearageAmount
	FROM 
    	#RtnTable rtn
	--LEFT JOIN
	--	dbo.mAgent ma ON ma.wAgentCodeIn = rtn.wAgentCodeIn
	WHERE 
		-- Bookmark
		(ISNULL(@pIsBookmark,'N') = 'N' OR ISNULL(@pIsBookmark,'N') = wIsBookmark)
	AND	-- Attention
		(ISNULL(@pAttention,'N') = 'N' OR ISNULL(@pAttention,'N') = rtn.wIsAttention)

	AND	-- 群組
		(ISNULL(@pGroup,'N') = 'N' OR ISNULL(@pGroup,'N') = rtn.wIsGroup)

	AND -- 不逹標次數
		((ISNULL(@pFailFm,-1) <= ISNULL(wFailCount,0) AND ISNULL(@pFailTo,-1) >= ISNULL(wFailCount,0)) OR (ISNULL(@pFailFm,-1) = -1 AND ISNULL(@pFailTo,-1) = -1))
		
	AND -- 失聯次數
		((ISNULL(@pDisConnectFm,-1) <= ISNULL(wDisConnectCount,0) AND ISNULL(@pDisConnectTo,-1) >= ISNULL(wDisConnectCount,0)) OR (ISNULL(@pDisConnectFm,-1) = -1 AND ISNULL(@pDisConnectTo,-1) = -1))		
		
	AND -- 約見次數
		((ISNULL(@pAppointmentFm,-1) <= ISNULL(wAppointmentCount,0) AND ISNULL(@pAppointmentTo,-1) >= ISNULL(wAppointmentCount,0)) OR (ISNULL(@pAppointmentFm,-1) = -1 AND ISNULL(@pAppointmentTo,-1) = -1))	
		
	AND -- 過期天數
		((ISNULL(@pDayPassedFm,0) <= wDayPassed AND ISNULL(@pDayPassedTo,0) >= wDayPassed) OR (ISNULL(@pDayPassedFm,0) = 0 AND ISNULL(@pDayPassedTo,0) = 0))

	AND -- 無還款天數 
		((ISNULL(@pNoReturnFm,0) <= ISNULL(wLastSettleDay,wDayPassed) AND ISNULL(@pNoReturnTo,0) >= ISNULL(wLastSettleDay,wDayPassed)) 
			OR (ISNULL(@pNoReturnFm,0) = 0 AND ISNULL(@pNoReturnTo,0) = 0))
					
	AND -- 倘欠利息
		((ISNULL(@pOutStandingPenaltyFm,0) <= ISNULL(wPenaltyHKD,0) AND ISNULL(@pOutStandingPenaltyTo,0) >= ISNULL(wPenaltyHKD,0)) OR (ISNULL(@pOutStandingPenaltyFm,0) = 0 AND ISNULL(@pOutStandingPenaltyTo,0) = 0))
				
	AND -- 過期數
		(((ISNULL(@pOverdueFm,0) <= ISNULL(wOverdueHKD,0) AND ISNULL(@pOverdueTo,0) >= ISNULL(wOverdueHKD,0)) OR (ISNULL(@pOverdueFm,0) = 0 AND ISNULL(@pOverdueTo,0) = 0)))
	
	AND -- 約見日期
		((@pAppointmentDateFm <= wFirstAppointmentDt AND @pAppointmentDateTo >= wFirstAppointmentDt) OR (@pAppointmentDateFm IS NULL AND @pAppointmentDateTo IS NULL))
	
	AND -- 跟進日期
		((@pFollowDateFm <= wFirstFollowDt AND @pFollowDateTo >= wFirstFollowDt) OR (@pFollowDateFm IS NULL AND @pFollowDateTo IS NULL))
	
	AND -- 方案到期日
		((@pSolutionExpDateFm <= wFirstSolutionExpDt AND @pSolutionExpDateTo >= wFirstSolutionExpDt) OR (@pSolutionExpDateFm IS NULL AND @pSolutionExpDateTo IS NULL))

	--Label 已取消
	--AND -- 不顯示HOLD 佣
	--	(@pNotShowHoldComm = 'N' OR wHoldCommCount = 0)

	AND -- 過期單比例
		(@pOverdueOrderPc = 0 OR wOverdueOrderPc >= @pOverdueOrderPc )

	AND -- 過期數比例
		(@pOverdueAmtPc = 0 OR wOverdueAmtPc >= @pOverdueAmtPc )

	AND -- 批額過期日數	(預算幾多天內批額會過期)
		(@pCreditExpDay	= 0 OR (wCreditExpDay > 0 AND @pCreditExpDay >= wCreditExpDay))

	AND -- 約見狀態
		(ISNULL(@pAppointmentStatus,'') = '' OR ISNULL(@pAppointmentStatus,'') = wAppointmentStatus)
	
	AND -- 有冇方案
		(ISNULL(@pCheckPlan,'A') = 'A' OR (ISNULL(@pCheckPlan,'A') = wHasPlan))

	AND -- 只有利息戶口顯示
		((@pInterestOnly = 'Y' AND rtn.wAmountHKD = 0 AND rtn.wPenaltyHKD > 0) 
		OR
		(@pInterestOnly = 'N' AND rtn.wAmountHKD > 0 AND rtn.wPenaltyHKD >= 0)
		OR
		(@pInterestOnly = 'A'))
	
	AND -- Label Filter
		(@pLabel='' OR EXISTS (SELECT wAgentCodeIn FROM cteLabel WHERE wAgentCodeIN=rtn.wAgentCodeIn) )
	
	AND ( @pShowType <> 'D' OR EXISTS (SELECT rtn.wAgentCodeIn FROM @sD_FilterAgentView WHERE wAgentCodeIn = rtn.wAgentCodeIn) )
	AND (@pLineGrp = '' OR @pLineGrp IN (rtn.wLineGrp,rtn.wViewGrp)) --2017-05-18 R#30577 加上wLineGrp處理
	
	--END
	
    
	IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
		DROP TABLE #RtnTable

	IF OBJECT_ID('tempdb..#sResult_IOU') IS NOT NULL
		DROP TABLE #sResult_IOU

	IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
		DROP TABLE #sAgentFilter

	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

	IF OBJECT_ID('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel

	IF OBJECT_ID('tempdb..#sTmpLstMarkerAgent') IS NOT NULL
		DROP TABLE #sTmpLstMarkerAgent

	IF OBJECT_ID('tempdb..#sTmpLstFirstCreditMarkerExpireAgent') IS NOT NULL
		DROP TABLE #sTmpLstFirstCreditMarkerExpireAgent

	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty
	
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	
	IF OBJECT_ID('tempdb..#sFinalAgentFilter') IS NOT NULL
		DROP TABLE #sFinalAgentFilter
END







GO
