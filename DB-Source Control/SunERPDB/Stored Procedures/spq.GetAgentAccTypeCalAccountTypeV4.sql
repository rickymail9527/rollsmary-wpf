SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccTypeCalAccountTypeV4]
(
/*
OP#35850
exec [spq].[GetAgentAccTypeCalAccountTypeV4] '1000057497','MANUAL_RECAL','Y',''
*/
	@pAgentList NVARCHAR(max),
	@pUpdDataAction VARCHAR(20),
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	CREATE TABLE #sParamInList_GetAgentAccTypeCalAccountTypeV4
	(		
		wAgentCodeIn VARCHAR(14)
	);

	CREATE TABLE #sRtnList_GetAgentAccTypeCalAccountTypeV4 (
			wRowIndex	INT , --用於查回自己方便一些
			wAgentCodeIn VARCHAR(14),
			wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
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
			wRollingAmtHKD_Month  NUMERIC(18,4), --月結的轉碼(沒有排除,用於計算升級)
			wRollingAmtHKD_OneGame NUMERIC(18,4), --單場的轉碼
			wRollingDay  INT,--轉碼天數(用於代理)
			wIOUOverDay	 INT, --欠M天數(用於股東)			
			wRollingUpAmt_Month_Rule  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
			wRollingUpAmt_OneGame_Rule NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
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
			wYearMth_CheckIn VARCHAR(6), --CheckIn的月份,CheckIn後會籍日期跟着CheckIn的月份更新,  本月+6個月

			--2019-11-19_10:41:44 OP#32175 新增
			wRuleCheckType_New VARCHAR(50),--中的Rule
			wRuleYearMth_New   VARCHAR(6), --中的Rule的月份, 用這個月份延長相應的層級或會籍日期
			wRollingAmtHKD_Month_ExcludeUsed NUMERIC(18,4),--月轉碼(排除上次用的, 可用於計算保持身份)
			wIsManual  CHAR(1), -- Y/N是否計算會籍或手動編輯會籍
			wIsFmManualChangeAcctType CHAR(1),--Y/N是否 手動編輯會籍
			wIsFmChangeRuleGroup  CHAR(1),--Y/N  更改身份
			wIsFmFirstCal CHAR(1),--Y/N 第一條記錄
			wIsFmManualRecal CHAR(1),--Y/N是否 手動編輯會籍
			wIsFmExpired CHAR(1), --Y/N  會籍到期
			wRsIsUp  CHAR(1),--是否升級層級(e.g.A01-->A02)
			wRsIsDown  CHAR(1), --是否降級(e.g.A02-->A01) 
			wRsIsExtendMemberDt CHAR(1),--是否延長MemberDate的DateTime
			wRsIsExtendLevelDt CHAR(1), --延長了 LevelDate的DateTime
			wRsIsUpdUsedRollingDt CHAR(1) DEFAULT('N'),--是否更新了AgentAccType.UsedRollingStartDt/UsedRollingEndDt
			wRsIsThisMonthNearlyDown CHAR(1),--本月即將降級
			wRollingMaxDate  DATETIME2(7), --轉碼最大時間,用於更新MemberDate,  或者升/降到G01/A01
			wUsedRollingStartDt  DATETIME2(7), --升級用到的轉碼 (開始時間)>
			wUsedRollingEndDt  DATETIME2(7), --升級用到的轉碼 (結束時間) <=
			wOneGameRolling_RollTranNo VARCHAR(14),--單場轉碼的RollTranNo
			wLevelUsedLastRollTranNo VARCHAR(14), --層級用到最新的轉碼RollTranNo
			wRecKey   VARCHAR(36), --每條Record重新生成, 用於關聯AgentAccType或Log
			wUpdDataSource  VARCHAR(50), --更新來源
			wUpdDataAction VARCHAR(20), --更新方法
			wUpdDataTableName VARCHAR(50), --更新的Table
			wUpdDataTableRid INT
			--END 2019-11-19_10:41:44 新增
		);

		IF ISNULL(@pAgentList,'') <> ''
		BEGIN
			INSERT INTO #sRtnList_GetAgentAccTypeCalAccountTypeV4(wRowIndex, wAgentCodeIn, wSysRemark, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
				wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, 
				wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
				wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, 
				wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,
				wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType, wIsFmChangeRuleGroup, wIsFmFirstCal, 
				wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
				wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid)
				EXEC Rollsmary.spa.CalAgentAccountTypeUpDownV4 @pAgentList= @pAgentList, -- nvarchar(max)
							@pDate= NULL, -- date
							@pFilterJson=N'', -- nvarchar(max)
							@pUpdDataSource='spq.GetAgentAccTypeCalAccountTypeV4', -- varchar(50)
							@pUpdDataAction=@pUpdDataAction -- varchar(20)
			END

	IF @pRtnResult = 'Y'
	BEGIN
		SELECT AgentCodeIn = r.wAgentCodeIn,
			   AccountTypeFm  = r.wAccountType_Org,
			   MemberDateFm =  r.wMemberDate_Org,
			   LevelDateFm = r.wLevelDate_Org,
			    AccountTypeCal  = r.wAccountType_Cal,
			   MemberDateCal =  r.wMemberDate_Cal,
			   LevelDateCal = r.wLevelDate_Cal,
			   AccountTypeTo  = r.wAccountType_New,
			   MemberDateTo =  r.wMemberDate_New,
			   LevelDateTo = r.wLevelDate_New
		  FROM #sRtnList_GetAgentAccTypeCalAccountTypeV4 r
	END
	ELSE 
	BEGIN
		SELECT @pResultJson =  (
				SELECT AgentCodeIn = r.wAgentCodeIn,
				   AccountTypeFm  = r.wAccountType_Org,
				   MemberDateFm =  r.wMemberDate_Org,
				   LevelDateFm = r.wLevelDate_Org,
				   AccountTypeCal  = r.wAccountType_Cal,
				   MemberDateCal =  r.wMemberDate_Cal,
				   LevelDateCal = r.wLevelDate_Cal,
				   AccountTypeTo  = r.wAccountType_New,
				   MemberDateTo =  r.wMemberDate_New,
				   LevelDateTo = r.wLevelDate_New
		  FROM #sRtnList_GetAgentAccTypeCalAccountTypeV4 r
			  FOR JSON PATH
		  );
	END

	IF OBJECT_ID('tempdb..#sParamInList_GetAgentAccTypeCalAccountTypeV4') IS NOT NULL
		DROP TABLE #sParamInList_GetAgentAccTypeCalAccountTypeV4;
	IF OBJECT_ID('tempdb..#sRtnList_GetAgentAccTypeCalAccountTypeV4') IS NOT NULL
		DROP TABLE #sRtnList_GetAgentAccTypeCalAccountTypeV4;
	


END
GO
GRANT EXECUTE ON  [spq].[GetAgentAccTypeCalAccountTypeV4] TO [ITUserSU]
GO
