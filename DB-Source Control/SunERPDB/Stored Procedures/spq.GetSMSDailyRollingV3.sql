SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDailyRollingV3]
	/*
		每日集團轉碼報表3.0 -"ROLLINGDAILY_V3"
		2019-10-24_15:50:43 更新 [spa].[CalAgentAccountTypeUpDownV4] 返回Value
		2019-10-29_10:00:00 fix 字段取值
		2019-10-29, [CalAgentAccountTypeUpDownV4] 加字段
		2019-11-02_15:28:04 不Recal AgentBal
		2019-11-18, OP#35135,SMS分升級版和保持版
		2019-11-28 OP#34846,OP#32175 取最後等級用新錶SUNERP.dbo.AgentAccType
		2019-12-17 加上是否有MD主跟進人，如果沒有的話，不需要發給GROUPID:=bw6d3
		2019-12-19 R#67377，OP#35507, [新會籍] 停止發送會籍SMS （不發給Agent）
		2020-02-05 OP#36675,轉碼排除 program下水
		2020-02-07 OP#36096 [新會籍] 澳洲場館的負轉碼數不計算在會籍

		EXEC [spq].[GetSMSDailyRollingV3] '1000010180','mac01','2019-04-25'
	*/

	@pAgentCodeIn VARCHAR(14),
	@pLocationGrp VARCHAR(15),
	@pDate DATETIME
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @sDefaultMainCompNo INT,
	        @sDefaultMainCageCodeIn varchar(14),
	        @sYearMth AS VARCHAR(6),
	        --@sSettleYearMth AS VARCHAR(6),
	        @sDate DATE = CAST(@pDate AS DATE),
	        @sExclusiveAssistantCName NVARCHAR(MAX),
			@sHasDownLvl VARCHAR(1) = 'N',
			@sLevelYearMth VARCHAR(6) = '',
			@sNow DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
			@sIsMDMainFollow VARCHAR(1) = 'N'

	DECLARE @sRtnTable TABLE (
		CurrDate DateTime,
		--SettleYearMth VARCHAR(6),
		AgentCodeIn VARCHAR(14),
		AgentCode NVARCHAR(40),
		AgentCName NVARCHAR(50),
		AccountType VARCHAR(10),

		-- 轉碼數
		MonthlyRollAmt_HKD NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_CNY NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_PHP NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_AUD NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_KRW NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_TWD NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_USD NUMERIC(22, 4) NOT NULL,
		MonthlyRollAmt_SUM NUMERIC(22, 4) NOT NULL,

		--條件
		NeedRollingAmtHKD_OneGame_ToNextGade NUMERIC(18,4) NOT NULL, --單場轉碼達等值港幣[XXX萬]，即晉升
		MoreRollingAmtHKD_ToNextGade NUMERIC(18,4) NOT NULL, --月結前多轉碼達等值港幣[XXX萬]，即晉升
		ThisGameMoreRollingAmtHKD_ToNextGade NUMERIC(18,4) NOT NULL, --本場多轉碼達等值港幣[XXX萬]，即晉升
		NeedRollingAmtHKD_OneGame_ToKeepGade NUMERIC(18,4) NOT NULL, --單場轉碼達等值港幣[XXX萬]，便能保持
		MoreRollingAmtHKD_ToKeepGade NUMERIC(18,4) NOT NULL, --月結前需多轉碼等值港幣[XXX萬]， 便能保持
		ExclusiveAssistantCName NVARCHAR(MAX), --專屬助理
		ExclusiveAssistantTel VARCHAR(20), --專屬電話
		HasDownLvl VARCHAR(1) NOT NULL, --是否有下線 'Y ' 'N'
		IsUpType  VARCHAR(1) NOT NULL,   --是否升級版  'Y' 發送升級版sms,'N'發送保持版SMS
		IsMDMainFollow VARCHAR(1) NOT NULL, --是否有MD主跟進人，如果沒有的話，不需要發給GROUPID:=bw6d3
		IsSendAgent VARCHAR(1) NOT NULL --是否發給Agent
	)
	--select * from @sRtnTable return

	CREATE TABLE #sRollSum (		
		wAgentCodeIn VARCHAR(14),		
		wMonthlyRollAmt_HKD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_CNY NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_PHP NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_AUD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_KRW NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_TWD NUMERIC(22, 4) DEFAULT(0),
		wMonthlyRollAmt_USD NUMERIC(22, 4) DEFAULT(0)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sAgentAccountTypeUpDown(
		wRowIndex INT , --用於查回自己方便一些
		wAgentCodeIn VARCHAR(14),
		wDate	   DATE, --當前的日期
		wAgentType  VARCHAR(15),
		wRuleGroup VARCHAR(14),--GAMBLER/AGENT/SHARE
		wYearMth  VARCHAR(6),--當前的年月, wAccountType_Snapshot會用這個Check			
		wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新
		wIsNeedUpDown VARCHAR(1),--Y/N 需要升降級
		wIsNeedRefreshDate VARCHAR(1),----Y/N 需要更新日期
		wRuleCheckType_Cal VARCHAR(50),--中的Rule
		wYearMth_Cal  VARCHAR(6),--中Rule的年月
		wAccountType_Org VARCHAR(10),--AccountType, 當前的
		wAccountType_Cal VARCHAR(10),--AccountType,實時算的, 不考慮過期問題, 未過期的, 降級的, 同時會顯示爲階級的.
		wAccountType_New VARCHAR(10), --AccountType,新的, 加上過期處理, 未過期的, 不變.
		wRollingAmtHKD_Month  NUMERIC(18,4), --月結的轉碼
		wRollingAmtHKD_OneGame NUMERIC(18,4), --單場的轉碼
		wRollingDay  INT,--轉碼天數(用於代理)
		wIOUOverDay	 INT, --欠M天數(用於股東)			
		wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
		wRollingAmtHKD_OneGame_In_Cal NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
		wRollingDay_In_Cal  INT,--中的Rule層級需要的--轉碼天數(用於代理)
		wIOUOverDay_In_Cal	 INT, --中的Rule層級需要的--欠M天數(用於股東)
		wMemberDate_Org DATETIME2(7),--會籍日期, 當前的
		wMemberDate_Cal DATETIME2(7),--會籍日期, 實時算的
		wMemberDate_New DATETIME2(7),----會籍日期, 新的
		wLevelDate_Org DATETIME2(7),---層級日期,當前的
		wLevelDate_Cal DATETIME2(7),---層級日期,實時算的
		wLevelDate_New DATETIME2(7), --層級日期,新的
		wAccountTypeGroup_Org VARCHAR(1), ---舊的AccountType的第一個字母  N/A/S
		wAccountTypeGroup_AgentType VARCHAR(1),--現在的身份 G/A/S
		wAccountTypeGroup_Cal VARCHAR(1), ---計算的AccountType的第一個字母  N/A/S
		wAccountTypeGroup_New VARCHAR(1), ---新的AccountType的第一個字母  N/A/S
		wRuleGade_Org INT,--舊的級別Gade
		wRuleGade_Cal INT,--計算的級別Gade
		wRuleGade_New INT,--新的級別Gade(加上過期)
		wComingDegradeDay  INT,--多少天後會降級(未達到維持層級,計算還有多少天會過期)
		wNeedRollingAmtHKD_OneGame_ToNextGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，即晉升 200萬
		wMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --月結前多轉碼達等值港幣[XXX萬]，即晉升  3000萬
		wThisGameMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --本場轉碼達等值港幣[XXX萬]，即晉升(wNeedRollingAmtHKD_OneGame_ToNextGade &  wThisGameMoreRollingAmtHKD_ToNextGade取最小)
		wNeedRollingAmtHKD_OneGame_ToKeepGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，便能保持
		wMoreRollingAmtHKD_ToKeepGade NUMERIC(18,4), --月結前需多轉碼等值港幣[XXX萬]， 便能保持
		wNewRuleRid BIGINT, --中的Rule
		wYearMth_CheckIn VARCHAR(6) --CheckIn的月份,CheckIn後會籍日
	);

	--B數要算的公司（只計菲律賓+西港再除以2）
	CREATE TABLE #sBPlayCompList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	DECLARE @sOtherLineGrp TABLE(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO @sOtherLineGrp
	(
		wLineGrp
	)
	SELECT wLineGrp
	FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()

	SET @sDefaultMainCompNo = RollsMary.dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM RollsMary.dbo.mCage WHERE wCompNo = @sDefaultMainCompNo and wCageCode ='001'

	--B數（只計菲律賓+西港再除以2）
	INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
	SELECT mc.wCompNo,mc.wCageCodeIn		
	FROM RollsMary.dbo.mCage AS mc 
	INNER JOIN RollsMary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
	WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND 
	       c.wStatus = 'A' AND 
		   c.wNotForRolling = 0 AND 
		   mc.wStatus = 'A';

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
	CREATE TABLE #TelebetTranAPlayBEX_Cal
	(
		AdmissionID BIGINT
	)
	INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0;

	-- Get Month Period
	SET @sYearMth = CONVERT(VARCHAR(6), @sNow, 112) --用當前日期拿轉碼是特別要求，月底拿的還是本月的轉碼，不用賬房月份

	;WITH cteRoll AS(
		SELECT ma.wAgentCodeIn,
			   mabrm.wCurrCode,
			   SUM(ISNULL(mabrm.wRollingAPlay_WithoutInstant, 0) - ISNULL(mabrm.wProgramRollingAPlay,0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,(mabrm.wRollingBPlay_WithoutInstant-mabrm.wProgramRollingBPlay) / 2, 0), 0)) AS wMonthlyRollAmt -- 2020-02-05 OP#36675,轉碼排除 program下水
		FROM RollsMary.dbo.mAgent ma
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn  AND mal.wExpireYearMth = ''
		INNER JOIN RollsMary.dbo.mAgentBalRollingMonth mabrm ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
		LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
		LEFT JOIN  #sAustCompList_Cal sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn  --先排除澳洲場館
		WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
			  (LEFT(ma.wAccountType,'1') <> 'G' OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn) AND --玩家只需要計算本戶的
			  mabrm.wYearMth = @sYearMth  AND sacl.wCageCodeIn IS NULL
		GROUP BY ma.wAgentCodeIn,mabrm.wCurrCode
	),cteAllRollTran AS (
		SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
			wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
		FROM Rollsmary.dbo.eRollTran AS ert
		LEFT JOIN #TelebetTranAPlayBEX_Cal AS ttapb ON wTelbSessionID = ttapb.AdmissionID
		WHERE ert.wProgramCentreRID IS NULL
	 ),cteRolling AS (
	    SELECT wAgentCodeIn, wCurrCode, SUM(wMonthlyRollAmt) AS wMonthlyRollAmt FROM (
			SELECT wAgentCodeIn, wCurrCode, wMonthlyRollAmt FROM cteRoll
		  UNION ALL 
			 --加澳洲場館非負轉碼
			SELECT rt.wAgentCodeIn, ertd.wCurrCode, wMonthlyRollAmt = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling) ELSE 0 END)
			FROM Rollsmary.dbo.eRollTranDtl AS ertd 
			INNER JOIN cteAllRollTran rt ON ertd.wTranNo = rt.wTranNo 
			INNER JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
			INNER JOIN Rollsmary.dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = ertd.wPeriodCodeIn
			WHERE ertd.wAgentCodeIn = @pAgentCodeIn AND (sp.wYear + sp.wMonth) = @sYearMth AND
				NOT(ISNULL(ertd.wSetType,'') = 'KEY' AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		) d GROUP BY wAgentCodeIn, wCurrCode
	 )
	INSERT INTO #sRollSum (
		wAgentCodeIn,
		wMonthlyRollAmt_HKD,
		wMonthlyRollAmt_CNY,
		wMonthlyRollAmt_PHP,
		wMonthlyRollAmt_AUD,
		wMonthlyRollAmt_KRW,
		wMonthlyRollAmt_TWD,
		wMonthlyRollAmt_USD
	)
	SELECT 
		cr.wAgentCodeIn,
		SUM(CASE WHEN cr.wCurrCode = 'HKD' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_HKD,
		SUM(CASE WHEN cr.wCurrCode = 'CNY' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_CNY,
		SUM(CASE WHEN cr.wCurrCode = 'PHP' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_PHP,
		SUM(CASE WHEN cr.wCurrCode = 'AUD' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_AUD,
		SUM(CASE WHEN cr.wCurrCode = 'KRW' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_KRW,
		SUM(CASE WHEN cr.wCurrCode = 'TWD' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_TWD,
		SUM(CASE WHEN cr.wCurrCode = 'USD' THEN ISNULL(cr.wMonthlyRollAmt, 0) ELSE 0 END) AS wMonthlyRollAmt_USD
	FROM cteRolling cr
	GROUP BY cr.wAgentCodeIn

	--要拿最新的身份和轉碼，所以@pDate傳NULL
	INSERT INTO #sAgentAccountTypeUpDown (wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, 
			wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
	EXEC RollsMary.spa.CalAgentAccountTypeUpDownV4 @pAgentCodeIn, NULL, N'{"ReturnAgentLimitParamIn":"Y","IsRecalAgentBal":"N"}' ; 

	IF EXISTS(SELECT mal.wLvlAgentCodeIn 
			  FROM RollsMary.dbo.mAgentLevel mal  
		      WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND 
				    mal.wExpireYearMth = '' AND 
					mal.wAgentCodeIn <> mal.wLvlAgentCodeIn)
	BEGIN
		SET @sHasDownLvl = 'Y'
	END
	 

	--2019-11-04 OP#34987，[新會籍] SMS 內的助理電話優化，只会有一个戶口的
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT ROW_NUMBER() OVER(ORDER BY wDept) AS RowNum ,CONCAT('<wtxtDeptName_' + md.wCode + '>',' - ',mt.wName,' - ',mu.wCName,N'(主):',mu.wPrivateTel) AS ExclusiveAssistantCName
		FROM RollsMary.dbo.mAgentFollow maf WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept IN ('DEVELOP','HOUSEKEEPER') AND
			  mafd.wIsMainInCharge = 'Y' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = '' AND
			  maf.wAgentCodeIn = @pAgentCodeIn
	)
	SELECT @sExclusiveAssistantCName = CONCAT(@sExclusiveAssistantCName,',',caf.ExclusiveAssistantCName)
	FROM cteAgentFollow caf
	ORDER BY caf.RowNum

	SET @sExclusiveAssistantCName = STUFF(@sExclusiveAssistantCName,1,1,'')

	IF CHARINDEX('<wtxtDeptName_DEVELOP>',@sExclusiveAssistantCName) > 0
	BEGIN
		SET @sIsMDMainFollow = 'Y'
	END

    --SELECT TOP 1 @sLevelYearMth = CONVERT(VARCHAR(6),wLevelDate,112) FROM RollsMary.[dbo].[eAgentAccountTypeTranV2] WHERE wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC
	SELECT @sLevelYearMth = CONVERT(VARCHAR(6),LevelDate,112) FROM SUNERP.dbo.AgentAccType WHERE AgentCodeIn = @pAgentCodeIn --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType

	;WITH cteSpecialAgentList AS(
		--ZU88,AM1,ZZZZZK1的所有下線不發，本戶要發
		SELECT mal.wAgentCodeIn
		FROM Rollsmary.dbo.mAgentLevel mal
		WHERE mal.wLvlAgentCodeIn IN ('4000029818','1000010278','9500031063') AND 
			  mal.wExpireYearMth = '' AND
			  mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
		GROUP BY mal.wAgentCodeIn
	)
	INSERT INTO @sRtnTable
	(
	    CurrDate,
	    AgentCodeIn,
	    AgentCode,
		AgentCName,
	    AccountType,
	    MonthlyRollAmt_HKD,
	    MonthlyRollAmt_CNY,
	    MonthlyRollAmt_PHP,
	    MonthlyRollAmt_AUD,
	    MonthlyRollAmt_KRW,
	    MonthlyRollAmt_TWD,
	    MonthlyRollAmt_USD,
	    MonthlyRollAmt_SUM,
	    NeedRollingAmtHKD_OneGame_ToNextGade,
	    MoreRollingAmtHKD_ToNextGade,
	    ThisGameMoreRollingAmtHKD_ToNextGade,
	    NeedRollingAmtHKD_OneGame_ToKeepGade,
	    MoreRollingAmtHKD_ToKeepGade,
	    ExclusiveAssistantCName,
	    ExclusiveAssistantTel,
	    HasDownLvl,
	    IsUpType,
	    IsMDMainFollow,
		IsSendAgent
	)
	SELECT @sDate as CurrDate,
		--@sSettleYearMth AS SettleYearMth, --暫時沒用
		ma.wAgentCodeIn AS AgentCodeIn, 
		ma.wAgentCode AS AgentCode,
		ma.wCName AS AgentCName,
		ma.wAccountType AS AccountType,
		ISNULL(rs.wMonthlyRollAmt_HKD,0) AS MonthlyRollAmt_HKD,
		ISNULL(rs.wMonthlyRollAmt_CNY,0) AS MonthlyRollAmt_CNY,
		ISNULL(rs.wMonthlyRollAmt_PHP,0) AS MonthlyRollAmt_PHP,
		ISNULL(rs.wMonthlyRollAmt_AUD,0) AS MonthlyRollAmt_AUD,
		ISNULL(rs.wMonthlyRollAmt_KRW,0) AS MonthlyRollAmt_KRW,
		ISNULL(rs.wMonthlyRollAmt_TWD,0) AS MonthlyRollAmt_TWD,
		ISNULL(rs.wMonthlyRollAmt_USD,0) AS MonthlyRollAmt_USD,
		ISNULL(aud.wRollingAmtHKD_Month,0) AS MonthlyRollAmt_SUM,
	    ISNULL(aud.wNeedRollingAmtHKD_OneGame_ToNextGade,0) AS NeedRollingAmtHKD_OneGame_ToNextGade, 
		ISNULL(aud.wMoreRollingAmtHKD_ToNextGade,0) AS MoreRollingAmtHKD_ToNextGade, 
		ISNULL(aud.wThisGameMoreRollingAmtHKD_ToNextGade,0) AS ThisGameMoreRollingAmtHKD_ToNextGade, 
		ISNULL(aud.wNeedRollingAmtHKD_OneGame_ToKeepGade,0) AS NeedRollingAmtHKD_OneGame_ToKeepGade, 
		ISNULL(aud.wMoreRollingAmtHKD_ToKeepGade,0) AS MoreRollingAmtHKD_ToKeepGade,
		ExclusiveAssistantCName = @sExclusiveAssistantCName, 
		ExclusiveAssistantTel = NULL, 
		HasDownLvl = @sHasDownLvl,
		IsUpType = CASE 
		                --WHEN ma.wAccountType IN('A01','G01','S01') THEN 'Y'
		                --WHEN ma.wAccountType IN('A04','G06','S02') THEN 'N'
		                WHEN @sLevelYearMth <> CONVERT(VARCHAR(6),@sDate,112) THEN 'Y' 
		                WHEN ISNULL(aud.wMoreRollingAmtHKD_ToKeepGade,0) > 0 THEN 'N' 
						ELSE 'Y' END,
		IsMDMainFollow = @sIsMDMainFollow,
		IsSendAgent = IIF(csal.wAgentCodeIn IS NULL,'Y','N')
	FROM RollsMary.dbo.mAgent ma 
	LEFT JOIN #sRollSum rs ON rs.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #sAgentAccountTypeUpDown aud ON aud.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteSpecialAgentList csal ON csal.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
		  ma.wAccountType <> 'N01'

	SELECT * FROM @sRtnTable

    IF OBJECT_ID('tempdb..#sRollSum') IS NOT NULL
		DROP TABLE #sRollSum
	IF OBJECT_ID('tempdb..#sAgentAccountTypeUpDown') IS NOT NULL
		DROP TABLE #sAgentAccountTypeUpDown
	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;
	IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal;
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX_Cal') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX_Cal;
END




GO
