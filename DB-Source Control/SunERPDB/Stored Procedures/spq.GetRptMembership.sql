SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMembership] (
    /*	
	  2019-10-11,OP#28419 (新會籍) 會籍部報表(report)
	  2019-11-28 OP#34846,OP#32175, 取最後等級用新錶SUNERP.dbo.AgentAccType
	  2020-02-06 OP#36675,轉碼排除 program下水
	  2020-02-13 OP#36096 [新會籍] 澳洲場館的負轉碼數不計算在會籍

	  Remark：公司戶口，外團戶口。。等是參考sp：[RollsMary].[spq].[GetAgentTypeLabelElite]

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
		LevelDate NVARCHAR(30), --級別日期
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
		RelateAgentStr NVARCHAR(MAX), --相關戶口
		OtherAgentStr NVARCHAR(MAX), --其他戶口
		AgentTypeStr NVARCHAR(MAX) --基本會籍類別
	)

	/*
		SELECT *
		FROM @sRtn
	*/
	
	CREATE TABLE #sTmpRtn(
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30), --戶口
		AgentCName NVARCHAR(50), --姓名
		AgentTypeName NVARCHAR(50), --身份
		AccountTypeName NVARCHAR(50), --會籍
		MemberDate NVARCHAR(30), --會籍日期
		IsShare NVARCHAR(1) NOT NULL, --股東
		AccountSubTypeName NVARCHAR(50), --層級
		LevelDate NVARCHAR(30), --級別日期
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
		RelateAgentStr NVARCHAR(MAX), --相關戶口
		OtherAgentStr NVARCHAR(MAX), --其他戶口
		AgentTypeStr NVARCHAR(MAX) --基本會籍類別
	)

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBaseAmt NUMERIC(18,4) = 10000,
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sYearMthBeforeSixM VARCHAR(6),
			@sYearMthBeforeOneYear VARCHAR(6),
			@sCageYear VARCHAR(4),
			@sCageMonth VARCHAR(2),
			@sCageYearMth VARCHAR(6)

	SET @sCageYear = DATEPART(YEAR ,@sNow) --參考sp: [SUNERP].[apiGet].[SUN_GetAgentChipTranList]
	SET @sCageMonth = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH,@sNow)),2) --參考sp: [SUNERP].[apiGet].[SUN_GetAgentChipTranList]

	SET @sYearMthBeforeSixM = CONVERT(VARCHAR(6),DATEADD(MONTH,-6,@sNow),112) --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]
    SET @sYearMthBeforeOneYear = CONVERT(VARCHAR(6),DATEADD(MONTH,-12,@sNow),112) --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]

	SET @sDateTime = CONVERT(VARCHAR(4),YEAR(@sNow)+ '0101') --參考sp: [RollsMary].[spq].[GetAgentTypeLabelElite]
	EXEC RollsMary.spq.GetUseArch @pTable = 'eRollTran',       -- varchar(50)
								  @pDateTime = @sDateTime,  -- varchar(20)
								  @pUseArch =  @sUseArcheRollTran OUTPUT; 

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
		wLevelDate NVARCHAR(30),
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
		wRelateAgentStr NVARCHAR(MAX), --相關戶口
		wOtherAgentStr NVARCHAR(MAX), --其他戶口
		wAgentTypeStr NVARCHAR(MAX) --基本會籍類別
	)

	CREATE INDEX index_AgentCodeIn ON #sTmpAgentList(wAgentCodeIn)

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
	)
	INSERT INTO #sTmpAgentList
	(
	    wAgentCodeIn,
		wAgentType,
		wCName,
		wIDNo,
		wBirthDate,
		wAccountType,
		wUpLvlAgentCodeIn,

		wHasAgentCard,
		wAuthCnt,
		wSubAgentCardCnt,
		wMainCageCName,
		wMemberDate,
		wIsShare,
		wLevelDate,
		wUpLvlAgentCode_Display,
		wIsAccounTypeHigherThanUpLvl,
		wExpAutoTransfer,
		wHasCardExpWithin180Days,
		wHasCCRMExpWithin180Days,
		wHasMthInterest,
		wHighDepositAmt,
	    wIsHighDeposit_5000,
	    wIsHighDeposit_3000,
	    wIsHighDeposit_1000,
	    wIsNearlyDown,
	    wReceiveSMSDT,

	    wIsAgentType_Company,
	    wIsAgentType_Oversea,
	    wIsAgentType_Sleep_A,
	    wIsAgentType_Sleep_G,
	    wIsAgentType_Notype,
	    wIsAgentType_New,
	    wIsAgentType_Transfer,
	    wIsAgentType_Expense,

		wRelateAgentStr,
		wOtherAgentStr,
		wAgentTypeStr
	)
	SELECT ma.wAgentCodeIn,
		   ma.wAgentType,
		   ma.wCName,
		   ma.wIDNo,
		   ma.wBirthDate,
		   ma.wAccountType,
		   ma.wUpLvlAgentCodeIn,

		   N'否',
		   0,
		   0,
		   N'',
		   N'',
		   N'否',
		   N'',
		   N'',
		   'N',
		   IIF(ma.wExpAutoTransfer = 'Y',N'是',N'否'),
		   'N',
		   'N',
		   'N',
		   cabhd.wHighDepositAmt,
		   IIF(cabhd.wHighDepositAmt >= 5000 * @sBaseAmt,'Y','N') AS wIsHighDeposit_5000, --大額5000
		   IIF(cabhd.wHighDepositAmt >= 3000 * @sBaseAmt AND cabhd.wHighDepositAmt < 5000 * @sBaseAmt,'Y','N') AS wIsHighDeposit_3000, --大額3000
		   IIF(cabhd.wHighDepositAmt >= 1000 * @sBaseAmt AND cabhd.wHighDepositAmt < 3000 * @sBaseAmt,'Y','N') AS wIsHighDeposit_1000, --大額1000
		   IIF(caatsd.wNearlyDownCnt > 0,'Y','N') AS wIsNearlyDown, --將降級
		   caatsd.wReceiveSMSDT, --收到SMS時間
		   'N',
		   'N',
		   'N',
		   'N',
		   'N',
		   'N',
		   'N',
		   'N',
		   N'',
		   N'',
		   N''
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
		  ma.wType = 'AGENT'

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
	WHERE ma.wLineGrp IN ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P') OR
			ma.wViewGrp IN ('RR','F','Q','V','OJ','U','ZCD',N'外OW','P')

	PRINT(CONCAT('222',CONVERT(VARCHAR(100),dbo.fnUTC8Now())))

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
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y' AND wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wChipCode FROM RollsMary.dbo.eRollTran WITH (NOLOCK) WHERE wProgramCentreRID IS NULL  --2020-02-06 OP#36675,轉碼排除 program下水
	),cteAllRollTranDtl AS(
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn,wSetType,wRolling FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK)
		WHERE @sUseArcheRollTran = 'Y' 
		UNION ALL
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode,wRollDateTime,wDate, wYear, wMonth, wAgentCodeIn,wSetType,wRolling FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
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
		WHERE ect.wStoreType = 'STORE_C' AND 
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
	SET stal.wMemberDate = IIF(aat.MemberDate IS NULL OR stal.wAccountType = 'S01','',IIF(aat.MemberDate = '2099-12-31',N'永久',FORMAT(aat.MemberDate ,'yyyy-MM-dd'))),
		stal.wLevelDate = IIF(aat.LevelDate IS NULL OR stal.wAccountType IN ('NO1','G01','A01','S01'),'',IIF(aat.LevelDate = '2099-12-31',N'永久',FORMAT(aat.LevelDate ,'yyyy-MM-dd')))
	FROM #sTmpAgentList stal
	--INNER JOIN cteAgentAccountTypeTranV2 caatt ON caatt.wAgentCodeIn = stal.wAgentCodeIn AND caatt.wRowNum = 1
	INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = stal.wAgentCodeIn  --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType
	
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
	    RelateAgentStr,
	    OtherAgentStr,
	    AgentTypeStr
	)
	SELECT stal.wAgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display, --戶口
		   ma.wCName AS AgentCName, --姓名
		   mlu_1.wTitle AS AgentTypeName, --身份
		   mlu_2.wTitle AS AccountTypeName, --會籍
		   stal.wMemberDate AS MemberDate, --會籍日期 參考sp:[RollsMary].[spq].[GetAgentAccountTypeTranV2Lst]的wLevelDate desc，如果是2099-12-31代表永久, 顯示內容參考OP#34730
		   stal.wIsShare AS IsShare, --股東
		   CASE WHEN  CHARINDEX('-',mlu_3.wTitle) = 0 THEN '' ELSE RIGHT(mlu_3.wTitle, LEN(mlu_3.wTitle) - CHARINDEX('-',mlu_3.wTitle)) END AS AccountSubTypeName, --層級
		   stal.wLevelDate AS LevelDate, --級別日期, 參考sp:[RollsMary].[spq].[GetAgentAccountTypeTranV2Lst]的wMemberDate desc，如果是2099-12-31代表永久， 顯示內容參考OP#34730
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
		   stal.wRelateAgentStr AS RelateAgentStr, --相關戶口
		   stal.wOtherAgentStr AS OtherAgentStr, --其他戶口
		   stal.wAgentTypeStr AS AgentTypeStr --基本會籍類別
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
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
	IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal;
END;

GO
