SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GenRptAccTypeWillUpDnDataV4]
(
/*
用於Gen [spq].[GetRptAccTypeWillUpDn]的Data， 因爲要RUN 很久，所以每天8:00 RUN一次 預先Gen Data
2020-05-06_15:29:30

exec [util].[GenRptAccTypeWillUpDnDataV4] @pDate = NULl

*/
	@pDate DATE = NULL --Default不傳時間 
)
AS 
BEGIN
	 --取得當天的時間
	 IF @pDate IS NULL
	 BEGIN
		SET @pDate = dbo.fnUTC8Now();
	 END

	 DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	CREATE TABLE #sAgentAccountTypeCall(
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
		wYearMth_CheckIn VARCHAR(6), --CheckIn的月份,CheckIn後會籍日
		wUpdDt DATETIME2(7)  
	);

	INSERT INTO #sAgentAccountTypeCall (wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, 
				wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
		EXEC RollsMary.spa.CalAgentAccountTypeUpDownV4 '', @pDate; 

	 -- Skip all trigger, test Use
    DECLARE @sContext_info VARBINARY(128);
    SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

	
	DELETE FROM Rollsmary_Sync.dbo.eRptAccTypeWillUpDnDataV4;

	INSERT INTO Rollsmary_Sync.dbo.eRptAccTypeWillUpDnDataV4(wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn, wUpdDt)
		SELECT c.wRowIndex, c.wAgentCodeIn, c.wDate, c.wAgentType, c.wRuleGroup, c.wYearMth, c.wHasUpdate, c.wIsNeedUpDown, c.wIsNeedRefreshDate, c.wRuleCheckType_Cal, c.wYearMth_Cal, c.wAccountType_Org, c.wAccountType_Cal, c.wAccountType_New, c.wRollingAmtHKD_Month, c.wRollingAmtHKD_OneGame, c.wRollingDay, c.wIOUOverDay, c.wRollingAmtHKD_Month_In_Cal, c.wRollingAmtHKD_OneGame_In_Cal, c.wRollingDay_In_Cal, c.wIOUOverDay_In_Cal, c.wMemberDate_Org, c.wMemberDate_Cal, c.wMemberDate_New, c.wLevelDate_Org, c.wLevelDate_Cal, c.wLevelDate_New, c.wAccountTypeGroup_Org, c.wAccountTypeGroup_AgentType, c.wAccountTypeGroup_Cal, c.wAccountTypeGroup_New, c.wRuleGade_Org, c.wRuleGade_Cal, c.wRuleGade_New, c.wComingDegradeDay, c.wNeedRollingAmtHKD_OneGame_ToNextGade, c.wMoreRollingAmtHKD_ToNextGade, c.wThisGameMoreRollingAmtHKD_ToNextGade, c.wNeedRollingAmtHKD_OneGame_ToKeepGade, c.wMoreRollingAmtHKD_ToKeepGade, c.wNewRuleRid, c.wYearMth_CheckIn, @sNow
			FROM #sAgentAccountTypeCall c

	
	IF OBJECT_ID('tempdb..#sAgentAccountTypeCall') IS NOT NULL
		DROP TABLE #sAgentAccountTypeCall;


END
GO
