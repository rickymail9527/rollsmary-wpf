SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMembership] (
    /*	
	  2019-10-11,OP#28419 (新會籍) 會籍部報表(report)
	  2019-11-28 OP#34846,OP#32175, 取最後等級用新錶SUNERP.dbo.AgentAccType
	  2019-12-30 OP#34841,FEATURE[新會籍] 會籍報表update
	  2020-02-06 OP#36675,轉碼排除 program下水
	  2020-02-07 OP#36096 [新會籍] 澳洲場館的負轉碼數不計算在會籍
	  2020-04-28 OP#34841 修改開戶經手人員工號碼    
	  2020-05-21 OP#35292 加特批日期&特批次數

	  Remark：公司戶口，外團戶口。。等是參考sp：[RollsMary].[spq].[GetAgenDtTypeLabelElite]

	*/
    -- exec  spq.GetRptMembership '', '', 'Y','Y','Y','Y','Y','Y','','2019-01-01','2019-05-01',''

    @pAgentCodeIn VARCHAR(14), --戶口
    @pMembershipCard VARCHAR(1), --會籍卡 A(尊盈卡)/G(尊悅卡)/N(尊華會卡)/S(尊皇卡)/''(全部)
	@pInlucdeAgentType_Company VARCHAR(1) = 'Y', --公司戶口 
	@pInlucdeAgentType_Oversea VARCHAR(1) = 'Y', --外團戶口 
	@pInlucdeAgentType_Sleep_A VARCHAR(1) = 'Y', --尊盈卡休息戶口 --名字的定義是參考sp:[RollsMary].[spq].[GetAgentTypeLabelElite]，雖然名怪怪的，但算了。。
	@pInlucdeAgentType_Sleep_G VARCHAR(1) = 'Y', --尊悅卡休息戶口
	@pInlucdeAgentType_Notype VARCHAR(1) = 'Y', --未分類戶口
	@pInlucdeAgentType_Expense VARCHAR(1) = 'Y', --消費戶口
	@pHighDeposit VARCHAR(5) = '', --大额  1000(大額1000)/3000(大額3000)/5000(大額5000)/''(全部)
	@pCreateDateFm DATETIME2(7), --開戶日期 開始
	@pCreateDateTo DATETIME2(7),  --開戶日期 到
    @pLineGrp	   NVARCHAR(20) = '' --線組，用LoginInfo.wLineGrp
)
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtn TABLE(
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30), --戶口
		AgentCName NVARCHAR(50), --姓名
		AgentTypeName NVARCHAR(50), --身份
		AccountTypeName NVARCHAR(50), --會籍
		MemberDate NVARCHAR(30), --會籍日期
		IsShare NVARCHAR(1) NOT NULL, --股東
		AccountSubTypeName NVARCHAR(50), --層級
		LevelDate DATETIME2(7), --級別日期&時間
		UpLvlAgentCode_Display NVARCHAR(30), --上線
		IsAccounTypeHigherThanUpLvl VARCHAR(1) NOT NULL, --是否高級過上線
		IsDontContact VARCHAR(1) NOT NULL, --不打擾接觸
		DoNotDistrubList NVARCHAR(MAX) NOT NULL, --會籍部不打擾名單
		DoNotDistrubReason NVARCHAR(MAX) NOT NULL, --會籍部不打擾原因
		LangCName NVARCHAR(20), --語言
		NationalityCName NVARCHAR(100), --國籍(地區)
		ProviceCName NVARCHAR(100), --省(直轄市)
		CityCName NVARCHAR(100), --市
		BirthDate DATE, --出生日期
		PassptExpiry DATE, --證件到期日
		IsActivated NVARCHAR(5) NOT NULL,--已激活/未激活,查數易激活
		HasAgentCard NVARCHAR(1) NOT NULL, --是否已開會員卡
		AuthCnt INT NOT NULL, --授權人數目
		SubAgentCardCnt INT NOT NULL, --附属卡張數
		CrtCageCName NVARCHAR(30), --開戶地點
		CreateDate DATETIME2(7) NOT NULL, --開戶日期
		CreateUserID VARCHAR(15) ,--開戶經手人員工號碼
		MainCageCName NVARCHAR(30) NOT NULL, --主場館
		ExpAutoTransfer NVARCHAR(1) NOT NULL, --消費自動轉賬
		HasCardExpWithin180Days VARCHAR(1) NOT NULL, --180天內有卡消費
		HasCCRMExpWithin180Days VARCHAR(1) NOT NULL, --180天內有訂務消費
		ExpCredit NUMERIC(18,4) NOT NULL, --消費批額
		HasMthInterest VARCHAR(1) NOT NULL, --是否有月息
		HighDepositAmt NUMERIC(18,4) NOT NULL, --存卡加月息總額
		IsHighDeposit_5000 VARCHAR(1), --大額5000
		IsHighDeposit_3000 VARCHAR(1), --大額3000
		IsHighDeposit_1000 VARCHAR(1), --大額1000
		IsNearlyDown VARCHAR(1), --將降級
		ReceiveSMSDT DATETIME2(7), --收到SMS時間
		RollingAmtWithDownlineHKD_10K_ThisMonth NUMERIC(18,4),--本月本戶連下線轉碼(萬)
		RollingAmtWithDownlineHKD_10K_Pre1Month NUMERIC(18,4),--上月本戶連下線轉碼(萬)
		RollingAmtWithDownlineHKD_10K_Pre2Month NUMERIC(18,4),--上上月本戶連下線轉碼(萬)
		RollingDay_ThisMonth INT,--本戶本月轉碼日數
		RollingDay_Pre1Month INT,--本戶上月轉碼日數
		RollingDay_Pre2Month INT,--本戶上上月轉碼日數
		IOUOverDayWithDownline INT,--最長欠M天數 (現有的全線MARKER單最長欠M天數)
		RollingAmtOnGameMaxHKD_10K_ThisMonth NUMERIC(18,4),--本月單場最高轉碼(萬)
		RollingAmtOnGameMaxHKD_10K_Pre1Month NUMERIC(18,4),--上月單場最高轉碼(萬)
		RollingAmtOnGameMaxHKD_10K_Pre2Month NUMERIC(18,4),--上上月單場最高轉碼(萬)
		RollingAmtOnGameMaxHKD_10K_Pre3Month NUMERIC(18,4),--上上上月單場最高轉碼(萬)
		RollingAmtHKD_10K_ThisMonth NUMERIC(18,4),--本月累計轉碼(萬)
		RollingAmtHKD_10K_Pre1Month NUMERIC(18,4),--上月累計轉碼(萬)
		RollingAmtHKD_10K_Pre2Month NUMERIC(18,4),--上上月累計轉碼(萬)
		RollingAmtHKD_10K_Pre3Month NUMERIC(18,4),--上上上月累計轉碼(萬)
		IsSpecialAccountTypeCond1_ThisMonth VARCHAR(1),--本月是否符合特批條件1  (身份層級特批)連續兩個月(即本月及上月)每次本戶出碼本金超過30萬
		IsSpecialAccountTypeCond1_Pre1Month VARCHAR(1),--上月是否符合特批條件1  (身份層級特批)連續兩個月(即上月及上上月)每次本戶出碼本金超過30萬
		SpecialAccountTypeCond1LastDate DATETIME2(7),--最后一次特批條件1日期  (身份層級特批)最后一次使用特批條件1的日期    
		SpecialAccountTypeCond1Count INT,--總特批條件1次數 (身份層級特批)總使用特批條件1特批次數 
		WinLossHKD_10K_ThisMonth NUMERIC(18,4),--本月累積下水(萬)
		WinLossHKD_10K_Pre1Month NUMERIC(18,4),--上月累積下水(萬)
		WinLossHKD_10K_Pre2Month NUMERIC(18,4),--上上月累積下水(萬)
		SpecialAccountTypeCond2LastDate DATETIME2(7),--最后一次特批條件2日期 (身份層級特批)最后一次使用特批條件2的日期（待確認）
		SpecialAccountTypeCond2Count INT,--總特批條件2次數 (身份層級特批)總使用特批條件2特批次數 （待確認）
		WinLossHKD_10K_PreYear NUMERIC(18,4),--上年度累計下水(萬)
		RelateAgentStr NVARCHAR(MAX), --相關戶口
		OtherAgentStr NVARCHAR(MAX), --其他戶口
		AgentTypeStr NVARCHAR(MAX), --基本會籍類別
		AgentStatus CHAR(1),
		AgentSex CHAR(1),
		AgentGiftStatus VARCHAR(30),
		AgentServiceStatus VARCHAR(30),
		AgentFollowMD NVARCHAR(MAX),
		AgentFollowVIP NVARCHAR(MAX),
		AgentFollowMEM NVARCHAR(MAX),
		AgentIsCF_INACTIVE CHAR(1),		--OP#42619, 會籍部報表新增欄位-合資不活躍,
		AgentIsCF_NON_STANDARD CHAR(1)  --OP#42619, 會籍部報表新增欄位-合資不達標 
	)

	--DBML
	IF 1 = 0
	BEGIN
		SELECT *
		FROM @sRtn
		RETURN
	END
	
	
	CREATE TABLE #sTmpRtn(
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30), --戶口
		AgentCName NVARCHAR(50), --姓名
		AgentTypeName NVARCHAR(50), --身份
		AccountTypeName NVARCHAR(50), --會籍
		MemberDate NVARCHAR(30), --會籍日期
		IsShare NVARCHAR(1) NOT NULL, --股東
		AccountSubTypeName NVARCHAR(50), --層級
		LevelDate DATETIME2(7), --級別日期&時間
		UpLvlAgentCode_Display NVARCHAR(30), --上線
		IsAccounTypeHigherThanUpLvl VARCHAR(1) NOT NULL, --是否高級過上線
		IsDontContact VARCHAR(1) NOT NULL, --不打擾接觸
		DoNotDistrubList NVARCHAR(MAX) NOT NULL, --會籍部不打擾名單
		DoNotDistrubReason NVARCHAR(MAX) NOT NULL, --會籍部不打擾原因
		LangCName NVARCHAR(20), --語言
		NationalityCName NVARCHAR(100), --國籍(地區)
		ProviceCName NVARCHAR(100), --省(直轄市)
		CityCName NVARCHAR(100), --市
		BirthDate DATE, --出生日期
		PassptExpiry DATE, --證件到期日
		IsActivated NVARCHAR(5) NOT NULL,--已激活/未激活,查數易激活
		HasAgentCard NVARCHAR(1) NOT NULL, --是否已開會員卡
		AuthCnt INT NOT NULL, --授權人數目
		SubAgentCardCnt INT NOT NULL, --附属卡張數
		CrtCageCName NVARCHAR(30), --開戶地點
		CreateDate DATETIME2(7) NOT NULL, --開戶日期
		CreateUserID VARCHAR(15) ,--開戶經手人員工號碼
		MainCageCName NVARCHAR(30) NOT NULL, --主場館
		ExpAutoTransfer NVARCHAR(1) NOT NULL, --消費自動轉賬
		HasCardExpWithin180Days VARCHAR(1) NOT NULL, --180天內有卡消費
		HasCCRMExpWithin180Days VARCHAR(1) NOT NULL, --180天內有訂務消費
		ExpCredit NUMERIC(18,4) NOT NULL, --消費批額
		HasMthInterest VARCHAR(1) NOT NULL, --是否有月息
		HighDepositAmt NUMERIC(18,4) NOT NULL, --存卡加月息總額
		IsHighDeposit_5000 VARCHAR(1), --大額5000
		IsHighDeposit_3000 VARCHAR(1), --大額3000
		IsHighDeposit_1000 VARCHAR(1), --大額1000
		IsNearlyDown VARCHAR(1), --將降級
		ReceiveSMSDT DATETIME2(7), --收到SMS時間
		RollingAmtWithDownlineHKD_10K_ThisMonth NUMERIC(18,4),--本月本戶連下線轉碼（萬）
		RollingAmtWithDownlineHKD_10K_Pre1Month NUMERIC(18,4),--上月本戶連下線轉碼（萬）
		RollingAmtWithDownlineHKD_10K_Pre2Month NUMERIC(18,4),--上上月本戶連下線轉碼（萬）
		RollingDay_ThisMonth INT,--本戶本月轉碼日數
		RollingDay_Pre1Month INT,--本戶上月轉碼日數
		RollingDay_Pre2Month INT,--本戶上上月轉碼日數
		IOUOverDayWithDownline INT,--最長欠M天數 (現有的全線MARKER單最長欠M天數)
		RollingAmtOnGameMaxHKD_10K_ThisMonth NUMERIC(18,4),--本月單場最高轉碼（萬）
		RollingAmtOnGameMaxHKD_10K_Pre1Month NUMERIC(18,4),--上月單場最高轉碼（萬）
		RollingAmtOnGameMaxHKD_10K_Pre2Month NUMERIC(18,4),--上上月單場最高轉碼（萬）
		RollingAmtOnGameMaxHKD_10K_Pre3Month NUMERIC(18,4),--上上上月單場最高轉碼（萬）
		RollingAmtHKD_10K_ThisMonth NUMERIC(18,4),--本月累計轉碼（萬）
		RollingAmtHKD_10K_Pre1Month NUMERIC(18,4),--上月累計轉碼（萬）
		RollingAmtHKD_10K_Pre2Month NUMERIC(18,4),--上上月累計轉碼（萬）
		RollingAmtHKD_10K_Pre3Month NUMERIC(18,4),--上上上月累計轉碼（萬）
		IsSpecialAccountTypeCond1_ThisMonth VARCHAR(1),--本月是否符合特批條件1  (身份層級特批)連續兩個月(即本月及上月)每次本戶出碼本金超過30萬
		IsSpecialAccountTypeCond1_Pre1Month VARCHAR(1),--上月是否符合特批條件1  (身份層級特批)連續兩個月(即上月及上上月)每次本戶出碼本金超過30萬
		SpecialAccountTypeCond1LastDate DATETIME2(7),--最后一次特批條件1日期  (身份層級特批)最后一次使用特批條件1的日期
		SpecialAccountTypeCond1Count INT,--總特批條件1次數 (身份層級特批)總使用特批條件1特批次數
		WinLossHKD_10K_ThisMonth NUMERIC(18,4),--本月累積下水（萬）
		WinLossHKD_10K_Pre1Month NUMERIC(18,4),--上月累積下水（萬）
		WinLossHKD_10K_Pre2Month NUMERIC(18,4),--上上月累積下水（萬）
		SpecialAccountTypeCond2LastDate DATETIME2(7),--最后一次特批條件2日期 (身份層級特批)最后一次使用特批條件2的日期
		SpecialAccountTypeCond2Count INT,--總特批條件2次數 (身份層級特批)總使用特批條件2特批次數
		WinLossHKD_10K_PreYear NUMERIC(18,4),--上年度累計下水（萬）
		RelateAgentStr NVARCHAR(MAX), --相關戶口
		OtherAgentStr NVARCHAR(MAX), --其他戶口
		AgentTypeStr NVARCHAR(MAX), --基本會籍類別
		AgentStatus CHAR(1),
		AgentSex CHAR(1),
		AgentGiftStatus VARCHAR(30),
		AgentServiceStatus VARCHAR(30),
		AgentFollowMD NVARCHAR(MAX),
		AgentFollowVIP NVARCHAR(MAX),
		AgentFollowMEM NVARCHAR(MAX),
		AgentIsCF_INACTIVE CHAR(1),		--OP#42619, 會籍部報表新增欄位-合資不活躍,
		AgentIsCF_NON_STANDARD CHAR(1)  --OP#42619, 會籍部報表新增欄位-合資不達標 
	)

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBaseAmt NUMERIC(18,4) = 10000,
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sYearMthBeforeSixM VARCHAR(6),
			@sYearMthBeforeOneYear VARCHAR(6),
			@sCageYear VARCHAR(4),
			@sCageMonth VARCHAR(2),
			@sCageYearMth VARCHAR(6),
			@sLoopMth int = 3

	SET @sCageYear = DATEPART(YEAR ,@sNow) --參考sp: [SUNERP].[apiGet].[SUN_GetAgentChipTranList]
	SET @sCageMonth = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH,@sNow)),2) --參考sp: [SUNERP].[apiGet].[SUN_GetAgentChipTranList]

	SET @sYearMthBeforeSixM = CONVERT(VARCHAR(6),DATEADD(MONTH,-6,@sNow),112) --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]
    SET @sYearMthBeforeOneYear = CONVERT(VARCHAR(6),DATEADD(MONTH,-12,@sNow),112) --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]

	SET @sDateTime = CONVERT(VARCHAR(4),YEAR(@sNow)+ '0101') --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]
	EXEC RollsMary.spq.GetUseArch @pTable = 'eRollTran',       -- varchar(50)
								  @pDateTime = @sDateTime,  -- varchar(20)
								  @pUseArch =  @sUseArcheRollTran OUTPUT; 
	DECLARE @sCurPeriod VARCHAR(6),
			 @sLastUpdateAccountTypeFromDateTime DATETIME2(7), 
			 @sLastUpdateAccountTypeToDateTime DATETIME2(7)

	SET @sCurPeriod = FORMAT(DATEADD(DAY, 1, @sNow), 'yyyyMM'); --參考sp：[RollsMary].[spa].[DailyAgentAccountTypeUpDownV4]
	SET @sLastUpdateAccountTypeFromDateTime =DATEADD(HOUR,8,DATEADD(DAY,-1,CONVERT(DATETIME2,CONVERT(char(8),DATEADD(DAY, 1, @sNow),120)+'01')))  --計算上个月最后一天8点
	SET @sLastUpdateAccountTypeToDateTime = DATEADD(HOUR,8,DATEADD(DAY,-1,CONVERT(DATETIME2,CONVERT(CHAR(8),DATEADD(MONTH,1,DATEADD(DAY, 1, @sNow)),120)+'01'))) --計算本月的最后一天8点


	CREATE TABLE #sTmpAgentList(
		wAgentCodeIn VARCHAR(14),
		wAgentType VARCHAR(15),
		wCName NVARCHAR(50),
		wIDNo VARCHAR(50),
		wBirthDate DATE,
		wAccountType VARCHAR(10),
		wUpLvlAgentCodeIn VARCHAR(14),

		wHasAgentCard NVARCHAR(1),
		wAuthCnt INT,
		wSubAgentCardCnt INT,
		wMainCageCName NVARCHAR(30),
		wMemberDate NVARCHAR(30),
		wIsShare NVARCHAR(1),
		wLevelDate DATETIME2(7),
		wUpLvlAgentCode_Display NVARCHAR(30),
		wIsAccounTypeHigherThanUpLvl VARCHAR(1),
		wExpAutoTransfer NVARCHAR(1),
		wHasCardExpWithin180Days VARCHAR(1),
		wHasCCRMExpWithin180Days VARCHAR(1),
		wHasMthInterest VARCHAR(1),
		wHighDepositAmt NUMERIC(18,4), --大額
		wIsHighDeposit_5000 VARCHAR(1), --大額5000
		wIsHighDeposit_3000 VARCHAR(1), --大額3000
		wIsHighDeposit_1000 VARCHAR(1), --大額1000
		wIsNearlyDown VARCHAR(1), --將降級
		wReceiveSMSDT DATETIME2(7), --收到SMS時間
		wIsAgentType_Company VARCHAR(1), --公司戶口
		wIsAgentType_Oversea VARCHAR(1), --外團戶口 
		wIsAgentType_Sleep_A VARCHAR(1), --尊盈卡休息戶口
		wIsAgentType_Sleep_G VARCHAR(1), --尊悅卡休息戶口
		wIsAgentType_Notype VARCHAR(1),--未分類戶口
		wIsAgentType_New VARCHAR(1), --未曾開通戶口,沒Filter，但是要顯示
		wIsAgentType_Transfer VARCHAR(1),--轉賬戶口, 沒Filter，但是要顯示
		wIsAgentType_Expense VARCHAR(1), --消費戶口
		wRollingAmtWithDownlineHKD_ThisMonth NUMERIC(18,4),--本月本戶連下線轉碼
		wRollingAmtWithDownlineHKD_Pre1Month NUMERIC(18,4),--上月本戶連下線轉碼
		wRollingAmtWithDownlineHKD_Pre2Month NUMERIC(18,4),--上上月本戶連下線轉碼
		wRollingDay_ThisMonth INT,--本戶本月轉碼日數
		wRollingDay_Pre1Month INT,--本戶上月轉碼日數
		wRollingDay_Pre2Month INT,--本戶上上月轉碼日數
		wIOUOverDayWithDownline INT,--最長欠M天數 (現有的全線MARKER單最長欠M天數)
		wRollingAmtOnGameMaxHKD_ThisMonth NUMERIC(18,4),--本月單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre1Month NUMERIC(18,4),--上月單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre2Month NUMERIC(18,4),--上上月單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre3Month NUMERIC(18,4),--上上上月單場最高轉碼
		wRollingAmtHKD_ThisMonth NUMERIC(18,4),--本月累計轉碼
		wRollingAmtHKD_Pre1Month NUMERIC(18,4),--上月累計轉碼
		wRollingAmtHKD_Pre2Month NUMERIC(18,4),--上上月累計轉碼
		wRollingAmtHKD_Pre3Month NUMERIC(18,4),--上上上月累計轉碼
		wIsSpecialAccountTypeCond1_ThisMonth VARCHAR(1),--本月是否符合特批條件1  (身份層級特批)連續兩個月(即本月及上月)每次本戶出碼本金超過30萬
		wIsSpecialAccountTypeCond1_Pre1Month VARCHAR(1),--上月是否符合特批條件1  (身份層級特批)連續兩個月(即上月及上上月)每次本戶出碼本金超過30萬
		wSpecialAccountTypeCond1LastDate DATETIME2(7),--最后一次特批條件1日期  (身份層級特批)最后一次使用特批條件1的日期
		wSpecialAccountTypeCond1Count INT,--總特批條件1次數 (身份層級特批)總使用特批條件1特批次數
		wWinLossHKD_ThisMonth NUMERIC(18,4),--本月累積下水
		wWinLossHKD_Pre1Month NUMERIC(18,4),--上月累積下水
		wWinLossHKD_Pre2Month NUMERIC(18,4),--上上月累積下水
		wSpecialAccountTypeCond2LastDate DATETIME2(7),--最后一次特批條件2日期 (身份層級特批)最后一次使用特批條件2的日期
		wSpecialAccountTypeCond2Count INT,--總特批條件2次數 (身份層級特批)總使用特批條件2特批次數
		wWinLossHKD_PreYear NUMERIC(18,4),--上年度累計下水
		wRelateAgentStr NVARCHAR(MAX), --相關戶口
		wOtherAgentStr NVARCHAR(MAX), --其他戶口
		wAgentTypeStr NVARCHAR(MAX) --基本會籍類別
	)

	CREATE INDEX index_AgentCodeIn ON #sTmpAgentList(wAgentCodeIn)

	CREATE TABLE #sYearMthList (
		wYearMth VARCHAR(6),
		wMthCount int
	);

	WHILE @sLoopMth >= 0 BEGIN
	INSERT INTO #sYearMthList (wYearMth, wMthCount)
	   SELECT
		CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sNow) AS DATETIME2), 112), 
		@sLoopMth

        SET @sLoopMth = @sLoopMth -1
	END

	----B數（只計菲律賓+西港再除以2）
	CREATE TABLE #sBPlayCompList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	-----取得開數 Agent wRatio =0, 有B數單爲偷食
	CREATE TABLE #TelebetTranAPlayBEX_Cal
	(
			AdmissionID BIGINT
	)


	--本戶轉碼
	CREATE TABLE #sAgentRollingList  (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wRollingAmtHKD NUMERIC(18,4)
	);

	
	--本戶轉碼天數
	CREATE TABLE #sAgentRollingDayList (
			wAgentCodeIn	VARCHAR(14),
			wYearMth		VARCHAR(6),---因爲是按月算, 所以要區分月
			wMthCount       INT,
			wRollingDay		INT
		);	

	--本戶連下線轉碼
	CREATE TABLE #sAgentRollingWithDownlineList  (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wRollingAmtWithDownlineHKD NUMERIC(18,4)
	);

	--單場最高轉碼
	CREATE TABLE #sAgentRollTranOneGame (
		wAgentCodeIn VARCHAR(14),
		wTranNo VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wOutDateTime DATETIME2(7),
		wRollingAmtHKD_OneGameMax NUMERIC(18,4)
	);

	--特批條件1  (身份層級特批)連續兩個月每次本戶出碼本金超過30萬
	CREATE TABLE #TempPitTranCapital(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		RecType VARCHAR(10),
		Amt NUMERIC(18,4),
		PlayType VARCHAR(1)
	)

	CREATE TABLE #sAgentCapitalMoreThan300000(
	    wAgentCodeIn VARCHAR(14),
		wMthCount_ThisMonth INT ,
		wMthCount_Pre1Month INT 
	)

	CREATE TABLE #sAgentSpecialAccountTypeCond1(
	    wAgentCodeIn VARCHAR(14),
		wSpecialAccountTypeCond1LastDate  DATETIME2(7),
		wSpecialAccountTypeCond1Count  INT 
	)


	--累積下水
	CREATE TABLE #sAgentWinLoss (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wWinLossHKD NUMERIC(18,4)
	);

	CREATE TABLE #sOrgPitTranCapital(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		wYearMth VARCHAR(6),
		wMthCount INT,
		RecType VARCHAR(10),
		Amt NUMERIC(18,4),
		PlayType VARCHAR(1)
	)
  --  用於算欠M天期
	CREATE TABLE #sAgentMarkerDownLineAgent(
		wAgentCodeIn		VARCHAR(14),
		wLvlAgentCodeIn		VARCHAR(14)
		);

	--用於算欠M, 查沒有壞賬的戶口List
	CREATE TABLE #sAgentNonBadDebtLst (
		wAgentCodeIn		VARCHAR(14)
		);


	--B數（只計菲律賓+西港再除以2）
	INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
		SELECT mc.wCompNo,mc.wCageCodeIn		
			FROM RollsMary.dbo.mCage AS mc INNER JOIN		
			RollsMary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
			WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

    --上年度累計下水
	CREATE TABLE #sAgentWinLossLastYear (
		wAgentCodeIn VARCHAR(14),
		wYear VARCHAR(6),
		wWinLossHKD NUMERIC(18,4)
	);

	CREATE TABLE #sOrgPitTranCapitalLastYear(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		wYear VARCHAR(6),
		RecType VARCHAR(10),
		Amt NUMERIC(18,4),
		PlayType VARCHAR(1)
	)

	CREATE TABLE #sTmpCurrRate(
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateMonth NUMERIC(12,6),
		wFxRateDefault NUMERIC(12,6)
	)
	
	CREATE TABLE #sTmpRelateAgent(
		wMainAgentCodeIn VARCHAR(14),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wIsOther VARCHAR(1)
	)
	CREATE INDEX index_MainAgentCodeIn ON #sTmpRelateAgent(wMainAgentCodeIn)

	CREATE TABLE #sTmpAllDownLineAgent(
		wLvlAgentCodeIn VARCHAR(14),
		wAgentCodeIn VARCHAR(14)
	)

	CREATE INDEX index_AgentCodeIn ON #sTmpAllDownLineAgent(wLvlAgentCodeIn,wAgentCodeIn) 

	CREATE TABLE #sTmpAgentIdentity(
		wAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX index_AgentCodeIn ON #sTmpAgentIdentity(wAgentCodeIn)

	CREATE TABLE #sTmpLookUp(
		wType VARCHAR(15),
		wCode VARCHAR(30),
		wTitle NVARCHAR(50)
	)
	
	CREATE INDEX index_TypeCode ON #sTmpLookUp(wType,wCode)

	SELECT @sCageYear = msp.wYear, @sCageMonth= msp.wMonth, @sCageYearMth = CONCAT(msp.wYear,msp.wMonth)
	FROM RollsMary.dbo.mSettlePeriod msp 
	WHERE msp.wCompNo = 95 AND 
	      @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

    --澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	CREATE TABLE #sAustCompList_Cal(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);
	-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
	SELECT mc.wCompNo,mc.wCageCodeIn		
	FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
	Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
	WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

	-----取得開數 Agent wRatio =0, 有B數單爲偷食
	INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0;

	INSERT INTO #sTmpAgentIdentity
	(
	    wAgentCodeIn
	)
	SELECT mai.wAgentCodeIn
	FROM RollsMary.dbo.mAgentIdentity mai
	WHERE mai.wType = 'DONT_CONTACT' AND 
		  mai.wValue= 'Y'

	INSERT INTO #sTmpLookUp
	(
	    wType,
	    wCode,
	    wTitle
	)
	SELECT mlu.wType,
	       mlu.wCode,
		   mlu.wTitle
	FROM RollsMary.dbo.mLookUp mlu
	WHERE mlu.wType IN ('AGENTTYPE','AGENT_ACCT_CADE','AGENT_ACCT_TYPE')

	--參考sp: [SUNERP].[apiGet].[SUN_GetAgentChipTranList]
	INSERT INTO #sTmpCurrRate
	(
	    wCurrCode,
	    wFxRate,
	    wFxRateMonth,
	    wFxRateDefault
	)
	SELECT mc.wCurrCode,
		(SELECT TOP 1 mcp.wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wDate <= @sNow 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'DATE'
		ORDER BY mcp.wDate DESC), 
		(SELECT TOP 1 mcp.wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wYearMth <= (@sCageYear+ @sCageMonth)
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'MONTH'
		ORDER BY mcp.wYearMth DESC), 
		ISNULL((SELECT TOP 1 mcp.wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wType = 'DEFAULT'
		ORDER BY mcp.wYearMth DESC),1) 	
	FROM RollsMary.dbo.mCurrency mc

	PRINT(CONCAT('111',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))


	;WITH cteAgentBalHighDeposit AS( --大額
		SELECT mab.wAgentCodeIn,SUM((mab.wStoreCashChip + mab.wMthInterestAmt) * ISNULL(stcr.wFxRate,stcr.wFxRateDefault)) AS wHighDepositAmt
		FROM  RollsMary.dbo.mAgentBal mab
		INNER JOIN #sTmpCurrRate stcr ON stcr.wCurrCode = mab.wCurrCode
		GROUP BY mab.wAgentCodeIn
	)
	--, cteAgentAccountTypeTranV2_MaxUpdDt AS( --最新級別的時間
	--	SELECT eaatt.wAgentCodeIn,MAX(eaatt.wUpdDt) AS wMaxUpdDt
	--	FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaatt
	--	GROUP BY eaatt.wAgentCodeIn
	--),cteAgentAccountTypeTranV2_ValidDate AS( --最新級別的有效時間
	--	SELECT eaatt.wAgentCodeIn, eaatt.wUpdDt AS wBeginDateTime, IIF(eaatt.wMemberDate>eaatt.wLevelDate,eaatt.wLevelDate,eaatt.wMemberDate) AS wEndDateTime --兩者取最小
	--	FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaatt
	--	INNER JOIN cteAgentAccountTypeTranV2_MaxUpdDt mud ON mud.wAgentCodeIn = eaatt.wAgentCodeIn AND mud.wMaxUpdDt = eaatt.wUpdDt
	--)
	,cteAgentAccTypeSMSDone AS( --即將降級SMS （正常不會在有效期內收到即將升級和即將降級的SMS）
		SELECT aatsd.AgentCodeIn AS wAgentCodeIn,
			   COUNT(1) AS wNearlyDownCnt,
			   MAX(aatsd.SendSMSDT) AS wReceiveSMSDT
		FROM SUNERP_Log.dbo.AgentAccTypeSMSDone aatsd
		--INNER JOIN cteAgentAccountTypeTranV2_ValidDate vd ON vd.wAgentCodeIn = aatsd.AgentCodeIn AND aatsd.SendSMSDT BETWEEN vd.wBeginDateTime AND vd.wEndDateTime
        INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = aatsd.AgentCodeIn AND aatsd.SendSMSDT BETWEEN aat.UpdDT AND IIF(aat.MemberDate>aat.LevelDate,aat.LevelDate,aat.MemberDate) --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType
		WHERE aatsd.SMSType = 'ACCOUNTTYPE_KEEP'
		GROUP BY aatsd.AgentCodeIn
	),cteAccountTypeTranSpec AS (
	  SELECT RowID,wAgentCodeIn,wDate,wStatus FROM RollsMary.dbo.eAgentAccountTypeTranV2 WHERE wRecStatus = 'A' AND ISNULL(wSpecApprovalType,'') <> ''
	)
	INSERT INTO #sTmpAgentList(wAgentCodeIn, wAgentType, wCName, wIDNo, wBirthDate, wAccountType, wUpLvlAgentCodeIn, wHasAgentCard, wAuthCnt, wSubAgentCardCnt, 
			wMainCageCName, wMemberDate, wIsShare, wLevelDate, wUpLvlAgentCode_Display, wIsAccounTypeHigherThanUpLvl, wExpAutoTransfer, wHasCardExpWithin180Days, 
			wHasCCRMExpWithin180Days, wHasMthInterest, wHighDepositAmt, wIsHighDeposit_5000, wIsHighDeposit_3000, wIsHighDeposit_1000, wIsNearlyDown, wReceiveSMSDT, 
			wIsAgentType_Company, wIsAgentType_Oversea, wIsAgentType_Sleep_A, wIsAgentType_Sleep_G, wIsAgentType_Notype, wIsAgentType_New, wIsAgentType_Transfer,
			wIsAgentType_Expense, wRollingAmtWithDownlineHKD_ThisMonth, wRollingAmtWithDownlineHKD_Pre1Month, wRollingAmtWithDownlineHKD_Pre2Month, wRollingDay_ThisMonth, 
			wRollingDay_Pre1Month, wRollingDay_Pre2Month, wIOUOverDayWithDownline, wRollingAmtOnGameMaxHKD_ThisMonth, wRollingAmtOnGameMaxHKD_Pre1Month, 
			wRollingAmtOnGameMaxHKD_Pre2Month, wRollingAmtOnGameMaxHKD_Pre3Month, wRollingAmtHKD_ThisMonth, wRollingAmtHKD_Pre1Month, wRollingAmtHKD_Pre2Month, 
			wRollingAmtHKD_Pre3Month, wIsSpecialAccountTypeCond1_ThisMonth, wIsSpecialAccountTypeCond1_Pre1Month, wSpecialAccountTypeCond1LastDate, 
			wSpecialAccountTypeCond1Count, wWinLossHKD_ThisMonth, wWinLossHKD_Pre1Month, wWinLossHKD_Pre2Month, wSpecialAccountTypeCond2LastDate, 
			wSpecialAccountTypeCond2Count, wWinLossHKD_PreYear, wRelateAgentStr, wOtherAgentStr, wAgentTypeStr)
		SELECT ma.wAgentCodeIn, -- wAgentCodeIn - varchar(14)
			ma.wAgentType , -- wAgentType - varchar(15)
			ma.wCName , -- wCName - nvarchar(50)
			ma.wIDNo, -- wIDNo - varchar(50)
			ma.wBirthDate, -- wBirthDate - date
			ma.wAccountType  , -- wAccountType - varchar(10)
			ma.wUpLvlAgentCodeIn , -- wUpLvlAgentCodeIn - varchar(14)
			N'否' , -- wHasAgentCard - nvarchar(1)
			0   , -- wAuthCnt - int
			0   , -- wSubAgentCardCnt - int
			N'' , -- wMainCageCName - nvarchar(30)
			N'' , -- wMemberDate - nvarchar(30)
			N'否' , -- wIsShare - nvarchar(1)
			N'', -- wLevelDate - datetime2(7)
			N'' , -- wUpLvlAgentCode_Display - nvarchar(30)
		    'N'  , -- wIsAccounTypeHigherThanUpLvl - varchar(1)
			IIF(ma.wExpAutoTransfer='Y', N'是', N'否') , -- wExpAutoTransfer - nvarchar(1)
			'N'  , -- wHasCardExpWithin180Days - varchar(1)
			'N'  , -- wHasCCRMExpWithin180Days - varchar(1)
			'N'  , -- wHasMthInterest - varchar(1)
			cabhd.wHighDepositAmt, -- wHighDepositAmt - numeric(18, 4)
			IIF(cabhd.wHighDepositAmt >= 5000 * @sBaseAmt, 'Y', 'N')  , -- wIsHighDeposit_5000 - varchar(1)
			IIF(cabhd.wHighDepositAmt >=3000 * @sBaseAmt AND cabhd.wHighDepositAmt < 5000 * @sBaseAmt, 'Y', 'N') , -- wIsHighDeposit_3000 - varchar(1)
			IIF(cabhd.wHighDepositAmt >=1000 * @sBaseAmt AND cabhd.wHighDepositAmt < 3000 * @sBaseAmt, 'Y', 'N'), -- wIsHighDeposit_1000 - varchar(1)
			IIF(caatsd.wNearlyDownCnt > 0, 'Y', 'N'), -- wIsNearlyDown - varchar(1)
			caatsd.wReceiveSMSDT, -- wReceiveSMSDT - datetime2(7)
			'N'  , -- wIsAgentType_Company - varchar(1)
			'N'  , -- wIsAgentType_Oversea - varchar(1)
			'N'  , -- wIsAgentType_Sleep_A - varchar(1)
			'N'  , -- wIsAgentType_Sleep_G - varchar(1)
			'N'  , -- wIsAgentType_Notype - varchar(1)
			'N'  , -- wIsAgentType_New - varchar(1)
			'N'  , -- wIsAgentType_Transfer - varchar(1)
			'N'  , -- wIsAgentType_Expense - varchar(1)
			0, -- wRollingAmtWithDownlineHKD_ThisMonth - numeric(18, 4)
			0, -- wRollingAmtWithDownlineHKD_Pre1Month - numeric(18, 4)
			0, -- wRollingAmtWithDownlineHKD_Pre2Month - numeric(18, 4)
			0   , -- wRollingDay_ThisMonth - int
			0   , -- wRollingDay_Pre1Month - int
			0   , -- wRollingDay_Pre2Month - int
			0   , -- wIOUOverDayWithDownline - int
			0, -- wRollingAmtOnGameMaxHKD_ThisMonth - numeric(18, 4)
			0, -- wRollingAmtOnGameMaxHKD_Pre1Month - numeric(18, 4)
			0, -- wRollingAmtOnGameMaxHKD_Pre2Month - numeric(18, 4)
			0, -- wRollingAmtOnGameMaxHKD_Pre3Month - numeric(18, 4)
			0, -- wRollingAmtHKD_ThisMonth - numeric(18, 4)
			0, -- wRollingAmtHKD_Pre1Month - numeric(18, 4)
			0, -- wRollingAmtHKD_Pre2Month - numeric(18, 4)
			0, -- wRollingAmtHKD_Pre3Month - numeric(18, 4)
			'N'  , -- wIsSpecialAccountTypeCond1_ThisMonth - varchar(1)
			'N'  , -- wIsSpecialAccountTypeCond1_Pre1Month - varchar(1)
			NULL, -- wSpecialAccountTypeCond1LastDate - datetime2(7)
			0   , -- wSpecialAccountTypeCond1Count - int
			0, -- wWinLossHKD_ThisMonth - numeric(18, 4)
			0, -- wWinLossHKD_Pre1Month - numeric(18, 4)
			0, -- wWinLossHKD_Pre2Month - numeric(18, 4)
			(SELECT MAX(wDate) FROM cteAccountTypeTranSpec WHERE wAgentCodeIn = ma.wAgentCodeIn) AS wSpecialAccountTypeCond2LastDate, -- wSpecialAccountTypeCond2LastDate - datetime2(7)
			(SELECT COUNT(*) FROM cteAccountTypeTranSpec WHERE wAgentCodeIn = ma.wAgentCodeIn AND wStatus <> 'D') AS  wSpecialAccountTypeCond2Count, -- wSpecialAccountTypeCond2Count - int
			0, -- wWinLossHKD_PreYear - numeric(18, 4)
			N'' , -- wRelateAgentStr - nvarchar(max)
			N'' , -- wOtherAgentStr - nvarchar(max)
			N'' -- wAgentTypeStr - nvarchar(max)
		FROM RollsMary.dbo.mAgent ma 
		LEFT JOIN cteAgentBalHighDeposit cabhd ON cabhd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN cteAgentAccTypeSMSDone caatsd ON caatsd.wAgentCodeIn = ma.wAgentCodeIn
		WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
			  (LEFT(ma.wAccountType,1) = @pMembershipCard OR ISNULL(@pMembershipCard,'') = '') AND
			  (
				(cabhd.wHighDepositAmt >= 1000 * @sBaseAmt AND cabhd.wHighDepositAmt < 3000 * @sBaseAmt AND @pHighDeposit = '1000') OR
				(cabhd.wHighDepositAmt >= 3000 * @sBaseAmt AND cabhd.wHighDepositAmt < 5000 * @sBaseAmt AND @pHighDeposit = '3000') OR
				(cabhd.wHighDepositAmt >= 5000 * @sBaseAmt AND @pHighDeposit = '5000') OR
				(ISNULL(@pHighDeposit,'') = '')
			  ) AND
			  (ma.wCreateDate >= @pCreateDateFm OR @pCreateDateFm IS NULL) AND
			  (ma.wCreateDate <= @pCreateDateTo OR @pCreateDateTo IS NULL) AND
			  (ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp OR @pLineGrp = '') AND
			  ma.wStatus IN ('A','I') AND
			  ma.wType = 'AGENT';

	--公司戶口


	UPDATE stal
	SET stal.wIsAgentType_Company = 'Y'
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.mAgentIdentity mai ON mai.wAgentCodeIn= stal.wAgentCodeIn
	WHERE mai.wType = 'COMPANY_ACCT' AND
			mai.wValue = 'Y'

	--外團戶口
	UPDATE stal
	SET stal.wIsAgentType_Oversea = 'Y'
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = stal.wAgentCodeIn
	WHERE ma.wLineGrp IN ('Q','V','U','ZCD','P') OR
			ma.wViewGrp IN ('Q','V','U','ZCD','P')

	PRINT(CONCAT('222',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	INSERT INTO #sTmpAllDownLineAgent
	(
	    wLvlAgentCodeIn,
	    wAgentCodeIn
	)
	SELECT mal.wLvlAgentCodeIn,mal.wAgentCodeIn
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = stal.wAgentCodeIn
	WHERE mal.wEffectYearMth <= @sCageYearMth AND
		  (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCageYearMth)

	--尊盈卡休息戶口（變為尊華會前，最後一次身份為尊盈）
	--尊悅卡休息戶口（變為尊華會前，最後一次身份為尊悅）
	--;WITH cteAgentAccountTypeV2 AS(
	--	SELECT tal.wAgentCodeIn, eaatt.wAccountTypeFm, ROW_NUMBER() OVER(PARTITION BY tal.wAgentCodeIn ORDER BY eaatt.wBatchNo DESC) AS wRowNum
	--	FROM #sTmpAgentList tal
	--	INNER JOIN RollsMary.dbo.eAgentAccountTypeTranV2 eaatt ON eaatt.wAgentCodeIn = tal.wAgentCodeIn
	--)
	UPDATE stal
	SET stal.wIsAgentType_Sleep_A = IIF(LEFT(aat.LastAccountTypeOrg,1) = 'A','Y','N'),
		stal.wIsAgentType_Sleep_G = IIF(LEFT(aat.LastAccountTypeOrg,1) = 'G','Y','N')
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = stal.wAgentCodeIn
	--INNER JOIN cteAgentAccountTypeV2 caat ON caat.wAgentCodeIn = stal.wAgentCodeIn AND caat.wRowNum = 1
	INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = stal.wAgentCodeIn --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType
	WHERE ma.wAccountType = 'N01' AND
			LEFT(aat.LastAccountTypeOrg,1) IN ('A','G') 
	
	PRINT(CONCAT('333',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	--未分類戶口(3天內本戶連下線有轉碼，但市場部未分類)
	;WITH cteAllRollTran AS(
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y' AND wProgramCentreRID IS NULL
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM RollsMary.dbo.eRollTran WITH (NOLOCK) WHERE wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
	),cteAllRollTranDtl AS(
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn, wSetType,wRolling FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK)
		WHERE @sUseArcheRollTran = 'Y' 
		UNION ALL
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn, wSetType,wRolling FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
	),cteAllDownRollTran AS(
		SELECT cada.wLvlAgentCodeIn, cada.wAgentCodeIn, ertd.wYear, ertd.wMonth, ertd.wRollDateTime
		FROM #sTmpAllDownLineAgent cada
		INNER JOIN cteAllRollTran ert ON ert.wAgentCodeIn = cada.wAgentCodeIn
		INNER JOIN cteAllRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
		LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn AND ertd.wSetType = 'KEY' AND ertd.wRolling < 0 --澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		WHERE sacl.wCageCodeIn IS NULL
	),cteRollTranWithinThreeDay AS(
		SELECT cadrt.wLvlAgentCodeIn
		FROM cteAllDownRollTran cadrt
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = cadrt.wLvlAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = cadrt.wLvlAgentCodeIn
		WHERE (ma.wAgentType IN('AGENT','ALL') OR (ma.wAgentType = 'GAMBLERS' AND cadrt.wAgentCodeIn = cadrt.wLvlAgentCodeIn)) AND
			  cadrt.wRollDateTime >= DATEADD(DAY,-3,@sNow) AND
			  mae.wIsManualAgentType = 'Y'
		GROUP BY cadrt.wLvlAgentCodeIn
	),cteNew AS(
		SELECT cadrt.wLvlAgentCodeIn
		FROM cteAllDownRollTran cadrt
		GROUP BY cadrt.wLvlAgentCodeIn
	),cteRollTranWithinSixYearMth AS(
		SELECT cadrt.wLvlAgentCodeIn
		FROM cteAllDownRollTran cadrt
		WHERE (cadrt.wYear + cadrt.wMonth) >= @sYearMthBeforeSixM
		GROUP BY cadrt.wLvlAgentCodeIn
	),cteChipTranWithinSixYearMth AS(
		SELECT ect.wAgentCodeIn
		FROM RollsMary.dbo.eChipTran ect 
		INNER JOIN RollsMary.dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
		WHERE ect.wStoreType IN ('STORE_C','STORE_C_N') AND 
		      ect.wStatus = 'O'  AND
			  (msp.wYear + msp.wMonth) > = @sYearMthBeforeSixM
		GROUP BY ect.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wIsAgentType_Notype = IIF(crtwtd.wLvlAgentCodeIn IS NULL,'Y','N'), --未分類戶口(3天內本戶連下線有轉碼，但市場部未分類)
		stal.wIsAgentType_New = IIF(cn.wLvlAgentCodeIn IS NULL,'Y','N'), --未曾開通戶口(本戶連下線沒有轉碼)
		stal.wIsAgentType_Transfer = IIF(crtwsym.wLvlAgentCodeIn IS NULL AND cctwsym.wAgentCodeIn IS NOT NULL,'Y','N') --轉賬戶口(6個月結月內，沒有轉碼而有轉賬或存款動作)
	FROM #sTmpAgentList stal
	LEFT JOIN cteRollTranWithinThreeDay crtwtd ON crtwtd.wLvlAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN cteNew cn ON cn.wLvlAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN cteRollTranWithinSixYearMth crtwsym ON crtwsym.wLvlAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN cteChipTranWithinSixYearMth cctwsym ON cctwsym.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('444',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	--消費戶口 (12個月內，有太陽城所有訂務/卡內/卡外消費)
	;WITH cteExpTranWithOneYear AS(
		SELECT eet.wAgentCodeIn
		FROM RollsMary.dbo.eExpTran eet 
		INNER JOIN RollsMary.dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eet.wPeriodCodeIn
		WHERE msp.wYear + msp.wMonth >= @sYearMthBeforeOneYear
		GROUP BY eet.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wIsAgentType_Expense = 'Y'
	FROM #sTmpAgentList stal
	INNER JOIN cteExpTranWithOneYear cetwoy ON cetwoy.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('555',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	--删除不满足条件的
	;WITH cteSatisfyAgentType AS(
		SELECT stal.wAgentCodeIn
		FROM #sTmpAgentList stal
		WHERE (stal.wIsAgentType_Company = 'Y' AND @pInlucdeAgentType_Company = 'Y') OR 
			  (stal.wIsAgentType_Oversea = 'Y' AND @pInlucdeAgentType_Oversea = 'Y') OR
			  (stal.wIsAgentType_Sleep_A = 'Y' AND @pInlucdeAgentType_Sleep_A = 'Y') OR
			  (stal.wIsAgentType_Sleep_G = 'Y' AND @pInlucdeAgentType_Sleep_G = 'Y') OR
			  (stal.wIsAgentType_Notype = 'Y' AND @pInlucdeAgentType_Notype = 'Y') OR
			  (stal.wIsAgentType_Expense = 'Y' AND @pInlucdeAgentType_Expense = 'Y')
	)
	DELETE stal
	FROM #sTmpAgentList stal
	LEFT JOIN cteSatisfyAgentType  csat ON csat.wAgentCodeIn = stal.wAgentCodeIn
	WHERE csat.wAgentCodeIn IS NULL

	UPDATE stal
	SET stal.wAgentTypeStr = STUFF(CONCAT(IIF(stal.wIsAgentType_Company = 'Y',N' 1.公司戶口',''),
										  IIF(stal.wIsAgentType_Oversea = 'Y',N' 2.外團戶口',''),
										  IIF(stal.wIsAgentType_Sleep_A = 'Y',N' 3.尊盈卡休息戶口',''),
										  IIF(stal.wIsAgentType_Sleep_G = 'Y',N' 4.尊悅卡休息戶口',''),
										  IIF(stal.wIsAgentType_Notype = 'Y',N' 5.未分類戶口',''),
										  IIF(stal.wIsAgentType_New = 'Y',N' 6.未曾開通戶口',''),
										  IIF(stal.wIsAgentType_Transfer = 'Y',N' 7.轉賬戶口',''),
										  IIF(stal.wIsAgentType_Expense = 'Y',N' 8.消費戶口','')), 1, 1, '')
	FROM #sTmpAgentList stal

	PRINT(CONCAT('666',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	--如果@pAgentCodeIn傳入所有戶口，暫時不顯示先，太慢了
	--相關戶口和其他戶口，參考sp: [RollsMary].[spq].[GetAgentRelation_Display]
	IF ISNULL(@pAgentCodeIn,'') <> ''
	BEGIN
		;WITH cteAllAgentRelation AS (
			SELECT ear.wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus 
			FROM RollsMary.dbo.eAgentRelation ear 
			WHERE wStatus = 'A' 
	    
			UNION

			SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus 	   
			FROM RollsMary.arch.vwAgentRelation vwar 
			WHERE wStatus = 'A'
		), cteSys_RelateAgent AS(
			SELECT ag.wAgentCodeIn AS wMainAgentCodeIn,
				   CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn,
				   ag_Relate.wAgentCode,
				   wRelation = 'AGENT'
			FROM #sTmpAgentList ag
			INNER JOIN RollsMary.dbo.mAgent ag_Relate ON ag.wAgentCodeIn <> ag_Relate.wAgentCodeIn AND
										   ag.wCName = ag_Relate.wCName AND
											(
											--帳房要求拎走 OP#33910
											--	(ag_Relate.wType = 'Auth' AND ag_Relate.wAuthIdentity IN ('Owner', 'MDBoss', 'Boss'))
											--OR
												(
												(ag.wIDNo = ag_Relate.wIDNo
												OR ag.wBirthDate = ag_Relate.wBirthDate)
												AND ag_Relate.wType = 'Agent'
												)
											) AND
											(ag_Relate.wUpLvlAgentCodeIn <> ag.wAgentCodeIn) AND
											 ag_Relate.wAgentLevel > 2 AND
											 ag_Relate.wAgentNo != ''
			INNER JOIN RollsMary.dbo.mAgent ag_Relate_Agent ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn
			LEFT JOIN cteAllAgentRelation ar ON 
					(ar.wAgentCodeIn = ag.wAgentCodeIn AND
					 ((ag_Relate.wType <> 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn)))

					OR

					(((ag_Relate.wType <> 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn))
					AND ar.wRelateAgentCodeIn = ag.wAgentCodeIn)
			WHERE ag_Relate.wStatus <> 'T' AND
				  --如果唔係AGENT 要CHECK 對應AGENT 係咪停用
				  (ag_Relate_Agent.wStatus <> 'T' OR ag_Relate.wType = 'AGENT') AND
				  (ar.wRelation IS NULL OR ar.wRelation = 'AGENT')
		), cteUsr_RelateAgent AS(
			SELECT ar.wAgentCodeIn AS wMainAgentCodeIn,
				   ag.wAgentCodeIn,
				   ag.wAgentCode,
				   ar.wRelation
			FROM cteAllAgentRelation ar
			INNER JOIN RollsMary.dbo.mAgent ag ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mAgent arag ON ar.wAgentCodeIn = arag.wAgentCodeIn
			WHERE ar.wRelation <> 'NORELATION' AND
				  ag.wStatus <> 'T' AND
				  arag.wStatus <> 'T'

			UNION ALL

			SELECT ag.wAgentCodeIn AS wMainAgentCodeIn, 
				   ar.wAgentCodeIn,
				   arag.wAgentCode,
				   ar.wRelation
			FROM cteAllAgentRelation ar
			INNER JOIN RollsMary.dbo.mAgent ag ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mAgent arag ON ar.wAgentCodeIn = arag.wAgentCodeIn
			WHERE ar.wRelation <> 'NORELATION' AND
				ag.wStatus <> 'T' AND
				arag.wStatus <> 'T'

			UNION ALL

			SELECT csra.wMainAgentCodeIn,
				   csra.wAgentCodeIn,
				   csra.wAgentCode,
				   csra.wRelation
			FROM cteSys_RelateAgent csra 
		),cte_RelateAgent AS(
			SELECT DISTINCT wMainAgentCodeIn,
					 wAgentCodeIn,
					 wAgentCode,
					 IIF(wRelation IN ('AGENT', 'NORELATION'),'N','Y') AS wIsOther
			FROM cteUsr_RelateAgent
		)

		INSERT INTO #sTmpRelateAgent
		(
			wMainAgentCodeIn,
			wAgentCodeIn,
			wAgentCode,
			wIsOther
		)
		SELECT wMainAgentCodeIn,
			   wAgentCodeIn,
			   wAgentCode,
			   wIsOther
		FROM cte_RelateAgent

		PRINT(CONCAT('777',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

		;WITH cte_RelateAgentStr AS(
			SELECT craa.wMainAgentCodeIn,
				   STUFF((SELECT  ';' + ISNULL(cra.wAgentCode, '')  
						  FROM #sTmpRelateAgent cra
						  WHERE cra.wMainAgentCodeIn = craa.wMainAgentCodeIn AND
				  				cra.wIsOther = 'N'
						  FOR XML PATH('')), 1, 1, '') AS wRelateAgentStr,
				   STUFF((SELECT  ';' + ISNULL(cra.wAgentCode, '')  
						  FROM #sTmpRelateAgent cra
						  WHERE cra.wMainAgentCodeIn = craa.wMainAgentCodeIn AND
				  				cra.wIsOther = 'Y'
						  FOR XML PATH('')), 1, 1, '') AS wOtherAgentStr
			FROM #sTmpRelateAgent craa
			GROUP BY craa.wMainAgentCodeIn
		)
		UPDATE stal
		SET stal.wRelateAgentStr = cras.wRelateAgentStr,
			stal.wOtherAgentStr = cras.wOtherAgentStr
		FROM #sTmpAgentList stal
		INNER JOIN cte_RelateAgentStr cras ON cras.wMainAgentCodeIn = stal.wAgentCodeIn
	END
	PRINT(CONCAT('888',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	--;WITH cteAgentAccountTypeTranV2 AS( --會籍日期和級別日期
	--	SELECT eaatt.wAgentCodeIn,eaatt.wMemberDate,eaatt.wLevelDate,ROW_NUMBER() OVER(PARTITION BY eaatt.wAgentCodeIn ORDER BY eaatt.wUpdDt DESC) AS wRowNum
	--	FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaatt 
	--)
	UPDATE stal
	SET stal.wMemberDate = IIF(aat.MemberDate IS NULL OR stal.wAccountType = 'S01',NULL,FORMAT(aat.MemberDate ,'yyyy-MM-dd')),
		stal.wLevelDate = IIF(aat.LevelDate IS NULL OR stal.wAccountType IN ('NO1','G01','A01','S01'),NULL ,aat.LevelDate)
	FROM #sTmpAgentList stal
	--INNER JOIN cteAgentAccountTypeTranV2 caatt ON caatt.wAgentCodeIn = stal.wAgentCodeIn AND caatt.wRowNum = 1
	LEFT  JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = stal.wAgentCodeIn  --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType
	
	PRINT(CONCAT('999',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteRollTran AS( --90內是否有入場
		SELECT ROW_NUMBER() OVER(PARTITION BY ert.wAgentCodeIn ORDER BY COUNT(1) DESC,MAX(ert.wInDateTime) DESC) AS wRowNum, 
		       ert.wAgentCodeIn,ert.wCageCodeIn,COUNT(1) AS wPlaceInCnt,MAX(ert.wInDateTime) AS MaxInDateTime
		FROM RollsMary.dbo.eRollTran ert 
		WHERE ert.wInDateTime >= DATEADD(DAY,-90,@sNow)
		   AND ert.wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		GROUP BY ert.wAgentCodeIn,ert.wCageCodeIn
	)
	UPDATE stal
	SET stal.wMainCageCName = mcg.wCName
	FROM #sTmpAgentList stal
	INNER JOIN cteRollTran crt ON crt.wAgentCodeIn = stal.wAgentCodeIn AND crt.wRowNum = 1
	INNER JOIN Rollsmary.dbo.mCage mcg ON mcg.wCageCodeIn = crt.wCageCodeIn

	PRINT(CONCAT('aaa',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteUpLvlAgentCodeIn AS( --90內是否有入場
		SELECT stal.wAgentCodeIn, mauplvl.wAgentCode_Display AS wUpLvlAgentCode_Display,--上線
		   IIF((LEFT(mauplvl.wAccountType,1) = LEFT(stal.wAccountType,1) AND mauplvl.wAccountType < stal.wAccountType) OR
		       (mauplvl.wAccountType = 'N01' AND stal.wAccountType <> 'N01') OR 
			   (LEFT(mauplvl.wAccountType,1) IN ('G','A') AND LEFT(stal.wAccountType,1) = 'S'),'Y','N') AS wIsAccounTypeHigherThanUpLvl--是否高級過上線
		FROM #sTmpAgentList stal
		INNER JOIN Rollsmary.dbo.mAgent mauplvl ON mauplvl.wAgentCodeIn = stal.wUpLvlAgentCodeIn
	)
	UPDATE stal
	SET stal.wUpLvlAgentCode_Display = cula.wUpLvlAgentCode_Display,
		stal.wIsAccounTypeHigherThanUpLvl = cula.wIsAccounTypeHigherThanUpLvl
	FROM #sTmpAgentList stal
	INNER JOIN cteUpLvlAgentCodeIn cula ON cula.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('bbb',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteCardExpTran AS( --180天內卡消費
		SELECT eet.wAgentCodeIn
		FROM RollsMary.dbo.eExpTran eet 
		WHERE eet.wExpGroup = 'UO' AND
			  eet.wDate >= DATEADD(DAY,-180,@sNow)
		GROUP BY eet.wAgentCodeIn
	),cteCCRMExpTran AS( --180天訂務消費
		SELECT eet.wAgentCodeIn
		FROM RollsMary.dbo.eExpTran eet 
		WHERE eet.wExpGroup = 'RCRM' AND
			  eet.wDate >= DATEADD(DAY,-180,@sNow)
		GROUP BY eet.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wHasCardExpWithin180Days = IIF(ccet.wAgentCodeIn IS NULL,'N','Y'),
		stal.wHasCCRMExpWithin180Days = IIF(cccet.wAgentCodeIn IS NULL,'N','Y')
	FROM #sTmpAgentList stal
	LEFT JOIN cteCardExpTran ccet ON ccet.wAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN cteCCRMExpTran cccet ON cccet.wAgentCodeIn = stal.wAgentCodeIn
	PRINT(CONCAT('ccc',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteAgentShare AS(--股東
		SELECT mab.wAgentCodeIn
		FROM RollsMary.dbo.mAgentBal mab 
		WHERE mab.wCapitalAmt > 0 OR 
			  mab.wForeignCapitalAmt >0
		GROUP BY mab.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wIsShare = N'是'
	FROM #sTmpAgentList stal
	INNER JOIN cteAgentShare cas ON cas.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('ddd',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteAgentCard AS( --會員卡
		SELECT mac.wAgentCodeIn
		FROM RollsMary.dbo.mAgentCard mac 
		WHERE mac.wStatus = 'A'
		GROUP BY mac.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wHasAgentCard = N'是'
	FROM #sTmpAgentList stal
	INNER JOIN cteAgentCard cac ON cac.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('eee',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteAuth AS(--授權人
		SELECT ma.wUpLvlAgentCodeIn, COUNT(1) AS wAuthCnt
		FROM RollsMary.dbo.mAgent ma 
		WHERE ma.wStatus IN ('A','I') AND
		      ma.wType = 'AUTH'
		GROUP BY ma.wUpLvlAgentCodeIn
	)
	UPDATE stal
	SET stal.wAuthCnt = ca.wAuthCnt
	FROM #sTmpAgentList stal
	INNER JOIN cteAuth ca ON ca.wUpLvlAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('fff',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteSubAgentCard AS( --附屬卡
		SELECT mac.wAgentCodeIn, COUNT(1) AS wSubAgentCardCnt
		FROM RollsMary.dbo.mAgentCard mac 
		WHERE mac.wStatus = 'A' AND
			  mac.wType = '6'
		GROUP BY mac.wAgentCodeIn 
	)
	UPDATE stal
	SET stal.wSubAgentCardCnt = csac.wSubAgentCardCnt
	FROM #sTmpAgentList stal
	INNER JOIN cteSubAgentCard csac ON csac.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('ggg',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	;WITH cteMthInterest AS( --月息
		SELECT mab.wAgentCodeIn
		FROM RollsMary.dbo.mAgentBal mab 
		WHERE mab.wMthInterestAmt > 0
		GROUP BY mab.wAgentCodeIn
	)
	UPDATE stal
	SET stal.wHasMthInterest = 'Y'
	FROM #sTmpAgentList stal
	INNER JOIN cteMthInterest cmi ON cmi.wAgentCodeIn = stal.wAgentCodeIn

	PRINT(CONCAT('hhh',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))


    --連下線轉碼
	;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				mabrm.wYearMth,
				wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = mabrm.wYearMth),
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) - ISNULL(mabrm.wProgramRollingAPlayHKD,0) + IIF(sbpcl.wCageCodeIn IS NOT NULL,(ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0) - ISNULL(mabrm.wProgramRollingBPlayHKD,0))/2,0)) AS wRollingAmtWithDownlineHKD  -- 2020-02-06 OP#36675,轉碼排除 program下水
			FROM #sTmpAgentList AS  al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 3
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			LEFT JOIN RollsMary.dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth  = syml.wYearMth
			LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn
			LEFT JOIN  #sAustCompList_Cal sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
			WHERE sacl.wCageCodeIn IS NULL   --先排除澳洲場館
			GROUP BY
				ma.wAgentCodeIn, mabrm.wYearMth--,syml.wMthCount
	 ),cteAllRollTran AS (
		SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
			wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
		FROM Rollsmary.dbo.eRollTran AS ert
		LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
		WHERE ert.wProgramCentreRID IS NULL
	 ),cteAllAgentRolling AS (
	    SELECT wAgentCodeIn,wYearMth, wMthCount, SUM(wRollingAmtWithDownlineHKD) AS wRollingAmtWithDownlineHKD  FROM (
	      SELECT wAgentCodeIn,wYearMth, wMthCount, wRollingAmtWithDownlineHKD FROM cteAgentRollingList
		  UNION ALL
		  --加澳洲場館非負轉碼
	      SELECT ma.wAgentCodeIn,
				syml.wYearMth,
				wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = syml.wYearMth),
				 (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) ELSE 0 END) AS wRollingAmtWithDownlineHKD
			FROM #sTmpAgentList AS  al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 3
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			INNER JOIN cteAllRollTran rt ON mal.wAgentCodeIn = rt.wAgentCodeIn 
			INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON ertd.wTranNo = rt.wTranNo 
			INNER JOIN Rollsmary.dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = ertd.wPeriodCodeIn AND (sp.wYear + sp.wMonth) = syml.wYearMth
			INNER JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
			WHERE NOT(ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0)
		) d GROUP BY wAgentCodeIn, wYearMth, wMthCount
	 )
	INSERT INTO #sAgentRollingWithDownlineList(wAgentCodeIn, wYearMth, wMthCount, wRollingAmtWithDownlineHKD)
		SELECT c.wAgentCodeIn,c.wYearMth, c.wMthCount, c.wRollingAmtWithDownlineHKD FROM cteAllAgentRolling c;

	UPDATE stal
	SET stal.wRollingAmtWithDownlineHKD_ThisMonth = sarwdl.wRollingAmtWithDownlineHKD
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingWithDownlineList sarwdl ON sarwdl.wAgentCodeIn = stal.wAgentCodeIn AND  sarwdl.wMthCount = 0;
	UPDATE stal
	SET stal.wRollingAmtWithDownlineHKD_Pre1Month = sarwdl.wRollingAmtWithDownlineHKD
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingWithDownlineList sarwdl ON sarwdl.wAgentCodeIn = stal.wAgentCodeIn AND  sarwdl.wMthCount = 1;
	UPDATE stal
	SET stal.wRollingAmtWithDownlineHKD_Pre2Month = sarwdl.wRollingAmtWithDownlineHKD
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingWithDownlineList sarwdl ON sarwdl.wAgentCodeIn = stal.wAgentCodeIn AND  sarwdl.wMthCount = 2;

	--轉碼日數
	;WITH cteAgentRollingCheckIn AS (
		SELECT 
			stal.wAgentCodeIn, 
			ertd.wYear + ertd.wMonth AS wYearMth,
			wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = ertd.wYear + ertd.wMonth),
		    ertd.wDate
		FROM #sTmpAgentList stal
		INNER JOIN RollsMary.dbo.eRollTran ert
			ON ert.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN #sYearMthList syml
			ON syml.wYearMth = ertd.wYear + ertd.wMonth AND syml.wMthCount <= 3
		LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn AND ertd.wSetType = 'KEY' AND ertd.wRolling < 0
		WHERE ertd.wDate <= @sNow
				AND ertd.wRolling <> 0
				AND ert.wShowType NOT IN ('B', 'BX', 'BE')
				AND ertd.wSettleInstantTranNo = ''
				AND ert.wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
				AND sacl.wCageCodeIn IS NULL--2020-02-07 排除 澳洲兩個場館 wSetType = 'KEY' 的負Rolling不計
		GROUP BY
				stal.wAgentCodeIn, 
				ertd.wYear + ertd.wMonth,
				ertd.wDate
		), cteAgentCheckIn AS (
			SELECT  caci.wAgentCodeIn, caci.wYearMth,wMthCount,COUNT(1) AS wRollingDay			
			FROM cteAgentRollingCheckIn caci
			GROUP BY caci.wAgentCodeIn,caci.wYearMth,wMthCount
		)
		INSERT INTO #sAgentRollingDayList(wAgentCodeIn, wYearMth, wMthCount, wRollingDay)
			SELECT caci.wAgentCodeIn, caci.wYearMth,caci.wMthCount, caci.wRollingDay  FROM cteAgentCheckIn caci

	UPDATE stal
	SET stal.wRollingDay_ThisMonth = sardl.wRollingDay
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingDayList sardl ON sardl.wAgentCodeIn = stal.wAgentCodeIn AND  sardl.wMthCount = 0;

	UPDATE stal
	SET stal.wRollingDay_Pre1Month = sardl.wRollingDay
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingDayList sardl ON sardl.wAgentCodeIn = stal.wAgentCodeIn AND  sardl.wMthCount = 1;

	UPDATE stal
	SET stal.wRollingDay_Pre2Month = sardl.wRollingDay
	FROM #sTmpAgentList stal
	INNER JOIN #sAgentRollingDayList sardl ON sardl.wAgentCodeIn = stal.wAgentCodeIn AND  sardl.wMthCount = 2;

	--最長欠M天數
	;WITH cteDirectCreditAccLst AS (
		SELECT ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma
				INNER JOIN #sTmpAgentList  stal ON ma.wAgentCodeIn = stal.wAgentCodeIn
				WHERE ma.wIsDirectCreditAcc = 'Y'
		),
		cteBadDebtLst AS (
			SELECT mae.wAgentCodeIn
				FROM RollsMary.dbo.mAgentExt AS mae
				INNER JOIN  cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
				WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
		)INSERT INTO #sAgentNonBadDebtLst(wAgentCodeIn)
			SELECT cdca.wAgentCodeIn 
			FROM cteDirectCreditAccLst AS cdca
			LEFT JOIN  cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
			WHERE cbd.wAgentCodeIn IS  NULL  -- 除了信貸黑名單的戶口

	INSERT INTO #sAgentMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
		SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
		FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList('', 'Y')  dcl
		INNER JOIN #sAgentNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn

	CREATE TABLE #sAgentIOUOverDayLst (
	    wAgentCodeIn VARCHAR(14),
		wIOUOverDay int
		);

	;WITH cteAgentOverdueLst AS (
		SELECT DISTINCT dla.wLvlAgentCodeIn AS wAgentCodeIn
		FROM Rollsmary.dbo.mAgentIOU iou
		INNER JOIN #sAgentMarkerDownLineAgent dla
			ON iou.wAgentCodeIn = dla.wAgentCodeIn
		WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
		AND iou.wOverdue = 'Y' AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 

		)
	--Agent欠M天數
	INSERT INTO #sAgentIOUOverDayLst(wAgentCodeIn,  wIOUOverDay)
		SELECT dla.wLvlAgentCodeIn,
				MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
		FROM Rollsmary.dbo.mAgentIOU iou	
		INNER JOIN #sAgentMarkerDownLineAgent dla
			ON iou.wAgentCodeIn = dla.wAgentCodeIn
		INNER JOIN cteAgentOverdueLst saol
			ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
		WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
			AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 
		GROUP BY dla.wLvlAgentCodeIn;

	 UPDATE stal
	 SET stal.wIOUOverDayWithDownline = saiodl.wIOUOverDay
		FROM #sTmpAgentList stal
		INNER JOIN #sAgentIOUOverDayLst AS saiodl ON saiodl.wAgentCodeIn = stal.wAgentCodeIn

	----單場最高轉碼  --移到上面
 --   INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
	--	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	--	FROM SUNERP.dbo.TelebetTran tt
	--	INNER JOIN #sTmpAgentList AS sgl ON   tt.AgentCodeIn = sgl.wAgentCodeIn
	--	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	--	INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	--	INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	--	WHERE ebpta.wRatio = 0;

	;WITH cteAllRollTran AS
	  (
		SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
		wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime
		FROM RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
		LEFT JOIN #TelebetTranAPlayBEX_Cal ttapb
			ON wTelbSessionID = ttapb.AdmissionID
		WHERE ert.wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		UNION ALL
		SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime FROM Rollsmary.arch.vwRollTran AS vrt WITH (NOLOCK) WHERE vrt.wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		),cteTranNoOneGame AS (
		    SELECT ertd.wTranNo, ertd.wAgentCodeIn
				FROM Rollsmary.dbo.eRollTranDtl AS ertd
				INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ertd.wTranNo = ert.wTranNo
				INNER JOIN  #sTmpAgentList AS stal ON stal.wAgentCodeIn =  ertd.wAgentCodeIn
				INNER JOIN #sYearMthList AS syml ON ertd.wYear + ertd.wMonth = syml.wYearMth
				WHERE ert.wStatus = 'C'--已經離場的
				  AND ert.wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
				GROUP BY ertd.wTranNo, ertd.wAgentCodeIn
			),cteRollingOneGame AS(
				SELECT srtd.wAgentCodeIn, srtd.wTranNo,MAX(srtd.wYear + srtd.wMonth) AS wYearMth,wOutDateTime = MAX(rt.wOutDateTime),
	    		wRollingAPlayHKD_WithoutInstant = SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)),
				wRollingBPlayHKD_WithoutInstant =SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END))
					FROM Rollsmary.dbo.eRollTranDtl AS srtd 
					INNER JOIN cteTranNoOneGame ctog ON ctog.wAgentCodeIn = srtd.wAgentCodeIn AND ctog.wTranNo = srtd.wTranNo
					INNER JOIN cteAllRollTran rt ON rt.wTranNo = srtd.wTranNo 
					LEFT JOIN #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = srtd.wCageCodeIn AND srtd.wSetType = 'KEY' AND srtd.wRolling < 0
					WHERE sacl.wCageCodeIn IS NULL --排除 澳洲兩個場館 wSetType = 'KEY' 的負Rolling不計
					GROUP BY srtd.wAgentCodeIn, srtd.wTranNo
			)SELECT *
			   INTO #sOrgRollingOneGame
			    FROM cteRollingOneGame;

     ;WITH cteRollingOneGameMax AS (
		SELECT crog.wAgentCodeIn,  crog.wYearMth, wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList WHERE wYearMth = crog.wYearMth),
			   wRollingAmtHKD_OneGameMax = max(crog.wRollingAPlayHKD_WithoutInstant + crog.wRollingBPlayHKD_WithoutInstant)
		FROM #sOrgRollingOneGame crog
		INNER JOIN  #sYearMthList AS syml ON syml.wYearMth = crog.wYearMth AND syml.wMthCount <= 3
		GROUP BY crog.wAgentCodeIn,crog.wYearMth
		)
	 INSERT INTO #sAgentRollTranOneGame(wAgentCodeIn, wTranNo, wYearMth,wMthCount, wOutDateTime, wRollingAmtHKD_OneGameMax)		
	 SELECT cm.wAgentCodeIn,cr.wTranNo,cm.wYearMth, cm.wMthCount,cr.wOutDateTime,cm.wRollingAmtHKD_OneGameMax
		 FROM cteRollingOneGameMax cm
		 OUTER APPLY(SELECT TOP  1 * FROM #sOrgRollingOneGame c WHERE c.wAgentCodeIn = cm.wAgentCodeIn AND c.wYearMth = cm.wYearMth AND 
				(c.wRollingAPlayHKD_WithoutInstant + c.wRollingBPlayHKD_WithoutInstant) = cm.wRollingAmtHKD_OneGameMax) AS cr

	UPDATE stal
	SET stal.wRollingAmtOnGameMaxHKD_ThisMonth =sarl.wRollingAmtHKD_OneGameMax 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 0;

	UPDATE stal
		 SET stal.wRollingAmtOnGameMaxHKD_Pre1Month=sarl.wRollingAmtHKD_OneGameMax 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 1;

	UPDATE stal
	SET stal.wRollingAmtOnGameMaxHKD_Pre2Month=sarl.wRollingAmtHKD_OneGameMax 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 2;

    UPDATE stal
	SET stal.wRollingAmtOnGameMaxHKD_Pre3Month=sarl.wRollingAmtHKD_OneGameMax 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 3;

    --本戶累計轉碼
	;WITH cteCurrentAgentRollingList AS (
		SELECT 
		 ma.wAgentCodeIn,
		 mabrm.wYearMth,
		 wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = mabrm.wYearMth),
		 SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) - ISNULL(mabrm.wProgramRollingAPlayHKD,0) + IIF(sbpcl.wCageCodeIn IS NOT NULL,(ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0) - ISNULL(mabrm.wProgramRollingBPlayHKD,0))/2,0)) AS wRollingAmtHKD  --2020-02-06 OP#36675,轉碼排除 program下水
		FROM #sTmpAgentList AS  stal
		--INNER JOIN #sYearMthList syml
		--	ON syml.wMthCount <= 3
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = stal.wAgentCodeIn
			AND mabrm.wYearMth IN(SELECT syml.wYearMth FROM #sYearMthList syml WHERE wMthCount<=3)
		LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn
		LEFT JOIN  #sAustCompList_Cal sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn  
		WHERE sacl.wCageCodeIn IS NULL --先排除澳洲場館
		GROUP BY
			ma.wAgentCodeIn, mabrm.wYearMth--, syml.wMthCount
	),cteAllRollTran AS (
		SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
			wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
		FROM Rollsmary.dbo.eRollTran AS ert
		LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
		WHERE ert.wProgramCentreRID IS NULL
	 ),cteAllAgentRolling AS (
	  SELECT wAgentCodeIn,wYearMth,wMthCount,SUM(wRollingAmtHKD) AS wRollingAmtHKD FROM  (
	   SELECT wAgentCodeIn,wYearMth,wMthCount,wRollingAmtHKD FROM cteCurrentAgentRollingList
	   UNION ALL
	   SELECT 
		 ma.wAgentCodeIn,
		 (sp.wYear + sp.wMonth) AS wYearMth,
		 wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = (sp.wYear + sp.wMonth)),
		 (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) ELSE 0 END) AS wRollingAmtHKD 
		FROM #sTmpAgentList AS  stal
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN cteAllRollTran rt ON stal.wAgentCodeIn = rt.wAgentCodeIn 
		INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON ertd.wTranNo = rt.wTranNo 
		INNER JOIN Rollsmary.dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = ertd.wPeriodCodeIn AND (sp.wYear + sp.wMonth) IN(SELECT syml.wYearMth FROM #sYearMthList syml WHERE wMthCount<=3)
		INNER JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
		WHERE NOT(ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0)
		) d GROUP BY wAgentCodeIn,wYearMth,wMthCount
	 )
	INSERT INTO #sAgentRollingList(wAgentCodeIn, wYearMth,wMthCount, wRollingAmtHKD)
	  SELECT c.wAgentCodeIn,c.wYearMth,wMthCount,c.wRollingAmtHKD FROM cteAllAgentRolling c;

    UPDATE stal
	SET stal.wRollingAmtHKD_ThisMonth =sarl.wRollingAmtHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 0;

    UPDATE stal
	SET stal.wRollingAmtHKD_Pre1Month =sarl.wRollingAmtHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 1;

    UPDATE stal
	SET stal.wRollingAmtHKD_Pre2Month =sarl.wRollingAmtHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 2;

    UPDATE stal
	SET stal.wRollingAmtHKD_Pre3Month =sarl.wRollingAmtHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = stal.wAgentCodeIn AND sarl.wMthCount = 3;

	--符合特批條件1
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y' AND wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock) WHERE wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
	)
	INSERT INTO #TempPitTranCapital
	(
	    AgentCodeIn,
		PitTranRID,
	    PitYear,
	    PitMonth,
	    RecType,
	    Amt,
		PlayType
	)
	SELECT pt.AgentCodeIn,pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType, SUM(ptc.Amt) AS Amt,
	       IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	FROM #sTmpAgentList stal
	INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = stal.wAgentCodeIn
	INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID
	INNER JOIN #sYearMthList syml ON syml.wYearMth = ptc.PitYear + ptc.PitMonth
	INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
	LEFT JOIN #TelebetTranAPlayBEX_Cal tttab ON tttab.AdmissionID = pt.AdmissionID
	WHERE  ptc.RecStatus = 'A' AND  syml.wMthCount < 3
	GROUP BY pt.AgentCodeIn,pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')

	;WITH cteCapitalLessThan300000 AS( --連續兩個月存在場次本金小於30萬的戶口
		SELECT stal.wAgentCodeIn,
		       syml.wYearMth
		FROM #sYearMthList syml
		INNER JOIN #sTmpAgentList stal ON 1 = 1
		LEFT  JOIN #TempPitTranCapital tptc ON tptc.AgentCodeIn = stal.wAgentCodeIn AND tptc.PitYear + tptc.PitMonth = syml.wYearMth AND tptc.RecType = 'CAPITAL'
		WHERE ISNULL(tptc.Amt,0) < 30 * @sBaseAmt AND syml.wMthCount <3
	),cteCapitalMoreThan300000	AS(
		SELECT stal.wAgentCodeIn,
		       syml.wYearMth
		FROM #sYearMthList syml
		INNER JOIN #sTmpAgentList stal ON 1 = 1
		INNER JOIN #TempPitTranCapital tptc ON tptc.AgentCodeIn = stal.wAgentCodeIn AND tptc.PitYear + tptc.PitMonth = syml.wYearMth AND tptc.RecType = 'CAPITAL'
		LEFT JOIN cteCapitalLessThan300000 lt ON lt.wAgentCodeIn = stal.wAgentCodeIn AND lt.wYearMth = syml.wYearMth
		WHERE lt.wAgentCodeIn IS NULL AND syml.wMthCount <3
	    GROUP BY stal.wAgentCodeIn,syml.wYearMth
	)
	INSERT INTO #sAgentCapitalMoreThan300000(wAgentCodeIn,wMthCount_ThisMonth,wMthCount_Pre1Month)
		SELECT stal.wAgentCodeIn, 
		       SUM(CASE WHEN syml.wMthCount = 0 THEN 1
					    WHEN syml.wMthCount = 1 THEN 1
					ELSE 0 END) AS wMthCount_ThisMonth,
			   SUM(CASE WHEN syml.wMthCount = 1 THEN 1
					    WHEN syml.wMthCount = 2 THEN 1
					ELSE 0 END) AS wMthCount_Pre1Month
		FROM #sYearMthList syml
		INNER JOIN #sTmpAgentList stal ON 1 = 1
		INNER JOIN cteCapitalMoreThan300000 mt ON mt.wAgentCodeIn = stal.wAgentCodeIn AND mt.wYearMth = syml.wYearMth
		WHERE syml.wMthCount <3
		GROUP BY stal.wAgentCodeIn

    UPDATE stal
	SET stal.wIsSpecialAccountTypeCond1_ThisMonth = IIF(ISNULL(adcmt.wMthCount_ThisMonth,0) = 2,'Y','N') ,
	    stal.wIsSpecialAccountTypeCond1_Pre1Month = IIF(ISNULL(adcmt.wMthCount_Pre1Month,0) = 2,'Y','N') 
		FROM #sTmpAgentList AS stal
		LEFT JOIN #sAgentCapitalMoreThan300000 AS adcmt ON adcmt.wAgentCodeIn = stal.wAgentCodeIn

    ;WITH cteSpecialAccountType AS(
		SELECT eaattv.wAgentCodeIn ,COUNT(eaattv.wRuleCheckType) AS SpecialAccountTypeCond1Count 
		FROM #sTmpAgentList AS  stal
		INNER JOIN  Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv  ON eaattv.wAgentCodeIn = stal.wAgentCodeIn
		WHERE eaattv.wRuleCheckType = 'TWO_MONTH_CAPITAL'
		GROUP BY eaattv.wAgentCodeIn,eaattv.wRuleCheckType
       ),cteAgentSpecialAccountTypeCond1 AS (
	     SELECT csat.wAgentCodeIn,eaat.wUpdDt,csat.SpecialAccountTypeCond1Count 
	     FROM  cteSpecialAccountType csat
	     OUTER APPLY( SELECT TOP 1 * FROM  Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv  WHERE  eaattv.wAgentCodeIn = csat.wAgentCodeIn  AND eaattv.wRuleCheckType = 'TWO_MONTH_CAPITAL' ORDER BY eaattv.wUpdDt DESC ) eaat
	   )
	     INSERT INTO #sAgentSpecialAccountTypeCond1 (wAgentCodeIn,wSpecialAccountTypeCond1LastDate,wSpecialAccountTypeCond1Count)
		  SELECT wAgentCodeIn,wUpdDt,SpecialAccountTypeCond1Count
		  FROM  cteAgentSpecialAccountTypeCond1 

    UPDATE stal
	SET stal.wSpecialAccountTypeCond1LastDate = aspat.wSpecialAccountTypeCond1LastDate ,
	    stal.wSpecialAccountTypeCond1Count = aspat.wSpecialAccountTypeCond1Count
		FROM #sTmpAgentList AS stal
		LEFT JOIN #sAgentSpecialAccountTypeCond1 AS aspat ON aspat.wAgentCodeIn = stal.wAgentCodeIn

	--累積下水
	--;With cteAllRollTran AS
	--(
	--	Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) 
	--	UNION ALL
	--	Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock)
	--  ),ctePitWinLoss AS (
	--		SELECT pt.AgentCodeIn, pt.RowID AS PitTranRID, wYearMth = ptc.PitYear + ptc.PitMonth,wMthCount = MAX(syml.wMthCount), ptc.RecType, SUM(ptc.Amt) AS Amt,
	--			   PlayType = IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	--		FROM #sTmpAgentList AS  sgl WITH(NOLOCK)
	--		INNER JOIN #sYearMthList syml ON  syml.wMthCount <= 3
	--		INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = sgl.wAgentCodeIn
	--		INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID AND ptc.PitYear + ptc.PitMonth = syml.wYearMth
	--		INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
	--		LEFT JOIN #TelebetTranAPlayBEX_Cal tttab ON tttab.AdmissionID = pt.AdmissionID
	--		WHERE   ptc.RecStatus = 'A' 
	--		GROUP BY pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	--	)
	INSERT INTO #sOrgPitTranCapital(AgentCodeIn, PitTranRID, wYearMth, wMthCount, RecType, Amt, PlayType)
		SELECT tptc.AgentCodeIn, tptc.PitTranRID, syml.wYearMth, syml.wMthCount, tptc.RecType, tptc.Amt, tptc.PlayType
	    FROM #TempPitTranCapital tptc
		LEFT JOIN #sYearMthList syml ON syml.wYearMth =tptc.PitYear + tptc.PitMonth

	--WinLoss
	;WITH cteWinLoss AS (
		SELECT sptc.AgentCodeIn,sptc.wYearMth,wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList WHERE wYearMth =sptc.wYearMth),
		WinLoss = SUM(ISNULL(IIF(sptc.RecType = 'LEAVE',1,-1) *sptc.Amt,0)) * -1
		FROM #sOrgPitTranCapital sptc
		 GROUP BY sptc.AgentCodeIn,sptc.wYearMth
		)
	INSERT INTO #sAgentWinLoss(wAgentCodeIn, wYearMth, wMthCount, wWinLossHKD)
		SELECT cw.AgentCodeIn, cw.wYearMth, cw.wMthCount, cw.WinLoss
		FROM cteWinLoss cw
		WHERE cw.WinLoss > 0 ;

    UPDATE stal
	SET stal.wWinLossHKD_ThisMonth =saws.wWinLossHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentWinLoss AS saws ON saws.wAgentCodeIn = stal.wAgentCodeIn AND saws.wMthCount = 0;

    UPDATE stal
	SET stal.wWinLossHKD_Pre1Month =saws.wWinLossHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentWinLoss AS saws ON saws.wAgentCodeIn = stal.wAgentCodeIn AND saws.wMthCount = 1;
    UPDATE stal
	SET stal.wWinLossHKD_Pre2Month =saws.wWinLossHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentWinLoss AS saws ON saws.wAgentCodeIn = stal.wAgentCodeIn AND saws.wMthCount = 2;
    --特批條件2日期

	--上年度累計下水
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) WHERE wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock) WHERE wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
	  ),ctePitWinLoss AS (
			SELECT pt.AgentCodeIn, pt.RowID AS PitTranRID, wYear = ptc.PitYear, ptc.RecType, SUM(ptc.Amt) AS Amt,
				   PlayType = IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
			FROM #sTmpAgentList AS  sgl WITH(NOLOCK)
			INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = sgl.wAgentCodeIn
			INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID  AND ptc.PitYear =  DateName(YEAR,GETDATE())-1
			INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
			LEFT JOIN #TelebetTranAPlayBEX_Cal tttab ON tttab.AdmissionID = pt.AdmissionID
			WHERE   ptc.RecStatus = 'A' 
			GROUP BY pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
		)
		INSERT INTO #sOrgPitTranCapitalLastYear(AgentCodeIn, PitTranRID, wYear, RecType, Amt, PlayType)
		SELECT pw.AgentCodeIn, pw.PitTranRID, pw.wYear,pw.RecType, pw.Amt, pw.PlayType
				FROM ctePitWinLoss pw;
	--WinLossLastYear
	;WITH cteWinLoss AS (
		SELECT sptcy.AgentCodeIn,sptcy.wYear,
		WinLoss = SUM(ISNULL(IIF(sptcy.RecType = 'LEAVE',1,-1) *sptcy.Amt,0)) * -1
		FROM #sOrgPitTranCapitalLastYear sptcy
		 GROUP BY sptcy.AgentCodeIn,sptcy.wYear
		)
	INSERT INTO #sAgentWinLossLastYear(wAgentCodeIn, wYear, wWinLossHKD)
		SELECT cw.AgentCodeIn, cw.wYear, cw.WinLoss
		FROM cteWinLoss cw
		WHERE cw.WinLoss > 0 ;

	UPDATE stal
	SET stal.wWinLossHKD_PreYear =saws.wWinLossHKD 
		FROM #sTmpAgentList AS stal
		INNER JOIN #sAgentWinLossLastYear AS saws ON saws.wAgentCodeIn = stal.wAgentCodeIn AND saws.wYear = DateName(YEAR,GETDATE())-1;
		
	----2020/11/17 BADDEBT Handle
	DECLARE @sAgentLabelData TABLE(
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20)
	);
 
	DECLARE @sNonBadDebtLst TABLE(
		wAgentCodeIn		VARCHAR(14)
	)
 
 
	INSERT INTO @sAgentLabelData ( wAgentCodeIn, wLabel)
	SELECT DISTINCT mae.wAgentCodeIn, 'BADDEBT'
	FROM RollsMary.dbo.mAgentExt AS mae
	INNER JOIN #sTmpAgentList stal ON stal.wAgentCodeIn = mae.wAgentCodeIn
	WHERE 
		ISNULL(mae.wCreditBlackList, 'N') = 'Y'
 
	INSERT INTO @sNonBadDebtLst	( wAgentCodeIn )		
	SELECT stal.wAgentCodeIn
	FROM #sTmpAgentList stal
	LEFT JOIN @sAgentLabelData ald
		ON ald.wAgentCodeIn = stal.wAgentCodeIn
		AND ald.wLabel = 'BADDEBT'
	WHERE 
		ald.wAgentCodeIn IS NULL
 
	----Handle IOU 100 Over
	DECLARE @sDayPassed TABLE(
		wAgentCodeIn		VARCHAR(14),
		wDayPassed			int
	)

	DECLARE @tmpDownLineAgent TABLE(
		wAgentCodeIn		VARCHAR(14),
		wLvlAgentCodeIn		VARCHAR(14)
	);

	DECLARE @sAgentOverdueLst TABLE(
		wAgentCodeIn		VARCHAR(14)
	)

	INSERT INTO @tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn)		
	SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
	FROM RollsMary.dbo.fnGetDirectCreditAccAgentList(IIF(@pAgentCodeIn = 'ALL','',@pAgentCodeIn), IIF(@pAgentCodeIn = 'ALL','Y','N'))  dcl
	INNER JOIN @sNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn

	INSERT INTO @sAgentOverdueLst ( wAgentCodeIn )		
	SELECT DISTINCT dla.wLvlAgentCodeIn
	FROM RollsMary.dbo.mAgentIOU iou
	INNER JOIN @tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
	AND iou.wOverdue = 'Y'
	AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)

	INSERT INTO @sDayPassed	( wAgentCodeIn, wDayPassed )
	SELECT 
		dla.wLvlAgentCodeIn,
		MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	FROM RollsMary.dbo.mAgentIOU iou	
	INNER JOIN @tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	INNER JOIN @sAgentOverdueLst saol
		ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
		AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
	GROUP BY 
		dla.wLvlAgentCodeIn

	INSERT INTO @sAgentLabelData ( wAgentCodeIn, wLabel)		
	SELECT wAgentCodeIn,
		'IOU_OVER100DAYS'
	FROM @sDayPassed
	WHERE wDayPassed >= 100	
	--Handle AgentStatus
	DECLARE @sAgentStatus TABLE(
		wAgentCodeIn VARCHAR(14),
		wGiftStatus VARCHAR(30),
		wServiceStatus VARCHAR(30)
	)
	----Get IOU 100 Over and Baddept
	;WITH cteAgent100DayLst AS (
	  SELECT wAgentCodeIn 
	        FROM  @sAgentLabelData 
			WHERE wLabel IN ( 'IOU_OVER100DAYS' ,'BADDEBT')
	  UNION ALL
	  SELECT  ma.wAgentCodeIn 
			FROM  RollsMary.dbo.mAgent ma 
			INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn 
				  AND  ISNULL(mae.wStopM,'') = 'Y'   
			WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')	
	)
	 INSERT INTO @sAgentStatus(wAgentCodeIn, wGiftStatus, wServiceStatus)
	 SELECT DISTINCT wAgentCodeIn, 'sys_FREEZE' AS wGiftStatus, 'sys_FREEZE' AS wServiceStatus FROM cteAgent100DayLst
	--Gift, Service DE/Freeze
	;WITH cteAgentStatus AS (
		SELECT mai.wAgentCodeIn, 
		MIN((CASE WHEN mai.wType IN ('FREEZE_GIFT','DE_FREEZE_GIFT') THEN 'Y' ELSE 'N' END)) AS wGiftStatus, 
		MIN((CASE WHEN mai.wType IN ('FREEZE_SERVICE','DE_FREEZE_SERVICE') THEN 'Y' ELSE 'N' END)) AS wServiceStatus
		FROM RollsMary.dbo.mAgentIdentity mai
		INNER JOIN #sTmpAgentList stal ON stal.wAgentCodeIn = mai.wAgentCodeIn
		INNER JOIN @sAgentStatus ags ON ags.wAgentCodeIn <> stal.wAgentCodeIn
		WHERE mai.wValue = 'Y'
		AND mai.wType IN ('FREEZE_GIFT', 'FREEZE_SERVICE', 'DE_FREEZE_GIFT', 'DE_FREEZE_SERVICE')
		GROUP BY mai.wAgentCodeIn
	)
	INSERT INTO @sAgentStatus(wAgentCodeIn, wGiftStatus, wServiceStatus)
	SELECT wAgentCodeIn, wGiftStatus, wServiceStatus FROM cteAgentStatus

	-- MD, VIP, MEM助理(主)
	DECLARE @sAgentFollow TABLE(
		wAgentCodeIn VARCHAR(14),
		wNameLst NVARCHAR(MAX),
		wCode VARCHAR(20)
	)

	DECLARE @sAgentFollowLst TABLE(
		wAgentCodeIn VARCHAR(14),
		wMdLst NVARCHAR(MAX),
		wVipLst NVARCHAR(MAX),
		wMemLst NVARCHAR(MAX)
	)
	
	INSERT INTO @sAgentFollow(wAgentCodeIn, wNameLst, wCode)
	SELECT maf.wAgentCodeIn, STRING_AGG(mu.wCName, ', ') AS wNameLst, mdept.wCode
	FROM RollsMary.dbo.mAgentFollow maf
	INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID
	INNER JOIN RollsMary.dbo.mDepartment mdept ON maf.wDeptRid = mdept.RowID
	INNER JOIN RollsMary.dbo.mUsr mu ON mafd.wUsrRid = mu.RowID
	INNER JOIN #sTmpAgentList stal ON stal.wAgentCodeIn = maf.wAgentCodeIn
	WHERE maf.wStatus = 'A'
	AND mafd.wStatus = 'A'
	AND mafd.wIsMainInCharge = 'Y'
	AND maf.wYearMth = ''
	AND mafd.wYearMth = ''
	AND mdept.wCode IN ('MEMBER', 'DEVELOP', 'HOUSEKEEPER')
	GROUP BY maf.wAgentCodeIn, mdept.wCode
	--Process Agent Follow Lst
	;WITH cteAgentFollowLst AS (
		SELECT wAgentCodeIn, 
		MAX(CASE WHEN (wCode = 'DEVELOP') THEN wNameLst ELSE '' END) AS wMdLst, 
		MAX(CASE WHEN (wCode = 'HOUSEKEEPER') THEN wNameLst ELSE '' END) AS wVipLst,
		MAX(CASE WHEN (wCode = 'MEMBER') THEN wNameLst ELSE '' END) AS wMemLst
		FROM @sAgentFollow
		GROUP BY wAgentCodeIn
	)
	INSERT INTO @sAgentFollowLst(wAgentCodeIn, wMdLst, wVipLst, wMemLst)
	SELECT wAgentCodeIn, wMdLst, wVipLst, wMemLst FROM cteAgentFollowLst
	-----------

	INSERT INTO #sTmpRtn
	(
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    AgentTypeName,
	    AccountTypeName,
	    MemberDate,
	    IsShare,
	    AccountSubTypeName,
	    LevelDate,
	    UpLvlAgentCode_Display,
	    IsAccounTypeHigherThanUpLvl,
	    IsDontContact,
	    DoNotDistrubList,
	    DoNotDistrubReason,
	    LangCName,
	    NationalityCName,
	    ProviceCName,
	    CityCName,
	    BirthDate,
	    PassptExpiry,
	    IsActivated,
	    HasAgentCard,
	    AuthCnt,
	    SubAgentCardCnt,
	    CrtCageCName,
	    CreateDate,
		CreateUserID,
	    MainCageCName,
	    ExpAutoTransfer,
	    HasCardExpWithin180Days,
	    HasCCRMExpWithin180Days,
	    ExpCredit,
	    HasMthInterest,
	    HighDepositAmt,
	    IsHighDeposit_5000,
	    IsHighDeposit_3000,
	    IsHighDeposit_1000,
	    IsNearlyDown,
	    ReceiveSMSDT,

		RollingAmtWithDownlineHKD_10K_ThisMonth,
		RollingAmtWithDownlineHKD_10K_Pre1Month,
		RollingAmtWithDownlineHKD_10K_Pre2Month,
		RollingDay_ThisMonth ,
		RollingDay_Pre1Month,
		RollingDay_Pre2Month,
		IOUOverDayWithDownline ,
		RollingAmtOnGameMaxHKD_10K_ThisMonth ,
		RollingAmtOnGameMaxHKD_10K_Pre1Month,
		RollingAmtOnGameMaxHKD_10K_Pre2Month,
		RollingAmtOnGameMaxHKD_10K_Pre3Month,
		RollingAmtHKD_10K_ThisMonth,
		RollingAmtHKD_10K_Pre1Month,
		RollingAmtHKD_10K_Pre2Month,
		RollingAmtHKD_10K_Pre3Month,
		IsSpecialAccountTypeCond1_ThisMonth,
		IsSpecialAccountTypeCond1_Pre1Month,
		SpecialAccountTypeCond1LastDate ,
		SpecialAccountTypeCond1Count,
		WinLossHKD_10K_ThisMonth,
		WinLossHKD_10K_Pre1Month,
		WinLossHKD_10K_Pre2Month,
		SpecialAccountTypeCond2LastDate ,
		SpecialAccountTypeCond2Count,
		WinLossHKD_10K_PreYear,

	    RelateAgentStr,
	    OtherAgentStr,
	    AgentTypeStr,

		AgentStatus,
		AgentSex,
		AgentGiftStatus,
		AgentServiceStatus,
		AgentFollowMD,
		AgentFollowVIP,
		AgentFollowMEM,

		AgentIsCF_INACTIVE,		--OP#42619 合資不活躍,
		AgentIsCF_NON_STANDARD  --OP#42619 合資不達標 
	)
	SELECT stal.wAgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display, --戶口
		   ma.wCName AS AgentCName, --姓名
		   mlu_1.wTitle AS AgentTypeName, --身份
		   mlu_2.wTitle AS AccountTypeName, --會籍
		   IIF(stal.wMemberDate ='2099-12-31' ,N'永久', stal.wMemberDate)AS MemberDate, --會籍日期 參考sp:[RollsMary].[spq].[GetAgentAccountTypeTranV2Lst]的wLevelDate desc，如果是2099-12-31代表永久, 顯示內容參考OP#34730
		   stal.wIsShare AS IsShare, --股東
		   CASE WHEN  CHARINDEX('-',mlu_3.wTitle) = 0 THEN '' ELSE RIGHT(mlu_3.wTitle, LEN(mlu_3.wTitle) - CHARINDEX('-',mlu_3.wTitle)) END AS AccountSubTypeName, --層級
		   stal.wLevelDate  AS LevelDate, --級別日期&時間, 參考sp:[RollsMary].[spq].[GetAgentAccountTypeTranV2Lst]的wMemberDate desc，如果是2099-12-31代表永久， 顯示內容參考OP#34730
		   stal.wUpLvlAgentCode_Display AS UpLvlAgentCode_Display,--上線
		   stal.wIsAccounTypeHigherThanUpLvl AS IsAccounTypeHigherThanUpLvl,--是否高級過上線
		   IIF(mai.wAgentCodeIn IS NULL,'N','Y') AS IsDontContact, --不打擾接觸
		   '' AS DoNotDistrubList,--會籍部不打擾名單，這個暫時還不確定，後面如果有界面可能要修改，有小小机会是mAgentExt的wDoNotDistrubList
		   '' AS DoNotDistrubReason, --會籍部不打擾原因
		   mal.wCName AS LangCName, --語言
		   mc.wCName AS NationalityCName, --國籍(地區)
		   mcdp.wCName AS ProviceCName, --省(直轄市)
		   mcdc.wCName AS CityCName, --市
		   ma.wBirthDate AS BirthDate, --出生日期
		   ma.wPassptExpiry AS PassptExpiry, --證件到期日
		   '' AS IsActivated,--已激活/未激活,查數易激活， 這個看code應該是call api 才可以得到結果的，BaseInfo.GetAgentMobileStatus，暫時空住先
		   stal.wHasAgentCard AS HasAgentCard, --是否已開會員卡
		   stal.wAuthCnt AS AuthCnt, --授權人數目
		   stal.wSubAgentCardCnt AS SubAgentCardCnt, --附属卡張數
		   mcg.wCName AS CrtCageCName, --開戶地點
		   ma.wCreateDate AS CreateDate, --開戶日期
		   mu.wUsrId AS CreateUserID  ,--開戶經手人員工號碼
		   stal.wMainCageCName AS MainCageCName, --主場館
		   stal.wExpAutoTransfer AS ExpAutoTransfer,--消費自動轉賬
		   stal.wHasCardExpWithin180Days AS HasCardExpWithin180Days, --180天內有卡消費
		   stal.wHasCCRMExpWithin180Days AS HasCCRMExpWithin180Days, --180天內有訂務消費
		   0 AS ExpCredit, --消費批額，功能暫時未處理
		   stal.wHasMthInterest AS HasMthInterest, --是否有月息
		   ISNULL(stal.wHighDepositAmt,0) AS HighDepositAmt, --存卡加月息總額
		   stal.wIsHighDeposit_5000 AS IsHighDeposit_5000, --大額5000
		   stal.wIsHighDeposit_3000 AS IsHighDeposit_3000, --大額3000
		   stal.wIsHighDeposit_1000 AS IsHighDeposit_1000, --大額1000
		   stal.wIsNearlyDown AS IsNearlyDown, --將降級
		   stal.wReceiveSMSDT AS ReceiveSMSDT, --收到SMS時間
		   stal.wRollingAmtWithDownlineHKD_ThisMonth/10000.0 AS RollingAmtWithDownlineHKD_10K_ThisMonth, --本月本戶連下線轉碼（萬）
		   stal.wRollingAmtWithDownlineHKD_Pre1Month/10000.0 AS RollingAmtWithDownlineHKD_10K_Pre1Month, --上月本戶連下線轉碼（萬）
		   stal.wRollingAmtWithDownlineHKD_Pre2Month/10000.0 AS RollingAmtWithDownlineHKD_10K_Pre2Month, --上上月本戶連下線轉碼（萬）
		   stal.wRollingDay_ThisMonth AS RollingDay_ThisMonth, --本戶本月轉碼日數
		   stal.wRollingDay_Pre1Month AS RollingDay_Pre1Month, --本戶上月轉碼日數
		   stal.wRollingDay_Pre2Month AS RollingDay_Pre2Month, --本戶上上月轉碼日數
		   stal.wIOUOverDayWithDownline AS IOUOverDayWithDownline, ----最長欠M天數 (現有的全線MARKER單最長欠M天數)
		   stal.wRollingAmtOnGameMaxHKD_ThisMonth/10000.0 AS RollingAmtOnGameMaxHKD_10K_ThisMonth, --本月單場最高轉碼（萬）
		   stal.wRollingAmtOnGameMaxHKD_Pre1Month/10000.0 AS RollingAmtOnGameMaxHKD_10K_Pre1Month, --上月單場最高轉碼（萬）
		   stal.wRollingAmtOnGameMaxHKD_Pre2Month/10000.0 AS RollingAmtOnGameMaxHKD_10K_Pre2Month, --上上月單場最高轉碼（萬）
		   stal.wRollingAmtOnGameMaxHKD_Pre3Month/10000.0 AS RollingAmtOnGameMaxHKD_10K_Pre3Month, --上上上月單場最高轉碼（萬）
		   stal.wRollingAmtHKD_ThisMonth/10000.0 AS RollingAmtHKD_10K_ThisMonth, --本月累計轉碼（萬）
		   stal.wRollingAmtHKD_Pre1Month/10000.0 AS RollingAmtHKD_10K_Pre1Month, --上月累計轉碼（萬）
		   stal.wRollingAmtHKD_Pre2Month/10000.0 AS RollingAmtHKD_10K_Pre2Month, --上上月累計轉碼（萬）
		   stal.wRollingAmtHKD_Pre3Month/10000.0 AS RollingAmtHKD_10K_Pre3Month, --上上上月累計轉碼（萬）
		   stal.wIsSpecialAccountTypeCond1_ThisMonth AS IsSpecialAccountTypeCond1_ThisMonth, --本月是否符合特批條件1
		   stal.wIsSpecialAccountTypeCond1_Pre1Month AS IsSpecialAccountTypeCond1_Pre1Month, --上月是否符合特批條件1 
		   stal.wSpecialAccountTypeCond1LastDate AS SpecialAccountTypeCond1LastDate, --最后一次特批條件1日期 
		   stal.wSpecialAccountTypeCond1Count AS SpecialAccountTypeCond1Count, --總特批條件1次數 
		   stal.wWinLossHKD_ThisMonth/10000.0 AS WinLossHKD_10K_ThisMonth, --本月累積下水（萬）
		   stal.wWinLossHKD_Pre1Month/10000.0 AS WinLossHKD_10K_Pre1Month, --上月累積下水（萬）
		   stal.wWinLossHKD_Pre2Month/10000.0 AS WinLossHKD_10K_Pre2Month, --上上月累積下水（萬）
		   stal.wSpecialAccountTypeCond2LastDate AS SpecialAccountTypeCond2LastDate, --最后一次特批條件2日期 ，待確認 暫時為空
		   stal.wSpecialAccountTypeCond2Count AS SpecialAccountTypeCond2Count, --總特批條件2次數   ，待確認 暫時為空
		   stal.wWinLossHKD_PreYear/10000.0 AS WinLossHKD_10K_PreYear, --上年度累計下水（萬）
		   stal.wRelateAgentStr AS RelateAgentStr, --相關戶口
		   stal.wOtherAgentStr AS OtherAgentStr, --其他戶口
		   stal.wAgentTypeStr AS AgentTypeStr, --基本會籍類別

		   ma.wStatus AS AgentStatus,
		   ma.wSex AS AgentSex,
		   ags.wGiftStatus AS AgentGiftStatus,
		   ags.wServiceStatus AS AgentServiceStatus,
		   afl.wMdLst AS AgentFollowMD,
		   afl.wVipLst AS AgentFollowVIP,
		   afl.wMemLst AS AgentFollowMEM,

		   ISNULL(mi1.wValue,'N')  AS AgentIsCF_INACTIVE,		--OP#42619,會籍部報表新增欄位-合資不活躍
		   ISNULL(mi2.wValue,'N')  AS AgentIsCF_NON_STANDARD	--OP#42619,會籍部報表新增欄位-合資不達標 
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteAgentShare cas ON cas.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #sTmpAgentIdentity mai  ON mai.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteAgentCard cac ON cac.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteAuth ca ON ca.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteSubAgentCard csac ON csac.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteRollTran crt ON crt.wAgentCodeIn = ma.wAgentCodeIn AND crt.wRowNum = 1
	--LEFT JOIN cteCardExpTran ccet ON ccet.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteCCRMExpTran cccet ON cccet.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteMthInterest cmi ON cmi.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCage mcg ON mcg.wCageCodeIn = ma.wCageCodeIn
	--LEFT JOIN RollsMary.dbo.mCage mcgrt ON mcgrt.wCageCodeIn = crt.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mCountry mc ON mc.wCountryCode = ma.wNationality
	LEFT JOIN RollsMary.dbo.mCountryDtl mcdp ON mcdp.wCountryDtlCode = mae.wProvinceCode 
	LEFT JOIN RollsMary.dbo.mCountryDtl mcdc ON mcdc.wCountryDtlCode = mae.wCityCode
	LEFT JOIN RollsMary.dbo.mAgentLang mal ON mal.wLangCode = ma.wLang1
	LEFT JOIN #sTmpLookUp mlu_1 ON mlu_1.wType = 'AGENTTYPE' AND mlu_1.wCode = ma.wAgentType
	LEFT JOIN #sTmpLookUp mlu_2 ON mlu_2.wType = 'AGENT_ACCT_CADE' AND mlu_2.wCode = LEFT(ma.wAccountType,1)
	LEFT JOIN #sTmpLookUp mlu_3 ON mlu_3.wType  = 'AGENT_ACCT_TYPE' AND mlu_3.wCode = ma.wAccountType
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ma.wCrtby 
	LEFT JOIN @sAgentStatus ags ON ags.wAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN @sAgentFollowLst afl ON afl.wAgentCodeIn = stal.wAgentCodeIn
	LEFT JOIN  RollsMary.dbo.mAgentIdentity mi1 ON ma.wAgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'CF_INACTIVE'
	LEFT JOIN  RollsMary.dbo.mAgentIdentity mi2 ON ma.wAgentCodeIn = mi2.wAgentCodeIn AND mi2.wType = 'CF_NON_STANDARD'

	PRINT(CONCAT('iii',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	SELECT *
	FROM #sTmpRtn

	PRINT(CONCAT('zzz',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

	IF OBJECT_ID('tempdb..#sTmpRtn') IS NOT NULL
		DROP TABLE #sTmpRtn
	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate
	IF OBJECT_ID('tempdb..#sTmpRelateAgent') IS NOT NULL
		DROP TABLE #sTmpRelateAgent
	IF OBJECT_ID('tempdb..#sTmpAllDownLineAgent') IS NOT NULL
		DROP TABLE #sTmpAllDownLineAgent
	IF OBJECT_ID('tempdb..#sTmpAgentIdentity') IS NOT NULL
		DROP TABLE #sTmpAgentIdentity
	IF OBJECT_ID('tempdb..#sTmpLookUp') IS NOT NULL
		DROP TABLE #sTmpLookUp
	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList;
	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;
	IF OBJECT_ID('tempdb..#sAgentRollingList') IS NOT NULL
		DROP TABLE #sAgentRollingList;
	IF OBJECT_ID('tempdb..#sAgentRollingWithDownlineList') IS NOT NULL
		DROP TABLE #sAgentRollingWithDownlineList;
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX_Cal') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX_Cal;
	IF OBJECT_ID('tempdb..#sAgentRollTranOneGame') IS NOT NULL
		DROP TABLE #sAgentRollTranOneGame;
	IF OBJECT_ID('tempdb..#sOrgRollingOneGame') IS NOT NULL
		DROP TABLE #sOrgRollingOneGame;
	IF OBJECT_ID('tempdb..#sOrgPitTranCapital') IS NOT NULL
		DROP TABLE #sOrgPitTranCapital
	IF OBJECT_ID('tempdb..#sAgentWinLoss') IS NOT NULL
		DROP TABLE #sAgentWinLoss;
	IF OBJECT_ID('tempdb..#sOrgPitTranCapitalLastYear') IS NOT NULL
		DROP TABLE #sOrgPitTranCapitalLastYear
	IF OBJECT_ID('tempdb..#sAgentWinLossLastYear') IS NOT NULL
		DROP TABLE #sAgentWinLossLastYear;
	IF OBJECT_ID('tempdb..#sAgentMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sAgentMarkerDownLineAgent;
	IF OBJECT_ID('tempdb..#sAgentNonBadDebtLst') IS NOT NULL
		DROP TABLE #sAgentNonBadDebtLst;
	IF OBJECT_ID('tempdb..#sAgentIOUOverDayLst') IS NOT NULL
		DROP TABLE #sAgentIOUOverDayLst;
	IF OBJECT_ID('tempdb..#sAgentRollingDayList') IS NOT NULL
		DROP TABLE #sAgentRollingDayList;
	IF OBJECT_ID('tempdb..#TempPitTranCapital') IS NOT NULL
		DROP TABLE #TempPitTranCapital;
	IF OBJECT_ID('tempdb..#sAgentCapitalMoreThan300000') IS NOT NULL
		DROP TABLE #sAgentCapitalMoreThan300000;
	IF OBJECT_ID('tempdb..#sAgentSpecialAccountTypeCond1') IS NOT NULL
		DROP TABLE #sAgentSpecialAccountTypeCond1;
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
    IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal;
END;

GO
