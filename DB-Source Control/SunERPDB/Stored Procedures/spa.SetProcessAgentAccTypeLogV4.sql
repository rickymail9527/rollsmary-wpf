SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentAccTypeLogV4]
(
/*
	OP#32175, OP#34846, OP#35026 寫Log
	Update: 2019-12-26_10:56:40
*/
	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
/*
2019-12-26_10:56:49  加CallUpKeepJson	
*/
)
/*

declare @pErrCode INT , @pErrMsg NVARCHAR(200);
exec  [spa].[SetProcessAgentAccTypeLogV4] @pBaseJson = N'{"TestModel":0,"UpdDataSource":"spa.SetProcessAgentAccountType","UpdDataAction":"demo","UpdDataTableName":"eRollTran","UpdDataTableRid":1000003002,"Remark":"離場升級","SysRemark":"離場升級Ref#30000301","UpdBy":1001,"ReturnResultSet":"Y"}',
@pJson = N'[{"AgentCodeIn":"2100043860","UpdDataAction":"demo","UpdDT":"2019-12-04T14:44:07.3372576","HasUpdate":"Y","RollingMaxDate":"2019-10-01T00:00:00","SysRemark":"","Remark":"離場升級","PDate":"2019-11-27","RuleGroupFm":"GAMBLER","AccountTypeFm":"G03","MemberDateFm":"2020-04-30T23:59:59","LevelDateFm":"2019-12-30T23:59:59","RuleGroupTo":"GAMBLER","AccountTypeTo":"G04","MemberDateTo":"2020-04-30T23:59:59","LevelDateTo":"2019-12-31T23:59:59","AccountTypeCal":"G04","MemberDateCal":"2020-04-30T23:59:59","LevelDateCal":"2019-12-31T23:59:59","SnapshotAccountTypeFm":"","SnapshotAccountTypeTo":"","LastTranV2Rid":10000000140810,"UsedRollingEndDt":"2019-10-02T21:05:42.4939410","IsFmManualChangeAcctType":"N","IsFmManualChangeData":"N","IsFmManualRecal":"N","IsFmChangeRuleGroup":"Y","IsFmFirstCal":"N","IsFmExpired":"Y","RsIsUp":"N","RsIsDown":" ","RsIsUpdAccTypeLevel":"Y","RsIsExtendMemberDt":" ","RsIsExtendLevelDt":" ","RsIsUpdUsedRollingDt":"Y","RsIsThisMonthNearlyDown":" ","RuleCheckType":"","RuleYearMth":"","RollingAmtHKD_Month":26641478.3800,"RollingAmtHKD_Month_ExcludeUsed":0.0000,"RollingAmtHKD_OneGame":0.0000,"OneGameRolling_RollTranNo":"21000000164452","LevelUsedLastRollTranNo":"","RollingDay":0,"IOUOverDay":0,"RecKey":"","BatchNo":4257,"UpdDataSource":"spa.SetProcessAgentAccountTyp","UpdDataTableName":"","UpdDataTableRid":0,"UpdBy":1001}]'
,
	@pErrCode = @pErrCode OUTPUT,
	@pErrMsg = @pErrMsg OUTPUT
SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg
*/
AS
BEGIN
	SET NOCOUNT ON;
	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
			
		DECLARE  @pDate					DATE = dbo.fnUTC8Now(), -- null就Get今日	
				 @pMainCompNo			INT = 10,
				 @sNow					DATETIME2(7) = dbo.fnUTC8Now(),
				 @sRecYear				VARCHAR(4) = '',
				 @sRecMonth				VARCHAR(2) = '',
				 @sBeginTranCount		INT = 0

	   SET @sBeginTranCount = @@trancount;
	   SET @pErrCode = ISNULL(@pErrCode, 0)
	   SET @pErrMsg = ISNULL(@pErrMsg, '')

	   SET @sRecYear = FORMAT(@sNow, 'yyyy');
	   SET @sRecMonth = FORMAT(@sNow,'MM');

		 --Base Json
	   CREATE TABLE #sBaseDataSet_SetProcessAgentAccTypeLogV4 (
		  pDate DATE,
		  TestModel	INT,
		  UpdDataSource VARCHAR(50), 
		  UpdDataAction VARCHAR(50),--@pUpdDataAction VARCHAR(20), --更新的Action   CHECKOUT/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
		  UpdDataTableName VARCHAR(50),
		  UpdDataTableRid BIGINT,
		  Remark NVARCHAR(500),
		  SysRemark NVARCHAR(1500),
		  UpdBy BIGINT,
		  ReturnResultSet CHAR(1)
	   );	 

	   CREATE TABLE #sDataSet_SetProcessAgentAccTypeLogV4 (
	      AgentCodeIn VARCHAR(14),
		  UpdDataAction VARCHAR(50),
		  CrtTimestamp DATETIME2(7),
		  UpdDT DATETIME2(7),
		  HasUpdate VARCHAR(1),
		  RollingMaxDate DATETIME2(7),
		  SysRemark NVARCHAR(3000),
		  CalUpKeepJson NVARCHAR(MAX),
		  Remark NVARCHAR(500),
		  UpdateHasError CHAR(1),
		  UpdateErrorRemark NVARCHAR(500),
		  PDate DATE,
		  RuleGroupFm VARCHAR(50),
		  AccountTypeFm VARCHAR(10),
		  MemberDateFm DATETIME2(7),
		  LevelDateFm DATETIME2(7),
		  RuleGroupTo VARCHAR(50),
		  AccountTypeTo VARCHAR(10),
		  MemberDateTo DATETIME2(7),
		  LevelDateTo DATETIME2(7),
		  AccountTypeCal VARCHAR(10),
		  MemberDateCal DATETIME2(7),
		  LevelDateCal DATETIME2(7),
		  SnapshotAccountTypeFm VARCHAR(10),
		  SnapshotAccountTypeTo VARCHAR(10),
		  LastTranV2Rid BIGINT,
		  UsedRollingStartDt DATETIME2(7),
		  UsedRollingEndDt DATETIME2(7),
		  IsFmManualChangeAcctType CHAR(1),
		  IsFmManualChangeData CHAR(1),
		  IsFmManualRecal CHAR(1),
		  IsFmChangeRuleGroup CHAR(1),
		  IsFmFirstCal CHAR(1),
		  IsFmExpired CHAR(1),
		  RsIsUp CHAR(1),
		  RsIsDown CHAR(1),
		  RsIsUpdAccTypeLevel CHAR(1),
		  RsIsExtendMemberDt CHAR(1),
		  RsIsExtendLevelDt CHAR(1),
		  RsIsUpdUsedRollingDt CHAR(1),
		  RsIsThisMonthNearlyDown CHAR(1),
		  RuleCheckType VARCHAR(50),
		  RuleYearMth VARCHAR(6),
		  RollingAmtHKD_Month NUMERIC(18, 4),
		  RollingAmtHKD_Month_ExcludeUsed NUMERIC(18, 4),
		  RollingAmtHKD_OneGame NUMERIC(18, 4),
		  OneGameRolling_RollTranNo VARCHAR(14),
		  LevelUsedLastRollTranNo VARCHAR(14),
		  RollingDay INT,
		  IOUOverDay INT,
		  RecKey VARCHAR(36),
		  BatchNo INT,
		  UpdDataSource VARCHAR(50),
		  UpdDataTableName VARCHAR(50),
		  UpdDataTableRid BIGINT,
		  UpdBy BIGINT 
	   );


	END

	
	----------Base Param------------------------------------
	BEGIN
		DECLARE 
				@pTestModel		INT = 0, 
				@pUpdDataSource VARCHAR(50) = '', --更新來源 spa.SetCounterRollingCheckOut/ spa.SetRollingCentreExchange/spa.SetRollingCentreExchangeV2 
				--/spa.SetAgentUpdate/spa.SetCapitalTran/SetProcessAgentTypeManualRecal/spa.ProcessAgentTypeImport/spa.SetProcessAgentAccountType
				@pUpdDataAction VARCHAR(50) = '', --更新的Action   CHECKOUT/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
				@pUpdDataTableName VARCHAR(50) = '', --更新Table
				@pUpdDataTableRid BIGINT = 0, --更新Ref Rid
				@pRemark NVARCHAR(500) = '', --用於eAgentAccountTypeTranV2.wRemark	
				@pSysRemark NVARCHAR(1500) = '', --系統備註, 用於記錄Log, Dev自己睇.
				@pUpdBy BIGINT = 0, --更新者
				@pReturnResultSet CHAR(1) ='N';
		INSERT INTO #sBaseDataSet_SetProcessAgentAccTypeLogV4(pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet)
		   SELECT pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet
			  FROM 
				OPENJSON(@pBaseJson) 
			   WITH (
			  pDate DATE,
			  TestModel	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(50),
			  UpdDataTableName VARCHAR(50),
			  UpdDataTableRid BIGINT,
			  Remark NVARCHAR(500),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
		   );

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentAccTypeLogV4)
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
				FROM #sBaseDataSet_SetProcessAgentAccTypeLogV4 AS ds
		END

		SET @pDate = ISNULL(@pDate, @sNow); --沒有傳Date GET今日
		
		IF ISNULL(@pUpdBy,0) = 0 BEGIN
			SET @pUpdBy = 1000000000;
		END

	END
	----------End Base Param--------------------------------------


	----------Main Json Data------------------------------------
	BEGIN
	    INSERT INTO #sDataSet_SetProcessAgentAccTypeLogV4(AgentCodeIn, UpdDataAction, CrtTimestamp, UpdDT, HasUpdate, RollingMaxDate, SysRemark, Remark, CalUpKeepJson, UpdateHasError, UpdateErrorRemark, PDate, 
				RuleGroupFm, AccountTypeFm, MemberDateFm, LevelDateFm, RuleGroupTo, AccountTypeTo, MemberDateTo, LevelDateTo, AccountTypeCal, MemberDateCal, LevelDateCal, 
				SnapshotAccountTypeFm, SnapshotAccountTypeTo, LastTranV2Rid, UsedRollingStartDt, UsedRollingEndDt, 
				IsFmManualChangeAcctType, IsFmManualChangeData, IsFmManualRecal, IsFmChangeRuleGroup, IsFmFirstCal, IsFmExpired, 
				RsIsUp, RsIsDown, RsIsUpdAccTypeLevel, RsIsExtendMemberDt, RsIsExtendLevelDt, RsIsUpdUsedRollingDt, RsIsThisMonthNearlyDown, 
				RuleCheckType, RuleYearMth, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LevelUsedLastRollTranNo, 
				RollingDay, IOUOverDay, RecKey, BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy)
			SELECT AgentCodeIn, UpdDataAction, CrtTimestamp, UpdDT, HasUpdate, RollingMaxDate, SysRemark, Remark, CalUpKeepJson, UpdateHasError, UpdateErrorRemark, PDate, 
				RuleGroupFm, AccountTypeFm, MemberDateFm, LevelDateFm, RuleGroupTo, AccountTypeTo, MemberDateTo, LevelDateTo, AccountTypeCal, MemberDateCal, LevelDateCal, 
				SnapshotAccountTypeFm, SnapshotAccountTypeTo, LastTranV2Rid, UsedRollingStartDt, UsedRollingEndDt, 
				IsFmManualChangeAcctType, IsFmManualChangeData, IsFmManualRecal, IsFmChangeRuleGroup, IsFmFirstCal, IsFmExpired, 
				RsIsUp, RsIsDown, RsIsUpdAccTypeLevel, RsIsExtendMemberDt, RsIsExtendLevelDt, RsIsUpdUsedRollingDt, RsIsThisMonthNearlyDown, 
				RuleCheckType, RuleYearMth, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LevelUsedLastRollTranNo, 
				RollingDay, IOUOverDay, RecKey, BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy
			  FROM OPENJSON(@pJson)
				WITH (
					AgentCodeIn VARCHAR(14),
					UpdDataAction VARCHAR(50),
					CrtTimestamp DATETIME2(7),
					UpdDT DATETIME2(7),
					HasUpdate VARCHAR(1),
					RollingMaxDate DATETIME2(7),
					SysRemark NVARCHAR(3000),
					Remark NVARCHAR(500),
					CalUpKeepJson NVARCHAR(MAX),
					UpdateHasError CHAR(1),
					UpdateErrorRemark NVARCHAR(500),
					PDate DATE,
					RuleGroupFm VARCHAR(50),
					AccountTypeFm VARCHAR(10),
					MemberDateFm DATETIME2(7),
					LevelDateFm DATETIME2(7),
					RuleGroupTo VARCHAR(50),
					AccountTypeTo VARCHAR(10),
					MemberDateTo DATETIME2(7),
					LevelDateTo DATETIME2(7),
					AccountTypeCal VARCHAR(10),
					MemberDateCal DATETIME2(7),
					LevelDateCal DATETIME2(7),
					SnapshotAccountTypeFm VARCHAR(10),
					SnapshotAccountTypeTo VARCHAR(10),
					LastTranV2Rid BIGINT,
					UsedRollingStartDt DATETIME2(7),
					UsedRollingEndDt DATETIME2(7),
					IsFmManualChangeAcctType CHAR(1),
					IsFmManualChangeData CHAR(1),
					IsFmManualRecal CHAR(1),
					IsFmChangeRuleGroup CHAR(1),
					IsFmFirstCal CHAR(1),
					IsFmExpired CHAR(1),
					RsIsUp CHAR(1),
					RsIsDown CHAR(1),
					RsIsUpdAccTypeLevel CHAR(1),
					RsIsExtendMemberDt CHAR(1),
					RsIsExtendLevelDt CHAR(1),
					RsIsUpdUsedRollingDt CHAR(1),
					RsIsThisMonthNearlyDown CHAR(1),
					RuleCheckType VARCHAR(50),
					RuleYearMth VARCHAR(6),
					RollingAmtHKD_Month NUMERIC(18, 4),
					RollingAmtHKD_Month_ExcludeUsed NUMERIC(18, 4),
					RollingAmtHKD_OneGame NUMERIC(18, 4),
					OneGameRolling_RollTranNo VARCHAR(14),
					LevelUsedLastRollTranNo VARCHAR(14),
					RollingDay INT,
					IOUOverDay INT,
					RecKey VARCHAR(36),
					BatchNo INT,
					UpdDataSource VARCHAR(50),
					UpdDataTableName VARCHAR(50),
					UpdDataTableRid BIGINT,
					UpdBy BIGINT 
				);
	END
	----------End Main Json Data------------------------------------
	BEGIN TRY

			IF @sBeginTranCount = 0 BEGIN
				PRINT('--SetProcessAgentAccTypeLogV4 @sBeginTranCount---')
				BEGIN TRAN
			END

			UPDATE ds
			   SET UpdDT = @sNow,
				  HasUpdate = ISNULL(ds.HasUpdate, 'N'),
				  RollingMaxDate = ds.RollingMaxDate,
				  SysRemark = ISNULL(ds.SysRemark, ''),
				  Remark = ISNULL(ds.Remark,''),
				  CalUpKeepJson = ISNULL(ds.CalUpKeepJson,''),
				  PDate = ISNULL(ds.PDate, @sNow),
				  RuleGroupFm = ISNULL(ds.RuleGroupFm, ''),
				  AccountTypeFm = ISNULL(ds.AccountTypeFm,''),
				  MemberDateFm = ds.MemberDateFm,
				  LevelDateFm = ds.LevelDateFm,
				  RuleGroupTo = ds.RuleGroupTo,
				  AccountTypeTo = ds.AccountTypeTo,
				  MemberDateTo = ds.MemberDateTo,
				  LevelDateTo = ds.LevelDateTo,
				  AccountTypeCal = ISNULL(ds.AccountTypeCal, ''),
				  MemberDateCal = ds.MemberDateCal,
				  LevelDateCal = ds.LevelDateCal,
				  SnapshotAccountTypeFm = ISNULL(ds.SnapshotAccountTypeFm, ''),
				  SnapshotAccountTypeTo = ISNULL(ds.SnapshotAccountTypeTo, ''),
				  LastTranV2Rid = ISNULL(ds.LastTranV2Rid,0),
				  UsedRollingStartDt = ds.UsedRollingStartDt,
				  UsedRollingEndDt = ds.UsedRollingEndDt,
				  IsFmManualChangeAcctType = ISNULL(ds.IsFmManualChangeAcctType, ''),
				  IsFmManualChangeData = ISNULL(ds.IsFmManualChangeData, ''),
				  IsFmManualRecal = ISNULL(ds.IsFmManualRecal, ''),
				  IsFmChangeRuleGroup = ISNULL(ds.IsFmChangeRuleGroup,''),
				  IsFmFirstCal = ISNULL(ds.IsFmFirstCal,''),
				  IsFmExpired = ISNULL(ds.IsFmExpired,''),
				  RsIsUp = ISNULL(ds.RsIsUp,''),
				  RsIsDown = ISNULL(ds.RsIsDown,''),
				  RsIsUpdAccTypeLevel = ISNULL(ds.RsIsUpdAccTypeLevel,''),
				  RsIsExtendMemberDt = ISNULL(ds.RsIsExtendMemberDt,''),
				  RsIsExtendLevelDt = ISNULL(ds.RsIsExtendLevelDt,''),
				  RsIsUpdUsedRollingDt = ISNULL(ds.RsIsUpdUsedRollingDt,''),
				  RsIsThisMonthNearlyDown =ISNULL( ds.RsIsThisMonthNearlyDown,''),
				  RuleCheckType = ISNULL(ds.RuleCheckType,''),
				  RuleYearMth = ISNULL(ds.RuleYearMth,''),
				  RollingAmtHKD_Month = ISNULL(ds.RollingAmtHKD_Month,0),
				  RollingAmtHKD_Month_ExcludeUsed = ISNULL(ds.RollingAmtHKD_Month_ExcludeUsed,0),
				  RollingAmtHKD_OneGame = ISNULL(ds.RollingAmtHKD_OneGame,0),
				  OneGameRolling_RollTranNo = ISNULL(ds.OneGameRolling_RollTranNo,''),
				  LevelUsedLastRollTranNo = ISNULL(ds.LevelUsedLastRollTranNo,''),
				  RollingDay = isnull(ds.RollingDay,0),
				  IOUOverDay = ISNULL(ds.IOUOverDay,0),
				  RecKey = ISNULL(ds.RecKey,''),
				  BatchNo = ISNULL(ds.BatchNo,0),
				  UpdDataSource = ISNULL(ds.UpdDataSource,''),
				  UpdDataTableName = ISNULL(ds.UpdDataTableName,''),
				  UpdDataTableRid = ISNULL(ds.UpdDataTableRid,0),
				  UpdateHasError = ISNULL(ds.UpdateHasError,'N'),
				  UpdateErrorRemark = ISNULL(ds.UpdateErrorRemark,''),
				  UpdBy = ds.UpdBy
			FROM #sDataSet_SetProcessAgentAccTypeLogV4 AS  ds;

		
		UPDATE ds
			SET ds.UpdDataAction = CONCAT(ds.UpdDataAction, FORMAT(ISNULL(ds.PDate,@sNow),'dd'))
			FROM #sDataSet_SetProcessAgentAccTypeLogV4 AS  ds
			WHERE ds.UpdDataAction = 'DAILY_ALL_AGENT'


	UPDATE ds
			SET ds.UpdDataAction = CONCAT(ds.UpdDataAction,'_ERROR_', FORMAT(@sNow,'yyyyMMdd'))
			FROM #sDataSet_SetProcessAgentAccTypeLogV4 AS  ds
			WHERE ds.UpdateHasError = 'Y'

		UPDATE aatl
			  SET UpdDT = @sNow,
				  HasUpdate = ds.HasUpdate,
				  RollingMaxDate = ds.RollingMaxDate,
				  SysRemark = ds.SysRemark,
				  CalUpKeepJson = ds.CalUpKeepJson,
				  Remark = ds.Remark,
				  PDate = ds.PDate,
				  RuleGroupFm = ds.RuleGroupFm,
				  AccountTypeFm = ds.AccountTypeFm,
				  MemberDateFm = ds.MemberDateFm,
				  LevelDateFm = ds.LevelDateFm,
				  RuleGroupTo = ds.RuleGroupTo,
				  AccountTypeTo = ds.AccountTypeTo,
				  MemberDateTo = ds.MemberDateTo,
				  LevelDateTo = ds.LevelDateTo,
				  AccountTypeCal = ds.AccountTypeCal,
				  MemberDateCal = ds.MemberDateCal,
				  LevelDateCal = ds.LevelDateCal,
				  SnapshotAccountTypeFm = ds.SnapshotAccountTypeFm,
				  SnapshotAccountTypeTo = ds.SnapshotAccountTypeTo,
				  LastTranV2Rid = ds.LastTranV2Rid,
				  UsedRollingStartDt = ds.UsedRollingStartDt,
				  UsedRollingEndDt = ds.UsedRollingEndDt,
				  IsFmManualChangeAcctType = ds.IsFmManualChangeAcctType,
				  IsFmManualChangeData = ds.IsFmManualChangeData,
				  IsFmManualRecal = ds.IsFmManualRecal,
				  IsFmChangeRuleGroup = ds.IsFmChangeRuleGroup,
				  IsFmFirstCal = ds.IsFmFirstCal,
				  IsFmExpired = ds.IsFmExpired,
				  RsIsUp = ds.RsIsUp,
				  RsIsDown = ds.RsIsDown,
				  RsIsUpdAccTypeLevel = ds.RsIsUpdAccTypeLevel,
				  RsIsExtendMemberDt = ds.RsIsExtendMemberDt,
				  RsIsExtendLevelDt = ds.RsIsExtendLevelDt,
				  RsIsUpdUsedRollingDt = ds.RsIsUpdUsedRollingDt,
				  RsIsThisMonthNearlyDown = ds.RsIsThisMonthNearlyDown,
				  RuleCheckType = ds.RuleCheckType,
				  RuleYearMth = ds.RuleYearMth,
				  RollingAmtHKD_Month = ds.RollingAmtHKD_Month,
				  RollingAmtHKD_Month_ExcludeUsed = ds.RollingAmtHKD_Month_ExcludeUsed,
				  RollingAmtHKD_OneGame = ds.RollingAmtHKD_OneGame,
				  OneGameRolling_RollTranNo = ds.OneGameRolling_RollTranNo,
				  LevelUsedLastRollTranNo = ds.LevelUsedLastRollTranNo,
				  RollingDay = ds.RollingDay,
				  IOUOverDay = ds.IOUOverDay,
				  RecKey = ds.RecKey,
				  BatchNo = ds.BatchNo,
				  UpdDataSource = ds.UpdDataSource,
				  UpdDataTableName = ds.UpdDataTableName,
				  UpdDataTableRid = ds.UpdDataTableRid,
				  UpdBy = ds.UpdBy,
				  UpdateHasError = ds.UpdateHasError,
				  UpdateErrorRemark = ds.UpdateErrorRemark
			FROM SUNERP.dbo.AgentAccTypeLog AS aatl
			INNER JOIN #sDataSet_SetProcessAgentAccTypeLogV4 AS ds ON aatl.AgentCodeIn = ds.AgentCodeIn AND aatl.UpdDataAction = ds.UpdDataAction;


			INSERT INTO dbo.AgentAccTypeLog(AgentCodeIn, UpdDataAction, CrtTimestamp, UpdDT, HasUpdate, RollingMaxDate, SysRemark, CalUpKeepJson, Remark, UpdateHasError, UpdateErrorRemark, PDate, 
						RuleGroupFm, AccountTypeFm, MemberDateFm, LevelDateFm, RuleGroupTo, AccountTypeTo, MemberDateTo, LevelDateTo, AccountTypeCal, MemberDateCal, LevelDateCal, 
						SnapshotAccountTypeFm, SnapshotAccountTypeTo, LastTranV2Rid, UsedRollingStartDt, UsedRollingEndDt, 
						IsFmManualChangeAcctType, IsFmManualChangeData, IsFmManualRecal, IsFmChangeRuleGroup, IsFmFirstCal, IsFmExpired, 
						RsIsUp, RsIsDown, RsIsUpdAccTypeLevel, RsIsExtendMemberDt, RsIsExtendLevelDt, RsIsUpdUsedRollingDt, RsIsThisMonthNearlyDown, 
						RuleCheckType, RuleYearMth, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LevelUsedLastRollTranNo, 
						RollingDay, IOUOverDay, RecKey, BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy)
				SELECT ds.AgentCodeIn, ds.UpdDataAction, @sNow, ds.UpdDT, ds.HasUpdate, ds.RollingMaxDate, ds.SysRemark, ds.CalUpKeepJson,ds.Remark,  ds.UpdateHasError, ds.UpdateErrorRemark, ds.PDate, 
					   ds.RuleGroupFm, ds.AccountTypeFm, ds.MemberDateFm, ds.LevelDateFm, ds.RuleGroupTo, ds.AccountTypeTo, ds.MemberDateTo, ds.LevelDateTo, ds.AccountTypeCal, ds.MemberDateCal, ds.LevelDateCal, 
					   ds.SnapshotAccountTypeFm, ds.SnapshotAccountTypeTo, ds.LastTranV2Rid, ds.UsedRollingStartDt, ds.UsedRollingEndDt, 
					   ds.IsFmManualChangeAcctType, ds.IsFmManualChangeData, ds.IsFmManualRecal, ds.IsFmChangeRuleGroup, ds.IsFmFirstCal, ds.IsFmExpired, 
					   ds.RsIsUp, ds.RsIsDown, ds.RsIsUpdAccTypeLevel, ds.RsIsExtendMemberDt, ds.RsIsExtendLevelDt, ds.RsIsUpdUsedRollingDt, ds.RsIsThisMonthNearlyDown, 
					   ds.RuleCheckType, ds.RuleYearMth, ds.RollingAmtHKD_Month, ds.RollingAmtHKD_Month_ExcludeUsed, ds.RollingAmtHKD_OneGame, ds.OneGameRolling_RollTranNo, ds.LevelUsedLastRollTranNo, 
					   ds.RollingDay, ds.IOUOverDay, ds.RecKey, ds.BatchNo, ds.UpdDataSource, ds.UpdDataTableName, ds.UpdDataTableRid, ds.UpdBy 
					FROM #sDataSet_SetProcessAgentAccTypeLogV4 AS ds
					LEFT JOIN SUNERP.dbo.AgentAccTypeLog AS aatl ON aatl.AgentCodeIn = ds.AgentCodeIn AND aatl.UpdDataAction = ds.UpdDataAction
					WHERE aatl.AgentCodeIn IS NULL;


		   IF @pUpdDataAction = 'DAILY_ALL_AGENT'
		   BEGIN
		   		DECLARE @sDailyAllAgentLogUpdDataAction VARCHAR(30) = ''
				SET @sDailyAllAgentLogUpdDataAction = CONCAT(@pUpdDataAction, '_DONE_',FORMAT(@sNow, 'yyyyMMdd'))
				IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.UpdDataAction = @sDailyAllAgentLogUpdDataAction)
				BEGIN
				INSERT INTO dbo.AgentAccTypeLog(AgentCodeIn, UpdDataAction, CrtTimestamp, UpdDT, HasUpdate, RollingMaxDate, SysRemark, CalUpKeepJson, Remark, PDate, RuleGroupFm, AccountTypeFm, MemberDateFm, LevelDateFm, RuleGroupTo, AccountTypeTo, MemberDateTo, LevelDateTo, AccountTypeCal, MemberDateCal, LevelDateCal, SnapshotAccountTypeFm, SnapshotAccountTypeTo, LastTranV2Rid, UsedRollingStartDt, UsedRollingEndDt, IsFmManualChangeAcctType, IsFmManualChangeData, IsFmManualRecal, IsFmChangeRuleGroup, IsFmFirstCal, IsFmExpired, RsIsUp, RsIsDown, RsIsUpdAccTypeLevel, RsIsExtendMemberDt, RsIsExtendLevelDt, RsIsUpdUsedRollingDt, RsIsThisMonthNearlyDown, RuleCheckType, RuleYearMth, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LevelUsedLastRollTranNo, RollingDay, IOUOverDay, RecKey, BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy)
					VALUES('', -- AgentCodeIn - varchar(14)
					@sDailyAllAgentLogUpdDataAction  , -- UpdDataAction - varchar(20)
					SYSDATETIME(), -- CrtTimestamp - datetime2(7)
					SYSDATETIME(), -- UpdDT - datetime2(7)
					''  , -- HasUpdate - varchar(1)
					SYSDATETIME(), -- RollingMaxDate - datetime2(7)
					N'DailyAgentAccountTypeUpDownV4 Done, 每月最後一天, 這個運行後, 才生成下月snapshot ' , -- SysRemark - nvarchar(3000)
					'',
					N'DailyAgentAccountTypeUpDownV4 Done, 每月最後一天, 這個運行後, 才生成下月snapshot' , -- Remark - nvarchar(500)
					GETDATE(), -- PDate - date
					''  , -- RuleGroupFm - varchar(50)
					''  , -- AccountTypeFm - varchar(10)
					SYSDATETIME(), -- MemberDateFm - datetime2(7)
					SYSDATETIME(), -- LevelDateFm - datetime2(7)
					''  , -- RuleGroupTo - varchar(50)
					''  , -- AccountTypeTo - varchar(10)
					SYSDATETIME(), -- MemberDateTo - datetime2(7)
					SYSDATETIME(), -- LevelDateTo - datetime2(7)
					''  , -- AccountTypeCal - varchar(10)
					SYSDATETIME(), -- MemberDateCal - datetime2(7)
					SYSDATETIME(), -- LevelDateCal - datetime2(7)
					''  , -- SnapshotAccountTypeFm - varchar(10)
					''  , -- SnapshotAccountTypeTo - varchar(10)
					0   , -- LastTranV2Rid - bigint
					SYSDATETIME(), -- UsedRollingStartDt - datetime2(7)
					SYSDATETIME(), -- UsedRollingEndDt - datetime2(7)
					''  , -- IsFmManualChangeAcctType - char(1)
					''  , -- IsFmManualChangeData - char(1)
					''  , -- IsFmManualRecal - char(1)
					''  , -- IsFmChangeRuleGroup - char(1)
					''  , -- IsFmFirstCal - char(1)
					''  , -- IsFmExpired - char(1)
					''  , -- RsIsUp - char(1)
					''  , -- RsIsDown - char(1)
					''  , -- RsIsUpdAccTypeLevel - char(1)
					''  , -- RsIsExtendMemberDt - char(1)
					''  , -- RsIsExtendLevelDt - char(1)
					''  , -- RsIsUpdUsedRollingDt - char(1)
					''  , -- RsIsThisMonthNearlyDown - char(1)
					''  , -- RuleCheckType - varchar(50)
					''  , -- RuleYearMth - varchar(6)
					0, -- RollingAmtHKD_Month - numeric(18, 4)
					0, -- RollingAmtHKD_Month_ExcludeUsed - numeric(18, 4)
					0, -- RollingAmtHKD_OneGame - numeric(18, 4)
					''  , -- OneGameRolling_RollTranNo - varchar(14)
					''  , -- LevelUsedLastRollTranNo - varchar(14)
					0   , -- RollingDay - int
					0   , -- IOUOverDay - int
					''  , -- RecKey - varchar(36)
					0   , -- BatchNo - int
					''  , -- UpdDataSource - varchar(50)
					''  , -- UpdDataTableName - varchar(50)
					0   , -- UpdDataTableRid - bigint
					0   -- UpdBy - bigint
						)
				END
		   END

			INSERT INTO SUNERP_Log.dbo.AgentAccTypeLogDtl(CrtTimestamp, RecYear, RecMonth, AgentCodeIn, UpdDataAction, HasUpdate, RollingMaxDate, SysRemark, CalUpKeepJson, Remark, PDate, 
					RuleGroupFm, AccountTypeFm, MemberDateFm, LevelDateFm, RuleGroupTo, AccountTypeTo, MemberDateTo, LevelDateTo, AccountTypeCal, MemberDateCal, LevelDateCal, 
					SnapshotAccountTypeFm, SnapshotAccountTypeTo, LastTranV2Rid, UsedRollingStartDt, UsedRollingEndDt, 
					IsFmManualChangeAcctType, IsFmManualChangeData, IsFmManualRecal, IsFmChangeRuleGroup, IsFmFirstCal, IsFmExpired, 
					RsIsUp, RsIsDown, RsIsUpdAccTypeLevel, RsIsExtendMemberDt, RsIsExtendLevelDt, RsIsUpdUsedRollingDt, RsIsThisMonthNearlyDown, 
					RuleCheckType, RuleYearMth, RollingAmtHKD_Month, RollingAmtHKD_Month_ExcludeUsed, RollingAmtHKD_OneGame, OneGameRolling_RollTranNo, LevelUsedLastRollTranNo, 
					RollingDay, IOUOverDay, RecKey, BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy)
				SELECT @sNow, @sRecYear, @sRecMonth, ds.AgentCodeIn, ds.UpdDataAction, ds.HasUpdate, ds.RollingMaxDate, ds.SysRemark, ds.CalUpKeepJson, ds.Remark, ds.PDate, 
					   ds.RuleGroupFm, ds.AccountTypeFm, ds.MemberDateFm, ds.LevelDateFm, ds.RuleGroupTo, ds.AccountTypeTo, ds.MemberDateTo, ds.LevelDateTo, ds.AccountTypeCal, ds.MemberDateCal, ds.LevelDateCal, 
					   ds.SnapshotAccountTypeFm, ds.SnapshotAccountTypeTo, ds.LastTranV2Rid, ds.UsedRollingStartDt, ds.UsedRollingEndDt, 
					   ds.IsFmManualChangeAcctType, ds.IsFmManualChangeData, ds.IsFmManualRecal, ds.IsFmChangeRuleGroup, ds.IsFmFirstCal, ds.IsFmExpired, 
					   ds.RsIsUp, ds.RsIsDown, ds.RsIsUpdAccTypeLevel, ds.RsIsExtendMemberDt, ds.RsIsExtendLevelDt, ds.RsIsUpdUsedRollingDt, ds.RsIsThisMonthNearlyDown, 
					   ds.RuleCheckType, ds.RuleYearMth, ds.RollingAmtHKD_Month, ds.RollingAmtHKD_Month_ExcludeUsed, ds.RollingAmtHKD_OneGame, ds.OneGameRolling_RollTranNo, ds.LevelUsedLastRollTranNo, 
					   ds.RollingDay, ds.IOUOverDay, ds.RecKey, ds.BatchNo, ds.UpdDataSource, ds.UpdDataTableName, ds.UpdDataTableRid, ds.UpdBy 
					FROM #sDataSet_SetProcessAgentAccTypeLogV4 AS ds;

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			PRINT('--SetProcessAgentAccTypeLogV4 ROLLBACK/COMMIT---')
			--IF @pTestModel <> 0
			--BEGIN
			--	ROLLBACK
			--END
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

		PRINT(@pErrMsg)
			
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

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentAccTypeLogV4') IS NOT NULL
		DROP TABLE #sBaseDataSet_SetProcessAgentAccTypeLogV4;
	IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentAccTypeLogV4') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessAgentAccTypeLogV4;
END
GO
