SET QUOTED_IDENTIFIER ON
GO
																														
SET ANSI_NULLS ON
GO
						
  
CREATE PROCEDURE [spa].[ImmediatelyAgentAccountTypeUpDownV4]
(
/*
 OP#34846, OP#35026  FEATURE [新會籍] 尊悅條件更新
 Update: 2020-03-02_16:22:57 
 */
	@pAgentList NVARCHAR(MAX) = '', --爲了方便處理,可以接收Json或單個Agent(不是Json格式), 注, 立即執行, @pAgentList不能傳null
	@pJson NVARCHAR(MAX),--UpdDataAction VARCHAR(20), --更新的Action   CHECKOUT/CHANGE_CAPITAL/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
	@pErrCode INT = 0 OUTPUT, 
	@pErrMsg NVARCHAR(200) = '' OUTPUT
/*
 2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加wCompNo,wCageCodeIn

*/
)
/*

BEGIN TRAN
	DECLARE @pAgentCodeIn varchar(14) = '2100043860';
	declare @pErrCode INT , @pErrMsg NVARCHAR(200),  @sNow DATETIME2(7) = SUNERP.dbo.fnUTC8Now();
	SELECT 'AgentAccType',aat.SysRemark,* FROM SUNERP.dbo.AgentAccType AS aat WHERE aat.AgentCodeIn = @pAgentCodeIn
	exec Rollsmary.spa.ImmediatelyAgentAccountTypeUpDownV4 
			@pAgentList = @pAgentCodeIn, 
			@pJson = N'{"Data":"2020-03-03",
				"TestModel":0,
				"UpdDataSource":"spa.SetProcessAgentAccountType",
				"UpdDataAction": "CHECKOUT",
				"UpdDataTableName":"eRollTran",
				"UpdDataTableRid":1000003002,
				"Remark":"離場升級",
				"SysRemark":"離場升級Ref#30000301",
				"UpdBy":1001,
				"ReturnResultSet":"Y"}',
			@pErrCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT;
	SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg;
	SELECT 'AgentAccType',aat.SysRemark,* FROM SUNERP.dbo.AgentAccType AS aat WHERE aat.AgentCodeIn = @pAgentCodeIn;
	SELECT 'mAgent',ma.wType,ma.wAccountType,ma.wUpdDt,* FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;
	SELECT  'eAgentAccountTypeTranV2',eaattv.wUpdCompNo, eaattv.wUpdCageCodeIn, eaattv.wRollingMaxDate,* FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv WHERE eaattv.wUpdDt >= @sNow ORDER BY eaattv.wUpdDt DESC;
	SELECT  'AgentAccTypeLog',* FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.UpdDT >= @sNow  ORDER BY aatl.UpdDT DESC;
	SELECT 'AgentAccTypeSnapshot',* FROM SUNERP.dbo.AgentAccTypeSnapshot AS aats WHERE aats.AgentCodeIn = @pAgentCodeIn ORDER BY aats.UpdDT DESC;
ROLLBACK

*/
AS BEGIN
    SET NOCOUNT ON;

	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
		DECLARE @sCalBaseJson					NVARCHAR(MAX),
				@sCalJson						NVARCHAR(max),	
				@sResultJson					NVARCHAR(max),
				@sBeginTranCount			INT = 0,
				@sNow                       DATETIME2(7) = dbo.fnUTC8Now()

		DECLARE @pIsFmManualChangeAcctType	CHAR(1), --Y/N 是否 手動編輯會籍, @pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE'時爲Y
				@pIsFmManualRecal			CHAR(1)  --Y/N  手動計算會籍

		SET @sBeginTranCount = @@trancount;

		SET @pErrCode = 0
		SET @pErrMsg = ''

	   CREATE TABLE #sDataSet_ImmediatelyAgentAccountTypeUpDownV4 (
		  pDate DATE,
		  TestModel	INT,
		  UpdDataSource VARCHAR(50),
		  UpdDataAction VARCHAR(20),
		  UpdDataTableName VARCHAR(50),
		  UpdDataTableRid BIGINT,
		  Remark NVARCHAR(500),
		  SysRemark NVARCHAR(1500),
		  UpdBy BIGINT,
		  ReturnResultSet CHAR(1)
	   );	   		 	  

		CREATE TABLE #sRtnList_Immediately (
			wRowIndex	INT , --用於查回自己方便一些
			wAgentCodeIn VARCHAR(14),
			wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
			wCalUpKeepJson NVARCHAR(max),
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
			wUpdDataTableRid INT,
			--END 2019-11-19_10:41:44 新增
			wCompNo INT,--OP#35598.P1 升級時記錄計算用到最新的場館
			wCageCodeIn VARCHAR(14) --OP#35598.P1 升級時記錄計算用到最新的場館
		);
	END
	--------------END ***Part01***  Declare Variable &  Create Temp Table-------------------------------------------


	----------Base Param------------------------------------
	BEGIN
		DECLARE @pDate DATE = NULL, -- null就Get今日
				@pTestModel		INT = 0, 
				@pUpdDataSource VARCHAR(50), --更新來源 spa.SetCounterRollingCheckOut/ spa.SetRollingCentreExchange/spa.SetRollingCentreExchangeV2 
				--/spa.SetAgentUpdate/spa.SetCapitalTran/SetProcessAgentTypeManualRecal/spa.ProcessAgentTypeImport/spa.SetProcessAgentAccountType
				@pUpdDataAction VARCHAR(20), --更新的Action   CHECKOUT/CHANGE_CAPITAL/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
				@pUpdDataTableName VARCHAR(50), --更新Table
				@pUpdDataTableRid BIGINT, --更新Ref Rid
				@pRemark NVARCHAR(500), --用於eAgentAccountTypeTranV2.wRemark	
				@pSysRemark NVARCHAR(1500), --系統備註, 用於記錄Log, Dev自己睇.
				@pUpdBy BIGINT, --更新者
				@pReturnResultSet CHAR(1) ='N';
		INSERT INTO #sDataSet_ImmediatelyAgentAccountTypeUpDownV4(pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet)
		   SELECT pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet
			  FROM 
				OPENJSON(@pJson) 
			   WITH (
			  pDate DATE,
			  TestModel	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(20),
			  UpdDataTableName VARCHAR(50),
			  UpdDataTableRid BIGINT,
			  Remark NVARCHAR(500),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
		   );

		IF EXISTS(SELECT 1 FROM #sDataSet_ImmediatelyAgentAccountTypeUpDownV4)
		BEGIN
			SELECT @pDate = ds.pDate, @pTestModel = ds.TestModel, @pUpdDataSource =  ds.UpdDataSource, @pUpdDataAction =  ds.UpdDataAction, 
				 @pUpdDataTableName = 	ds.UpdDataTableName, @pUpdDataTableRid = ds.UpdDataTableRid, @pRemark =  ds.Remark, @pSysRemark =  ds.SysRemark,
					@pUpdBy =  ds.UpdBy, @pReturnResultSet =  ds.ReturnResultSet
				FROM #sDataSet_ImmediatelyAgentAccountTypeUpDownV4 AS ds
		END

	
		SET @pIsFmManualChangeAcctType = IIF(@pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE', 'Y','N');
		SET @pIsFmManualRecal = IIF(@pUpdDataAction = 'MANUAL_RECAL', 'Y','N');
	END
	----------End Base Param------------------------------------

	--Call  CalAgentAccountTypeUpDownV4
	IF ISNULL(@pAgentList,'') <> ''
	BEGIN
		SET @sResultJson = '';


		 EXEC Rollsmary.spa.CalAgentAccountTypeUpDownV4 @pAgentList= @pAgentList, -- nvarchar(max)
					 @pDate= NULL, -- date
					 @pFilterJson = @pJson, -- nvarchar(max)
					 @pUpdDataSource=@pUpdDataSource, -- varchar(50)
					 @pUpdDataAction=@pUpdDataAction,-- varchar(20)
					 @pRtnResult = 'N',
					 @pResultJson = @sResultJson OUTPUT


		IF ISNULL(@sResultJson, '') <> ''
		BEGIN
			INSERT INTO #sRtnList_Immediately(wRowIndex, wAgentCodeIn, wSysRemark, wCalUpKeepJson,wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
				wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, 
				wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
				wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, 
				wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,
				wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType, wIsFmChangeRuleGroup, wIsFmFirstCal, 
				wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
				wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid,wCompNo, wCageCodeIn)
			 SELECT wRowIndex, wAgentCodeIn, wSysRemark, wCalUpKeepJson,wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
				wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, 
				wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
				wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, 
				wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,
				wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType, wIsFmChangeRuleGroup, wIsFmFirstCal, 
				wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
				wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid,
				wCompNo, wCageCodeIn
				FROM OPENJSON(@sResultJson)
				WITH (
					wRowIndex	INT , --用於查回自己方便一些
					wAgentCodeIn VARCHAR(14),
					wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
					wCalUpKeepJson NVARCHAR(max) ,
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
					wRsIsUpdUsedRollingDt CHAR(1) ,--是否更新了AgentAccType.UsedRollingStartDt/UsedRollingEndDt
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
					wUpdDataTableRid INT,
					wCompNo INT,--OP#35598.P1 升級時記錄計算用到最新的場館
					wCageCodeIn VARCHAR(14) --OP#35598.P1 升級時記錄計算用到最新的場館
					);
		

	 END
	END
	BEGIN TRY	

		IF @sBeginTranCount = 0 BEGIN
			PRINT('Im BEGIN TRAN')
	        BEGIN TRAN 
	    END

		SET @sCalJson  = '';
		SET @sCalBaseJson = '';

		SELECT @sCalJson = (
			       SELECT srli.wRowIndex, srli.wAgentCodeIn, srli.wSysRemark, srli.wCalUpKeepJson, srli.wDate, srli.wAgentType, srli.wRuleGroup, srli.wYearMth, srli.wHasUpdate, srli.wIsNeedUpDown, srli.wIsNeedRefreshDate, 
					   srli.wRuleCheckType_Cal, srli.wYearMth_Cal, srli.wAccountType_Org, srli.wAccountType_Cal, srli.wAccountType_New, srli.wRollingAmtHKD_Month, srli.wRollingAmtHKD_OneGame, 
					   srli.wRollingDay, srli.wIOUOverDay, srli.wRollingUpAmt_Month_Rule, srli.wRollingUpAmt_OneGame_Rule, srli.wRollingDay_In_Cal, srli.wIOUOverDay_In_Cal, srli.wMemberDate_Org, 
					   srli.wMemberDate_Cal, srli.wMemberDate_New, srli.wLevelDate_Org, srli.wLevelDate_Cal, srli.wLevelDate_New, srli.wAccountTypeGroup_Org, srli.wAccountTypeGroup_AgentType, 
					   srli.wAccountTypeGroup_Cal, srli.wAccountTypeGroup_New, srli.wRuleGade_Org, srli.wRuleGade_Cal, srli.wRuleGade_New, srli.wComingDegradeDay, srli.wNeedRollingAmtHKD_OneGame_ToNextGade, 
					   srli.wMoreRollingAmtHKD_ToNextGade, srli.wThisGameMoreRollingAmtHKD_ToNextGade, srli.wNeedRollingAmtHKD_OneGame_ToKeepGade, srli.wMoreRollingAmtHKD_ToKeepGade, srli.wNewRuleRid, 
					   srli.wYearMth_CheckIn, srli.wRuleCheckType_New, srli.wRuleYearMth_New, srli.wRollingAmtHKD_Month_ExcludeUsed, srli.wIsManual, srli.wIsFmManualChangeAcctType, srli.wIsFmChangeRuleGroup, 
					   srli.wIsFmFirstCal, srli.wIsFmManualRecal, srli.wIsFmExpired, srli.wRsIsUp, srli.wRsIsDown, srli.wRsIsExtendMemberDt, srli.wRsIsExtendLevelDt, srli.wRsIsUpdUsedRollingDt, 
					   srli.wRsIsThisMonthNearlyDown, srli.wRollingMaxDate, srli.wUsedRollingStartDt, srli.wUsedRollingEndDt, srli.wOneGameRolling_RollTranNo,
					   srli.wLevelUsedLastRollTranNo, srli.wRecKey, srli.wUpdDataSource, srli.wUpdDataAction, wUpdDataTableName = @pUpdDataTableName, wUpdDataTableRid = @pUpdDataTableRid,
					   srli.wCompNo, srli.wCageCodeIn
					FROM #sRtnList_Immediately AS srli 
					--WHERE srli.wHasUpdate = 'Y'
					FOR JSON PATH
				);

		SELECT @sCalBaseJson = (
			SELECT ds.pDate, ds.TestModel, ds.UpdDataSource, ds.UpdDataAction, ds.UpdDataTableName, ds.UpdDataTableRid, ds.Remark, ds.SysRemark, ds.UpdBy, ds.ReturnResultSet,
				ReturnAgentLimitParamIn = 'Y'
				FROM #sDataSet_ImmediatelyAgentAccountTypeUpDownV4 AS ds
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

		IF @pTestModel = 10
		BEGIN
			SELECT @sResultJson
			SELECT '##sRtnList_Immediately',* FROM #sRtnList_Immediately
		END

		--SELECT @sCalJson;
		IF ISNULL(@sCalJson,'') <> ''
		BEGIN
			--SELECT @sCalBaseJson AS '##@sCalBaseJson'
			EXEC SUNERP.spa.SetProcessAgentAccTypeV4 @pBaseJson=@sCalBaseJson,
							@pJson = @sCalJson,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT;

	  		IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg,16,1);
			END	
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			--PRINT('--Imm ROLLBACK/COMMIT---')
			IF @pTestModel <> 0			
				ROLLBACK  
			ELSE
	      		COMMIT  
		END

			
		IF @pReturnResultSet = 'Y'
		BEGIN
			SELECT rtn.*
				FROM #sRtnList_Immediately rtn
		END
	END TRY	

		BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
			-- transaction created within this sp
	        ROLLBACK;
		END
	    ELSE
                THROW;   
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	   	 

	IF OBJECT_ID('tempdb..#sRtnList_Immediately') IS NOT NULL
		DROP TABLE #sRtnList_Immediately;
	IF OBJECT_ID('tempdb..#sDataSet_ImmediatelyAgentAccountTypeUpDownV4') IS NOT NULL
		DROP TABLE #sDataSet_ImmediatelyAgentAccountTypeUpDownV4;

END;
GO