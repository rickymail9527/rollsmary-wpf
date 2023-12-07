SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentAccTypeV4]
(
/*
	OP#32175, OP#34846,OP#35026,,OP#36675  用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新
	Update: 2020-02-28_19:33:19 ***simon***
*/
	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT,
	@pPreviewHistJson		NVARCHAR(max) = '' OUTPUT,
	@pPreviewHistUpdJson	NVARCHAR(max) = '' OUTPUT 
/*
2020-05-28_16:00:37 特別延長MemberDate範圍包括所有尊悅G， 尊盈A
2020-05-20_15:52:32  OP#35292  [新會籍] 手動編輯會籍功能優化  加特批指示 wSpecApprovalType 
2020-03-13_15:40:34  加上Preview Log
2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加wCompNo,wCageCodeIn
2020-02-28_23:25:03 月底DailyRUN 加入Log到 AgentAccTypeHist
2020-02-28_22:28:47 Monthend每月最後一天特別處理， 未到8:00前要更新本月， 8：00後更新下月
2020-02-28_19:33:19 OP#36926 MemberDate有延長時間 要特別處理 CheckIn
2020-02-17_15:05:15 新增 AgentAccType時, 如果MemberDate或LevelDate爲NULL 則Update
2020-01-05_10:24:23 OP#35351 因為離場後更新了會籍日期已新增記錄
2019-12-13_17:50:43 Update DataSource 
2019-12-13_18:25:03  加上12月31日前降級Check
2019-12-17_14:53:31 系統自動升級的, 經手人放系統 1000000000,手動計算, 手動編輯, 更改身份, 都要經手人
2019-12-31_18:48:16 --LevelDate & AccountType不變時, 不更新UsedRollingStartDt
*/
)
/*

--Call_Example_SetProcessAgentAccTypeV4
BEGIN TRAN
	DECLARE @pAgentCodeIn VARCHAR(14) = '2100043860',
			@pAccountTypeCal VARCHAR(10) = 'G04',
			@pAccountTypeNew VARCHAR(10) = 'G04',
			@pLevelDateCal DATETIME2(7) = '2020-04-30 23:59:59',
			@pLevelDateNew DATETIME2(7) = '2020-04-30 23:59:59',
			@pMemberDateCal DATETIME2(7) = '2020-04-30 23:59:59',
			@pMemberDateNew DATETIME2(7) = '2020-04-30 23:59:59';

	DECLARE @pTestMode INT = 0, @pUpdDataAction VARCHAR(20) = 'CHECKOUT';			
	DECLARE @pErrCode INT , @pErrMsg NVARCHAR(200), @sNow datetime2(7) = SUNERP.dbo.fnUTC8Now(), @sBaseJson NVARCHAR(max),@sJson NVARCHAR(max);
	SELECT @sBaseJson = (SELECT TestModel = @pTestMode, UpdDataSource = 'spa.SetProcessAgentAccountType', UpdDataAction = @pUpdDataAction, UpdDataTableName = 'eRollTran',
							UpdDataTableRid = 1000003002, Remark = N'離場升級',SysRemark = N'離場升級Ref#30000301', UpdBy = 1001, ReturnResultSet = 'Y' FOR JSON PATH);	
	SELECT @sJson = (SELECT wRowIndex = 1,wAgentCodeIn = aat.AgentCodeIn, wDate = @sNow, wAgentType = ma.wAgentType,   wYearMth = '',wHasUpdate = 'Y',wIsNeedUpDown = 'N',
						wIsNeedRefreshDate = 'Y',wRuleCheckType_Cal = ISNULL(NULL,aat.RuleCheckType), wRuleGroup = aat.RuleGroup,
						wYearMth_Cal = ISNULL(NULL,'202001'), wYearMth_CheckIn = ISNULL(NULL, '202001'), 
						wIsManual = 'N', wIsFmManualChangeAcctType = 'N',wIsFmChangeRuleGroup = 'N',wIsFmManualRecal = 'N',wIsFmExpired = 'N',wRsIsUpdUsedRollingDt = 'Y',
						wRollingMaxDate = aat.RollingMaxDate, wUsedRollingEndDt = aat.UsedRollingEndDt,wOneGameRolling_RollTranNo = aat.OneGameRolling_RollTranNo,wUpdDataSource = 'spa.SetProcessAgentAccountType',
						wUpdDataTableName = '',wUpdDataTableRid = 0,
						wAccountType_Org = aat.AccountType,wAccountType_Cal = ISNULL(@pAccountTypeCal, aat.AccountType), wAccountType_New = ISNULL(@pAccountTypeCal, aat.AccountType),
					    wLevelDate_Org = aat.LevelDate, wLevelDate_Cal = ISNULL(@pLevelDateCal, aat.LevelDate), wLevelDate_New = ISNULL(@pLevelDateNew, aat.LevelDate),
						wMemberDate_Org = aat.MemberDate, wMemberDate_Cal = ISNULL(@pMemberDateCal, aat.MemberDate), wMemberDate_New = ISNULL(@pMemberDateNew, aat.MemberDate),
						wRollingAmtHKD_Month = aat.RollingAmtHKD_Month,wRollingUpAmt_OneGame_Rule = aat.RollingAmtHKD_OneGame,
						wCompNo = 10,wCageCodeIn = '100000030'
						FROM SUNERP.dbo.AgentAccType AS aat INNER JOIN Rollsmary.dbo.mAgent AS ma ON aat.AgentCodeIn = ma.wAgentCodeIn
						WHERE aat.AgentCodeIn = @pAgentCodeIn FOR JSON PATH);
	SELECT 'AgentAccType', aat.* FROM dbo.AgentAccType AS aat WHERE aat.AgentCodeIn = @pAgentCodeIn
	SELECT 'mAgent',ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wAgentType, ma.wAgentLevel FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	exec sunerp.spa.SetProcessAgentAccTypeV4 @pBaseJson = @sBaseJson,@pJson=@sJson,@pErrCode = @pErrCode OUTPUT,@pErrMsg = @pErrMsg OUTPUT
	SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg
	SELECT 'AgentAccType', * FROM dbo.AgentAccType AS aat WHERE aat.UpdDT >= @sNow
	SELECT 'AgentAccTypeLog',* FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.UpdDT >= @sNow
	SELECT  'AgentAccTypeLogDtl',* FROM SUNERP_Log.dbo.AgentAccTypeLogDtl AS aatld WHERE aatld.CrtTimestamp >=@sNow
	SELECT 'eAgentAccountTypeTranV2',* FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv WHERE eaattv.wUpdDt >=@sNow
ROLLBACK

*/
AS
BEGIN
	SET NOCOUNT ON;

	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
		DECLARE @pDate					DATE = dbo.fnUTC8Now(), -- null就Get今日	
			@sDate_DateTime				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNow                       DATETIME2(7) = dbo.fnUTC8Now(),
			@sNullDateUseMinCompare DATE = '1900-01-01', --爲了方便處理包括null值的Data的對比是否相等, 加上了Min date
			@sCurSnapshotYearMth		VARCHAR(6),--Snapshot YearMth要加一日(Monthend每月最後一天特別處理， 未到8:00前要更新本月， 8：00後更新下月)
			@sIsRunDailyAllAgent		CHAR(1) = 'N',--每月最後一天, 是否運行每天DailyAgentAccountTypeUpDownV4 Job,運行了這個之後, 才生成下一個月的Snapshot
			@pMainCompNo				INT = 10,
			@sBatchNo					INT,
			@sBeginTranCount			INT = 0,
			@sAgentListJson			     NVARCHAR(max),
			@sUpdateBaseJson			NVARCHAR(MAX),
			@sUpdateJson				NVARCHAR(max);

		--Preview 寫Log
		DECLARE @sPreviewHistVersion VARCHAR(50),
				@sPreviewHistUpdVersion VARCHAR(50);

		SET @sPreviewHistVersion = FORMAT(@sNow,'Previewyyyy.MM.dd_HH_mm_ss');
		SET @sPreviewHistUpdVersion = @sPreviewHistVersion + 'U'


		DECLARE @pIsFmManualChangeAcctType	CHAR(1) = 'N', --Y/N 是否 手動編輯會籍, @pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE'時爲Y
				@pIsFmManualRecal			CHAR(1) = 'N', --Y/N  手動計算會籍
				@sIsManual                   CHAR(1) = 'N';--Y/N 是否 手動編輯或手動計算, 3天轉碼根據這個是否忽略

		SET @sBeginTranCount = @@trancount;

	   --Base Json
	   CREATE TABLE #sBaseDataSet_SetProcessAgentAccTypeV4 (
		  pDate DATE,
		  TestModel	INT,
		  UpdDataSource VARCHAR(50), 
		  UpdDataAction VARCHAR(20),--@pUpdDataAction VARCHAR(20), --更新的Action   CHECKOUT/CHANGE_CAPITAL/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
		  UpdDataTableName VARCHAR(50),
		  UpdDataTableRid BIGINT,
		  Remark NVARCHAR(500),
		  SysRemark NVARCHAR(1500),
		  UpdBy BIGINT,
		  ReturnResultSet CHAR(1)
	   );	   

	   --Json Data
	   CREATE TABLE #sDataSet_SetProcessAgentAccTypeV4 (
			wRowIndex	INT , --用於查回自己方便一些
			wAgentCodeIn VARCHAR(14) PRIMARY KEY,
			wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
			wRemark NVARCHAR(500),--用於更新Remark OP#35351
			wCalUpKeepJson NVARCHAR(max) DEFAULT(''),
			wDate	   DATE, --當前的日期
			wAgentType  VARCHAR(15),
			Current_RuleGroup VARCHAR(14), --重新拿出來的RuleGroup, : GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
			wRuleGroup VARCHAR(14),--RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
			wYearMth  VARCHAR(6),--當前的年月, wAccountType_Snapshot會用這個Check			
			wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新
			wUpdateHasError  CHAR(1) DEFAULT('N'), --Y/N有更新錯誤.e.g mAgent &  AgentAccType類型不一致
			wUpdateErrorRemark NVARCHAR(500) DEFAULT(''), --更新有錯誤時的備註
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
			wIsFmManualChangeData  CHAR(1) DEFAULT('N'),--Y/N是否 手動更新數據.e.g. Fix數據, 或特別延長層級日期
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
			wUpdDataTableRid BIGINT,
			--END 2019-11-19_10:41:44 新增
			wCompNo INT, --OP#35598.P1 升級時記錄計算用到最新的場館
			wCageCodeIn VARCHAR(14),
			wSpecApprovalType varchar(30)
		);

	    --準備寫入AgentAccountTypeTranV2的
	   CREATE table #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 (
			RowID BIGINT,
			wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新, Y時才寫入
			wBatchNo INT,
			wDate date,
			wAgentCodeIn varchar(14) PRIMARY KEY,
			wAccountTypeFm varchar(10),
			wAccountTypeTo varchar(10),
			wStatus char(1),
			wUpdBy bigint,
			wUpdDt DATETIME2(7),
			wValidDate date,
			wNewStarCount int,
			wRollingAmt numeric(22, 4),
			wIsManual char(1),
			wStarCount int,
			wKingCount int,
			wRemark nvarchar(500),
			wMemberDate DATETIME2(7),
			wLevelDate DATETIME2(7),
			wAgentLabelElite nvarchar(200),
			wPopStarCount int,
			wPrePopStarCount int,
			wPreStarCount int,
			wRecStatus char(1),
			wLastTranV2Rid bigint,
			wRollingMaxDate DATETIME2(7),
			wUsedRollingStartDt DATETIME2(7),
			wUsedRollingEndDt DATETIME2(7),
			wIsFmManualChangeAcctType char(1),
			wIsFmManualChangeData CHAR(1),
			wIsFmManualRecal char(1),
			wIsFmChangeRuleGroup char(1),
			wIsFmFirstCal char(1),
			wIsFmExpired char(1),
			wRsIsUp char(1),
			wRsIsDown char(1),
			wRsIsUpdAccTypeLevel char(1),
			wRsIsExtendMemberDt char(1),
			wRsIsExtendLevelDt char(1),
			wRsIsUpdUsedRollingDt char(1),
			wRsIsThisMonthNearlyDown char(1),
			wRuleGroupFm varchar(50),
			wRuleGroupTo varchar(50),
			wSnapshotAccountTypeFm varchar(10),
			wSnapshotAccountTypeTo varchar(10),
			wRuleCheckType varchar(50),
			wRuleYearMth varchar(6),
			wRollingAmtHKD_Month numeric(18, 4),
			wRollingAmtHKD_Month_ExcludeUsed numeric(18, 4),
			wRollingAmtHKD_OneGame numeric(18, 4),
			wOneGameRolling_RollTranNo varchar(14),
			wLevelUsedLastRollTranNo varchar(14),
			wRollingDay int,
			wIOUOverDay int,
			wSysRemark nvarchar(1500),
			wCalUpKeepJson NVARCHAR(max),
			wRecKey varchar(36),
			wMemberDateOrg DATETIME2(7),
			wLevelDateOrg DATETIME2(7),
			wUpdDataSource varchar(50),
			wUpdDataAction varchar(20),
			wUpdDataTableName varchar(50),
			wUpdDataTableRid BIGINT,
			wUpdCompNo INT, --OP#35598.P1 升級時記錄計算用到最新的場館
			wUpdCageCodeIn VARCHAR(14),
			wSpecApprovalType varchar(30)
		 );

	   --準備寫入AgentAccType
	   CREATE TABLE #sAgentAccType_SetProcessAgentAccTypeV4 (
			  IsNew CHAR(1), --Y/N Y=新增, N=Update
			  AgentCodeIn VARCHAR(14) PRIMARY KEY,
			  CrtTimestamp DATETIME2,
			  AccountType VARCHAR(10),
			  MemberDate DATETIME2(7),
			  LevelDate DATETIME2(7),
			  RollingMaxDate DATETIME2(7),
			  UsedRollingStartDt DATETIME2(7),
			  UsedRollingEndDt DATETIME2(7),
			  LastAccountTypeOrg VARCHAR(10),
			  RuleGroup VARCHAR(14),
			  RuleCheckType VARCHAR(50),
			  LastLevelIsFmManual CHAR(1),
			  LastLevelIsFmManualChangeAcctType CHAR(1),
			  LastLevelIsFmManualChangeData CHAR(1),
			  LastLevelIsFmManualRecal CHAR(1),
			  UpdAccTypeMemberDt DATETIME2(7),
			  UpdAccTypeLevelDt DATETIME2(7),
			  RollingAmtHKD_Month NUMERIC(18,4),
			  RollingAmtHKD_Month_ExcludeUsed NUMERIC(18, 4),
			  RollingAmtHKD_OneGame NUMERIC(18, 4),
			  OneGameRolling_RollTranNo VARCHAR(14),
			  LastTranV2Rid BIGINT,
			  LastUpdUsedRollingDtTranV2Rid BIGINT,
			  LastLevelTranV2Rid BIGINT,
			  LastMemberDtTranV2Rid BIGINT,
			  LevelUsedLastRollTranNo VARCHAR(14),
			  RollingDay INT,
			  IOUOverDay INT,
			  RecKey varchar(36),
			  SysRemark NVARCHAR(1500),
			  UpdDT DATETIME2(7)
		);

	  --準備寫入AgentAccTypeSnapshot
	  CREATE TABLE #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4 (
	     IsInsert CHAR(1) DEFAULT('N'),--Y/N新增或更新
		 AgentCodeIn VARCHAR(14) PRIMARY KEY,
		 YearMth VARCHAR(6),
		 SnapshotAccountTypeFm VARCHAR(10),
		 SnapshotAccountTypeTo varchar(10),
		 UpdDT DATETIME2(7)
	  );

	END
	--------------***End Part01***  Declare Variable &  Create Temp Table-------------------------------------------

	----------Base Param------------------------------------
	BEGIN
		DECLARE 
				@pTestModel		INT = 0, 
				@pUpdDataSource VARCHAR(50) = '', --更新來源 spa.SetCounterRollingCheckOut/ spa.SetRollingCentreExchange/spa.SetRollingCentreExchangeV2 
				--/spa.SetAgentUpdate/spa.SetCapitalTran/SetProcessAgentTypeManualRecal/spa.ProcessAgentTypeImport/spa.SetProcessAgentAccountType
				@pUpdDataAction VARCHAR(20) = '', --更新的Action   CHECKOUT/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
				@pUpdDataTableName VARCHAR(50) = '', --更新Table
				@pUpdDataTableRid BIGINT = 0, --更新Ref Rid
				@pRemark NVARCHAR(500) = '', --用於eAgentAccountTypeTranV2.wRemark	
				@pSysRemark NVARCHAR(1500) = '', --系統備註, 用於記錄Log, Dev自己睇.
				@pUpdBy BIGINT = 0, --更新者
				@pReturnResultSet CHAR(1) ='N';
		INSERT INTO #sBaseDataSet_SetProcessAgentAccTypeV4(pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet)
		   SELECT pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet
			  FROM 
				OPENJSON(@pBaseJson) 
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

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentAccTypeV4)
		BEGIN
			SELECT @pDate = ds.pDate, @pTestModel = ds.TestModel, 
					@pUpdDataSource = ISNULL(ds.UpdDataSource, ''), 
					@pUpdDataAction = ISNULL(ds.UpdDataAction, ''), 
					@pUpdDataTableName = ISNULL(ds.UpdDataTableName, ''), 
					@pUpdDataTableRid = ISNULL(ds.UpdDataTableRid, ''), 
					@pRemark = ISNULL(ds.Remark, ''), 
					@pSysRemark = ISNULL(ds.SysRemark, ''),
					@pUpdBy = ISNULL(ds.UpdBy, 0), 
					@pReturnResultSet =  ISNULL(ds.ReturnResultSet, '')
				FROM #sBaseDataSet_SetProcessAgentAccTypeV4 AS ds
		END

	
		SET @pIsFmManualChangeAcctType = IIF(@pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE', 'Y','N');
		SET @pIsFmManualRecal = IIF(@pUpdDataAction = 'MANUAL_RECAL', 'Y','N');
		SET @sIsManual = IIF(@pIsFmManualChangeAcctType = 'Y' OR @pIsFmManualRecal = 'Y', 'Y','N');
		SET @sDate_DateTime = ISNULL(@pDate, @sDate_DateTime);
		SET @pDate = ISNULL(@pDate, @sDate_DateTime); --沒有傳Date GET今日

		SET @sCurSnapshotYearMth = FORMAT(DATEADD(DAY, 1, @sDate_DateTime), 'yyyyMM');
		--Monthend每月最後一天處理， 未到8:00前要更新本月， 8：00後更新下月
		IF (EOMONTH(@pDate) = @pDate) AND DATEPART(HOUR,@sNow) < 8
		BEGIN
			SET @sCurSnapshotYearMth = FORMAT(DATEADD(DAY, 0, @sDate_DateTime), 'yyyyMM');
		END


		IF @pTestModel = 20
		BEGIN
			SELECT @sCurSnapshotYearMth AS '@sCurSnapshotYearMth', @pDate AS pDate, @sDate_DateTime AS '@sDate_DateTime'
		END
		
		--2019-12-17_11:47:51 系統自動升級的, 經手人放系統 1000000000, 手動計算, 手動編輯, 更改身份, 都要經手人
		IF ISNULL(@pUpdBy,0) = 0 OR  @pUpdDataAction NOT IN('CHANGE_RULEGROUP','MANUAL_RECAL','MANUAL_CHG_ACCT_TYPE') BEGIN
			SET @pUpdBy = 1000000000;
		END

	END
	----------End Base Param--------------------------------------

	----------Main Json Data------------------------------------
	BEGIN
		INSERT INTO #sDataSet_SetProcessAgentAccTypeV4(wRowIndex, wAgentCodeIn, wCalUpKeepJson, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
					wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, 
					wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, 
					wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, 
					wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType,wIsFmManualChangeData, wIsFmChangeRuleGroup, wIsFmFirstCal,
					wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, wUsedRollingStartDt, wUsedRollingEndDt, 
					wOneGameRolling_RollTranNo, wLevelUsedLastRollTranNo, wRemark, wSysRemark, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid, wCompNo, wCageCodeIn, wSpecApprovalType)
				SELECT wRowIndex, wAgentCodeIn,wCalUpKeepJson, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
						wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, 
						wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, 
						wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, 
						wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType,wIsFmManualChangeData, wIsFmChangeRuleGroup, 
						wIsFmFirstCal, wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, 
						wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo, wLevelUsedLastRollTranNo,wRemark, wSysRemark, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid, wCompNo, wCageCodeIn, wSpecApprovalType
					FROM 
						OPENJSON(@pJson) 
						WITH (
							wRowIndex	INT , --用於查回自己方便一些
							wAgentCodeIn VARCHAR(14),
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
							wIsFmManualChangeData CHAR(1),--Y/N是否 手動更新數據.e.g. Fix數據, 或特別延長層級日期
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
							wLevelUsedLastRollTranNo VARCHAR(14),
							wRemark   NVARCHAR(500),
							wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
							wRecKey   VARCHAR(36), --每條Record重新生成, 用於關聯AgentAccType或Log
							wUpdDataSource  VARCHAR(50), --更新來源
							wUpdDataAction VARCHAR(20), --更新方法
							wUpdDataTableName VARCHAR(50), --更新的Table
							wUpdDataTableRid BIGINT,
							wCompNo INT, --OP#35598.P1 升級時記錄計算用到最新的場館
							wCageCodeIn VARCHAR(14),
							wSpecApprovalType VARCHAR(30)
						);


	END
	----------End Main Json Data------------------------------------

	BEGIN TRY 

			          

		--取得wAgentLabelElite
		CREATE TABLE #sAgentLabelElite_SetProcessAgentAccTypeV4 (
			wAgentCodeIn VARCHAR(14),
			wAgentLabelElite NVARCHAR(200)
		)

		SET @sAgentListJson = ''
		SELECT @sAgentListJson =  (
			SELECT ds.wAgentCodeIn
				FROM #sDataSet_SetProcessAgentAccTypeV4 ds
				WHERE ds.wHasUpdate = 'Y'
				FOR JSON PATH
		);

		INSERT INTO #sAgentLabelElite_SetProcessAgentAccTypeV4(wAgentCodeIn, wAgentLabelElite)
				EXEC Rollsmary.spq.GetAgentLabelEliteByAgentListV4 @sAgentListJson
		
		
		--取得RuleGroup
		  CREATE TABLE #sAgentRuleGroupList_SetProcessAgentAccTypeV4
		  (		
				AgentCodeIn	   VARCHAR(14),
				RuleGroup		VARCHAR(14),
				RuleGroupDesc	NVARCHAR(300),
				AgentLevel	    INT,
				HasFind		  CHAR(1) DEFAULT 'N'
		  );

		  SET @sAgentListJson = ''
			SELECT @sAgentListJson =  (
				SELECT AgentCodeIn = ds.wAgentCodeIn
					FROM #sDataSet_SetProcessAgentAccTypeV4 ds		
					FOR JSON PATH
			);


		  INSERT INTO #sAgentRuleGroupList_SetProcessAgentAccTypeV4(AgentCodeIn, RuleGroup, RuleGroupDesc,AgentLevel, HasFind)
			 EXEC SUNERP.spq.GetAgentRuleGroupV4  @sAgentListJson,  @sIsManual


		UPDATE ds
			  SET ds.Current_RuleGroup = sarg.RuleGroup
			FROM #sDataSet_SetProcessAgentAccTypeV4 ds
			LEFT JOIN  #sAgentRuleGroupList_SetProcessAgentAccTypeV4 AS sarg ON ds.wAgentCodeIn = sarg.AgentCodeIn
			
          

		IF @sBeginTranCount = 0 BEGIN
			PRINT('--SetProcess @sBeginTranCount P20010A---')
			BEGIN TRAN
		END

	--OP#36926 2020-02-28_19:33:19  MemberDate有延長時間 要特別處理 CheckIn,
	--2020-05-28_16:00:37 特別延長MemberDate範圍包括所有尊悅G， 尊盈A
	 UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101A1 A/G MemberDate有延長時間 要特別處理 不用Update,wMemberDate=', 
			 ds.wMemberDate_New,' ',aat.MemberDate,' /,LevelDate= ', ds.wLevelDate_New ,' ', aat.LevelDate ,'/AccountType= ',ds.wAccountType_New,' ',aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND @sIsManual = 'N' AND  aat.AccountType = ds.wAccountType_New AND LEFT(aat.AccountType,1) IN('A','G') AND  aat.MemberDate > ds.wMemberDate_New  

		
    --股東,不是手動計算, S02 LevelDate為2099的,不能改小
  	UPDATE  ds
		SET ds.wLevelDate_New = aat.LevelDate		
	  FROM #sDataSet_SetProcessAgentAccTypeV4 ds 
	  INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
	  WHERE ds.wAccountType_New = 'S02' AND ds.wAccountType_New = aat.AccountType AND wIsFmManualRecal = 'N' AND ds.wLevelDate_New < aat.LevelDate



	 --如果即時拿出來的RuleGroup跟Cal出來的wRuleGroup不一致, 則不更新
	 UPDATE ds
			  SET ds.wHasUpdate = 'N',
				 ds.wUpdateHasError = 'Y',
				 ds.wUpdateErrorRemark = CONCAT(N', #SE101A 數據異常,RuleGroup不一致, wRuleGroup=',ds.wRuleGroup,', Current_RuleGroup=',ds.Current_RuleGroup)
			FROM #sDataSet_SetProcessAgentAccTypeV4 ds 
			LEFT JOIN #sAgentRuleGroupList_SetProcessAgentAccTypeV4 AS sarg ON ds.wAgentCodeIn = sarg.AgentCodeIn
			WHERE ds.Current_RuleGroup <> ds.wRuleGroup AND ds.wHasUpdate = 'Y'


	  --如果mAgent 跟AgentAccType的Account不一致, 則不更新 
	  UPDATE ds
		 SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = N', #SE101B 數據異常, mAgent 跟AgentAccType的Account不一致,'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ds.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y'  AND  ISNULL(ma.wAccountType, '') <> ISNULL(aat.AccountType, '');
		

	 UPDATE ds
		 SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = N', #SE101C 數據異常, wAccountType_New 爲empty,'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ds.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y'  AND ISNULL(ds.wAccountType_New,'') = '';

		 --2020-02-17_15:05:15 新增 AgentAccType時, 如果MemberDate或LevelDate爲NULL 則Update
	  	 UPDATE ds
		 SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = N', #SE101C2 數據異常, MemberDate 爲NULL,'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		LEFT JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y'  AND aat.AgentCodeIn IS NULL AND ds.wMemberDate_New IS NULL        

		 UPDATE ds
		 SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = N', #SE101C2 數據異常, wLevelDate_New 爲empty,'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		LEFT JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y'  AND aat.AgentCodeIn IS NULL AND ds.wLevelDate_New IS NULL
        

	  UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101D 數據異常, wAccountType_Org <> AccountType,wAccountType_Org=', ds.wAccountType_Org,', AccountType=', aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ds.wAccountType_Org <> aat.AccountType


		UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101E 數據異常, wMemberDate_Org <> MemberDate,wMemberDate_Org=', ds.wMemberDate_Org,', MemberDate=', aat.MemberDate)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ds.wMemberDate_Org <> aat.MemberDate


		UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101F 數據異常, wLevelDate_Org <> LevelDate,wLevelDate_Org=', ds.wLevelDate_Org,', LevelDate=', aat.LevelDate)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ds.wLevelDate_Org <> aat.LevelDate


		--SUNERP.dbo.fnGetIsAccountTypeInRuleGroupV4(wRuleGroup,r.wAccountType_Cal) = 'Y'
		UPDATE ds
			SET ds.wHasUpdate = 'N',
				ds.wUpdateHasError = 'Y',
			   ds.wUpdateErrorRemark = CONCAT(N', #SE101G 數據異常,當前的wAccountType_New不是所在的級別, wRuleGroup=', ds.wRuleGroup,', wAccountType_New=', ds.wAccountType_New)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		WHERE ds.wHasUpdate = 'Y' AND SUNERP.dbo.fnGetIsAccountTypeInRuleGroupV4(wRuleGroup,ds.wAccountType_New) = 'N'


	  UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101H 數據異常, 層級& Date沒更新, 不用Update,wMemberDate=', 
			 ds.wMemberDate_New,' ',aat.MemberDate,' /,LevelDate= ', ds.wLevelDate_New ,' ', aat.LevelDate ,'/AccountType= ',ds.wAccountType_New,' ',aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ds.wMemberDate_New = aat.MemberDate AND ds.wLevelDate_New = aat.LevelDate AND ds.wAccountType_New = aat.AccountType


	  --類別相同, 未過期, 又不是手動, 不降級
	  
	  UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101I 數據異常, 未過期, 又不是手動, 不降級,wMemberDate=', 
			 ds.wMemberDate_New,' ',aat.MemberDate,' /,LevelDate= ', ds.wLevelDate_New ,' ', aat.LevelDate ,'/AccountType= ',ds.wAccountType_New,' ',aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND aat.RuleGroup = ds.wRuleGroup AND SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup, wAccountType_Org,wAccountType_New) < 0
			  AND CAST(aat.MemberDate AS DATE) > @pDate AND CAST(aat.LevelDate AS DATE) > @pDate
			 AND ISNULL(@sIsManual,'') <> 'Y';



	 --狀態爲T的,又不是手動, 過期才更新會籍
	 	  UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101J 狀態爲T的,又不是手動, 過期才更新會籍,wMemberDate=', 
			 ds.wMemberDate_New,' ',aat.MemberDate,' /,LevelDate= ', ds.wLevelDate_New ,' ', aat.LevelDate ,'/AccountType= ',ds.wAccountType_New,' ',aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		INNER JOIN Rollsmary.dbo.mAgent AS ma  ON ds.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ma.wStatus = 'T' 
			  AND CAST(aat.MemberDate AS DATE) > @pDate AND CAST(aat.LevelDate AS DATE) > @pDate
			 AND ISNULL(@sIsManual,'') <> 'Y';

		--停用的,又不是股東, 只能更改爲N01
	  UPDATE ds
			SET ds.wHasUpdate = 'N',
			 ds.wUpdateHasError = 'Y',
			 ds.wUpdateErrorRemark = CONCAT(N', #SE101K 狀態爲T的,停用的,又不是股東, 只能到過期後更改爲N01,wMemberDate=', 
			 ds.wMemberDate_New,' ',aat.MemberDate,' /,LevelDate= ', ds.wLevelDate_New ,' ', aat.LevelDate ,'/AccountType= ',ds.wAccountType_New,' ',aat.AccountType)
		FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
		INNER JOIN dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
		INNER JOIN Rollsmary.dbo.mAgent AS ma  ON ds.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ds.wHasUpdate = 'Y' AND ma.wStatus = 'T' 
			  AND (CAST(aat.MemberDate AS DATE) <= @pDate OR  CAST(aat.LevelDate AS DATE) <= @pDate)
			  AND ds.wRuleGroup <> 'SHARE' AND ds.wAccountType_New <> 'N01'
			 AND ISNULL(@sIsManual,'') <> 'Y';

		--每月最後一天, 要先Run了DailyAllAgent才寫入Snapshot, 
			DECLARE @sDailyAllAgentLogUpdDataAction VARCHAR(30) = ''
			SET @sDailyAllAgentLogUpdDataAction = CONCAT('DAILY_ALL_AGENT_DONE_',FORMAT(@sNow, 'yyyyMMdd'));
			SET @sIsRunDailyAllAgent = 'N'
			IF EXISTS(SELECT 1 FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.AgentCodeIn = '' AND aatl.UpdDataAction = @sDailyAllAgentLogUpdDataAction)
			BEGIN
				SET @sIsRunDailyAllAgent = 'Y'
			END



		 --特別處理
		--DELETE FROM #sUpdateAgentList_Gen WHERE (ISNULL(@pIsManual,'N') = 'N' AND wHasUpdate = 'N') OR (ISNULL(@pIsManual,'N') = 'Y')
		DECLARE @sDt20191231 DATETIME2(7) = '2019-12-31 23:59:59'
		DECLARE @sIsSpecalKeepInDt20191231 CHAR(1) = 'N'; --Y執行特別處理  N不用執行

		IF @pDate < '2019-12-31' AND NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'CalAgentAccountTypeUpDownV4_Version' AND mst.wValue  = 'V4.3')
		BEGIN
			SET @sIsSpecalKeepInDt20191231 = 'Y'
		END

		IF  DATEDIFF(DAY,'2019-12-31',@pDate) = 0  AND NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'CalAgentAccountTypeUpDownV4_Version' AND mst.wValue  = 'V4.3')
		BEGIN
			IF @sIsRunDailyAllAgent = 'N' AND @pUpdDataAction <> 'DAILY_ALL_AGENT' 
			BEGIN
				SET @sIsSpecalKeepInDt20191231 = 'Y';
			END
		END

		--臨時刪除平級的,並且層級日期算出的還小的
		IF @sIsSpecalKeepInDt20191231 = 'Y'--想將保留期延到12月31, 不想這個月有人降級
		BEGIN


			--Case 2. 類變相同.e.g.都是A, 層級變小. e.g. A03-->A02, 那就保留A03
			UPDATE 	#sDataSet_SetProcessAgentAccTypeV4 SET wHasUpdate = 'N' ,wSysRemark = CONCAT(N', #SE102A 想將保留期延到12月31, 不想這個月有人降級 ',wSysRemark) 
								WHERE wHasUpdate = 'Y'  AND LEFT(wAccountType_Org,1) =  LEFT(wAccountType_New,1) AND wRuleGade_New < wRuleGade_Org AND wAccountType_Org IN ('A02','A03','A04','G02','G03','G04','G05','G06','S01','S02') 
								AND ISNULL(@pIsFmManualChangeAcctType,'') <> 'Y' --手動時不限制
						
			--或從不是N01, 變爲N01, 也不能改, 所以Delete(--GAMBLER/AGENT/SHARE)
			--玩家(類別未變時, 不能從'G02','G03','G04','G05','G06'-->N01)k
			UPDATE #sDataSet_SetProcessAgentAccTypeV4 SET wHasUpdate = 'N',wSysRemark = CONCAT(N', #SE102B 想將保留期延到12月31, 不想這個月有人降級 ',wSysRemark) 
				WHERE wHasUpdate = 'Y' AND   wAccountType_New = 'N01'  AND wRuleGroup = 'GAMBLER' AND wAccountType_Org  IN('G02','G03','G04','G05','G06') AND ISNULL(@pIsFmManualChangeAcctType,'') <> 'Y' --手動時不限制

			--代理(類別未變時, 不能從A02, A03,A04-->N01)
			UPDATE #sDataSet_SetProcessAgentAccTypeV4 SET wHasUpdate = 'N',wSysRemark = CONCAT(N', #SE102C 想將保留期延到12月31, 不想這個月有人降級 ',wSysRemark) 
				WHERE wHasUpdate = 'Y' AND   wAccountType_New = 'N01'  AND wRuleGroup = 'AGENT' AND wAccountType_Org  IN('A02','A03','A04') AND ISNULL(@pIsFmManualChangeAcctType,'') <> 'Y' --手動時不限制
					

			 --用AccountType來Check
			 UPDATE #sDataSet_SetProcessAgentAccTypeV4 SET wHasUpdate = 'N',wSysRemark = CONCAT(N', #SE102D 想將保留期延到12月31, 不想這個月有人降級 ',wSysRemark) 
				WHERE  wHasUpdate = 'Y' AND   wRuleGroup IN('GAMBLER','AGENT','SHARE') AND sunerp.dbo.fnGetAccountTypeFmToGradeUpRankV4(wRuleGroup, wAccountType_Org,wAccountType_New) < 0 AND ISNULL(@pIsFmManualChangeAcctType,'') <> 'Y' --手動時不限制


			--Case 1.層級不變e.g. 都是A03, 但LevelDate<='12月31日'的 直接換爲 '12月31日'更改
			UPDATE  u
				SET u.wLevelDate_New = IIF(u.wLevelDate_New < @sDt20191231, @sDt20191231, u.wLevelDate_New),
				wSysRemark = CONCAT(N', #SE103A  LevelDate更改爲 12月31日',wSysRemark) 
			 FROM #sDataSet_SetProcessAgentAccTypeV4 u WHERE wHasUpdate = 'Y' AND  wAccountType_Org =  wAccountType_New AND wLevelDate_New < @sDt20191231;

			--Case 3.換身份, 從玩家, 變爲代理 e.g.  G03-->A03,   (1).層級變爲:A03,  (2).如果LevelDate<='12月31日'的直接換爲 '12月31日'
			UPDATE u
				SET u.wLevelDate_New = IIF(u.wLevelDate_New < @sDt20191231, @sDt20191231, u.wLevelDate_New),
				 wSysRemark = CONCAT(N', #SE103B  LevelDate更改爲 12月31日',wSysRemark) 
			 FROM #sDataSet_SetProcessAgentAccTypeV4 u WHERE wHasUpdate = 'Y' AND   u.wAccountType_New IN ('A02','A03','A04','G02','G03','G04','G05','G06','S01','S02') ;

		END

		
		--初始一些null Value
		UPDATE ds
		SET ds.wRecKey = ISNULL(ds.wRecKey,CONVERT(VARCHAR(36), NEWID())),
			 ds.wSysRemark = CONCAT(@pSysRemark, ' ',ds.wSysRemark),
			 ds.wRemark = IIF(ISNULL(ds.wRemark,'') <> '', ds.wRemark, @pRemark)
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds

		-- 2020-01-05_10:24:23 OP#35351 因為離場後更新了會籍日期已新增記錄
		UPDATE ds
		SET ds.wRemark = N'因為離場後更新了會籍日期已新增記錄'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		WHERE ds.wHasUpdate = 'Y' AND ds.wLevelDate_Org = ds.wLevelDate_New AND ds.wAccountType_Org = ds.wAccountType_New AND ds.wMemberDate_Org <> ds.wMemberDate_New
		AND @pRemark = N'離場升級' AND @pUpdDataAction = 'CHECKOUT'


		-- 2021-02-24 OP#35351  [新會籍] 在編輯資訊內計算會籍/轉換身份需要在新查易內新增記錄 - 因為延伸了級別時間而新增記錄
		UPDATE ds
		SET ds.wRemark = N'因為延伸了級別時間而新增記錄'
		FROM #sDataSet_SetProcessAgentAccTypeV4 ds
		WHERE ds.wHasUpdate = 'Y' AND ds.wLevelDate_Org <> ds.wLevelDate_New AND ds.wAccountType_Org = ds.wAccountType_New AND ds.wMemberDate_Org = ds.wMemberDate_New
		AND @pRemark = N'離場升級' AND @pUpdDataAction = 'CHECKOUT'

		IF @pTestModel = 5
		BEGIN
			SELECT wHasUpdate,wUpdateHasError,wUpdateErrorRemark,* FROM #sDataSet_SetProcessAgentAccTypeV4
		END
			

	   -------準備寫入前, 先寫到Temp Table------------------
	   BEGIN 
			EXEC Rollsmary.dbo.spaNextSeq @pCompNo = @pMainCompNo, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;

		   ;WITH cteAgentAccountTypeTranV2 AS (
				SELECT
					RowID = 0, 
					wHasUpdate = ds.wHasUpdate,
					wBatchNo = @sBatchNo, ds.wDate, ds.wAgentCodeIn, wAccountTypeFm = ds.wAccountType_Org, wAccountTypeTo = ds.wAccountType_New,
					wStatus = '',
					wUpdBy = @pUpdBy, wUpdDt = @sNow, wValidDate = IIF(ds.wMemberDate_New > ds.wLevelDate_New, ds.wLevelDate_New, ds.wMemberDate_New), 
					wNewStarCount = 0, wRollingAmt = ISNULL(ds.wRollingAmtHKD_Month, 0), wIsManual = IIF(ds.wIsFmManualRecal = 'Y' OR ds.wIsFmManualChangeAcctType = 'Y' , 'Y','N') , 
					wStarCount = 0, wKingCount = 0,
					wRemark = ds.wRemark, wMemberDate = ds.wMemberDate_New, wLevelDate = ds.wLevelDate_New, 
					wAgentLabelElite = '', 
					wPopStarCount = 0, wPrePopStarCount = 0, wPreStarCount = 0, 
					wRecStatus ='A', 
					wLastTranV2Rid = ISNULL(aat.LastTranV2Rid, 0),
					ds.wRollingMaxDate, 
					ds.wUsedRollingStartDt, 
					wUsedRollingEndDt,
					wIsFmManualChangeAcctType = ISNULL(ds.wIsFmManualChangeAcctType,'N'), 
					wIsFmManualChangeData = ISNULL(ds.wIsFmManualChangeData, 'N'),
					wIsFmManualRecal = ISNULL(ds.wIsFmManualRecal,'N'), 
					wIsFmChangeRuleGroup = ISNULL(ds.wIsFmChangeRuleGroup,''), 
					wIsFmFirstCal = ISNULL(ds.wIsFmFirstCal,''), wIsFmExpired = ISNULL(ds.wIsFmExpired,''),
					wRsIsUp = ISNULL(ds.wRsIsUp,''), wRsIsDown = ISNULL(ds.wRsIsDown,''), 
					wRsIsUpdAccTypeLevel = IIF(ds.wAccountType_Org <> ds.wAccountType_New OR ds.wLevelDate_Org <> ds.wLevelDate_New, 'Y','N'), 
					wRsIsExtendMemberDt = ISNULL(wRsIsExtendMemberDt,''), 
					wRsIsExtendLevelDt = ISNULL(wRsIsExtendLevelDt,''), 
					wRsIsUpdUsedRollingDt = ISNULL(wRsIsUpdUsedRollingDt,''), 
					wRsIsThisMonthNearlyDown = ISNULL(wRsIsThisMonthNearlyDown,''),
					wRuleGroupFm = COALESCE(aat.RuleGroup, ds.wRuleGroup, ''), 
					wRuleGroupTo = ISNULL(ds.wRuleGroup, ''), 
					wSnapshotAccountTypeFm = ISNULL(aats.AccountType,''), 
					wSnapshotAccountTypeTo = ISNULL(aats.AccountType,''), --後面要更新, 用生成的#sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4
					wRuleCheckType = ISNULL(ds.wRuleCheckType_New, ''),
					wRuleYearMth = ISNULL(ds.wRuleYearMth_New, ''), 
					wRollingAmtHKD_Month = ISNULL(wRollingAmtHKD_Month, 0), 
					wRollingAmtHKD_Month_ExcludeUsed = ISNULL(wRollingAmtHKD_Month_ExcludeUsed, 0), 
					wRollingAmtHKD_OneGame = ISNULL(wRollingAmtHKD_OneGame, 0), 
					wOneGameRolling_RollTranNo = ISNULL(wOneGameRolling_RollTranNo, ''), 
					wLevelUsedLastRollTranNo = ISNULL(wLevelUsedLastRollTranNo, ''),
					wRollingDay = ISNULL(wRollingDay, 0), 
					wIOUOverDay = ISNULL(wIOUOverDay, 0), 
					wSysRemark = ISNULL(wSysRemark,''), 
					wCalUpKeepJson = ISNULL(ds.wCalUpKeepJson,''),
					wRecKey = ISNULL(wRecKey,''),
					wMemberDateOrg = ds.wMemberDate_Org, wLevelDateOrg = ds.wLevelDate_Org,
					wUpdDataSource = ISNULL(wUpdDataSource, @pUpdDataSource), 
					wUpdDataAction = ISNULL(wUpdDataAction, @pUpdDataAction), 
					wUpdDataTableName = ISNULL(ds.wUpdDataTableName, @pUpdDataTableName), 
					wUpdDataTableRid = ISNULL(ds.wUpdDataTableRid, @pUpdDataTableRid), 
					wUpdCompNo = ISNULL(ds.wCompNo, 0),
					wUpdCageCodeIn = ISNULL(wCageCodeIn, ''),
					wSpecApprovalType = ISNULL(wSpecApprovalType,'')
				FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
				LEFT JOIN  SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ds.wAgentCodeIn
				LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot AS aats ON aats.AgentCodeIn = ds.wAgentCodeIn AND aats.YearMth = @sCurSnapshotYearMth
				WHERE ds.wHasUpdate = 'Y'
		   )
		  INSERT INTO #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4(RowID, wHasUpdate, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wStatus, wUpdBy, wUpdDt, wValidDate, wNewStarCount, wRollingAmt, 
				wIsManual, wStarCount, wKingCount, wRemark, wMemberDate, wLevelDate, wAgentLabelElite, wPopStarCount, wPrePopStarCount, wPreStarCount, 
				wRecStatus, wLastTranV2Rid, wRollingMaxDate, wUsedRollingStartDt, wUsedRollingEndDt, wIsFmManualChangeAcctType,wIsFmManualChangeData, wIsFmManualRecal, wIsFmChangeRuleGroup, wIsFmFirstCal, wIsFmExpired, 
				wRsIsUp, wRsIsDown, wRsIsUpdAccTypeLevel, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, 
				wRuleGroupFm, wRuleGroupTo, wSnapshotAccountTypeFm, wSnapshotAccountTypeTo, wRuleCheckType, wRuleYearMth, wRollingAmtHKD_Month, wRollingAmtHKD_Month_ExcludeUsed, wRollingAmtHKD_OneGame, wOneGameRolling_RollTranNo, 
				wLevelUsedLastRollTranNo, wRollingDay, wIOUOverDay, wSysRemark, wCalUpKeepJson, wRecKey, wMemberDateOrg, wLevelDateOrg, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid, wUpdCompNo, wUpdCageCodeIn, wSpecApprovalType)
			  SELECT v.RowID, v.wHasUpdate, v.wBatchNo, v.wDate, v.wAgentCodeIn, v.wAccountTypeFm, v.wAccountTypeTo, v.wStatus, v.wUpdBy, v.wUpdDt, v.wValidDate, v.wNewStarCount, v.wRollingAmt,
				v.wIsManual, v.wStarCount, v.wKingCount, v.wRemark, v.wMemberDate, v.wLevelDate, v.wAgentLabelElite, v.wPopStarCount, v.wPrePopStarCount, v.wPreStarCount, 
				v.wRecStatus, v.wLastTranV2Rid, v.wRollingMaxDate, v.wUsedRollingStartDt, v.wUsedRollingEndDt, v.wIsFmManualChangeAcctType, v.wIsFmManualChangeData, v.wIsFmManualRecal, v.wIsFmChangeRuleGroup, v.wIsFmFirstCal, v.wIsFmExpired, 
				  wRsIsUp, wRsIsDown, wRsIsUpdAccTypeLevel, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown,
				wRuleGroupFm, wRuleGroupTo, wSnapshotAccountTypeFm, wSnapshotAccountTypeTo, wRuleCheckType, wRuleYearMth, wRollingAmtHKD_Month, wRollingAmtHKD_Month_ExcludeUsed, wRollingAmtHKD_OneGame, wOneGameRolling_RollTranNo, 
				wLevelUsedLastRollTranNo, wRollingDay, wIOUOverDay, wSysRemark, v.wCalUpKeepJson, wRecKey,wMemberDateOrg, wLevelDateOrg, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid, wUpdCompNo, wUpdCageCodeIn, v.wSpecApprovalType
				FROM cteAgentAccountTypeTranV2 v

			--Update AgentAccTypeSnapshot
		    
			IF (EOMONTH(@pDate) <> @pDate)  OR (@sIsRunDailyAllAgent = 'Y') OR 
							(@pUpdDataAction <> 'DAILY_ALL_AGENT' AND @sIsRunDailyAllAgent = 'N' AND (EOMONTH(@pDate) = @pDate) AND DATEPART(HOUR,@sNow) < 8) --加上 Monthend每月最後一天特別處理， 未到8:00前要更新本月Snapshot 
			BEGIN
				;WITH cteAgentAccTypeSnapshot AS (
					SELECT  IsInsert = IIF(aats.AgentCodeIn IS NULL, 'Y','N'), 
							AgentCodeIn = ds.wAgentCodeIn,
							YearMth = @sCurSnapshotYearMth,
							ISNULL(aats.AccountType,ds.wAccountType_New) AS SnapshotAccountTypeFm, 
							ds.wAccountType_New AS SnapshotAccountTypeTo,
							aats.UpdDT
						FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
						LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot AS aats ON ds.wAgentCodeIn = aats.AgentCodeIn AND aats.YearMth = @sCurSnapshotYearMth
						WHERE ds.wHasUpdate = 'Y' AND  ds.wAccountType_Org = 'N01' AND ds.wAccountType_New <> 'N01' AND ds.wAccountType_New <> '' AND (aats.AgentCodeIn IS NULL OR aats.AccountType = 'N01')
				)
				INSERT INTO #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4(IsInsert, AgentCodeIn, YearMth, SnapshotAccountTypeFm, SnapshotAccountTypeTo, UpdDT)
					SELECT caats.IsInsert,caats.AgentCodeIn, caats.YearMth, caats.SnapshotAccountTypeFm, caats.SnapshotAccountTypeTo, caats.UpdDT
						FROM cteAgentAccTypeSnapshot caats;

			  IF @pTestModel = 20
			  BEGIN
				SELECT 'EOMONTH(@pDate) <> @pDate', EOMONTH(@pDate), @pDate, @sIsRunDailyAllAgent
			  END

		   END


		   UPDATE  ds
				  SET ds.wSnapshotAccountTypeFm = COALESCE(aats.AccountType, aats_new.SnapshotAccountTypeFm,''), 
					   ds.wSnapshotAccountTypeTo = COALESCE(aats.AccountType, aats_new.SnapshotAccountTypeTo,'')
			   FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS ds
			   LEFT JOIN #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4 AS aats_new ON ds.wAgentCodeIn = aats_new.AgentCodeIn
			   LEFT JOIN  SUNERP.dbo.AgentAccTypeSnapshot AS aats ON ds.wAgentCodeIn = aats.AgentCodeIn AND aats.YearMth = @sCurSnapshotYearMth
			   WHERE ds.wHasUpdate = 'Y';
			   
		
		  --Update AgentLabelElite
		  UPDATE saattv2
			 SET saattv2.wAgentLabelElite = ale.wAgentLabelElite
			FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS saattv2
			INNER JOIN #sAgentLabelElite_SetProcessAgentAccTypeV4 AS ale ON ale.wAgentCodeIn = saattv2.wAgentCodeIn;


		END
	   -------End 準備寫入前, 先寫到Temp Table------------------

	  IF @pTestModel <> 0
	  BEGIN
		  SELECT @pPreviewHistJson  = (
			  SELECT  HistVersion = @sPreviewHistVersion, HistCrtTimestamp = @sNow,*
					FROM SUNERP.dbo.AgentAccType AS aat
					LEFT JOIN #sDataSet_SetProcessAgentAccTypeV4 AS ds ON ds.wAgentCodeIn = aat.AgentCodeIn
					WHERE @pUpdDataAction = 'DAILY_ALL_AGENT' and (@pUpdDataSource <> 'spa.DailyAgentAccountTypeUpDownV4_Preview_1Agent' OR ds.wAgentCodeIn IS NOT NULL)
					FOR JSON PATH
			);
	 END

	  ----實際寫入Db--------------
	   BEGIN 

		   --月底寫Log
		   IF (EOMONTH(@pDate) = @pDate) AND @pUpdDataAction = 'DAILY_ALL_AGENT'
		   BEGIN
					--寫AgentAccTypeHist
				DECLARE @sVersion VARCHAR(20) = CONCAT('V',FORMAT(@pDate,'yyyy.MM.dd'),''),
					  @sHistCrtTimestamp DATETIME2(7) = dbo.fnUTC8Now();
				INSERT INTO SUNERP_Log.dbo.AgentAccTypeHist
					SELECT @sVersion AS HistVersion,@sNow AS HistCrtTimestamp,*
					FROM SUNERP.dbo.AgentAccType AS aat;

		   END


			   --#sAgentAccType_SetProcessAgentAccTypeV4

			--Update mAgent
			UPDATE
				ma
				SET ma.wAccountType = ds.wAccountType_New,
					ma.wUpdDt = @sNow,--Limo 有有更改wAccountType時才需要傳(更新wUpdDt時, Limo會自動Get),  2019-11-29_11:18:27
					ma.wUpdBy = @pUpdBy
				FROM Rollsmary.dbo.mAgent AS ma
				INNER JOIN  #sDataSet_SetProcessAgentAccTypeV4 AS ds ON ma.wAgentCodeIn = ds.wAgentCodeIn
				WHERE ds.wHasUpdate = 'Y' AND  ma.wAccountType <> ds.wAccountType_New



			--Update eAgentAccountTypeTranV2
			SET @sUpdateBaseJson = ''
			SET @sUpdateJson = ''
			SELECT @sUpdateBaseJson = (
				   SELECT  @pTestModel AS TestMode, '' AS NonceToken, @sBatchNo AS BatchNo,@sNow AS LastUpdDT FOR JSON PATH				    
				);
			SELECT @sUpdateJson =  (
					SELECT ds.RowID, ds.wBatchNo, ds.wDate, ds.wAgentCodeIn, ds.wAccountTypeFm, ds.wAccountTypeTo, ds.wStatus, ds.wUpdBy, ds.wUpdDt, ds.wValidDate, 
							ds.wNewStarCount, ds.wRollingAmt, ds.wIsManual, ds.wStarCount, ds.wKingCount, ds.wRemark, ds.wMemberDate, ds.wLevelDate, ds.wAgentLabelElite, 
							ds.wPopStarCount, ds.wPrePopStarCount, ds.wPreStarCount, ds.wRecStatus, ds.wLastTranV2Rid, ds.wRollingMaxDate, ds.wUsedRollingStartDt, 
							ds.wUsedRollingEndDt, ds.wIsFmManualChangeAcctType, ds.wIsFmManualChangeData, ds.wIsFmManualRecal, ds.wIsFmChangeRuleGroup, ds.wIsFmFirstCal, ds.wIsFmExpired, 
							ds.wRsIsUp, ds.wRsIsDown, ds.wRsIsUpdAccTypeLevel, ds.wRsIsExtendMemberDt, ds.wRsIsExtendLevelDt, ds.wRsIsUpdUsedRollingDt, ds.wRsIsThisMonthNearlyDown, 
							ds.wRuleGroupFm, ds.wRuleGroupTo, ds.wSnapshotAccountTypeFm, ds.wSnapshotAccountTypeTo, ds.wRuleCheckType, ds.wRuleYearMth, ds.wRollingAmtHKD_Month, 
							ds.wRollingAmtHKD_Month_ExcludeUsed, ds.wRollingAmtHKD_OneGame, ds.wOneGameRolling_RollTranNo, ds.wLevelUsedLastRollTranNo, ds.wRollingDay, 
							ds.wIOUOverDay, ds.wSysRemark, ds.wRecKey, ds.wMemberDateOrg, ds.wLevelDateOrg, ds.wUpdDataSource, ds.wUpdDataAction, ds.wUpdDataTableName, ds.wUpdDataTableRid,
							ds.wUpdCompNo, ds.wUpdCageCodeIn, ds.wSpecApprovalType
						FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS ds
						WHERE ds.wHasUpdate = 'Y'
						FOR JSON PATH
				);

			IF @pTestModel = 5
			BEGIN
			  SELECT @sUpdateJson;
			END

			IF ISNULL(@sUpdateJson,'') <> ''
			BEGIN
				EXEC Rollsmary.spa.SetAgentAccountTypeTranV4 @pBaseJson= @sUpdateBaseJson, -- nvarchar(max)
									  @pJson=@sUpdateJson, -- nvarchar(max)
									  @pActionType='I', -- char(1)
									  @pMainCompNo=@pMainCompNo, -- int
									  @pReturnResultSet='N', -- char(1)
									  @pErrCode=@pErrCode OUTPUT, -- int
									  @pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)
		  

	  			IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
			END

			--更新回
			UPDATE dtl
					SET dtl.RowID = eaattv.RowID,
						dtl.wUpdDt = eaattv.wUpdDt
				FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS dtl
				INNER JOIN Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv ON dtl.wRecKey = eaattv.wRecKey
				WHERE dtl.wHasUpdate = 'Y';
		   



			;WITH cteAgentAccType AS (
					SELECT IsInsert = IIF(aat.AgentCodeIn IS NULL, 'Y','N'), 
							AgentCodeIn = dtl.wAgentCodeIn, 
							CrtTimestamp = ISNULL(aat.CrtTimestamp, @sNow), 
							AccountType = dtl.wAccountTypeTo, 
							MemberDate = dtl.wMemberDate, 
							LevelDate = dtl.wLevelDate, 
							RollingMaxDate = dtl.wRollingMaxDate, 	
							LastAccountTypeOrg = dtl.wAccountTypeFm,
							RuleGroup = dtl.wRuleGroupTo, 
							RuleCheckType = dtl.wRuleCheckType, 		
							RollingAmtHKD_Month = dtl.wRollingAmtHKD_Month, 
							RollingAmtHKD_Month_ExcludeUsed = dtl.wRollingAmtHKD_Month_ExcludeUsed, 
							RollingAmtHKD_OneGame = dtl.wRollingAmtHKD_OneGame, 
							OneGameRolling_RollTranNo = dtl.wOneGameRolling_RollTranNo, 
							RollingDay = dtl.wRollingDay, 
							IOUOverDay = dtl.wIOUOverDay, 
							RecKey = dtl.wRecKey,
							SysRemark = dtl.wSysRemark, 
							CalUpKeepJson = dtl.wCalUpKeepJson,
							aat.UpdDT,
							---------以下這些Field要計算才得知---------------
							UpdAccTypeMemberDt = IIF(ISNULL(ds.wMemberDate_Org,@sNullDateUseMinCompare) <> ISNULL(ds.wMemberDate_New,@sNullDateUseMinCompare), dtl.wUpdDt, aat.UpdAccTypeMemberDt), 
							UpdAccTypeLevelDt = IIF(dtl.wRsIsUpdAccTypeLevel = 'Y', dtl.wUpdDt, aat.UpdAccTypeLevelDt), 
							LastLevelIsFmManual = IIF(dtl.wIsFmManualChangeAcctType = 'Y' OR ds.wIsFmManualRecal = 'Y','Y','N'), 
							LastLevelIsFmManualChangeAcctType = ISNULL(dtl.wIsFmManualChangeAcctType, 'N'),
							LastLevelIsFmManualChangeData = ISNULL(dtl.wIsFmManualChangeData, 'N'),
							LastLevelIsFmManualRecal = ISNULL(ds.wIsFmManualRecal, 'N'),
							UsedRollingStartDt = (CASE WHEN dtl.wRuleGroupTo IN('AGENT','SHARE', 'OTHER')  THEN NULL --只有尊悅(GAMBLER玩家)時, 才需要計UsedRolling Dt
												  WHEN dtl.wAccountTypeTo IN('N01','G01') THEN NULL  --N01或G01時,不算UsedRolling Dt
												  WHEN dtl.wIsFmManualChangeAcctType = 'Y' THEN aat.UsedRollingStartDt --手動編輯時, 不更改UsedRolling Dt
												  WHEN dtl.wRsIsUp = 'Y' THEN  NULL  --升級時, 不算開始時間
												  ELSE dtl.wUsedRollingStartDt 
											   END), 
							UsedRollingEndDt = (CASE WHEN dtl.wRuleGroupTo IN('AGENT','SHARE', 'OTHER')  THEN NULL --只有尊悅(GAMBLER玩家)時, 才需要計UsedRolling Dt
												  WHEN dtl.wAccountTypeTo IN('N01','G01') THEN NULL  --N01或G01時,不算UsedRolling Dt
												  WHEN dtl.wIsFmManualChangeAcctType = 'Y' THEN aat.UsedRollingEndDt --手動編輯時, 不更改UsedRolling Dt
												  ELSE dtl.wUsedRollingEndDt 
											   END) , 
							LastTranV2Rid = dtl.RowID, 
							LastLevelTranV2Rid = IIF(dtl.wRsIsUpdAccTypeLevel = 'Y', dtl.RowID, aat.LastLevelTranV2Rid), 
							LastMemberDtTranV2Rid = IIF(ISNULL(ds.wMemberDate_Org,@sNullDateUseMinCompare) <> ds.wMemberDate_New, dtl.RowID, aat.LastMemberDtTranV2Rid), 
							LevelUsedLastRollTranNo = IIF(dtl.wRsIsUpdAccTypeLevel = 'Y',dtl.wLevelUsedLastRollTranNo, aat.LevelUsedLastRollTranNo),
							aat.LastUpdUsedRollingDtTranV2Rid
						FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS dtl
						INNER JOIN  #sDataSet_SetProcessAgentAccTypeV4 AS ds ON dtl.wAgentCodeIn = ds.wAgentCodeIn
						LEFT JOIN  SUNERP.dbo.AgentAccType AS aat ON aat.AgentCodeIn = dtl.wAgentCodeIn
						WHERE ds.wHasUpdate = 'Y'
				)
				INSERT INTO #sAgentAccType_SetProcessAgentAccTypeV4(IsNew, AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate, UsedRollingStartDt, UsedRollingEndDt, 
									LastAccountTypeOrg,RuleGroup, RuleCheckType, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType, LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, 
									RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, LastLevelTranV2Rid,
									LastMemberDtTranV2Rid, LevelUsedLastRollTranNo, RollingDay, IOUOverDay, RecKey, SysRemark, UpdDT)
						SELECT caat.IsInsert, caat.AgentCodeIn, caat.CrtTimestamp, caat.AccountType, caat.MemberDate, caat.LevelDate, caat.RollingMaxDate, caat.UsedRollingStartDt, caat.UsedRollingEndDt, 
						caat.LastAccountTypeOrg, caat.RuleGroup, caat.RuleCheckType,  caat.LastLevelIsFmManual, caat.LastLevelIsFmManualChangeAcctType, caat.LastLevelIsFmManualChangeData, caat.LastLevelIsFmManualRecal, caat.UpdAccTypeMemberDt, caat.UpdAccTypeLevelDt, 
						caat.RollingAmtHKD_Month, caat.RollingAmtHKD_Month_ExcludeUsed, caat.RollingAmtHKD_OneGame, caat.OneGameRolling_RollTranNo, 
						ISNULL(caat.LastTranV2Rid,0), ISNULL(caat.LastUpdUsedRollingDtTranV2Rid,0), ISNULL(caat.LastLevelTranV2Rid,0), ISNULL(caat.LastMemberDtTranV2Rid,0), 
								caat.LevelUsedLastRollTranNo, caat.RollingDay, caat.IOUOverDay, caat.RecKey, caat.SysRemark, caat.UpdDT
							FROM cteAgentAccType caat;

			--更新 LastUpdUsedRollingDtTranV2Rid
			UPDATE ds
				SET	ds.LastUpdUsedRollingDtTranV2Rid =  
						(IIF(ISNULL(ds.UsedRollingStartDt, @sNullDateUseMinCompare) <> ISNULL(aat.UsedRollingStartDt, @sNullDateUseMinCompare) OR ISNULL(ds.UsedRollingEndDt,@sNullDateUseMinCompare) <> ISNULL(aat.UsedRollingEndDt, @sNullDateUseMinCompare), 
								ds.LastTranV2Rid, aat.LastUpdUsedRollingDtTranV2Rid))                        
				FROM #sAgentAccType_SetProcessAgentAccTypeV4 AS ds
					LEFT JOIN  SUNERP.dbo.AgentAccType AS aat ON ds.AgentCodeIn = ds.AgentCodeIn
		

			--Update  AgentAccType;
			INSERT INTO SUNERP.dbo.AgentAccType(AgentCodeIn, CrtTimestamp, AccountType, MemberDate, LevelDate, RollingMaxDate, UsedRollingStartDt, UsedRollingEndDt, LastAccountTypeOrg, RuleGroup, 
						RuleCheckType, LastLevelIsFmManual, LastLevelIsFmManualChangeAcctType, LastLevelIsFmManualChangeData, LastLevelIsFmManualRecal, UpdAccTypeMemberDt, UpdAccTypeLevelDt, 
						RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LastTranV2Rid, LastUpdUsedRollingDtTranV2Rid, 
						LastLevelTranV2Rid, LastMemberDtTranV2Rid, LevelUsedLastRollTranNo, RollingDay, IOUOverDay, SysRemark, UpdRecKey, UpdBy, UpdDT)
				  SELECT  ds.AgentCodeIn, ds.CrtTimestamp, ds.AccountType, ds.MemberDate, ds.LevelDate, ds.RollingMaxDate, ds.UsedRollingStartDt, ds.UsedRollingEndDt, ISNULL(ds.LastAccountTypeOrg,''), ds.RuleGroup, 
				  ISNULL(ds.RuleCheckType,''), ISNULL(ds.LastLevelIsFmManual,''), ISNULL(ds.LastLevelIsFmManualChangeAcctType,''), ISNULL(ds.LastLevelIsFmManualChangeData,''), 
				   ISNULL(ds.LastLevelIsFmManualRecal,''), ISNULL(ds.UpdAccTypeMemberDt,@sNow), ISNULL(ds.UpdAccTypeLevelDt,@sNow), 
				  ISNULL(ds.RollingAmtHKD_Month,0), ISNULL(ds.RollingAmtHKD_Month_ExcludeUsed,0), ISNULL(ds.RollingAmtHKD_OneGame,0), ISNULL(ds.OneGameRolling_RollTranNo,''), ds.LastTranV2Rid, 
				  ISNULL(ds.LastUpdUsedRollingDtTranV2Rid,0), 
				  ISNULL(ds.LastLevelTranV2Rid,0), ISNULL(ds.LastMemberDtTranV2Rid,0), ISNULL(ds.LevelUsedLastRollTranNo,''), ISNULL(ds.RollingDay,0), ISNULL(ds.IOUOverDay,0), ISNULL(ds.SysRemark,''), ds.RecKey, @pUpdBy,UpdDT = @sNow
				  FROM #sAgentAccType_SetProcessAgentAccTypeV4 AS ds

				  WHERE ds.IsNew = 'Y';
		
			UPDATE aat
					SET   AccountType = ds.AccountType,
						  MemberDate = ISNULL(ds.MemberDate, aat.MemberDate),
						  LevelDate = ISNULL(ds.LevelDate, aat.LevelDate),
						  RollingMaxDate = ds.RollingMaxDate,
						  UsedRollingStartDt =  IIF(ds.AccountType = aat.AccountType AND ds.LevelDate = aat.LevelDate,aat.UsedRollingStartDt,ds.UsedRollingStartDt),--LevelDate & AccountType不變時, 不更新UsedRollingStartDt
						  UsedRollingEndDt = IIF(ds.AccountType = aat.AccountType AND ds.LevelDate = aat.LevelDate,aat.UsedRollingEndDt,ds.UsedRollingEndDt),--LevelDate & AccountType不變時, 不更新UsedRollingStartDt
						  RuleGroup = ds.RuleGroup,
						  RuleCheckType = ISNULL(ds.RuleCheckType,''),
						  LastAccountTypeOrg = ISNULL(ds.LastAccountTypeOrg,''),
						  LastLevelIsFmManual = ISNULL(ds.LastLevelIsFmManual,''),
						  LastLevelIsFmManualChangeAcctType = ISNULL(ds.LastLevelIsFmManualChangeAcctType,''),
						  LastLevelIsFmManualChangeData = ISNULL(ds.LastLevelIsFmManualChangeData,''),
						  LastLevelIsFmManualRecal = ISNULL(ds.LastLevelIsFmManualRecal,''),
						  UpdAccTypeMemberDt = COALESCE(ds.UpdAccTypeMemberDt,aat.UpdAccTypeMemberDt,@sNow),
						  UpdAccTypeLevelDt = COALESCE(ds.UpdAccTypeLevelDt,aat.UpdAccTypeLevelDt,@sNow),
						  RollingAmtHKD_Month = ISNULL(ds.RollingAmtHKD_Month,0),
						  RollingAmtHKD_Month_ExcludeUsed = ISNULL(ds.RollingAmtHKD_Month_ExcludeUsed,0),
						  RollingAmtHKD_OneGame = ISNULL(ds.RollingAmtHKD_OneGame,0),
						  OneGameRolling_RollTranNo = ISNULL(ds.OneGameRolling_RollTranNo,0),
						  LastTranV2Rid = COALESCE(ds.LastTranV2Rid,aat.LastTranV2Rid,0),
						  LastUpdUsedRollingDtTranV2Rid = COALESCE(ds.LastUpdUsedRollingDtTranV2Rid,aat.LastUpdUsedRollingDtTranV2Rid,0),
						  LastLevelTranV2Rid = COALESCE(ds.LastLevelTranV2Rid,aat.LastLevelTranV2Rid,0),
						  LastMemberDtTranV2Rid = COALESCE(ds.LastMemberDtTranV2Rid,aat.LastMemberDtTranV2Rid,0),
						  LevelUsedLastRollTranNo = COALESCE(ds.LevelUsedLastRollTranNo,aat.LevelUsedLastRollTranNo,''),
						  RollingDay = ISNULL(ds.RollingDay,0),
						  IOUOverDay = ISNULL(ds.IOUOverDay,0),
						  SysRemark = ISNULL(ds.SysRemark,''),
						  UpdRecKey = ds.RecKey,
						  UpdBy = @pUpdBy,
						  UpdDT = @sNow
				FROM SUNERP.dbo.AgentAccType AS aat 
				INNER JOIN  #sAgentAccType_SetProcessAgentAccTypeV4 AS ds ON ds.AgentCodeIn = aat.AgentCodeIn


			--Update AgentAccTypeSnapshot
			INSERT INTO SUNERP.dbo.AgentAccTypeSnapshot(AgentCodeIn, YearMth, AccountType, UpdDT)
				  SELECT saats.AgentCodeIn,saats.YearMth,saats.SnapshotAccountTypeTo, @sNow
					FROM #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4 AS saats
					WHERE saats.IsInsert = 'Y'

			UPDATE  aats
					SET aats.AccountType = saats.SnapshotAccountTypeTo, 
					  aats.UpdDT = @sNow
				FROM SUNERP.dbo.AgentAccTypeSnapshot AS aats
					INNER JOIN #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4 AS saats ON  aats.AgentCodeIn = saats.AgentCodeIn AND  aats.YearMth = saats.YearMth
				WHERE saats.IsInsert = 'N'

			--Log
			SET @sUpdateBaseJson = ''
			SET @sUpdateJson = ''
			SELECT @sUpdateBaseJson = (
				  SELECT bds.pDate, bds.TestModel, bds.UpdDataSource, bds.UpdDataAction, bds.UpdDataTableName, bds.UpdDataTableRid, bds.Remark, bds.SysRemark, bds.UpdBy, bds.ReturnResultSet
					FROM #sBaseDataSet_SetProcessAgentAccTypeV4 AS bds
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);

			SELECT @sUpdateJson  = (
				SELECT AgentCodeIn = ds.wAgentCodeIn,
					  UpdDataAction = ISNULL(ds.wUpdDataAction, @pUpdDataAction),
					  UpdDT = @sNow,
					  HasUpdate = ISNULL(ds.wHasUpdate, 'N'),
					  UpdateHasError = ISNULL(ds.wUpdateHasError, 'N'),
					  UpdateErrorRemark = ISNULL(ds.wUpdateErrorRemark,''),
					  RollingMaxDate = ds.wRollingMaxDate,
					  SysRemark = ISNULL(ds.wSysRemark, ''),
					  Remark = ISNULL(@pRemark,''),
					  CalUpKeepJson = ISNULL(ds.wCalUpKeepJson,''),
					  PDate = ISNULL(ds.wDate, @sNow),
					  RuleGroupFm = COALESCE(aat.RuleGroup, ds.wRuleGroup, ''),
					  AccountTypeFm = ISNULL(ds.wAccountType_Org,''),
					  MemberDateFm = ds.wMemberDate_Org,
					  LevelDateFm = ds.wLevelDate_Org,
					  RuleGroupTo = ds.wRuleGroup,
					  AccountTypeTo = ds.wAccountType_New,
					  MemberDateTo = ds.wMemberDate_New,
					  LevelDateTo = ds.wLevelDate_New,
					  AccountTypeCal = ISNULL(ds.wAccountType_Cal, ''),
					  MemberDateCal = ds.wMemberDate_Cal,
					  LevelDateCal = ds.wLevelDate_Cal,
					  SnapshotAccountTypeFm = ISNULL(aats.AccountType,''),
					  SnapshotAccountTypeTo = ISNULL(aats_new.SnapshotAccountTypeTo, ''),
					  LastTranV2Rid = ISNULL(aat.LastTranV2Rid,0),
					  UsedRollingStartDt = ds.wUsedRollingStartDt,
					  UsedRollingEndDt = ds.wUsedRollingEndDt,
					  IsFmManualChangeAcctType = ISNULL(ds.wIsFmManualChangeAcctType, 'N'),
					  IsFmManualChangeData = ISNULL(ds.wIsFmManualChangeData, 'N'),
					  IsFmManualRecal = ISNULL(ds.wIsFmManualRecal, 'N'),
					  IsFmChangeRuleGroup = ISNULL(ds.wIsFmChangeRuleGroup,'N'),
					  IsFmFirstCal = ISNULL(ds.wIsFmFirstCal,''),
					  IsFmExpired = ISNULL(ds.wIsFmExpired,''),
					  RsIsUp = ISNULL(ds.wRsIsUp,''),
					  RsIsDown = ISNULL(ds.wRsIsDown,''),
					  RsIsUpdAccTypeLevel = IIF(ds.wAccountType_Org <> ds.wAccountType_New OR ds.wLevelDate_Org <> ds.wLevelDate_New, 'Y','N'), 
					  RsIsExtendMemberDt = ISNULL(ds.wRsIsExtendMemberDt,''),
					  RsIsExtendLevelDt = ISNULL(ds.wRsIsExtendLevelDt,''),
					  RsIsUpdUsedRollingDt = ISNULL(ds.wRsIsUpdUsedRollingDt,''),
					  RsIsThisMonthNearlyDown =ISNULL( ds.wRsIsThisMonthNearlyDown,''),
					  RuleCheckType = ISNULL(ds.wRuleCheckType_New,''),
					  RuleYearMth = ISNULL(ds.wRuleYearMth_New,''),
					  RollingAmtHKD_Month = ISNULL(ds.wRollingAmtHKD_Month,0),
					  RollingAmtHKD_Month_ExcludeUsed = ISNULL(ds.wRollingAmtHKD_Month_ExcludeUsed,0),
					  RollingAmtHKD_OneGame = ISNULL(ds.wRollingAmtHKD_OneGame,0),
					  OneGameRolling_RollTranNo = ISNULL(ds.wOneGameRolling_RollTranNo,''),
					  LevelUsedLastRollTranNo = ISNULL(ds.wLevelUsedLastRollTranNo,''),
					  RollingDay = isnull(ds.wRollingDay, 0),
					  IOUOverDay = ISNULL(ds.wIOUOverDay, 0),
					  RecKey = ISNULL(ds.wRecKey,''),
					  BatchNo = ISNULL(@sBatchNo, 0),
					  UpdDataSource = ISNULL(ds.wUpdDataSource, @pUpdDataSource),
					  UpdDataTableName = ISNULL(ds.wUpdDataTableName, @pUpdDataTableName),
					  UpdDataTableRid = ISNULL(ds.wUpdDataTableRid, @pUpdDataTableRid),
					  UpdBy = @pUpdBy
				FROM #sDataSet_SetProcessAgentAccTypeV4 AS ds
					LEFT JOIN  SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ds.wAgentCodeIn
					LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot AS aats ON aats.AgentCodeIn = ds.wAgentCodeIn AND aats.YearMth = @sCurSnapshotYearMth
					LEFT JOIN #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4 AS aats_new ON ds.wAgentCodeIn = aats_new.AgentCodeIn
				FOR JSON PATH
			);

			IF ISNULL(@sUpdateJson,'') <> ''
			BEGIN

				EXEC spa.SetProcessAgentAccTypeLogV4 @pBaseJson=@sUpdateBaseJson, -- nvarchar(max)
					@pJson= @sUpdateJson, -- nvarchar(max)
					@pErrCode=@pErrCode OUTPUT, -- int
					@pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)
				
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
			END

			;WITH cteUpdateAgentList AS (
						SELECT @sNow AS wCurDateTime, @sBatchNo AS wBatchNo, '' AS wFilterAgentCodeIn, '' AS wFilterJson,@pDate AS wFilterDate,
						ISNULL(sualg.wIsFmFirstCal,'') AS wIsFirstRun,
						 sualg.wAgentCodeIn,sualg.wNewRuleRid, sualg.wDate, sualg.wAgentType, sualg.wRuleGroup, sualg.wYearMth,
						sualg.wHasUpdate,  sualg.wYearMth_Cal, sualg.wAccountType_Org, sualg.wAccountType_New, sualg.wMemberDate_Org,sualg.wMemberDate_New,sualg.wLevelDate_Org,sualg.wLevelDate_New,
						sualg.wRollingAmtHKD_Month, sualg.wRollingAmtHKD_OneGame, sualg.wRollingDay, sualg.wIOUOverDay,	 
			
						sualg.wIsNeedUpDown, sualg.wIsNeedRefreshDate, 
						sualg.wRuleCheckType_Cal, sualg.wAccountType_Cal,
					
						wRollingAmtHKD_Month_In_Cal = sualg.wRollingUpAmt_Month_Rule, wRollingAmtHKD_OneGame_In_Cal = sualg.wRollingUpAmt_OneGame_Rule, sualg.wRollingDay_In_Cal, sualg.wIOUOverDay_In_Cal, sualg.wMemberDate_Cal, 
						 sualg.wLevelDate_Cal,  sualg.wAccountTypeGroup_Org, sualg.wAccountTypeGroup_AgentType, sualg.wAccountTypeGroup_Cal, 
						sualg.wAccountTypeGroup_New, sualg.wRuleGade_Org, sualg.wRuleGade_Cal, sualg.wRuleGade_New, sualg.wComingDegradeDay, sualg.wNeedRollingAmtHKD_OneGame_ToNextGade, 
						sualg.wMoreRollingAmtHKD_ToNextGade, sualg.wThisGameMoreRollingAmtHKD_ToNextGade, sualg.wNeedRollingAmtHKD_OneGame_ToKeepGade,
						sualg.wMoreRollingAmtHKD_ToKeepGade, sualg.wYearMth_CheckIn,
						LogDataSource = ISNULL(sualg.wUpdDataSource,'')
					FROM #sDataSet_SetProcessAgentAccTypeV4 AS sualg 
						WHERE ( wHasUpdate = 'Y' OR sualg.wIsFmChangeRuleGroup = 'Y' OR sualg.wIsFmManualChangeAcctType = 'Y' OR sualg.wIsFmManualRecal = 'Y' OR sualg.wUpdateHasError = 'Y') 

					)
	 		INSERT INTO RollsMary_Sync.dbo.eCalAgentAccountTypeUpDownLog(wCurDateTime, LogDataSource, wBatchNo, wFilterAgentCodeIn, wFilterJson, wFilterDate, wIsFirstRun, wAgentCodeIn, wNewRuleRid, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wYearMth_Cal, wAccountType_Org, wAccountType_New, wMemberDate_Org, wMemberDate_New, wLevelDate_Org, wLevelDate_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
						wAccountType_Cal, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Cal, wLevelDate_Cal, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade,wYearMth_CheckIn)

					 SELECT  u.wCurDateTime, LogDataSource ,u.wBatchNo, u.wFilterAgentCodeIn, u.wFilterJson, u.wFilterDate, u.wIsFirstRun, u.wAgentCodeIn, u.wNewRuleRid, u.wDate, u.wAgentType, u.wRuleGroup, u.wYearMth, u.wHasUpdate, u.wYearMth_Cal, u.wAccountType_Org, u.wAccountType_New, u.wMemberDate_Org, u.wMemberDate_New, u.wLevelDate_Org, u.wLevelDate_New, u.wRollingAmtHKD_Month, u.wRollingAmtHKD_OneGame, u.wRollingDay, u.wIOUOverDay, u.wIsNeedUpDown, u.wIsNeedRefreshDate, u.wRuleCheckType_Cal, 
					 u.wAccountType_Cal, u.wRollingAmtHKD_Month_In_Cal, u.wRollingAmtHKD_OneGame_In_Cal, u.wRollingDay_In_Cal, u.wIOUOverDay_In_Cal, u.wMemberDate_Cal, u.wLevelDate_Cal, u.wAccountTypeGroup_Org, u.wAccountTypeGroup_AgentType, u.wAccountTypeGroup_Cal, u.wAccountTypeGroup_New, u.wRuleGade_Org, u.wRuleGade_Cal, u.wRuleGade_New, u.wComingDegradeDay, u.wNeedRollingAmtHKD_OneGame_ToNextGade, u.wMoreRollingAmtHKD_ToNextGade, 
					 u.wThisGameMoreRollingAmtHKD_ToNextGade, u.wNeedRollingAmtHKD_OneGame_ToKeepGade, u.wMoreRollingAmtHKD_ToKeepGade,u.wYearMth_CheckIn 
			
						FROM cteUpdateAgentList u	;	

			/*
			--[util].[SetQueProcsWynnPointExchange]
			--Call 積分轉換(非玩家-->玩家時, 才需要積分轉換)
			SET @sUpdateJson = ''
			SELECT @sUpdateJson = (
					SELECT sas.wAgentCodeIn, sas.wAccountTypeFm, sas.wAccountTypeTo
						FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 sas
						WHERE sas.wHasUpdate = 'Y' AND  LEFT(wAccountTypeFm, 1) <> 'G' AND LEFT(wAccountTypeTo, 1) = 'G'	
						FOR	 JSON PATH
					);

			IF ISNULL(@sUpdateJson, '') <> ''
			BEGIN
				EXEC Rollsmary.spa.SetQueProcsWynnPointExchange @pJson=@sUpdateJson, -- nvarchar(max)
					@pCurSnapshotYearMth=@sCurSnapshotYearMth, -- varchar(6)
					@pUpdBy=@pUpdBy, -- bigint
					@pErrCode=@pErrCode OUTPUT, -- int
					@pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
		    		
			END


			--OtherParts
			SET @sUpdateJson = ''
			SELECT @sUpdateJson = 
					(SELECT DISTINCT wAgentCodeIn = ss.wAgentCodeIn  
						FROM #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4 AS ss 
						WHERE ss.wHasUpdate = 'Y'
						FOR JSON PATH);

			IF ISNULL(@sUpdateJson,'') <> ''
			BEGIN
				EXEC Rollsmary.util.SynAgentListToOtherParties @pAgentList=@sUpdateJson, -- nvarchar(max)
							@pErrCode=@pErrCode OUTPUT, -- int
							@pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)
		
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
			END
			*/

			IF (EOMONTH(@pDate) = @pDate) AND @pUpdDataAction = 'DAILY_ALL_AGENT'
			BEGIN
				--每月最後一天生成snapshot
				EXEC SUNERP.spa.SetMonthEndAccTypeSnapshot @pIsPreview='N', -- varchar(1)
					@pErrCode=@pErrCode OUTPUT, -- int
					@pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)
			
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	

			END

			--月底Done 寫Log
		   IF (EOMONTH(@pDate) = @pDate) AND @pUpdDataAction = 'DAILY_ALL_AGENT'
		   BEGIN
					--寫AgentAccTypeHist
				DECLARE @sVersionU VARCHAR(20) = CONCAT('V',FORMAT(@pDate,'yyyy.MM.dd'),'U'),
					  @sHistCrtTimestampU DATETIME2(7) = dbo.fnUTC8Now();
				INSERT INTO SUNERP_Log.dbo.AgentAccTypeHist
					SELECT @sHistCrtTimestampU AS HistVersion,@sHistCrtTimestampU AS HistCrtTimestamp,*
					FROM SUNERP.dbo.AgentAccType AS aat;

		   END

	   END
	   	----End 實際寫入DB---------

	   IF @pTestModel <> 0
	   BEGIN
			SET @sNow = SUNERP.dbo.fnUTC8Now();
			SELECT @pPreviewHistUpdJson  = (
				SELECT  HistVersion = @sPreviewHistUpdVersion, HistCrtTimestamp = @sNow,*
					FROM SUNERP.dbo.AgentAccType AS aat
					LEFT JOIN #sDataSet_SetProcessAgentAccTypeV4 AS ds ON ds.wAgentCodeIn = aat.AgentCodeIn
					WHERE  @pUpdDataAction = 'DAILY_ALL_AGENT' and (@pUpdDataSource <> 'spa.DailyAgentAccountTypeUpDownV4_Preview_1Agent' OR ds.wAgentCodeIn IS NOT NULL)
					FOR JSON PATH
			);

	   END

		IF @pTestModel = 5
		BEGIN
			SELECT '##sDataSet_SetProcessAgentAccTypeV4 SE#201A ',*  
				FROM #sDataSet_SetProcessAgentAccTypeV4;

			SELECT '##sBaseDataSet_SetProcessAgentAccTypeV4 SE#201B',*
				FROM #sBaseDataSet_SetProcessAgentAccTypeV4 AS sbdsspaatv
		END

		IF @pTestModel = 7
		BEGIN
			SELECT '##sDataSet_SetProcessAgentAccTypeV4 SE#202A',ds.Current_RuleGroup,ds.wRuleGroup,ds.wHasUpdate, * FROM #sDataSet_SetProcessAgentAccTypeV4 ds WHERE ds.Current_RuleGroup <> ISNULL(ds.wRuleGroup,'')
		END

		IF @pTestModel = 20
		BEGIN
			PRINT('@pTestModel = 20')
			SELECT '#sAgentAccType_SetProcessAgentAccTypeV4, SE#203A ',* FROM #sAgentAccType_SetProcessAgentAccTypeV4 

			SELECT '##sDataSet_SetProcessAgentAccTypeV4, SE#203B',ds.Current_RuleGroup,ds.wRuleGroup,ds.wHasUpdate, * FROM #sDataSet_SetProcessAgentAccTypeV4 ds WHERE ds.Current_RuleGroup <> ISNULL(ds.wRuleGroup,'')
		END

	
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			PRINT('--SetProcess COMMIT 1002---')
			IF @pTestModel <> 0
				ROLLBACK
			ELSE
	      		COMMIT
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, '','',@sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
    
	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sBaseDataSet_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sAgentAccType_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sAgentAccType_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sAgentAccountTypeTranV2_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sAgentAccTypeSnapshot_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sAgentLabelElite_SetProcessAgentAccTypeV4') IS NOT NULL
		DROP TABLE #sAgentLabelElite_SetProcessAgentAccTypeV4;
	IF OBJECT_ID('tempdb..#sAgentRuleGroupList_SetProcessAgentAccTypeV4') IS NOT NULL 
		DROP TABLE #sAgentRuleGroupList_SetProcessAgentAccTypeV4;
END
GO
