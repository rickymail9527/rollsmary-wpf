SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRollingShare]
	/*
		版面:報表-->轉碼報表-->股東轉碼報表
		exec spq.GetRptRollingShare '2015-10-31','','N'

		--OP#14914  (mSysTable裡面wItemCode = 'IS_ENABLE_COMPGROUP_ROLLINGSHARE'的wValue = 'Y'用2018年1月1號后的新計法，否則用原來的計法)
		--2018年1月1日開始合併澳門股及馬尼拉股，統一變為集團股、每股為港幣500萬，
		--因此，會對原來澳門及馬尼拉股東的股本數作出調整：
		--"澳門股東"由原來的港幣1000萬為一股轉為兩股港幣500萬
		--"馬尼拉股東"由原來的人民幣500萬為一股轉為一股港幣500萬

		--OP#26186 月息及股東倍數新計法(19年4月起用)
		--1. 如下線月息轉碼不達標, 月息只收0.5%的話, 該下線之轉碼歸上線;
		--2. 如下線月息轉碼剛好1:1達標, 月息收1%的話, 該下線之轉碼不歸上線;
		--3. 如下線月息轉碼大於1:1超標, 月息收1%的話, 該下線超出1:1 之轉碼歸上線.

		***當月轉碼數需要先扣除..達標月轉碼

		--OP#32631 菲律賓西港新月息計劃
		--1. 新月息需要在月息單上加FLAG 辨認出是新月息單 
		--2. 新月息轉碼業績計算標準: 菲律賓&西港A 100% + 菲律賓&西港B 50% (本戶連下線 但需要減去下線達標月息及新月息轉碼數)回報%業績1倍 = 0.5%業績2倍 = 1.0%業績5倍 = 1.2%
		
		--OP#33739 股本月息業績偷食處理
		--偷食時需要 / 2 先向上推

		--2020-02-21 OP#36884股東業績不計算澳洲場館負轉碼數
	*/
	@pDate AS DATETIME,
	@pLineGrp AS NVARCHAR(10), --2017-05-16 R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1),
	@pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
AS

--DECLARE

--@pDate AS DATETIME = '2019-06-30 07:42:22',
--@pLineGrp AS NVARCHAR(10) = '', --2017-05-16 R#30577 加上wLineGrp處理
--@pIncludeInactiveAccount AS			VARCHAR(1) = ''

BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON
	DECLARE @sDate AS DATETIME = @pDate
	--DECLARE @sDate	AS DATETIME = '2015-06-10'
	DECLARE @sYear AS NVARCHAR(4)
	DECLARE @sMonth AS NVARCHAR(2)
	DECLARE @sLstYear AS NVARCHAR(4)
	DECLARE @sLstMonth AS NVARCHAR(2)
	DECLARE @sLstDate AS DATETIME
	DECLARE @sLstTwoYear AS NVARCHAR(4)
	DECLARE @sLstTwoMonth AS NVARCHAR(2)
	DECLARE @sLstTwoDate AS DATETIME
	DECLARE @sLstPrvYear AS NVARCHAR(4)
	DECLARE @sLstPrvMonth AS NVARCHAR(2)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn varchar(14)
	DECLARE @sBase INT = 10000
	DECLARE @sLocationGrp NVARCHAR(15) = 'mac01'
	DECLARE @sMaxManliaRolling AS NUMERIC(22,4) = 30000000
	DECLARE @sIsEnable_CompGroup_RollingShare CHAR(1) = 'N'
	DECLARE @sMacauShareAmt INT = 1000 --澳門每股金額，單位萬
	
	--   OP#15915  股東轉碼報表加入欄位 20180315
	DECLARE @sStartDate AS DATETIME2(7);
    DECLARE @sEndDate AS DATETIME2(7);
	DECLARE @sCapitalAmt NUMERIC(18, 6)= 5000000;        
    DECLARE @sRollingDividends NUMERIC(18, 6)= 0;		--轉碼倍數分紅(每股)

	-------------------------------------------------------------------------------
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

	SELECT @sIsEnable_CompGroup_RollingShare = st.wValue FROM dbo.mSysTable st WHERE st.wItemCode = 'IS_ENABLE_COMPGROUP_ROLLINGSHARE'
	------------------------------------------------------------------------------------------------------------------------
	SELECT @sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wCageCodeIn = @sDefaultMainCageCodeIn
		AND wStartDate <= CONVERT(DATE,@sDate)
		AND wEndDate >= CONVERT(DATE,@sDate)
	

	SET @sLstDate = @sYear + '-' + @sMonth + '-01'
	SET @sLstMonth =  @sMonth  - 1
	SET @sLstYear =  @sYear

	IF (@sLstMonth = 0) BEGIN 
		SET @sLstMonth =  '12'
		SET @sLstYear = @sLstYear - 1
	END 

	SET @sLstMonth =  RIGHT('0' + CAST(@sLstMonth AS VARCHAR(2)),2)

	SET @sLstTwoDate = @sLstYear + '-' + @sLstMonth + '-01'
	SET @sLstTwoMonth =  @sLstMonth  - 1
	SET @sLstTwoYear =  @sLstYear

	IF (@sLstTwoMonth = 0) BEGIN 
		SET @sLstTwoMonth =  '12'
		SET @sLstTwoYear = @sLstYear - 1
	END 

	SET @sLstTwoMonth =  right('0' + CAST(@sLstTwoMonth AS VARCHAR(2)),2)
	
	SET @sLstPrvYear = CAST(YEAR(DATEADD(YEAR,-1,LEFT(@sYear + @sMonth, 4) + '-' + RIGHT(@sYear + @sMonth, 2) + '-01')) AS VARCHAR(4))
	SET @sLstPrvMonth =  CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,LEFT(@sYear + @sMonth, 4) + '-' + RIGHT(@sYear + @sMonth, 2) + '-01')) AS VARCHAR(2)),2)AS VARCHAR(2))

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sLstTwoYear, @sLstTwoMonth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sLstTwoYear, @sLstTwoMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	--唔理二線股東 OP#30328
	SELECT wAgentCodeIn 
	INTO #sSpecialAgent
	FROM dbo.mAgent WHERE wAgentCode IN ( 'RR1', 'ZU88', 'AP1') AND wType = 'agent'
	
	-- For edmx	--
/*	DECLARE @taRtnLst TABLE
    (
    	wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(10),
		wAgentNo NVARCHAR(20),
		wAgentCName NVARCHAR(50),
		wMacauShare NUMERIC(18,4),
		wManilaShare NUMERIC(18,4),
		wShareType NVARCHAR(10), -- MACAU = 澳門股東 MANLIA = 馬尼拉股東 Mix = 雙重股東
		wMacauDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wExtDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthMultiple VARCHAR(20) ,
		wMacauMthRanking INT,

		wMacauLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstMthMultiple VARCHAR(20),
		wMacauLstMthRanking INT,

		wMacauLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstTwoMthMultiple VARCHAR(20),
		wMacauLstTwoMthRanking INT,
		
		wMacauLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstYearMthMultiple VARCHAR(20),
		wMacauLstYearMthRanking INT,

		--如果是澳門股東身份 包括 澳門A數+韓國A數+墨爾本A數+卡卡灣A數+(卡卡灣B數/2)+馬尼拉A數+(馬尼拉B數/2)
		--如果是雙重股東身份 包括 澳門A數+韓國A數+墨爾本A數
		--(全部變為港幣轉碼)

		wManilaDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthMultiple VARCHAR(20),
		wManilaMthRanking INT,

		wManilaLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstMthRanking INT,

		wManilaLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstTwoMthRanking INT,

		wManilaLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstYearMthRanking INT,

		--2018年1月1日開始合併澳門股及馬尼拉股，統一變為集團股、每股為港幣500萬，
		--因此，會對原來澳門及馬尼拉股東的股本數作出調整：
		--"澳門股東"由原來的港幣1000萬為一股轉為兩股港幣500萬
		--"馬尼拉股東"由原來的人民幣500萬為一股轉為一股港幣500萬
		wGroupShare NUMERIC(18,4),
		wGroupDailyRolling NUMERIC(22,4) DEFAULT 0,
		wGroupMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt_Self NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
		wGroupMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
		
		--OP#33830 新月息報表修改
		wGroupMthRollingPHPMthInt_Self NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
		wGroupPHPMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,

		wGroupMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupMthRanking INT,

		wGroupLstMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupLstMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstMthRanking INT,

		wGroupLstTwoMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstTwoMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstTwoMthRanking INT,

		wGroupLstYearMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstYearMthRanking INT,

		--OP#15915  股東轉碼報表加入欄位 20180307
		wOrgDividendsRate	NUMERIC(18, 6),	--原可得分紅(比例)
		wDividendsRate	NUMERIC(18, 6),	--可得分紅(比例)
		wExtraBonusRate	NUMERIC(18, 6),	--分紅業績獎賞(比例)
		wRealDividendsRate	NUMERIC(18, 6),--實可得分紅(比例)
		wDividendsAmt	NUMERIC(22,4), -- 分紅金額
		wDividends		NUMERIC(22,4), -- 扣減轉碼不達標後實收分紅金額
		wIOUPenality	NUMERIC(22,4) ,	-- 付過期M息   

		--只會在馬尼拉身份包括 馬尼拉A數+(馬尼拉B數/2)+卡卡灣A數+(卡卡灣B數/2)
		--(全部變為人民幣轉碼)
		wDefCurrCode VARCHAR(3) DEFAULT 'CNY',
		wLineGrp NVARCHAR(10) DEFAULT ''
    )

	select * from @taRtnLst					
	return;   --*/
	

	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sRtnLst (
		wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(10),
		wAgentNo NVARCHAR(20),
		wAgentCName NVARCHAR(50),
		wMacauShare NUMERIC(18,4),
		wMacauShareYearMth VARCHAR(6),
		wMacauShareMth INT,
		wManilaShare NUMERIC(18,4),
		wManilaShareYearMth VARCHAR(6),
		wManilaShareMth INT,
		wShareType NVARCHAR(10) DEFAULT '', -- MACAU = 澳門股東 MANLIA = 馬尼拉股東 Mix = 雙重股東
		wMacauDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wExtDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthMultiple VARCHAR(20) ,
		wMacauMthRanking INT,

		wMacauLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstMthMultiple VARCHAR(20),
		wMacauLstMthRanking INT,

		wMacauLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstTwoMthMultiple VARCHAR(20),
		wMacauLstTwoMthRanking INT,

		wMacauLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstYearMthMultiple VARCHAR(20),
		wMacauLstYearMthRanking INT,
		
		--如果是澳門股東身份 包括 澳門A數+韓國A數+墨爾本A數+卡卡灣A數+(卡卡灣B數/2)+馬尼拉A數+(馬尼拉B數/2)
		--如果是雙重股東身份 包括 澳門A數+韓國A數+墨爾本A數
		--(全部變為港幣轉碼)

		wManilaDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthMultiple VARCHAR(20),
		wManilaMthRanking INT,

		wManilaLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstMthRanking INT,

		wManilaLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstTwoMthRanking INT,

		wManilaLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstYearMthRanking INT,

		--2018年1月1日開始合併澳門股及馬尼拉股，統一變為集團股、每股為港幣500萬，
		--因此，會對原來澳門及馬尼拉股東的股本數作出調整：
		--"澳門股東"由原來的港幣1000萬為一股轉為兩股港幣500萬
		--"馬尼拉股東"由原來的人民幣500萬為一股轉為一股港幣500萬
		wGroupShare NUMERIC(18,4),
		
		wGroupDailyRolling NUMERIC(22,4) DEFAULT 0,
		wGroupMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt_Self NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
		wGroupMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupMthInt_DnLv NUMERIC(22,4) DEFAULT 0,

		--OP#33830 新月息報表修改
		wGroupMthRollingPHPMthInt_Self NUMERIC(22,4) DEFAULT 0,
		wGroupMthRollingPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
		wGroupPHPMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,

		wGroupMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupMthRanking INT,

		wGroupLstMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupLstMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstMthRanking INT,

		wGroupLstTwoMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstTwoMthRollingMthInt NUMERIC(22,4) DEFAULT 0,
		wGroupLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstTwoMthRanking INT,

		wGroupLstYearMthRolling NUMERIC(22,4) DEFAULT 0,
		wGroupLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wGroupLstYearMthRanking INT,

		--OP#15915  股東轉碼報表加入欄位 20180307
		wOrgDividendsRate	NUMERIC(18, 6),	--原可得分紅(比例)
		wDividendsRate	NUMERIC(18, 6),	--可得分紅(比例)
		wExtraBonusRate	NUMERIC(18, 6),	--分紅業績獎賞(比例)
		wRealDividendsRate	NUMERIC(18, 6),--實可得分紅(比例)
		wDividendsAmt	NUMERIC(22,4), -- 分紅金額
		wDividends		NUMERIC(22,4), -- 扣減轉碼不達標後實收分紅金額
		wIOUPenality	NUMERIC(22,4) ,	-- 付過期M息   

		--只會在馬尼拉身份包括 馬尼拉A數+(馬尼拉B數/2)+卡卡灣A數+(卡卡灣B數/2)
		--(2018年1月1號前用人民幣，否則全部變為港币轉碼)
		wDefCurrCode VARCHAR(3) DEFAULT 'CNY',
		wLineGrp NVARCHAR(10) DEFAULT '',

		PRIMARY KEY(wAgentCodeIn,wShareType)
		)

	CREATE TABLE #Rolling(
		wAgentCodeIn  VARCHAR(14),
		wLocationGrp  NVARCHAR(15),
		wCurrCode  CHAR(3),
		wDailyRollAmt  NUMERIC(22,4),
		wMonthlyRollAmt  NUMERIC(22,4),
		wYearMth NVARCHAR(6)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taRolling ON #Rolling(wAgentCodeIn)

	CREATE TABLE #AgentLevel(
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT 
	)
	  CREATE CLUSTERED INDEX idx_tmp_taAgentLevel ON #AgentLevel(wAgentCodeIn)

	CREATE TABLE #MacauAgentLevel(
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT 
	)
	  CREATE CLUSTERED INDEX idx_tmp_taMacauAgentLevel ON #MacauAgentLevel(wAgentCodeIn)


	CREATE TABLE #ChangeAgentUpLvl(
		wOrgAgentCode_Old		NVARCHAR(20),
		wChangeAgentCode_Old	NVARCHAR(20),
		wOrgAgentCodeIn			VARCHAR(14),
		wChangeAgentCodeIn		VARCHAR(14)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taChangeAgentUpLvl ON #ChangeAgentUpLvl(wOrgAgentCode_Old)

	

	CREATE TABLE #ChangeAgentLine(
		wAgentLine		VARCHAR(1),
		wAgentCode_Old	NVARCHAR(20),
		wAgentCodeIn	VARCHAR(14)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taChangeAgentLine ON #ChangeAgentLine(wAgentLine)

	--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	CREATE TABLE #sAustCompList_Cal(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	DECLARE @sFixedBonusAgents AS TABLE (
		wAgentCodeIn	VARCHAR(14),
		wBonusRatio		INT
	)

	--澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
		SELECT mc.wCompNo,mc.wCageCodeIn		
			FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
			Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
			WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';
	
	----------------------Hard Code 退股 的Agent 轉到 某一個上線戶口
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AD1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AEA2201', N'AE88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AG44', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AH9', N'AA1')
	INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ALA568', N'AL1618')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ALC110', N'AL1618')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AN512', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AO607', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'APA7', N'AP1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'APD1', N'AP1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AQ38', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AV1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AX99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AY109', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAB122', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAD966', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAF1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAG88', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAKA999', N'AAK9')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAL2100', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AALZ2100', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAM8', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAN181', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AARZ7181', N'AAR7')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAU1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAW88', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAY99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAB111', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAE8', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAG2718', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAI729', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAL176', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAALL888', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAM336', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAS177', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAW77', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAY1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAZ776', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAC2300', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAI888', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAK108', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAS99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BA7', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BJ4449', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BKY8', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BW1', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BZ22', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XA886', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XB912', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XC565', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XD6688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XE9333', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XF9517', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XG666', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XH9', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XK8818', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XL5', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XN5555', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XO1', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XP1', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XQ8688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XR999', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XS555', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XT66', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XV999', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XW88', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XY888', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXC168', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXFF369', N'XXF1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXG6868', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXK6688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXY80208', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZD36', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZF9999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZGA1', N'ZG9')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZH8', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZI1581', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZK227', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZL388', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZO999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZP28', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZQ99', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZT6180', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZTH8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZUA66', N'ZU88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZUB888', N'ZU88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZV888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZW33', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZX1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXA1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXB1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXC1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXD1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXE1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXF1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXG333', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXH18', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXK1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXQ3', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXV1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXY1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZY77777', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZD1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZE231', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZF20', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZG1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZH18', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZI8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZJ2168', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZK888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZN77', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZO8107', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZQ666', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZR6666', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZT888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZU999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZW888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZX5555', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZY8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAP966', N'AA1')


	UPDATE tmp SET wOrgAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentUpLvl tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wOrgAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'

	UPDATE tmp SET wChangeAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentUpLvl tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wChangeAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'


	
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'A', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'D', N'AA1')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'W', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'B', N'BB1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'C', N'CC31')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'E', N'EE1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'I', N'I')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'G', N'GG68')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'J', N'J')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'K', N'KK222')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'M', N'MM8')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'X', N'XX1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Y', N'YY95')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Z', N'ZZ1')


	UPDATE tmp SET wAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentLine tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCreateDate, wCurrCode, wCapitalAmt, wForeignCapitalAmt, ect.wMthInterestAmt, wCurDateTime
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCreateDate, wCurrCode, wCapitalAmt, wForeignCapitalAmt, vct.wMthInterestAmt, wCurDateTime
		FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllCreditTran
	FROM cteAllCreditTran WITH (nolock)
	WHERE CONVERT(datetime, wCurDateTime) <= @pDate AND wCurrCode in ('HKD','CNY')
	--WHERE CONVERT(DATE,wCreateDate) <= @pDate And  wCurrCode in ('HKD','CNY')

	;WITH cteCreditDtl AS
	(
	   SELECT RowID,
			 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn ORDER BY wCurDateTime DESC) AS rn
	   FROM #sAllCreditTran
	   WHERE CONVERT(datetime, wCurDateTime) <= @pDate  And  wCurrCode = 'HKD'
	   --WHERE CONVERT(DATE,wCreateDate) <= @pDate  And  wCurrCode = 'HKD'
	)
	
		SELECT  cd.RowID,wAgentCodeIn
		INTO #MacauShare
		FROM cteCreditDtl cd
		INNER JOIN #sAllCreditTran ct ON cd.RowID = ct.RowID
		WHERE rn = 1
		 AND wCapitalAmt != 0

	;WITH cteCreditDtl AS
	(
	   SELECT RowID,
			 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn ORDER BY wCurDateTime DESC) AS rn
	   FROM #sAllCreditTran
	   WHERE CONVERT(datetime, wCurDateTime) <= @pDate  And  wCurrCode = 'CNY' 
	   --WHERE CONVERT(DATE,wCreateDate) <= @pDate  And  wCurrCode = 'CNY' 
	)
	
		SELECT  cd.RowID,wAgentCodeIn
		INTO #ManilaShare
		FROM cteCreditDtl cd
		INNER JOIN #sAllCreditTran ct ON cd.RowID = ct.RowID
		WHERE rn = 1
		AND wForeignCapitalAmt != 0
	

	-------------------------------------#AgentLevel 搵番 澳門股東 及馬尼拉股東的下線 一線股東不會包含二次股東的Agnet

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND ( wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #ManilaShare) OR wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare))
	


	DELETE al  FROM #AgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #AgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #AgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #AgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #AgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #AgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #AgentLevel al  WHERE ( wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #ManilaShare) OR wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare))
	 GROUP BY al.wAgentCodeIn

	 )  tm ON ml.wAgentCodeIn = tm.wAgentCodeIn 
	 WHERE 
	 tm.wAgentCodeIn IS NULL) ml ON tmp.wAgentCodeIn  = ml.wAgentCodeIn AND tmp.wLvlAgentCodeIn = ml.wLvlAgentCodeIn 
	 INNER JOIN 
	 #ChangeAgentLine cl ON cl.wAgentLine = ml.wLineGrp 


	 ---------------------------------------------------------------------------------------------------------------
	 

	 -------------------------------------#AgentLevel 搵番 澳門股東的下線 一線股東不會包含二次股東的Agnet 如果是馬尼拉股東的非馬尼拉的轉碼會歸番澳門股東

	INSERT INTO #MacauAgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wLvlAgentCodeIn IN
	(SELECT wAgentCodeIn FROM #MacauShare)


	DELETE al  FROM #MacauAgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #MacauAgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #MacauAgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #MacauAgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #MacauAgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #MacauAgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #MacauAgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #MacauAgentLevel al WHERE  al.wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare)
	 GROUP BY al.wAgentCodeIn

	 )  tm ON ml.wAgentCodeIn = tm.wAgentCodeIn 
	 WHERE 
	 tm.wAgentCodeIn IS NULL) ml ON tmp.wAgentCodeIn  = ml.wAgentCodeIn AND tmp.wLvlAgentCodeIn = ml.wLvlAgentCodeIn 
	 INNER JOIN 
	 #ChangeAgentLine cl ON cl.wAgentLine = ml.wLineGrp 


	 ---------------------------------------------------------------------------------------------------------------



	 


	------------------------------------------------------------------
	--TEST
	--SET @sDate= '2014-04-04'
	--SET @sYear = '2014'
	--SET @sMonth = '04'
	--

	DECLARE @sYearMth NVARCHAR(6) = @sYear + @sMonth
	
	
	------------------------------------------------------------------------------------------------------------------------

	

	
	
	--Insert 澳門股東
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName, SUM(wCapitalAmt),0
	FROM #sAllCreditTran ec
		INNER JOIN #MacauShare cct ON cct.RowID = ec.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
	WHERE 
	--	CONVERT(DATE,ec.wCreateDate) <= @pDate And  wCurrCode = 'HKD'
	--AA9999 不顯示
	--AND 
		ma.wStatus != 'T' AND ma.wAgentCodeIn != '1000031235'
	GROUP BY 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName
	HAVING SUM(wCapitalAmt) != 0


	--Insert 馬尼拉股東
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName,0,SUM(wForeignCapitalAmt)
	FROM #sAllCreditTran ec
		INNER JOIN #ManilaShare cct ON cct.RowID = ec.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
		LEFT JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE 
	--	CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	--AND wCurrCode = 'CNY'
	--AND 
		rtl.wAgentCodeIn IS NULL
     --AA9999 不顯示
	AND ma.wStatus != 'T' AND ma.wAgentCodeIn != '1000031235'
	GROUP BY
		 ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName
	HAVING SUM(wForeignCapitalAmt) != 0


	UPDATE rtl SET 
		wManilaShare = wForeignCapitalAmt
	FROM #sRtnLst rtl INNER JOIN 
	(SELECT 
		ec.wAgentCodeIn,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
	FROM 
		#sAllCreditTran ec
		INNER JOIN #ManilaShare cct ON cct.RowID = ec.RowID
		INNER JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	--WHERE 
	-- CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	--AND wCurrCode = 'CNY'
	
	GROUP BY 
		ec.wAgentCodeIn
	HAVING SUM(wForeignCapitalAmt) != 0
	) ec ON ec.wAgentCodeIn = rtl.wAgentCodeIn

	
	---------------------------------------------

	UPDATE #sRtnLst SET 
		wShareType = 
			CASE WHEN wMacauShare != 0 AND wManilaShare != 0 THEN 'MIX' ELSE 
				CASE WHEN  wMacauShare != 0 THEN 'MACAU' ELSE 'MANLIA' END 
			END 
	WHERE wLineGrp = ''
	
	--
	--Delete 外線Agent
	DELETE  FROM #sRtnLst 
	WHERE wAgentCodeIn IN
	(SELECT 
		a.wAgentCodeIn 
	FROM #sRtnLst a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	
	 AND ma.wLineGrp!=''
	 AND ma.wStatus != 'T'
	WHERE 
		mlg.wCompNo IS NOT NULL
		AND mlg.wCageCodeIn IS NOT NULL
	)	

	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN
	(SELECT 
		a.wAgentCodeIn 
	FROM #AgentLevel a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	
	 AND ma.wLineGrp!=''
	 AND ma.wStatus != 'T'
	WHERE 
		mlg.wCompNo IS NOT NULL
		AND mlg.wCageCodeIn IS NOT NULL
	)	

	

	----------加外線團
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wLineGrp,wShareType)
	SELECT 
		ma.wAgentCodeIn,ma.wAgentCode_Old,ma.wAgentNo,wCName,wLineGrp,'OTHER'
	FROM 
		 dbo.mAgent ma 
	WHERE 
		wAgentCode IN (SELECT wLineGrp FROM dbo.mCompanyLineGrp mlg WHERE  (
		wEffectYearMth <= @sYear + @sMonth
		AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
		)
	
	 AND ma.wLineGrp!='')
	AND ma.wStatus != 'T'
	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '')
	AND wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #AgentLevel)

	-------------------	


	----------加雜線
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wLineGrp,wShareType)
	SELECT 
		ma.wAgentCodeIn,CASE WHEN ma.wAgentCode_Old = '' THEN wAgentNo ELSE ma.wAgentCode_Old END ,ma.wAgentNo,wCName,CASE WHEN ma.wAgentCode_Old = '' THEN wAgentNo ELSE ma.wAgentCode_Old END ,'OTHERMIX'
	FROM 
		 dbo.mAgent ma 
	WHERE 
	(	wAgentCode IN ('E','I','O','TT','WW','X','Z','J','SS','LL')
	OR 
		wAgentCode_Src  IN ('E','I','O','TT','WW','X','Z','J','SS','LL') 
	OR 
		wAgentNo  IN ('E','I','O','TT','WW','X','Z','J','SS','LL') 
	OR 
		wAgentCode_Old  IN ('E','I','O','TT','WW','X','Z','J','SS','LL')
	) AND wStatus != 'T'

	
	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN(
	SELECT wAgentCodeIn FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '' AND wShareType = 'OTHERMIX')
	)
	 AND wAgentCodeIn NOT IN ( SELECT er.wAgentCodeIn FROM #AgentLevel er INNER JOIN #sRtnLst rl ON er.wlvlAgentCodeIn =rl.wAgentCodeIn WHERE wLineGrp ='')


	 

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '' AND wShareType = 'OTHERMIX')
	AND wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #AgentLevel)


	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN(
	SELECT wAgentCodeIn FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareGrp = 'JO')
	)
	
	INSERT INTO #AgentLevel (
		wAgentCodeIn,
		wLvlAgentCodeIn,
		wAgentLevel
		)
	SELECT wAgentCodeIn,
		wLvlAgentCodeIn,
		wAgentLevel
	FROM dbo.mAgentLevel
	WHERE (
			wEffectYearMth <= @sYear + @sMonth
			AND (
				wExpireYearMth = ''
				OR wExpireYearMth >= @sYear + @sMonth
				)
			)
		AND wLvlAgentCodeIn IN (
			SELECT wAgentCodeIn
			FROM #sRtnLst
			WHERE wShareGrp = 'JO'
			)

	--個人化 - Get 股本SETTING, 連結戶口INSERT
	INSERT INTO #AgentLevel
	(
	    wAgentCodeIn,
	    wLvlAgentCodeIn,
	    wAgentLevel
	)
	SELECT aprr.RelatedAgentCodeIn, 
		AgentCodeIn,
		0 
	FROM SUNERP.dbo.AgentProfileRollingRelated aprr
	WHERE aprr.RecStatus = 'A'
		AND aprr.RollTypeCode = 'S'
		AND aprr.AgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst)
	
	--Get 澳門開股日期
		-- 找現有股東
	declare @sCurrCode varchar(3)
	set @sCurrCode ='HKD'
	;with cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wCapitalAmt, wStatus, wCurrCode FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wCapitalAmt, wStatus, wCurrCode FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteActiveShare as (
		SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareType = 'MACAU' OR wShareType = 'Mix'
	)
	-- History中, 曾經是退了股
	, cteBeginIsNotShare as(
	   SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	 FROM 
	  cteAllCreditTran with (nolock)
	 WHERE 
	  wCapitalAmt=0
	  and wStatus='C'
	  and wCurrCode=@sCurrCode
	  and wAgentCodeIn in (Select wAgentCodeIn from cteActiveShare)
	 group by wAgentCodeIn 
	), 
	   -- History 一直已是股東,從來未退過股
	 cteNonZeroTran as(
	 SELECT wAgentCodeIn, min(wCurDateTime) as wCurDateTime
	  FROM 
	   cteAllCreditTran with (nolock)
	  WHERE 
	   --wAgentCodeIn = '7000029954' and 
	   wCapitalAmt>0
	   and wCurrCode=@sCurrCode
	   and wAgentCodeIn not in (Select wAgentCodeIn from cteBeginIsNotShare)
	   and wAgentCodeIn in     (Select wAgentCodeIn from cteActiveShare)
	   AND wCurDateTime <= @pDate
	 group by wAgentCodeIn 
  
	),
	 cteLastZeroTran as(
	 SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	  FROM 
	   cteAllCreditTran with (nolock)
	  WHERE 
	   wCurrCode=@sCurrCode
	   and wAgentCodeIn  in (Select wAgentCodeIn from cteActiveShare)
	   and wCapitalAmt=0
	   AND wCurDateTime <= @pDate
	  group by wAgentCodeIn 
	),
	cteNextZeroTran as (
	 SELECT e.wAgentCodeIn, min(e.wCurDateTime) as wCurDateTime
	 FROM cteAllCreditTran e with (nolock)
	 inner join cteLastZeroTran z on z.wAgentCodeIn =e.wAgentCodeIn
	 where wCurrCode=@sCurrCode
		and e.wCurDateTime>z.wCurDateTime   
		AND e.wCurDateTime <= @pDate  
	 group by e.wAgentCodeIn
	),
	cteAgent AS (
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2)) AS wYearMth from cteNextZeroTran
		union all
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2))  AS wYearMth from cteNonZeroTran
	--ORDER by wAgentCodeIn
	)
	UPDATE rt SET wMacauShareYearMth = ca.wYearMth
	FROM #sRtnLst rt INNER JOIN cteAgent ca ON ca.wAgentCodeIn = rt.wAgentCodeIn 


	--Get 馬尼拉開股日期
		-- 找現有股東
	--DECLARE @sCurrCode varchar(3)
	set @sCurrCode ='CNY'
	;with cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wForeignCapitalAmt, wStatus, wCurrCode FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wForeignCapitalAmt, wStatus, wCurrCode FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteActiveShare as (
	SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareType = 'MANLIA' OR wShareType = 'Mix'
	)
	-- History中, 曾經是退了股
	, cteBeginIsNotShare as(
	   SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	 FROM 
	  cteAllCreditTran with (nolock)
	 WHERE 
	  wForeignCapitalAmt=0
	  and wStatus='C'
	  and wCurrCode=@sCurrCode
	  and wAgentCodeIn in (Select wAgentCodeIn from cteActiveShare)
	 group by wAgentCodeIn 
	), 
	   -- History 一直已是股東,從來未退過股
	 cteNonZeroTran as(
	 SELECT wAgentCodeIn, min(wCurDateTime) as wCurDateTime
	  FROM 
	   cteAllCreditTran with (nolock)
	  WHERE 
	   --wAgentCodeIn = '7000029954' and 
	   wForeignCapitalAmt>0
	   and wCurrCode=@sCurrCode
	   and wAgentCodeIn not in (Select wAgentCodeIn from cteBeginIsNotShare)
	   and wAgentCodeIn in     (Select wAgentCodeIn from cteActiveShare)
	   AND wCurDateTime <= @pDate
	 group by wAgentCodeIn 
  
	),
	 cteLastZeroTran as(
	 SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	  FROM 
	   cteAllCreditTran with (nolock)
	  WHERE 
	   wCurrCode=@sCurrCode
	   and wAgentCodeIn  in (Select wAgentCodeIn from cteActiveShare)
	   and wForeignCapitalAmt=0
	   AND wCurDateTime <= @pDate
	  group by wAgentCodeIn 
	),
	cteNextZeroTran as (
	 SELECT e.wAgentCodeIn, min(e.wCurDateTime) as wCurDateTime
	 FROM cteAllCreditTran e with (nolock)
	 inner join cteLastZeroTran z on z.wAgentCodeIn =e.wAgentCodeIn
	 where wCurrCode=@sCurrCode
		and e.wCurDateTime>z.wCurDateTime   
		AND e.wCurDateTime <= @pDate  
	 group by e.wAgentCodeIn
	),
	cteAgent AS (
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2)) AS wYearMth from cteNextZeroTran
		union all
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2))  AS wYearMth from cteNonZeroTran
	--ORDER by wAgentCodeIn
	)
	UPDATE rt SET wManilaShareYearMth = ca.wYearMth
	FROM #sRtnLst rt INNER JOIN cteAgent ca ON ca.wAgentCodeIn = rt.wAgentCodeIn 

	UPDATE #sRtnLst SET wManilaShareYearMth = CASE WHEN wManilaShareYearMth <= @sLstPrvYear + @sLstPrvMonth THEN @sLstPrvYear + @sLstPrvMonth ELSE wManilaShareYearMth END,
						wMacauShareYearMth = CASE WHEN wMacauShareYearMth <= @sLstPrvYear + @sLstPrvMonth THEN @sLstPrvYear + @sLstPrvMonth ELSE wMacauShareYearMth END
	

	UPDATE #sRtnLst SET wMacauShareMth = DATEDIFF(MONTH,LEFT(wMacauShareYearMth, 4) + '-' + RIGHT(wMacauShareYearMth, 2) + '-01',LEFT(@sYear +@sMonth, 4) + '-' + RIGHT(@sYear +@sMonth, 2) + '-01') +1 ,
						wManilaShareMth = DATEDIFF(MONTH,LEFT(wManilaShareYearMth, 4) + '-' + RIGHT(wManilaShareYearMth, 2) + '-01',LEFT(@sYear +@sMonth, 4) + '-' + RIGHT(@sYear +@sMonth, 2) + '-01') +1 
	-------------------	
	-- All RollTranDtl	
	;WITH cteAllRollTranDtl AS
	(
		Select vrtd.RowID, vrtd.wTranNo, vrtd.wAgentCodeIn, vrtd.wRolling, vrtd.wFxRateChip, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wYear, vrtd.wMonth, vrtd.wDate
		from arch.vwRollTranDtl vrtd WITH (nolock) 
		LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = vrtd.wCageCodeIn
		                 AND vrtd.wSetType = 'KEY' AND vrtd.wRolling < 0
		WHERE @sUseArchRollTran = 'Y' AND sacl.wCageCodeIn IS NULL
		UNION ALL
		Select ertd.RowID, ertd.wTranNo, ertd.wAgentCodeIn, ertd.wRolling, ertd.wFxRateChip, ertd.wCompNo, ertd.wCageCodeIn, ertd.wYear, ertd.wMonth, ertd.wDate
		from dbo.eRollTranDtl ertd WITH (nolock)
		LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
		                 AND ertd.wSetType = 'KEY' AND ertd.wRolling < 0
	    WHERE sacl.wCageCodeIn IS NULL
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
		ON ml.wAgentCodeIn = rtd.wAgentCodeIn
	INNER JOIN #sRtnLst a
		ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
	WHERE (
		rtd.wYear > @sLstTwoYear
		OR (
			rtd.wYear = @sLstTwoYear
			AND rtd.wMonth >= @sLstTwoMonth
			)
		)

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode
		from dbo.eRollTran WITH (nolock)
		WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM #sAllRollTranDtl rtd WITH (nolock)
	INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	
	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth) 
		--Gen 全年 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			-- Nick: 偷食當B, 要/2 OP#16548
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									CASE WHEN wMacauShareYearMth IS NULL OR wManilaShareYearMth IS NULL 
										OR  (wMacauShareYearMth IS NOT NULL AND (mc.wLocationGrp  != 'philip02' AND mc.wLocationGrp  != 'philip01') AND wMacauShareYearMth <= rtd.wYear + rtd.wMonth)
										OR (wManilaShareYearMth IS NOT NULL AND (mc.wLocationGrp  = 'philip02' or mc.wLocationGrp  = 'philip01') AND wManilaShareYearMth <= rtd.wYear + rtd.wMonth)
										 THEN rtd.wRolling * rtd.wFxRateChip ELSE 0 END
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54 ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										--(rtd.wRolling/2) * rtd.wFxRateChip			
										CASE WHEN wMacauShareYearMth IS NULL OR wManilaShareYearMth IS NULL 
										OR  (wMacauShareYearMth IS NOT NULL AND (mc.wLocationGrp  != 'philip02' AND mc.wLocationGrp  != 'philip01' AND mc.wCompNo != 54) AND wMacauShareYearMth <= rtd.wYear + rtd.wMonth)
										OR (wManilaShareYearMth IS NOT NULL AND (mc.wLocationGrp  = 'philip02' or mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54) AND wManilaShareYearMth <= rtd.wYear + rtd.wMonth)
										 THEN rtd.wRolling/2 * rtd.wFxRateChip ELSE 0 END
									ELSE 
										0
									END
								END),''
		FROM #sAllRollTran ert
		INNER JOIN #sAllRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear + rtd.wMonth >= @sLstPrvYear + @sLstPrvMonth AND  rtd.wYear + rtd.wMonth <= @sYear +@sMonth AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode

		
	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth)
		--Gen 前月 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			-- Nick: 偷食當B, 要/2 OP#16548
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54 ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END),@sLstYear + @sLstMonth
		FROM #sAllRollTran ert
		INNER JOIN #sAllRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sLstYear
			AND rtd.wMonth = @sLstMonth
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode



	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth)
		--Gen 前兩月有 Rolling 數的 Agent
		-- Nick: 偷食當B, 要/2 OP#16548
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54 ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END),@sLstTwoYear + @sLstTwoMonth
		FROM #sAllRollTran ert
		INNER JOIN #sAllRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = rtd.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sLstTwoYear
			AND rtd.wMonth = @sLstTwoMonth
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode

	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wDailyRollAmt,wMonthlyRollAmt,wYearMth)
		--Gen 當月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			-- Nick: 偷食當B, 要/2 OP#16548
			wDailyRollAmt = SUM(
			   CASE WHEN CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @sDate) THEN 
					CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
						rtd.wRolling * rtd.wFxRateChip 
				ELSE 
					CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54 ) AND ISNULL(ert.wShowType,'')IN ('B','BG','BE','BX') THEN 
						(rtd.wRolling/2) * rtd.wFxRateChip   
					ELSE 
						0
					END
				END
				ELSE 0 END),
		   wMonthlyRollAmt = SUM(
				CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
					rtd.wRolling * rtd.wFxRateChip 
				ELSE 
					CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' OR mc.wCompNo = 54 ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
					(rtd.wRolling/2) * rtd.wFxRateChip   
				ELSE 
					0
				END
				END),@sYear +@sMonth
		FROM #sAllRollTran ert
		INNER JOIN #sAllRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sYear
			AND rtd.wMonth = @sMonth
			AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode
	
	--由下線推上線計算月息達標數字-------------------------------------------------------------------------------------------------------------------------------------------------------

	DECLARE @sMthIntDate datetime2 
	,@sMthIntDate_LstMth datetime2
	,@sMthIntDate_Lst2Mth datetime2
	SET @sMthIntDate = DATEADD(DAY, - 1, DATEADD(MM,1,@sYear + '-' + @sMonth + '-01'))
	SET @sMthIntDate_LstMth = DATEADD(DAY, - 1, DATEADD(MM,0,@sYear + '-' + @sMonth + '-01'))
	SET @sMthIntDate_Lst2Mth = DATEADD(DAY, - 1, DATEADD(MM,-1,@sYear + '-' + @sMonth + '-01'))

	CREATE TABLE #sTmpAgentLvlList_lv (
		wYearMth VARCHAR(6),
		wUpLvlAgentCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wAgentLevel  INT,
		wShareLevel INT 
	)

	CREATE TABLE #sTmpCapitalList (
		wYearMth VARCHAR(6),
		wAgentCodeIn varchar(14), 
		wMIType VARCHAR(10),
		wAmount DECIMAL(18,4)
	)


	;WITH cteAllCapitalTran AS (
			SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
			wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn, wMIType
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			--UNION ALL
			--SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
			--wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
		)
	INSERT INTO #sTmpCapitalList
	(
	    wYearMth,
	    wAgentCodeIn,
		wMIType,
	    wAmount
	)
	SELECT 
		@sYear+@sMonth, wAgentCodeIn, ect.wMIType, SUM(wAmount * cr.wFxRate)
	FROM cteAllCapitalTran ect
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sYear+@sMonth,'','') cr 
	ON ect.wCurrCode = cr.wCurr
	WHERE ect.wType = 'M'
		AND ect.wTranType = 'CS'
		AND (
			ect.wStatus = 'O'
			OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate		-- if 31/08/2016 提走, 都有息
			)
		AND (
			Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sMthIntDate)		-- get 單 up to 30/08/2016
			)
		AND ect.wRefNo NOT IN (SELECT ect2.wRefNo 
								FROM cteAllCapitalTran ect2 WHERE 
									ect2.wType = 'M'
								AND 
									ect2.wTranType = 'CS'
								AND 
									(
									ect.wStatus = 'O'
									OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate
								)
								AND
									Convert(DATE, ect2.wCurDateTime) >= @sMthIntDate
								AND 
									ISNULL(ect2.wLinkRefNo ,'')!=''
								)
		AND (ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY' ) 
		GROUP BY ect.wAgentCodeIn, ect.wMIType
	UNION ALL
	SELECT 
		@sLstYear+@sLstMonth, wAgentCodeIn, ect.wMIType , SUM(wAmount * cr.wFxRate)
	FROM cteAllCapitalTran ect
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear+@sLstMonth,'','') cr 
	ON ect.wCurrCode = cr.wCurr
	WHERE ect.wType = 'M'
		AND ect.wTranType = 'CS'
		AND (
			ect.wStatus = 'O'
			OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate_LstMth		-- if 31/08/2016 提走, 都有息
			)
		AND (
			Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sMthIntDate_LstMth)		-- get 單 up to 30/08/2016
			)
		AND ect.wRefNo NOT IN (SELECT ect2.wRefNo 
								FROM cteAllCapitalTran ect2 WHERE 
									ect2.wType = 'M'
								AND 
									ect2.wTranType = 'CS'
								AND 
									(
									ect.wStatus = 'O'
									OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate_LstMth
								)
								AND
									Convert(DATE, ect2.wCurDateTime) >= @sMthIntDate_LstMth
								AND 
									ISNULL(ect2.wLinkRefNo ,'')!=''
								)
		AND (ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY' ) 
		GROUP BY ect.wAgentCodeIn, ect.wMIType
	UNION ALL
	SELECT 
		@sLstTwoYear+@sLstTwoMonth, wAgentCodeIn, ect.wMIType , SUM(wAmount * cr.wFxRate)
	FROM cteAllCapitalTran ect
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear+@sLstTwoMonth,'','') cr 
	ON ect.wCurrCode = cr.wCurr
	WHERE ect.wType = 'M'
		AND ect.wTranType = 'CS'
		AND (
			ect.wStatus = 'O'
			OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate_Lst2Mth		-- if 31/08/2016 提走, 都有息
			)
		AND (
			Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sMthIntDate_Lst2Mth)		-- get 單 up to 30/08/2016
			)
		AND ect.wRefNo NOT IN (SELECT ect2.wRefNo 
								FROM cteAllCapitalTran ect2 WHERE 
									ect2.wType = 'M'
								AND 
									ect2.wTranType = 'CS'
								AND 
									(
									ect.wStatus = 'O'
									OR Convert(DATE, ect.wLastSettleDate) >= @sMthIntDate_Lst2Mth
								)
								AND
									Convert(DATE, ect2.wCurDateTime) >= @sMthIntDate_Lst2Mth
								AND 
									ISNULL(ect2.wLinkRefNo ,'')!=''
								)
		AND (ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY' ) 
		GROUP BY ect.wAgentCodeIn, ect.wMIType
	----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	--Up lv have capital but no mth Interest
	INSERT INTO #sTmpCapitalList
	(
	    wYearMth,
	    wAgentCodeIn,
	    wAmount
	)
	SELECT 
		@sYear+@sMonth, rl.wAgentCodeIn , 0
	FROM #sRtnLst rl
	LEFT JOIN #sTmpCapitalList cl
	ON rl.wAgentCodeIn = cl.wAgentCodeIn
	AND cl.wYearMth = @sYear+@sMonth
	WHERE cl.wAgentCodeIn IS NULL
	UNION ALL
	SELECT 
		@sLstYear+@sLstMonth, rl.wAgentCodeIn , 0
	FROM #sRtnLst rl
	LEFT JOIN #sTmpCapitalList cl
	ON rl.wAgentCodeIn = cl.wAgentCodeIn
	AND cl.wYearMth = @sLstYear+@sLstMonth
	WHERE cl.wAgentCodeIn IS NULL
	UNION ALL
	SELECT 
		@sLstTwoYear+@sLstTwoMonth, rl.wAgentCodeIn , 0
	FROM #sRtnLst rl
	LEFT JOIN #sTmpCapitalList cl
	ON rl.wAgentCodeIn = cl.wAgentCodeIn
	AND cl.wYearMth = @sLstTwoYear+@sLstTwoMonth
	WHERE cl.wAgentCodeIn IS NULL
	

	----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	;WITH cteCapital AS (
			SELECT stcl.wYearMth, stcl.wAgentCodeIn FROM #sTmpCapitalList stcl GROUP BY stcl.wYearMth, stcl.wAgentCodeIn
		)
	INSERT INTO #sTmpAgentLvlList_lv
	(
		wYearMth,
		wUpLvlAgentCodeIn,
		wAgentCodeIn,
		wAgentLevel,
		wShareLevel
	)
	SELECT
		DISTINCT -- 如果上下線都有月息..會出現重覆記錄
		cc.wYearMth,
		ma.wUpLvlAgentCodeIn, 
		mal.wAgentCodeIn,
		ma.wAgentLevel,
		CASE WHEN cc.wagentCodeIn IN (SELECT cc.wAgentCodeIn FROM #sSpecialAgent) THEN 1 ELSE mal2.wShareLevel END AS wShareLevel
		--mal2.wShareLevel
	FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma
		ON mal.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN cteCapital cc
		ON mal.wLvlAgentCodeIn = cc.wAgentCodeIn 
	INNER JOIN dbo.mAgentLevel mal2
		ON mal.wAgentCodeIn = mal2.wAgentCodeIn
		AND mal.wAgentCodeIn = mal2.wLvlAgentCodeIn
		AND (
			mal2.wEffectYearMth <= cc.wYearMth
			AND (
				mal2.wExpireYearMth = ''
				OR mal2.wExpireYearMth >= cc.wYearMth
				)
			)
	WHERE (
			mal.wEffectYearMth <= cc.wYearMth
			AND (
				mal.wExpireYearMth = ''
				OR mal.wExpireYearMth >= cc.wYearMth
				)
			)

	-- OP#24509 Get Rolling Sum 月息計算業績方法:(澳門+韓國+澳洲+越南+柬埔寨+菲律賓)A數+(菲律賓)B數/2,全部以HKD結算
	-- OP#26186 月息及股東倍數新計法(19年4月起用)
	/*
		1. 如下線月息轉碼不達標, 月息只收0.5%的話, 該下線之轉碼歸上線;
		2. 如下線月息轉碼剛好1:1達標, 月息收1%的話, 該下線之轉碼不歸上線;
		3. 如下線月息轉碼大於1:1超標, 月息收1%的話, 該下線超出1:1 之轉碼歸上線.

		--OP#32631 菲律賓西港新月息計劃
		--1. 新月息需要在月息單上加FLAG 辨認出是新月息單 
		--2. 新月息轉碼業績計算標準: 菲律賓&西港A 100% + 菲律賓&西港B 50% (本戶連下線 但需要減去下線達標月息及新月息轉碼數)回報%業績1倍 = 0.5%業績2倍 = 1.0%業績5倍 = 1.2%
		
		--OP#33739 股本月息業績偷食處理
		--偷食時需要 / 2 先向上推
	*/

	--SELECT stcl.wAgentCodeIn, SUM(wAmount) AS wMthIntAmt FROM #sTmpCapitalList stcl　 GROUP BY stcl.wAgentCodeIn

	;WITH cteCapital AS (
		SELECT stcl.wYearMth,
			stcl.wAgentCodeIn,
			SUM(IIF(stcl.wMIType = '', stcl.wAmount, 0)) AS wMthIntAmt,
			SUM(IIF(stcl.wMIType = 'PHP_XIGANG', stcl.wAmount, 0)) AS wPHPMthIntAmt
		FROM #sTmpCapitalList stcl
		GROUP BY stcl.wYearMth,
			stcl.wAgentCodeIn
	), cteRolling AS (
		SELECT 
		sall.wYearMth
		,sall.wShareLevel
		,sall.wUpLvlAgentCodeIn
		,sall.wAgentCodeIn
		,sall.wAgentLevel
		,ISNULL(cc.wMthIntAmt,0) AS wMthIntAmt
		,cast(0 as decimal(22,4)) AS wUpLvMthIntAmt
		,cast(0 as decimal(22,4)) AS wDnLvMthIntAmt
		,ISNULL(cc.wPHPMthIntAmt,0) AS wPHP_MthIntAmt
		,cast(0 as decimal(22,4)) AS wPHP_UpLvMthIntAmt
		,cast(0 as decimal(22,4)) AS wPHP_DnLvMthIntAmt

		,SUM(IIF(mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54, mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD / 2, 0)) AS wPHP_Rolling
		,SUM(IIF(NOT(mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54), mabrm.wRollingAPlayHKD, 0)) AS wNonPHP_Rolling -- 唔係菲律賓同西港 唔計B
		,SUM(IIF(mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54, mabrm.wRollingSecretPlayHKD, 0) ) AS wPHP_RollingSecretPlay
		,SUM(IIF(NOT(mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54), mabrm.wRollingSecretPlayHKD, 0) ) AS wNonPHP_RollingSecretPlay

		,SUM(ISNULL(mabrm.wRollingAPlayHKD + CASE WHEN (mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54) THEN mabrm.wRollingBPlayHKD / 2 ELSE 0 END,0)) AS wRolling

		,cast(0 as decimal(22,4)) AS wPHP_UpLvRolling -- 推上上線的PHP ROLLING
		,cast(0 as decimal(22,4)) AS wPHP_DnLvRolling -- 下線推上黎的PHP ROLLING
		,cast(0 as decimal(22,4)) AS wPHP_RealRolling -- 自己用左黎扣月息的PHP ROLLING
		,cast(0 as decimal(22,4)) AS wPHP_DnLvGoalRolling -- 下線用左黎扣月息的PHP ROLLING
			
		,cast(0 as decimal(22,4)) AS wNonPHP_UpLvRolling -- 推上上線的Non PHP ROLLING
		,cast(0 as decimal(22,4)) AS wNonPHP_DnLvRolling -- 下線推上黎的Non PHP ROLLING
		,cast(0 as decimal(22,4)) AS wNonPHP_RealRolling -- 自己用左黎扣月息的Non PHP ROLLING
		,cast(0 as decimal(22,4)) AS wNonPHP_DnLvGoalRolling -- 下線用左黎扣月息的Non PHP ROLLING
		FROM #sTmpAgentLvlList_lv sall		
		LEFT JOIN cteCapital cc
			ON sall.wAgentCodeIn = cc.wAgentCodeIn
			AND sall.wYearMth = cc.wYearMth		
		LEFT JOIN dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = sall.wAgentCodeIn
			AND mabrm.wYearMth = sall.wYearMth
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		GROUP BY sall.wYearMth
		,sall.wShareLevel
		,sall.wUpLvlAgentCodeIn
		,sall.wAgentCodeIn
		,sall.wAgentLevel		
		,ISNULL(cc.wMthIntAmt,0)	
		,ISNULL(cc.wPHPMthIntAmt,0)
			
	)

	SELECT  cr.wYearMth,
			cr.wShareLevel,
			cr.wUpLvlAgentCodeIn,
            cr.wAgentCodeIn,
            cr.wAgentLevel,
            cr.wMthIntAmt,
			cr.wUpLvMthIntAmt,
			cr.wDnLvMthIntAmt,

			cr.wPHP_MthIntAmt,
			cr.wPHP_UpLvMthIntAmt,
			cr.wPHP_DnLvMthIntAmt,
			
			cr.wNonPHP_Rolling,
			cr.wPHP_Rolling,
			cr.wNonPHP_RollingSecretPlay,
			cr.wPHP_RollingSecretPlay,
            cr.wRolling,
            cr.wNonPHP_UpLvRolling,
			cr.wNonPHP_DnLvRolling,
            cr.wNonPHP_RealRolling,
			cr.wNonPHP_DnLvGoalRolling,
            cr.wPHP_UpLvRolling,
			cr.wPHP_DnLvRolling,
            cr.wPHP_RealRolling,
			cr.wPHP_DnLvGoalRolling	
	INTO #sAgentRolling_MthInt
	FROM cteRolling cr
	ORDER BY cr.wAgentLevel DESC
				
	DECLARE @sLoopEND INT = 1, @sLoopStart INT = 10
	WHILE (@sLoopStart >= @sLoopEND)
	BEGIN
		IF (SELECT COUNT(1) FROM #sAgentRolling_MthInt WHERE wAgentLevel = @sLoopStart) > 0
		BEGIN
			
			UPDATE ar
			SET 
				ar.wUpLvMthIntAmt = ar.wMthIntAmt + ar.wDnLvMthIntAmt,
				ar.wPHP_UpLvMthIntAmt = ar.wPHP_MthIntAmt + ar.wPHP_DnLvMthIntAmt,
				-- 計算舊月息
				ar.wNonPHP_RealRolling = IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0) +
											CASE WHEN (wMthIntAmt > 0) 
												THEN CASE WHEN ((wNonPHP_Rolling + wNonPHP_DnLvRolling) >= wMthIntAmt) THEN wMthIntAmt
														WHEN ((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt) THEN (wNonPHP_Rolling + wNonPHP_DnLvRolling)
														ELSE 0
													END
												ELSE 0 
											END,
				ar.wNonPHP_UpLvRolling = (wNonPHP_Rolling + wNonPHP_DnLvRolling) -
											CASE WHEN (wMthIntAmt > 0) 
												THEN CASE WHEN ((wNonPHP_Rolling + wNonPHP_DnLvRolling) >= wMthIntAmt) THEN wMthIntAmt
														WHEN ((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt) THEN (wNonPHP_Rolling + wNonPHP_DnLvRolling)
														ELSE 0
													END
												ELSE 0 
											END - (wNonPHP_RollingSecretPlay / 2), --偷食轉碼 達唔達標都要減半

				-- 計算新月息
				ar.wPHP_RealRolling =   CASE WHEN (wPHP_MthIntAmt > 0) 
											THEN CASE WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 1 AND (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt < 2 THEN (wPHP_MthIntAmt)
														WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 2 AND (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt < 5 THEN (wPHP_MthIntAmt * 2)
														WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 5 THEN (wPHP_MthIntAmt * 5)
														ELSE 0
												END 
											ELSE 0 
										END,
				ar.wPHP_UpLvRolling = wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)
										- CASE WHEN (wPHP_MthIntAmt > 0) 
											THEN CASE WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 1 AND (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt < 2 THEN (wPHP_MthIntAmt)
														WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 2 AND (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt < 5 THEN (wPHP_MthIntAmt * 2)
														WHEN (wPHP_Rolling + wPHP_DnLvRolling - IIF(((wNonPHP_Rolling + wNonPHP_DnLvRolling) < wMthIntAmt AND (wNonPHP_Rolling + wNonPHP_DnLvRolling + wPHP_Rolling + wPHP_DnLvRolling) >= wMthIntAmt), wMthIntAmt - (wNonPHP_Rolling + wNonPHP_DnLvRolling), 0)) / wPHP_MthIntAmt >= 5 THEN (wPHP_MthIntAmt * 5)
														ELSE 0
												END 
											ELSE 0 
										  END - (wPHP_RollingSecretPlay / 2) --偷食轉碼 達唔達標都要減半
			FROM #sAgentRolling_MthInt ar 
			WHERE wAgentLevel = @sLoopStart

			IF (SELECT COUNT(1) FROM #sAgentRolling_MthInt ar WHERE ar.wAgentLevel = @sLoopStart - 1) > 0
			BEGIN
					
				;WITH cteUp AS (
					SELECT * FROM #sAgentRolling_MthInt ar WHERE ar.wAgentLevel = @sLoopStart - 1	
				), cteDown AS (
					SELECT * FROM #sAgentRolling_MthInt ar WHERE ar.wAgentLevel = @sLoopStart AND (ar.wPHP_UpLvRolling <> 0 OR ar.wNonPHP_UpLvRolling <> 0 OR wUpLvMthIntAmt > 0 OR wPHP_UpLvMthIntAmt > 0)
				), cteDownGroup AS (
					SELECT up.wYearMth
					, up.wAgentCodeIn
					, SUM(dn.wUpLvMthIntAmt) AS wUpLvMthIntAmt
					, SUM(dn.wPHP_UpLvMthIntAmt) AS wPHP_UpLvMthIntAmt

					, SUM(dn.wPHP_UpLvRolling) AS wPHP_UpLvRolling
					, SUM(dn.wPHP_RealRolling + dn.wPHP_DnLvGoalRolling) AS wPHP_UpLvGoalRolling
					, SUM(dn.wNonPHP_UpLvRolling) AS wNonPHP_UpLvRolling
					, SUM(dn.wNonPHP_RealRolling + dn.wNonPHP_DnLvGoalRolling) AS wNonPHP_UpLvGoalRolling
					FROM cteUp up
					INNER JOIN cteDown dn
					ON up.wAgentCodeIn = dn.wUpLvlAgentCodeIn
					AND dn.wShareLevel = up.wShareLevel
					AND up.wYearMth = dn.wYearMth
					GROUP BY up.wYearMth, up.wAgentCodeIn
				)

				UPDATE up 
				SET up.wDnLvMthIntAmt = dn.wUpLvMthIntAmt
				, up.wPHP_DnLvMthIntAmt = dn.wPHP_UpLvMthIntAmt
				, up.wPHP_DnLvRolling = dn.wPHP_UpLvRolling 
				, up.wPHP_DnLvGoalRolling = dn.wPHP_UpLvGoalRolling
				, up.wNonPHP_DnLvRolling = dn.wNonPHP_UpLvRolling 
				, up.wNonPHP_DnLvGoalRolling = dn.wNonPHP_UpLvGoalRolling
				FROM #sAgentRolling_MthInt up
				INNER JOIN cteDownGroup dn
				ON up.wAgentCodeIn = dn.wAgentCodeIn
				AND up.wYearMth = dn.wYearMth

			END
		END
		SET @sLoopStart = @sLoopStart - 1
	END

	--SELECT * FROM #sAgentRolling_MthInt WHERE wAgentCodeIn = '9000013579' OR wUpLvlAgentCodeIn = '9000013579' AND wDnLvGoalRolling > 0
	--ORDER BY wYearMth, wAgentLevel
	
	--UPDATE 根據身份 Update Rolling 數------------------------------------------------------------------------------------------------------------------
	UPDATE rtl
	SET 
		wManilaDailyRolling = ISNULL(tManilaFinal.wDailyRolling,0),
		wManilaMthRolling = ISNULL(tManilaFinal.wMonthlyRolling,0),
		wManilaLstMthRolling = ISNULL(tManilaLstFinal.wMonthlyRolling,0),
		wManilaLstTwoMthRolling =  ISNULL(tManilaLstTwoFinal.wMonthlyRolling,0),
		wManilaLstYearMthRolling = ISNULL(tManilaYearFinal.wMonthlyRolling,0)/ 12		
	FROM #sRtnLst  rtl
	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currCNY.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('',IIF(@sIsEnable_CompGroup_RollingShare = 'Y','HKD','CNY'),@sYearMth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr

		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
			AND cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaFinal ON tManilaFinal.wAgentCodeIn = rtl.wAgentCodeIn

	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('',IIF(@sIsEnable_CompGroup_RollingShare = 'Y','HKD','CNY'),@sLstYear + @sLstMonth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr 
		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' ) 
		 AND cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaLstFinal ON tManilaLstFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('',IIF(@sIsEnable_CompGroup_RollingShare = 'Y','HKD','CNY'),@sLstTwoYear + @sLstTwoMonth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr  
		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
		AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaLstTwoFinal ON tManilaLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('',IIF(@sIsEnable_CompGroup_RollingShare = 'Y','HKD','CNY'),@sYearMth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr

		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
			AND wYearMth = ''
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaYearFinal ON tManilaYearFinal.wAgentCodeIn = rtl.wAgentCodeIn



	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0),
		wMacauLstYearMthRolling =  ISNULL(tMacauYearFinal.wMonthlyRolling,0)/ISNULL(rtl.wMacauShareMth,12)
	FROM #sRtnLst  rtl
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		AND  cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauFinal ON tMacauFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD', @sLstYear + @sLstMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		AND  cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauLstFinal ON tMacauLstFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD', @sLstTwoYear + @sLstTwoMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	LEFT JOIN
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
			AND wYearMth = ''
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauYearFinal ON tMacauYearFinal.wAgentCodeIn = rtl.wAgentCodeIn

	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0),
		wMacauLstYearMthRolling =  ISNULL(tMacauLstYearFinal.wMonthlyRolling,0)/ISNULL(rtl.wManilaShareMth,12)
	FROM #sRtnLst  rtl
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE  cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauFinal ON tMacauFinal.wAgentCodeIn = rtl.wAgentCodeIn

	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
			WHERE cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstFinal ON tMacauLstFinal.wAgentCodeIn = rtl.wAgentCodeIn

	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
			WHERE cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE wYearMth = ''
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstYearFinal ON tMacauLstYearFinal.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE rtl.wShareType = 'MACAU' OR rtl.wShareType = 'OTHERMIX' OR rtl.wShareType ='OTHER'


	---Update 馬尼拉股東的非馬尼拉的數到澳門股東
	UPDATE rtl
	SET wExtDailyRolling = ISNULL(nManilaRolling.wMacauDailyRolling, 0),
		wExtMthRolling = ISNULL(nManilaRolling.wMacauMonthlyRolling, 0),
		wExtLstMthRolling = ISNULL(nManilaRolling.wMacauLstRolling, 0),
		wExtLstTwoMthRolling = ISNULL(nManilaRolling.wMacauLstTwoMthRolling, 0)
	FROM #sRtnLst rtl
	INNER JOIN (
		SELECT wLvlAgentCodeIn AS wAgentCodeIn,
			SUM(wMacauDailyRolling) AS wMacauDailyRolling,
			SUM(wMacauMthRolling) AS wMacauMonthlyRolling,
			SUM(wMacauLstMthRolling) AS wMacauLstRolling,
			SUM(wMacauLstTwoMthRolling) AS wMacauLstTwoMthRolling
		FROM (
			SELECT DISTINCT wAgentCodeIn,
				wLvlAgentCodeIn
			FROM #MacauAgentLevel
			) mmal
		INNER JOIN #sRtnLst rtl
			ON mmal.wAgentCodeIn = rtl.wAgentCodeIn
		WHERE wShareType = 'MANLIA'
		GROUP BY mmal.wLvlAgentCodeIn
		) AS nManilaRolling
		ON rtl.wAgentCodeIn = nManilaRolling.wAgentCodeIn
		
	UPDATE rtl
	SET 
		wMacauDailyRolling = wMacauDailyRolling + wExtDailyRolling,
		wMacauMthRolling = wMacauMthRolling + wExtMthRolling,
		wMacauLstMthRolling =  wMacauLstMthRolling +wExtLstMthRolling,
		wMacauLstTwoMthRolling = wMacauLstTwoMthRolling + wExtLstTwoMthRolling
	FROM #sRtnLst  rtl 


	--DECLARE @sMthInterest TABLE (
	--	wAgentCodeIn varchar(14), wMthInterestAmt decimal(18,4), wYear VARCHAR(4) , wMth VARCHAR(2)
	--)
	--;WITH cteCreditDtl_Mth AS
	--(
	--   SELECT RowID,
	--		 @sYear AS wYear,
	--		 @sMonth AS wMth,
	--		 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn, wCurrCode ORDER BY wCurDateTime DESC) AS rn
	--   FROM #sAllCreditTran
	--   WHERE CONVERT(datetime, wCurDateTime) <= @pDate  
	--), cteCreditDtl_LastMth AS
	--(
	--   SELECT RowID,
	--		 @sLstYear AS wYear,
	--		 @sLstMonth AS wMth,
	--		 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn, wCurrCode ORDER BY wCurDateTime DESC) AS rn
	--   FROM #sAllCreditTran
	--   WHERE CONVERT(datetime, wCurDateTime) <= @pDate  
	--), cteCreditDtl_LastTwoMth AS
	--(
	--   SELECT RowID,
	--		 @sLstTwoYear AS wYear,
	--		 @sLstTwoMonth AS wMth,
	--		 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn, wCurrCode ORDER BY wCurDateTime DESC) AS rn
	--   FROM #sAllCreditTran
	--   WHERE CONVERT(datetime, wCurDateTime) <= @pDate  
	--), cteCreditDtl AS (
	--	SELECT  wAgentCodeIn, ct.wMthInterestAmt, cd.wYear, cd.wMth
	--	FROM cteCreditDtl_Mth cd
	--	INNER JOIN #sAllCreditTran ct ON cd.RowID = ct.RowID
	--	WHERE rn = 1
	--		AND wMthInterestAmt != 0

	--	UNION ALL

	--	SELECT  wAgentCodeIn, ct.wMthInterestAmt, cd.wYear, cd.wMth
	--	FROM cteCreditDtl_LastMth cd
	--	INNER JOIN #sAllCreditTran ct ON cd.RowID = ct.RowID
	--	WHERE rn = 1
	--		AND wMthInterestAmt != 0

	--	UNION ALL

	--	SELECT  wAgentCodeIn, ct.wMthInterestAmt, cd.wYear, cd.wMth
	--	FROM cteCreditDtl_LastTwoMth cd
	--	INNER JOIN #sAllCreditTran ct ON cd.RowID = ct.RowID
	--	WHERE rn = 1
	--		AND wMthInterestAmt != 0
	--)
	

	--INSERT INTO @sMthInterest
	--(
	--    wAgentCodeIn,
	--	wYear,
	--	wMth,
	--    wMthInterestAmt
	--)
	--SELECT cd.wAgentCodeIn,
	--	   cd.wYear,
	--	   cd.wMth,
	--	   SUM(cd.wMthInterestAmt) 
	--FROM cteCreditDtl cd 
	--GROUP BY 
	--cd.wAgentCodeIn,
	--cd.wYear,
	--cd.wMth

	--;WITH cteMthInterestRolling AS (
	--	SELECT mi.wAgentCodeIn, mi.wMthInterestAmt, mi.wYear, mi.wMth, SUM(wRolling * rtd.wFxRateChip) AS wRolling 
	--	FROM @sMthInterest mi
	--	INNER JOIN #sAllRollTranDtl rtd
	--	ON mi.wAgentCodeIn = rtd.wAgentCodeIn
	--	AND mi.wYear = rtd.wYear
	--	AND mi.wMth = rtd.wMonth
	--	WHERE rtd.wDate <= @sDate
	--	GROUP BY mi.wAgentCodeIn, mi.wMthInterestAmt, mi.wYear, mi.wMth
	--), cteHoldMthInt AS (
	--	SELECT mr.wAgentCodeIn,
	--		   mr.wYear,
	--		   mr.wMth,
	--		   mr.wMthInterestAmt,
	--		   mr.wRolling,
	--		   CASE WHEN mr.wRolling > mr.wMthInterestAmt THEN mr.wMthInterestAmt ELSE 0 END AS wHoldMthInterestAmt
	--	FROM cteMthInterestRolling mr
	--	WHERE CASE WHEN mr.wRolling > mr.wMthInterestAmt THEN mr.wMthInterestAmt ELSE 0 END > 0
	--), cteAgentHoldMthIntRolling AS (
	--	SELECT al.wLvlAgentCodeIn AS wAgentCodeIn,
	--		hi.wYear,
	--		hi.wMth,
	--		SUM(hi.wMthInterestAmt) AS wMthInterestAmt,
	--		SUM(hi.wRolling) AS wRolling,
	--		SUM(hi.wHoldMthInterestAmt) AS wHoldMthInterestAmt 
	--		FROM cteHoldMthInt hi
	--	INNER JOIN #AgentLevel al
	--	ON hi.wAgentCodeIn = al.wAgentCodeIn
	--	GROUP BY al.wLvlAgentCodeIn,
	--	hi.wYear,
	--	hi.wMth
	--)

	--SELECT mr.wAgentCodeIn,
 --          mr.wYear,
 --          mr.wMth,
 --          mr.wMthInterestAmt,
 --          mr.wRolling,
 --          mr.wHoldMthInterestAmt
	--INTO #sMthIntRolling
	--FROM cteAgentHoldMthIntRolling mr

	UPDATE srl 
	SET srl.wGroupMthRollingMthInt = mr.wNonPHP_RealRolling + mr.wNonPHP_DnLvGoalRolling + mr.wPHP_RealRolling + mr.wPHP_DnLvGoalRolling
	, srl.wGroupMthRollingMthInt_Self = mr.wNonPHP_RealRolling
	, srl.wGroupMthRollingMthInt_DnLv = mr.wNonPHP_DnLvGoalRolling
	, srl.wGroupMthRollingPHPMthInt_Self = mr.wPHP_RealRolling
	, srl.wGroupMthRollingPHPMthInt_DnLv = mr.wPHP_DnLvGoalRolling
	, srl.wGroupMthInt = mr.wMthIntAmt
	, srl.wGroupMthInt_DnLv = mr.wDnLvMthIntAmt
	, srl.wGroupPHPMthInt = mr.wPHP_MthIntAmt
	, srl.wGroupPHPMthInt_DnLv = mr.wPHP_DnLvMthIntAmt
	FROM #sRtnLst srl
	INNER JOIN #sAgentRolling_MthInt mr
	ON srl.wAgentCodeIn = mr.wAgentCodeIn
	WHERE mr.wYearMth = @sYear + @sMonth

	UPDATE srl 
	SET srl.wGroupLstMthRollingMthInt = mr.wNonPHP_RealRolling + mr.wNonPHP_DnLvGoalRolling + mr.wPHP_RealRolling + mr.wPHP_DnLvGoalRolling
	FROM #sRtnLst srl
	INNER JOIN #sAgentRolling_MthInt mr
	ON srl.wAgentCodeIn = mr.wAgentCodeIn
	WHERE mr.wYearMth = @sLstYear + @sLstMonth

	UPDATE srl 
	SET srl.wGroupLstTwoMthRollingMthInt = mr.wNonPHP_RealRolling + mr.wNonPHP_DnLvGoalRolling + mr.wPHP_RealRolling + mr.wPHP_DnLvGoalRolling
	FROM #sRtnLst srl
	INNER JOIN #sAgentRolling_MthInt mr
	ON srl.wAgentCodeIn = mr.wAgentCodeIn
	WHERE mr.wYearMth = @sLstTwoYear + @sLstTwoMonth

	------------------------------------------------------------------------------------------------------------------------------------------------------------------

	--UPDATE rtl 
	--SET	
	--	wImportMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  rtl.wManilaMthRolling ELSE 0 END,
	--	wManilaMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  @sMaxManliaRolling ELSE  rtl.wManilaMthRolling END  
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	--UPDATE rtl 
	--SET	
	--	wImportLstMthRolling =CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstMthRolling ELSE 0 END,
	--	wManilaLstMthRolling = CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstMthRolling END  
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	--UPDATE rtl 
	--SET	
	--	wImportLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstTwoMthRolling ELSE 0 END,
	--	wManilaLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstTwoMthRolling END 
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	DECLARE @sMultipleBase INT = 6;

	UPDATE rtl 
	SET	
		wImportMthRolling =CASE WHEN rtl.wManilaMthRolling > wManilaShare * @sMultipleBase THEN  (rtl.wManilaMthRolling - (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstMthRolling =CASE WHEN rtl.wManilaLstMthRolling > (wManilaShare * @sMultipleBase) THEN  (rtl.wManilaLstMthRolling -  (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > (wManilaShare * @sMultipleBase) THEN  (rtl.wManilaLstTwoMthRolling -  (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	SET @sMacauShareAmt = IIF(@sIsEnable_CompGroup_RollingShare = 'Y',500,1000)

	--2017-12-22 @sIsEnable_CompGroup_RollingShare = 'Y'的时候不需要算上wImportMthRolling等
	UPDATE rtl 
	SET	
		wMacauMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauMthRolling, 0) - ISNULL(rtl.wGroupMthRollingMthInt, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(rtl.wImportMthRolling,0))) / (@sBase * @sMacauShareAmt)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * @sMacauShareAmt)), 3, 1), '#,##0.##')),
		wMacauLstMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstMthRolling, 0) - ISNULL(rtl.wGroupLstMthRollingMthInt, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(rtl.wImportLstMthRolling,0))) / (@sBase * @sMacauShareAmt)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * @sMacauShareAmt)), 3, 1), '#,##0.##')),
		wMacauLstTwoMthMultiple =CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstTwoMthRolling, 0) - ISNULL(rtl.wGroupLstTwoMthRollingMthInt, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(rtl.wImportLstTwoMthRolling,0))) / (@sBase * @sMacauShareAmt)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * @sMacauShareAmt)), 3, 1), '#,##0.##')),
		wMacauLstYearMthMultiple =CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstYearMthRolling, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(rtl.wImportLstYearMthRolling,0))) / (@sBase * @sMacauShareAmt)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * @sMacauShareAmt)), 3, 1), '#,##0.##'))
		
	FROM #sRtnLst rtl WHERE wShareType IN ('MACAU','MIX') AND wLineGrp  = ''
	

	UPDATE rtl
	SET 
		wManilaMthMultiple =CONVERT(NVARCHAR,FORMAT(ROUND((ISNULL(rtl.wManilaMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##')),
		wManilaLstMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') ),
		wManilaLstTwoMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstTwoMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') ),
		wManilaLstYearMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstYearMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') )
		
	FROM #sRtnLst rtl WHERE wShareType IN ('MANLIA','MIX') AND wLineGrp  = ''


	;WITH cteManlia AS (
		SELECT wAgentCodeIn,
			(ROW_NUMBER() over (order by wManilaMthRolling DESC )) as wManilaMthRanking,
			(ROW_NUMBER() over (order by wManilaLstMthRolling DESC )) AS wManilaLstMthRanking,
			(ROW_NUMBER() over (order by wManilaLstTwoMthRolling DESC )) AS wManilaLstTwoMthRanking
		FROM #sRtnLst WHERE wShareType IN ('MANLIA','MIX') AND wLineGrp  = ''
	)

	UPDATE rtl SET wManilaMthRanking = cm.wManilaMthRanking,wManilaLstMthRanking = cm.wManilaLstMthRanking,wManilaLstTwoMthRanking = cm.wManilaLstTwoMthRanking
	  FROM #sRtnLst rtl INNER JOIN cteManlia cm ON rtl.wAgentCodeIn = cm.wAgentCodeIn

	--2017-12-22 @sIsEnable_CompGroup_RollingShare = 'Y'的时候不需要算上wImportMthRolling等
	;WITH cteMacau AS (
		SELECT wAgentCodeIn,
			(ROW_NUMBER() OVER (ORDER BY (ISNULL(wMacauMthRolling, 0) - ISNULL(wGroupMthRollingMthInt, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(wImportMthRolling,0))) DESC )) AS wMacauMthRanking,
			(ROW_NUMBER() OVER (ORDER BY (ISNULL(wMacauLstMthRolling, 0) - ISNULL(wGroupLstMthRollingMthInt, 0)  + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(wImportLstMthRolling,0))) DESC )) AS wMacauLstMthRanking,
			(ROW_NUMBER() OVER (ORDER BY (ISNULL(wMacauLstTwoMthRolling, 0) - ISNULL(wGroupLstTwoMthRollingMthInt, 0) + IIF(@sIsEnable_CompGroup_RollingShare = 'Y',0,ISNULL(wImportLstTwoMthRolling,0))) DESC )) AS wMacauLstTwoMthRanking
		FROM #sRtnLst WHERE wShareType IN ('MACAU','MIX') AND wLineGrp  = ''
	)

	UPDATE rtl SET wMacauMthRanking = cm.wMacauMthRanking,wMacauLstMthRanking = cm.wMacauLstMthRanking,wMacauLstTwoMthRanking = cm.wMacauLstTwoMthRanking
	FROM #sRtnLst rtl INNER JOIN cteMacau cm ON rtl.wAgentCodeIn = cm.wAgentCodeIn

	--2017-12-22 @sIsEnable_CompGroup_RollingShare = 'Y'的时候不需要算上wImportMthRolling等
	IF @sIsEnable_CompGroup_RollingShare = 'Y'
	BEGIN
		UPDATE rtl
		SET
			rtl.wGroupShare = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauShare,0)
														 WHEN 'MANLIA' THEN ISNULL(rtl.wManilaShare,0)
														 WHEN 'MIX' THEN ISNULL(rtl.wMacauShare,0) + ISNULL(rtl.wManilaShare,0)
														 ELSE 0 END, 
			rtl.wGroupDailyRolling = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauDailyRolling,0)
														 WHEN 'MANLIA' THEN ISNULL(rtl.wManilaDailyRolling,0)
														 WHEN 'MIX' THEN ISNULL(rtl.wMacauDailyRolling,0) + ISNULL(rtl.wManilaDailyRolling,0)
														 ELSE 0 END,
			rtl.wGroupMthRolling = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauMthRolling,0)
													   WHEN 'MANLIA' THEN ISNULL(rtl.wManilaMthRolling,0)
													   WHEN 'MIX' THEN ISNULL(rtl.wMacauMthRolling,0) + ISNULL(rtl.wManilaMthRolling,0)
													   ELSE 0 END,
			rtl.wGroupLstMthRolling = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstMthRolling,0)
														  WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstMthRolling,0)
														  WHEN 'MIX' THEN ISNULL(rtl.wMacauLstMthRolling,0) + ISNULL(rtl.wManilaLstMthRolling,0)
														  ELSE 0 END,
			rtl.wGroupLstTwoMthRolling = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstTwoMthRolling,0)
															 WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstTwoMthRolling,0)
															 WHEN 'MIX' THEN ISNULL(rtl.wMacauLstTwoMthRolling,0) + ISNULL(rtl.wManilaLstTwoMthRolling,0)
															 ELSE 0 END,
			rtl.wGroupLstYearMthRolling = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstYearMthRolling,0)
															  WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstYearMthRolling,0)
															  WHEN 'MIX' THEN ISNULL(rtl.wMacauLstYearMthRolling,0) + ISNULL(rtl.wManilaLstYearMthRolling,0)
															  ELSE 0 END,
			rtl.wGroupMthMultiple = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauMthMultiple,'0')
														WHEN 'MANLIA' THEN ISNULL(rtl.wManilaMthMultiple,'0')
														WHEN 'MIX' THEN CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauMthRolling, 0) + ISNULL(rtl.wManilaMthRolling,0)) / (@sBase * 500)) / 
																		((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare,0)) / (@sBase * 500)), 3, 1), '#,##0.##'))
														ELSE '0' END,
			rtl.wGroupLstMthMultiple = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstMthMultiple,'0')
														   WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstMthMultiple,'0')
														   WHEN 'MIX' THEN CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstMthRolling, 0) + ISNULL(rtl.wManilaLstMthRolling,0)) / (@sBase * 500)) / 
																			((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare,0)) / (@sBase * 500)), 3, 1), '#,##0.##'))
														   ELSE '0' END,
			rtl.wGroupLstTwoMthMultiple = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstTwoMthMultiple,'0')
														   WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstTwoMthMultiple,'0')
														   WHEN 'MIX' THEN CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstTwoMthRolling, 0) + ISNULL(rtl.wManilaLstTwoMthRolling,0)) / (@sBase * 500)) / 
																			((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare,0)) / (@sBase * 500)), 3, 1), '#,##0.##'))
														   ELSE '0' END,
			rtl.wGroupLstYearMthMultiple = CASE rtl.wShareType WHEN 'MACAU' THEN ISNULL(rtl.wMacauLstYearMthMultiple,'0')
														   WHEN 'MANLIA' THEN ISNULL(rtl.wManilaLstYearMthMultiple,'0')
														   WHEN 'MIX' THEN CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstYearMthRolling, 0) + ISNULL(rtl.wManilaLstYearMthRolling,0)) / (@sBase * 500)) / 
																			((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare,0)) / (@sBase * 500)), 3, 1), '#,##0.##'))
														   ELSE '0' END
		
		FROM #sRtnLst rtl WHERE wLineGrp  = ''

		;WITH cteGroup AS (
			SELECT wAgentCodeIn,
				(ROW_NUMBER() OVER (ORDER BY (ISNULL(wGroupMthRolling, 0)) DESC )) AS wGroupMthRanking,
				(ROW_NUMBER() OVER (ORDER BY (ISNULL(wGroupLstMthRolling, 0)) DESC )) AS wGroupLstMthRanking,
				(ROW_NUMBER() OVER (ORDER BY (ISNULL(wGroupLstTwoMthRolling, 0)) DESC )) AS wGroupLstTwoMthRanking,
				(ROW_NUMBER() OVER (ORDER BY (ISNULL(wGroupLstYearMthRolling, 0)) DESC )) AS wGroupLstYearMthRanking
			FROM #sRtnLst WHERE wShareType IN ('MACAU','MANLIA','MIX') AND wLineGrp  = ''
		)

		UPDATE rtl SET wGroupMthRanking = cg.wGroupMthRanking,wGroupLstMthRanking = cg.wGroupLstMthRanking,
					   wGroupLstTwoMthRanking = cg.wGroupLstTwoMthRanking, rtl.wGroupLstYearMthRanking = cg.wGroupLstYearMthRanking
		FROM #sRtnLst rtl INNER JOIN cteGroup cg ON rtl.wAgentCodeIn = cg.wAgentCodeIn
	END
	
	-------------  OP#15915  股東轉碼報表加入欄位  BEGIN  --------------------------------------------
	-- 参考[spq].[GetRptAccountingShareholderProfitAndLoss]	
	
	SELECT  @sYearMth = wYear + wMonth ,
            @sStartDate = wStartDate ,
            @sEndDate = wEndDate
    FROM    dbo.mSettlePeriod
    WHERE   wCompNo = @sDefaultMainCompNo
            AND wCageCodeIn = @sDefaultMainCageCodeIn
            AND wStartDate <= @sDate
            AND wEndDate >= @sDate;

       
    SELECT  wRptSection = CAST('DTL' AS VARCHAR(30)) ,
            rl.wAgentCodeIn ,
			-- 股份
            wCapitalAmt = rl.wGroupShare * ISNULL(cp.wFxRate, 0) , --要用線組的股本，應該要換成港幣
			-- 股數 ( @每手股)
            wAgentShareMultiple = CAST(0 AS NUMERIC(18, 6)) ,
			--分紅金額
            wDividendsAmt = CAST(0 AS NUMERIC(18, 6)) ,
			--轉碼倍數
            wAgentRollingMultiple = CAST(0 AS NUMERIC(18, 6)) ,
            wOrgDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,
            wDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,
            wExtraBonusRate = CAST(0 AS NUMERIC(18, 6)) ,
            wRealDividendsRate = CAST(0 AS NUMERIC(18, 6)) ,					
			--扣減轉碼不達標後實收分紅金額
            wDividends = CAST(0 AS NUMERIC(18, 6)) ,  					
			--分紅業績獎賞
            wExtraBonus = CAST(0 AS NUMERIC(18, 6)) ,
			--付過期M息	refer Excel Col(M)	  
            wIOUPenality = CAST(0 AS NUMERIC(18, 6)) ,
			--實收金額
            wNetBalance = CAST(0 AS NUMERIC(18, 6)) ,
			--實收之佣金差額數	
            wNetCommDiff = CAST(0 AS NUMERIC(18, 6)) ,
			--應收/付盈虧為
            wProfitAndLossAmt = CAST(0 AS NUMERIC(18, 6)) ,
			--扣減金額
            wDeductAmt = CAST(0 AS NUMERIC(18, 6))
    INTO    #sAgentCapitalLst
    FROM    #sRtnLst rl
	LEFT JOIN (SELECT  * FROM dbo.fnGetCurrList('','HKD',@sYearMth,'','')) cp ON rl.wDefCurrCode = cp.wCurr

	SET @sRollingDividends = ( SELECT TOP 1
                                            ISNULL(aci.wAmt, 0)
                                   FROM     dbo.eAccountingIncome aci WITH ( NOLOCK )
                                            INNER JOIN dbo.mAccountingIncomeItem aii WITH ( NOLOCK ) ON aii.RowID = aci.wAccountingIncomeItemRid
                                   WHERE    aii.wItemCd = 'ROLLING_DIVIDENDS_FOREACH'
                                            AND aci.wStatus = 'A'
                                            AND aci.wYearMth = @sYearMth
                                 );
	--轉碼倍數分紅(每股)
    SET @sRollingDividends = ISNULL(@sRollingDividends, 0);

	UPDATE  cap
        SET     -- 股數  refer Excel Col(D)
                wAgentShareMultiple = ROUND(cap.wCapitalAmt / @sCapitalAmt, 0, 1) ,
				--分紅金額 refer Excel Col(F)
                wDividendsAmt = ROUND(ROUND(cap.wCapitalAmt / @sCapitalAmt, 0, 1) * @sRollingDividends, 2) ,

				--轉碼倍數 refer Excel Col(G)
                wAgentRollingMultiple = r.wGroupMthMultiple

        FROM    #sAgentCapitalLst cap
                LEFT JOIN #sRtnLst r ON r.wAgentCodeIn = cap.wAgentCodeIn;


	-- 付過期M息     

    WITH    cteAgentCapitalLst
                AS ( SELECT   ( CASE WHEN mag.wGroupID IS NOT NULL THEN mag.wForeignID
                                    ELSE cap.wAgentCodeIn
                                END ) AS wAgentCodeIn ,
                            mag.wGroupID
                    FROM     #sAgentCapitalLst cap
                            LEFT JOIN dbo.mAccountingGroup mag WITH ( NOLOCK ) ON mag.wGroupID = cap.wAgentCodeIn
                                                                                    AND mag.wType = 'SHAREHOLDER_PROFIT_AND_LOSS'
                                                                                    AND mag.wStatus = 'A'
                                                                                    AND mag.wEffectYearMth <= FORMAT(@sStartDate, 'yyyyMM')
                                                                                    AND ( ISNULL(mag.wExpiryYearMth, '') = ''
                                                                                        OR mag.wExpiryYearMth >= @pDate
                                                                                        )
                    ),
            cteIOUPen
                AS ( SELECT   RowID AS wPenaltyRID ,
                            wCurrCode ,
                            SUM(wInAmt) AS wInAmt
                    FROM     eIOUPenalty ip WITH ( NOLOCK )
                            INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ip.wAgentCodeIn
                    WHERE    ip.wActionType = ''
                            AND ( ip.wStatus <> 'O'
                                    OR ( ip.wStatus = 'C'
                                        AND ip.wLastSettleDate > @pDate
                                        )
                                )
                    GROUP BY RowID ,
                            wCurrCode
                    ),
            cteIOUPenSet
                AS ( SELECT   ps.wPenaltyRID ,
                            ip.wCurrCode ,
                            SUM(ps.wAmount) AS wOutAmt
                    FROM     eIOUPenalty ip WITH ( NOLOCK )
                            INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ip.wAgentCodeIn
                            LEFT JOIN eIOUPenaltySettle ps WITH ( NOLOCK ) ON ps.wSettleRID = ip.RowID
                    WHERE    ip.wActionType = 'ADJ'
                            AND ip.wDate <= @pDate
                    GROUP BY ps.wPenaltyRID ,
                            ip.wCurrCode
                    ),
            cteTran
                AS ( SELECT   p.wPenaltyRID ,
                            p.wCurrCode ,
                            --SUM(ISNULL(p.wInAmt, 0)) AS wInAmt ,
                            --SUM(ISNULL(ps.wOutAmt, 0)) AS wOutAmt ,
                            SUM(ISNULL(p.wInAmt, 0) - ISNULL(ps.wOutAmt, 0)) AS wBal
                    FROM     cteIOUPen p
                            LEFT JOIN cteIOUPenSet ps ON ps.wPenaltyRID = p.wPenaltyRID
                    GROUP BY p.wPenaltyRID ,
                            p.wCurrCode
                    HAVING   SUM(ISNULL(p.wInAmt, 0) - ISNULL(ps.wOutAmt, 0)) <> 0
                    ),
            cteGrpTran
                AS ( SELECT   ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                    ELSE ioup.wAgentCodeIn
                                END ) AS wAgentCodeIn ,
                            SUM(ip.wBal * cp.wFxRate) AS wBalance
                    FROM     cteTran ip
                            INNER JOIN dbo.eIOUPenalty ioup WITH ( NOLOCK ) ON ioup.RowID = ip.wPenaltyRID
                            INNER JOIN cteAgentCapitalLst cap ON cap.wAgentCodeIn = ioup.wAgentCodeIn
                            LEFT JOIN ( SELECT  *
                                        FROM    dbo.fnGetCurrList('', 'HKD', '', '', '')
                                        ) cp ON ip.wCurrCode = cp.wCurr
                    GROUP BY ( CASE WHEN cap.wGroupID IS NOT NULL THEN cap.wGroupID
                                    ELSE ioup.wAgentCodeIn
                                END )
                    )
        UPDATE  cap
        SET     cap.wIOUPenality = c.wBalance
        FROM    #sAgentCapitalLst cap
                INNER JOIN cteGrpTran c ON c.wAgentCodeIn = cap.wAgentCodeIn;

		 -- Get 原可得分紅(比例)
        UPDATE  cap
        SET     cap.wOrgDividendsRate = dbo.fnAccountingConditionResultValue('BONUS_ORIGINAL_PERCENT', cap.wAgentRollingMultiple, @sYearMth, wAgentCodeIn)
        FROM    #sAgentCapitalLst cap;

        UPDATE  cap
        SET     cap.wDividendsRate = cap.wOrgDividendsRate
        FROM    #sAgentCapitalLst cap;

		-- Get 分紅業績獎賞(比例)
        UPDATE  cap
        SET     cap.wExtraBonusRate = dbo.fnAccountingConditionResultValue('BONUS_ACHIEVEMENT_PERCENT', cap.wAgentRollingMultiple, @sYearMth, wAgentCodeIn)
        FROM    #sAgentCapitalLst cap;

				
		-- 扣減轉碼不達標後實收分紅金額 refer Excel Col(L)
        UPDATE  cap
        SET     cap.wDividends = ROUND(wDividendsAmt * wDividendsRate, 3, 1)
        FROM    #sAgentCapitalLst cap;
		

		-- 實可得分紅(比例) refer Excel Col(K)
        UPDATE  cap
        SET     cap.wRealDividendsRate = wDividendsRate + wExtraBonusRate
        FROM    #sAgentCapitalLst cap;

		----------------------------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 1: **當股東欠之過期利息大於分紅數, 即扣曬成份分紅後都係欠過期息者, 就不用考慮倍數問題, 所以 "原可得" 及 "實可得" 分紅百分比都以 "100%" 表示*
		----------------------------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividendsRate = 1 ,
                cap.wDividends = ROUND(wDividendsAmt * 1, 3, 1)				-- 100%
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) <= 0
                AND cap.wIOUPenality <> 0
                AND cap.wRealDividendsRate <> 1;

        ------------------------------------------------------------------------------------------------------------------------------------------

		-------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 2: **當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比為100%者, 就直接分紅數減利息數就可**
		-------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividends = ( cap.wDividendsAmt - cap.wIOUPenality )
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) > 0
                AND cap.wIOUPenality <> 0
                AND cap.wRealDividendsRate = 1;
		------------------------------------------------------------------------------------------------------------------------------------------

		------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Remark Case 3: **當股東欠之過期息小於分紅數, 即分紅數扣m息後仍有剩, 而 "實可得" 分紅百分比小於100%者, 就要先用分紅數扣減左利息數後得出之數再作倍數% 計算**
		------------------------------------------------------------------------------------------------------------------------------------------------------
        UPDATE  cap
        SET     cap.wDividends = ROUND(( cap.wDividendsAmt - cap.wIOUPenality ) * wDividendsRate, 3, 1)
        FROM    #sAgentCapitalLst cap
        WHERE   cap.wDividends <> 0
                AND ( cap.wDividends - cap.wIOUPenality ) > 0
                AND cap.wIOUPenality <> 0
                AND ( cap.wDividendsRate + cap.wExtraBonusRate ) < 1;
		------------------------------------------------------------------------------------------------------------------------------------------


		-- 實可得分紅(比例) refer Excel Col(K)
        UPDATE  cap
        SET     cap.wRealDividendsRate = wDividendsRate + wExtraBonusRate
        FROM    #sAgentCapitalLst cap;

		-- 分紅業績獎賞 refer Excel Col(M)
        UPDATE  cap
        SET     cap.wExtraBonus = ROUND(wDividendsAmt * wExtraBonusRate, 3, 1)
        FROM    #sAgentCapitalLst cap;
		

		-- 實收金額  refer Excel Col(P)= (L+M+N+O)  -- N  收過期M息 (唔計)
        UPDATE  cap
        SET     cap.wNetBalance = ROUND(cap.wDividends + cap.wExtraBonus + cap.wIOUPenality, 4, 1)
        FROM    #sAgentCapitalLst cap;

		-- 應收/付盈虧為 refer Excel Col(P+Q) 
        UPDATE  cap
        SET     cap.wProfitAndLossAmt = ROUND(cap.wNetBalance + cap.wNetCommDiff, 3, 1)
        FROM    #sAgentCapitalLst cap;

		-- 扣減金額 refer Excel Col (P-F-N-O-M) -- N  收過期M息 (唔計)
        UPDATE  cap
        SET     cap.wDeductAmt = ROUND(cap.wNetBalance - wDividendsAmt - cap.wIOUPenality - cap.wExtraBonus, 3, 1)
        FROM    #sAgentCapitalLst cap;

		UPDATE data
		SET data.wOrgDividendsRate = cap.wOrgDividendsRate,
			data.wDividendsRate = cap.wDividendsRate,
			data.wExtraBonusRate = cap.wExtraBonusRate,
			data.wRealDividendsRate = cap.wRealDividendsRate,
			data.wDividendsAmt = cap.wDividendsAmt,
			data.wDividends = cap.wDividends,
			data.wIOUPenality = cap.wIOUPenality
		FROM #sRtnLst AS data
		INNER JOIN #sAgentCapitalLst AS cap ON data.wAgentCodeIn = cap.wAgentCodeIn

	-------------  OP#15915  股東轉碼報表加入欄位  END  --------------------------------------------


	SELECT rtn.* 
	FROM #sRtnLst rtn
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rtn.wAgentCodeIn
	WHERE (@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) --2017-05-16 R#30577 加上wLineGrp處理
	and ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
	 	
	
		IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

		IF OBJECT_ID('tempdb..#Rolling') IS NOT NULL
		DROP TABLE #Rolling

		IF OBJECT_ID('tempdb..#AgentLevel') IS NOT NULL
		DROP TABLE #AgentLevel
		
		IF OBJECT_ID('tempdb..#MacauAgentLevel') IS NOT NULL
		DROP TABLE #MacauAgentLevel

		IF OBJECT_ID('tempdb..#ChangeAgentUpLvl') IS NOT NULL
		DROP TABLE #ChangeAgentUpLvl
		
		IF OBJECT_ID('tempdb..#ChangeAgentLine') IS NOT NULL
		DROP TABLE #ChangeAgentLine

		IF OBJECT_ID('tempdb..#ManilaShare') IS NOT NULL
		DROP TABLE #ManilaShare

		IF OBJECT_ID('tempdb..#MacauShare') IS NOT NULL
		DROP TABLE #MacauShare

		IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
		DROP TABLE #sAllCreditTran;

		IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl;

		IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran;

		IF OBJECT_ID('tempdb..#sAgentCapitalLst') IS NOT NULL
        DROP TABLE #sAgentCapitalLst;

		IF OBJECT_ID('tempdb..#sMthIntRolling') IS NOT NULL
		DROP TABLE #sMthIntRolling

		IF OBJECT_ID('tempdb..#sTmpCapitalList') IS NOT NULL
		DROP TABLE #sTmpCapitalList

		IF OBJECT_ID('tempdb..#sTmpAgentLvlList_lv') IS NOT NULL
		DROP TABLE #sTmpAgentLvlList_lv

		IF OBJECT_ID('tempdb..#sAgentRolling_MthInt') IS NOT NULL
		DROP TABLE #sAgentRolling_MthInt

		IF OBJECT_ID('tempdb..#sSpecialAgent') IS NOT NULL
			DROP TABLE #sSpecialAgent
END






GO
