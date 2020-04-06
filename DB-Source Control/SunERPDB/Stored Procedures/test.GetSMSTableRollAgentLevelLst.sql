SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSMSTableRollAgentLevelLst] (
/*
		版面：R#63632,OP#34381 會籍部需要發送SMS, 會籍即將升級
		2019-10-29, [CalAgentAccountTypeUpDownV4] 加字段

		exec [spq].[GetSMSTableRollAgentLevelLst] '1000050200'
		Remark:參考sp,[RollsMary].[spq].[GetSMSLineBPlay]
	*/
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sJsonAgentList NVARCHAR(MAX)

	DECLARE @sRtn TABLE (
		AgentCodeIn VARCHAR(14), --戶口
		AccountType VARCHAR(10), --層級
		MoreRollingAmtHKD_ToNextGade NUMERIC(18,4) NOT NULL, --月結前多轉碼達等值港幣，即晉升
		ThisGameMoreRollingAmtHKD_ToNextGade NUMERIC(18,4) NOT NULL, --本場多轉碼達等值港幣，即晉升
		IOUOverDay INT NOT NULL, --欠M天期
		HasDownLvl VARCHAR(1), --是否有下線
		ExclusiveAssistantCName NVARCHAR(30), --專屬助理
		ExclusiveAssistantTel VARCHAR(20) --專屬電話
	)

	/*
		SELECT *
		FROM @sRtn
	*/

	DECLARE @sPitTranTableRollAgentLevel TABLE(
		AgentCodeIn VARCHAR(14), --戶口
		HasDownLvl VARCHAR(1) --是否有下線
	)

	CREATE TABLE #sAgentAccountTypeUpDownV4List(
			wRowIndex INT, --用於查回自己方便一些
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
	)

	;WITH cteData AS (
		SELECT mal.wLvlAgentCodeIn
		FROM RollsMary.dbo.mAgentLevel mal WITH(NOLOCK)
		WHERE mal.wAgentCodeIn = @pAgentCodeIn AND
			  mal.wType = 'AGENT' AND 
			  mal.wExpireYearMth = ''
	),cteHasDownLvl AS(
		--判斷是否有包下線
		SELECT cd.wLvlAgentCodeIn, IIF(COUNT(mal.wAgentCodeIn)>1,'Y','N') AS wHasDownLvl 
		FROM cteData cd
		INNER JOIN RollsMary.dbo.mAgentLevel mal WITH(NOLOCK) ON mal.wLvlAgentCodeIn = cd.wLvlAgentCodeIn
		WHERE mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
		GROUP BY cd.wLvlAgentCodeIn
	)
	INSERT INTO @sPitTranTableRollAgentLevel
	(
	    AgentCodeIn,
	    HasDownLvl
	)
	SELECT cd.wLvlAgentCodeIn,ISNULL(chdl.wHasDownLvl,'N')
	FROM cteData cd
	LEFT JOIN cteHasDownLvl chdl ON chdl.wLvlAgentCodeIn = cd.wLvlAgentCodeIn

	SET @sJsonAgentList = (
		SELECT  pttral.AgentCodeIn AS wAgentCodeIn
		FROM @sPitTranTableRollAgentLevel pttral
		FOR JSON PATH
	)
	

   INSERT INTO #sAgentAccountTypeUpDownV4List (wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, 
		wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, 
		wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, 
		wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
		wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, 
		wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
	EXEC RollsMary.spa.CalAgentAccountTypeUpDownV4 @pAgentList = @sJsonAgentList,     -- nvarchar(max)
	                                               @pDate = NULL, -- date
	                                               @pFilterJson = NULL     -- nvarchar(max)

	INSERT INTO @sRtn
	(
	    AgentCodeIn,
	    AccountType,
	    MoreRollingAmtHKD_ToNextGade,
		ThisGameMoreRollingAmtHKD_ToNextGade,
	    IOUOverDay,
	    HasDownLvl,
	    ExclusiveAssistantCName,
	    ExclusiveAssistantTel
	)
	SELECT pttral.AgentCodeIn,
		   ISNULL(aatudl.wAccountType_Org,''),
		   ISNULL(aatudl.wMoreRollingAmtHKD_ToNextGade,0),
		   ISNULL(aatudl.wThisGameMoreRollingAmtHKD_ToNextGade,0),
		   ISNULL(aatudl.wIOUOverDay,0),
		   pttral.HasDownLvl,
		   N'',
		   N''
	FROM @sPitTranTableRollAgentLevel pttral --以防#sAgentAccountTypeUpDownV4List的數據有問題
	LEFT JOIN #sAgentAccountTypeUpDownV4List aatudl ON aatudl.wAgentCodeIn = pttral.AgentCodeIn

	;WITH cteAgentFollow AS(
		SELECT sr.AgentCodeIn, mu.wCName AS ExclusiveAssistantCName, mu.wPrivateTel AS ExclusiveAssistantTel
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept = 'DEVELOP' AND
			  mafd.wIsMainInCharge = 'Y' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = ''
	)
	UPDATE sr
	SET sr.ExclusiveAssistantCName = caf.ExclusiveAssistantCName,
		sr.ExclusiveAssistantTel = caf.ExclusiveAssistantTel
	FROM @sRtn sr
	INNER JOIN cteAgentFollow caf ON caf.AgentCodeIn = sr.AgentCodeIn
	
	SELECT *
	FROM @sRtn

	IF OBJECT_ID('tempdb..#sAgentAccountTypeUpDownV4List') IS NOT NULL
		DROP TABLE #sAgentAccountTypeUpDownV4List
END

GO
