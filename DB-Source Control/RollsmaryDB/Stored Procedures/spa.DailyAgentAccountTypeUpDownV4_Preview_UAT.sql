SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[DailyAgentAccountTypeUpDownV4_Preview_UAT]
	/*
	版面: 每日Job 計算Agent會籍,Logic 看 CalAgentAccountTypeUpDownV4
	  2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
	  2019-10-09,OP#32175,FEATURE [新會籍] 尊華會條件優化
	  2019-10-26_15:30:23  加上eCalAgentAccountTypeUpDownLog ***s***
	  2019-10-29, [CalAgentAccountTypeUpDownV4] 加字段
	  2019-11-01, 計算@sCurPeriod 時加一天,@pIsManual = 'Y' 時算自己
	  2019-11-05, 加參數@pUpdBy，手動時傳
	  2019-11-12, [spa].[CalAgentAccountTypeUpDownV4],手動時傳加參數{"IsManual":"Y"}
      2019-11-13, 因為code沒上live,傳有默認值，手動時暫時固定參數"IsManual":"Y"
	  2019-11-21_08:50:45 Fix  Rollsmary.dbo.eAgentAccountTypeTranV2  wRollingAmt is null  Error
	  2019-11-22_07:05:29 臨時增加: 不更新平級的,並且層級日期算出的還小的
	  2019-11-25_19:38:15 Fix 更新Snapshot有問題, 更新不了.
	  2019-11-26_06:35:25 加Snapshot Log
	  2019-11-27_17:28:33 將保留期延到12月31, 不想這個月有人降級(UI上重新計算, 也不要降級)(2019-12-31日前)
	  2019-12-10_15:11:38 OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新
	  2019-12-27_15:46:12 OP#35026  加CallUpKeepJson

	  EXEC  [spa].[DailyAgentAccountTypeUpDownV4_Preview_UAT] 
			@pAgentCodeIn = '7000032509', -- varchar(14)
			@pDate = NULL, -- date
			@pIsUpdate = 'Y', -- char(1)
			@pIsKeepLog = 'Y', -- char(1)
			@pIsManual = 'N',
			@pFilterJson = N'{"ReturnAgentLimitParamIn":"N"}',
			@pUpdBy = 0
	*/
	@pAgentCodeIn VARCHAR(14) = '', -- 1000010180  --爲了方便處理,可以接收Json或單個Agent(不是Json格式)
	@pDate DATE = NULL, -- null就Get今日
	@pIsUpdate CHAR(1) = 'N', -- Y : update magent, N : Preview
	@pIsKeepLog	CHAR(1) = 'N', -- Y : Insert Log, N : no Log
	@pIsManual 	CHAR(1) = 'N',  --是否手動，手動情況下會立即更新級別，不考慮過期
	@pFilterJson  NVARCHAR(MAX)  = '',  -- N'{"ReturnAgentLimitParamIn":"N"}', N'{ "ComingDegradeBeforeDay":"15" }'  --用於查降級前多少天未達到維持層級轉碼。發sms用
	@pUpdBy BIGINT =0      --0默認系統1000000000

AS BEGIN
    SET NOCOUNT ON;

	------------Preview-----------------------------------
	DECLARE @sPreviewHistJson		NVARCHAR(max) ,
			@sPreviewHistUpdJson	NVARCHAR(max) ;


	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
		DECLARE @pErrCode		INT = 0,
					@pErrMsg		NVARCHAR(200);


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

			   --Base Json
	   CREATE TABLE #sFilterJsonDataSet_DailyAgentAccountTypeUpDownV4 (
		  TestModel	INT
		)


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
			wUpdDataTableRid INT
			--END 2019-11-19_10:41:44 新增
		);
	END
	--------------END ***Part02***  Declare Variable &  Create Temp Table-------------------------------------------


	----------Param------------------------------------
	BEGIN
		DECLARE 
				@pTestModel		INT = 100, 
				@pUpdDataSource VARCHAR(50) = 'spa.DailyAgentAccountTypeUpDownV4_Preview_all', --更新來源 spa.SetCounterRollingCheckOut/ spa.SetRollingCentreExchange/spa.SetRollingCentreExchangeV2 
				--/spa.SetAgentUpdate/spa.SetCapitalTran/SetProcessAgentTypeManualRecal/spa.ProcessAgentTypeImport/spa.SetProcessAgentAccountType
				@pUpdDataAction VARCHAR(20) = 'DAILY_ALL_AGENT', --更新的Action   CHECKOUT/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
				@pUpdDataTableName VARCHAR(50) = '', --更新Table
				@pUpdDataTableRid BIGINT = 0, --更新Ref Rid
				@pRemark NVARCHAR(500) = '', --用於eAgentAccountTypeTranV2.wRemark	
				@pSysRemark NVARCHAR(1500) = '', --系統備註, 用於記錄Log, Dev自己睇.
				@pReturnResultSet CHAR(1) ='N';
	  
	
		SET @pIsFmManualChangeAcctType = IIF(@pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE', 'Y','N');
		SET @pIsFmManualRecal = IIF(@pUpdDataAction = 'MANUAL_RECAL', 'Y','N');
		IF ISNULL(@pAgentCodeIn, '')  <> ''
		BEGIN
			SET @pUpdDataSource = 'spa.DailyAgentAccountTypeUpDownV4_Preview_1Agent';
		END

		INSERT INTO #sFilterJsonDataSet_DailyAgentAccountTypeUpDownV4(TestModel)
		   SELECT TestModel
			  FROM 
				OPENJSON(@pFilterJson) 
			   WITH (
				TestModel	INT
			  )

			SELECT @pTestModel = TestModel FROM #sFilterJsonDataSet_DailyAgentAccountTypeUpDownV4

		 SET @pTestModel = ISNULL(IIF(@pTestModel = 0, 100, @pTestModel),100);


	END
	----------End Param------------------------------------

	--Call  CalAgentAccountTypeUpDownV4

	BEGIN
		INSERT INTO #sDataSet_ImmediatelyAgentAccountTypeUpDownV4(pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet)
		VALUES(@pDate, -- pDate - date
				@pTestModel  , -- TestModel - int
				@pUpdDataSource  , -- UpdDataSource - varchar(50)
				@pUpdDataAction  , -- UpdDataAction - varchar(20)
				''  , -- UpdDataTableName - varchar(50)
				0   , -- UpdDataTableRid - bigint
				N'' , -- Remark - nvarchar(500)
				N'' , -- SysRemark - nvarchar(1500)
				0   , -- UpdBy - bigint
				'Y'  -- ReturnResultSet - char(1)
					)

		SET @sResultJson = '';

		--INSERT INTO #sRtnList_Immediately(wRowIndex, wAgentCodeIn, wSysRemark, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
		--	wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, 
		--	wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
		--	wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, 
		--	wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,
		--	wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFromManualChangeAcctType, wIsFromChangeRuleGroup, wIsFromFirstCal, 
		--	wIsFromManualRecal, wIsFromExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
		--	wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid)
		 EXEC Rollsmary.spa.CalAgentAccountTypeUpDownV4 @pAgentList= @pAgentCodeIn, -- nvarchar(max)
					 @pDate= @pDate, -- date
					 @pFilterJson=N'{"ReturnAgentLimitParamIn":"N"}', -- nvarchar(max)
					 @pUpdDataSource=@pUpdDataSource, -- varchar(50)
					 @pUpdDataAction=@pUpdDataAction, -- varchar(20)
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
				wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid)
			 SELECT wRowIndex, wAgentCodeIn, wSysRemark, wCalUpKeepJson,wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
				wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, 
				wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, 
				wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, 
				wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,
				wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType, wIsFmChangeRuleGroup, wIsFmFirstCal, 
				wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
				wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo,wLevelUsedLastRollTranNo, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid 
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
					wUpdDataTableRid INT
					);

		END
	 END
	
	BEGIN TRY	

		IF @sBeginTranCount = 0 BEGIN
			PRINT('Im BEGIN TRAN')
	        BEGIN TRAN
	    END

		SELECT @sCalJson = (
			       SELECT srli.*  
					FROM #sRtnList_Immediately AS srli 
					WHERE srli.wHasUpdate = 'Y' OR @pUpdDataSource = 'spa.DailyAgentAccountTypeUpDownV4_Preview_1Agent'
					FOR JSON PATH
				);

		SELECT @sCalBaseJson = (
			SELECT ds.pDate, TestModel = IIF(@pTestModel = 0, 100,@pTestModel), ds.UpdDataSource, ds.UpdDataAction, ds.UpdDataTableName, ds.UpdDataTableRid, ds.Remark, SysRemark = CONCAT(N' #RF101 每天RUN ',ds.SysRemark), ds.UpdBy, ds.ReturnResultSet,
				ReturnAgentLimitParamIn = 'Y'
				FROM #sDataSet_ImmediatelyAgentAccountTypeUpDownV4 AS ds
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

		IF @pUpdDataSource = 'spa.DailyAgentAccountTypeUpDownV4_Preview_1Agent'
		BEGIN
			SELECT 'ds',*  FROM #sRtnList_Immediately AS ds;
		END

		IF ISNULL(@sCalJson,'') <> ''
		BEGIN
			--SELECT @sCalJson;
			EXEC SUNERP.spa.SetProcessAgentAccTypeV4_UAT @pBaseJson=@sCalBaseJson,
							@pJson = @sCalJson,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT,
							@pPreviewHistJson = @sPreviewHistJson OUTPUT,
							@pPreviewHistUpdJson = @sPreviewHistUpdJson OUTPUT;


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


		IF ISNULL(@sPreviewHistJson, '') <> '' OR ISNULL(@sPreviewHistUpdJson,'') <> ''
		BEGIN
			  -- Skip all trigger, test Use
			   DECLARE @sContext_info VARBINARY(128);
			   SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
			   SET CONTEXT_INFO @sContext_info;

			INSERT INTO SUNERP_Log.dbo.AgentAccTypeHist(HistVersion, HistCrtTimestamp, AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate,
				UsedRollingStartDt, UsedRollingEndDt, RuleGroup, RuleCheckType, LastAccountTypeOrg, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType, 
				LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, 
				RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, LastLevelTranV2Rid, LastMemberDtTranV2Rid, 
				LevelUsedLastRollTranNo, RollingDay, IOUOverDay, SysRemark, UpdRecKey, UpdBy, UpdDT)
			SELECT HistVersion, HistCrtTimestamp ,AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate, UsedRollingStartDt, 
							UsedRollingEndDt, RuleGroup, RuleCheckType, LastAccountTypeOrg, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType,
							 LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, RollingAmtHKD_Month, 
							 RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, 
							 LastLevelTranV2Rid, LastMemberDtTranV2Rid, LevelUsedLastRollTranNo, RollingDay, IOUOverDay, SysRemark, UpdRecKey, UpdBy, UpdDT
				FROM OPENJSON(@sPreviewHistJson)
				WITH(
					[HistVersion] VARCHAR(50)  ,
					[HistCrtTimestamp] DATETIME2(7) ,
					[AgentCodeIn] [varchar](14) ,
					[CrtTimestamp] [datetime2](7),
					[AccountType] [varchar](10) ,
					[MemberDate] [datetime2](7) ,
					[LevelDate] [datetime2](7),
					[RollingMaxDate] [datetime2](7) ,
					[UsedRollingStartDt] [datetime2](7),
					[UsedRollingEndDt] [datetime2](7) ,
					[RuleGroup] [varchar](14),
					[RuleCheckType] [varchar](50),
					[LastAccountTypeOrg] [varchar](10),
					[LastLevelIsFmManual] [char](1),
					[LastLevelIsFmManualChangeAcctType] [char](1),
					[LastLevelIsFmManualChangeData] [char](1) ,
					[LastLevelIsFmManualRecal] [char](1) ,
					[UpdAccTypeMemberDt] [datetime2](7) ,
					[UpdAccTypeLevelDt] [datetime2](7) ,
					[RollingAmtHKD_Month] [numeric](18, 4) ,
					[RollingAmtHKD_Month_ExcludeUsed] [numeric](18, 4) ,
					[RollingAmtHKD_OneGame] [numeric](18, 4) ,
					[OneGameRolling_RollTranNo] [varchar](14) ,
					[LastTranV2Rid] [bigint] ,
					[LastUpdUsedRollingDtTranV2Rid] [bigint] ,
					[LastLevelTranV2Rid] [bigint] ,
					[LastMemberDtTranV2Rid] [bigint] ,
					[LevelUsedLastRollTranNo] [varchar](14) ,
					[RollingDay] [int] ,
					[IOUOverDay] [int] ,
					[SysRemark] [nvarchar](1500) ,
					[UpdRecKey] [varchar](36) ,
					[UpdBy] [bigint] ,
					[UpdDT] [datetime2](7)
				);


		 INSERT INTO SUNERP_Log.dbo.AgentAccTypeHist(HistVersion, HistCrtTimestamp, AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate,
				UsedRollingStartDt, UsedRollingEndDt, RuleGroup, RuleCheckType, LastAccountTypeOrg, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType, 
				LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, 
				RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, LastLevelTranV2Rid, LastMemberDtTranV2Rid, 
				LevelUsedLastRollTranNo, RollingDay, IOUOverDay, SysRemark, UpdRecKey, UpdBy, UpdDT)
			SELECT HistVersion, HistCrtTimestamp ,AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate, UsedRollingStartDt, 
							UsedRollingEndDt, RuleGroup, RuleCheckType, LastAccountTypeOrg, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType,
							 LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, RollingAmtHKD_Month, 
							 RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, 
							 LastLevelTranV2Rid, LastMemberDtTranV2Rid, LevelUsedLastRollTranNo, RollingDay, IOUOverDay, SysRemark, UpdRecKey, UpdBy, UpdDT
				FROM OPENJSON(@sPreviewHistUpdJson)
				WITH(
					[HistVersion] VARCHAR(50)  ,
					[HistCrtTimestamp] DATETIME2(7) ,
					[AgentCodeIn] [varchar](14) ,
					[CrtTimestamp] [datetime2](7),
					[AccountType] [varchar](10) ,
					[MemberDate] [datetime2](7) ,
					[LevelDate] [datetime2](7),
					[RollingMaxDate] [datetime2](7) ,
					[UsedRollingStartDt] [datetime2](7),
					[UsedRollingEndDt] [datetime2](7) ,
					[RuleGroup] [varchar](14),
					[RuleCheckType] [varchar](50),
					[LastAccountTypeOrg] [varchar](10),
					[LastLevelIsFmManual] [char](1),
					[LastLevelIsFmManualChangeAcctType] [char](1),
					[LastLevelIsFmManualChangeData] [char](1) ,
					[LastLevelIsFmManualRecal] [char](1) ,
					[UpdAccTypeMemberDt] [datetime2](7) ,
					[UpdAccTypeLevelDt] [datetime2](7) ,
					[RollingAmtHKD_Month] [numeric](18, 4) ,
					[RollingAmtHKD_Month_ExcludeUsed] [numeric](18, 4) ,
					[RollingAmtHKD_OneGame] [numeric](18, 4) ,
					[OneGameRolling_RollTranNo] [varchar](14) ,
					[LastTranV2Rid] [bigint] ,
					[LastUpdUsedRollingDtTranV2Rid] [bigint] ,
					[LastLevelTranV2Rid] [bigint] ,
					[LastMemberDtTranV2Rid] [bigint] ,
					[LevelUsedLastRollTranNo] [varchar](14) ,
					[RollingDay] [int] ,
					[IOUOverDay] [int] ,
					[SysRemark] [nvarchar](1500) ,
					[UpdRecKey] [varchar](36) ,
					[UpdBy] [bigint] ,
					[UpdDT] [datetime2](7)
				);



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
	IF OBJECT_ID('tempdb..#sFilterJsonDataSet_DailyAgentAccountTypeUpDownV4') IS NOT NULL
		DROP TABLE #sFilterJsonDataSet_DailyAgentAccountTypeUpDownV4;

END;
GO
