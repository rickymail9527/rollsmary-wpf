SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ManualChangeAgentAccountTypeUpDownV4]
(
/*
	OP#32175, OP#34846 手動更改會籍 或 Fix Data
	Update: 2020-05-15_18:49:52 OP#38635  Fix @pIsFmManualRecal傳值
*/
	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
/*

declare @pErrCode INT , @pErrMsg NVARCHAR(200),
		@pAgentCodeIn VARCHAR(14) = '2100043860', @sJson NVARCHAR(MAX), @sNow DATETIME2 = GETDATE();
SELECT @sJson = (SELECT wAgentCodeIn = @pAgentCodeIn, wDate = '2019-11-27',wAccountTypeFm = 'G04', wAccountTypeTo = 'G01',wLevelDate_New='2020-01-31 23:59:59',wMemberDate_New='2020-05-31 23:59:59',wIsResetMemberLevelDt = 'Y' FOR JSON PATH);

exec Rollsmary.[spa].[ManualChangeAgentAccountTypeUpDownV4] @pBaseJson = N'{"pDate":"2019-11-27","TestModel":0,"UpdDataSource":"spa.SetProcessAgentAccountType",
		"UpdDataAction":"MANUAL_CHG_ACCT_TYPE","UpdDataTableName":"eRollTran","UpdDataTableRid":1000003002,"Remark":"UI EDIT","SysRemark":"UI EDIT"}',
	@pJson= @sJson,
	@pErrCode = @pErrCode OUTPUT,
	@pErrMsg = @pErrMsg OUTPUT
SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg
SELECT 'mAgent',ma.wAccountType,ma.wUpdDt,ma.wAgentLevel,ma.wShareGrp,ma.wLineGrp,* FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
SELECT 'AgentAccType',* FROM SUNERP.dbo.AgentAccType AS aat WHERE aat.AgentCodeIn = @pAgentCodeIn 
SELECT TOP 2 'AgentAccTypeSnapshot',* FROM sunerp.dbo.AgentAccTypeSnapshot AS aats WHERE aats.AgentCodeIn = @pAgentCodeIn ORDER BY aats.YearMth desc
SELECT 'AgentAccTypeLog',* FROM sunerp.dbo.AgentAccTypeLog AS aatl WHERE aatl.UpdDT >=@sNow
SELECT 'AgentAccTypeLogDtl',* FROM SUNERP_Log.dbo.AgentAccTypeLogDtl AS aatld WHERE aatld.CrtTimestamp >=@sNow 

*/
)
AS
BEGIN
	SET NOCOUNT ON;

	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
		DECLARE @sCalBaseJson					NVARCHAR(MAX),
				@sCalJson						NVARCHAR(max),
				@sAgentListJson				    NVARCHAR(max),					
				@sBeginTranCount			INT = 0,
				@sNow                       DATETIME2(7) = dbo.fnUTC8Now()

		DECLARE @pIsFmManualChangeAcctType	CHAR(1), --Y/N 是否 手動編輯會籍, @pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE'時爲Y
				@pIsFmManualRecal			CHAR(1),  --Y/N  手動計算會籍
				@pIsManual				    CHAR(1)--  Y/N 是否 手動編輯會籍/手動計算會籍(這個SP僅有手動編輯會籍, 如果是Fix Data的, 也不要發sms, 要特別處理)

		SET @sBeginTranCount = @@trancount;
	
		CREATE TABLE #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4 (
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
 

		CREATE TABLE #sDataSet_ManualChangeAgentAccountTypeUpDownV4 (
			  wAgentCodeIn VARCHAR(14),
			  wDate DATE,
			  wYearMth VARCHAR(6),
			  wAccountTypeFm VARCHAR(10),
			  wAccountTypeTo  VARCHAR(10),
			  wLevelDate_New DATETIME2(7),
			  wMemberDate_New DATETIME2(7),
			  wIsResetMemberLevelDt CHAR(1) DEFAULT('Y')			  
		   );

		--取得RuleGroup
		CREATE TABLE #sAgentRuleGroupList_ManualChangeAgentAccountTypeUpDownV4
		(		
			AgentCodeIn	   VARCHAR(14),
			RuleGroup		VARCHAR(14),
			RuleGroupDesc	NVARCHAR(300),
			AgentLevel	    INT,
			HasFind		  CHAR(1) DEFAULT 'N'
		);

		CREATE TABLE #sRtnList_ManualChange (
				wRowIndex	INT IDENTITY(1, 1), --用於查回自己方便一些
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
				wSysRemark NVARCHAR(1500), --系統備註, .g.  Fix Data時可以標記
				wRecKey   VARCHAR(36), --每條Record重新生成, 用於關聯AgentAccType或Log
				wUpdDataSource  VARCHAR(50), --更新來源
				wUpdDataAction VARCHAR(20), --更新方法
				wUpdDataTableName VARCHAR(50), --更新的Table
				wUpdDataTableRid BIGINT
				--END 2019-11-19_10:41:44 新增
			);
	END
	--------------END ***Part01***  Declare Variable &  Create Temp Table-------------------------------------------


	----------Base Param------------------------------------
	BEGIN
		DECLARE @pDate DATE = NULL, -- null就Get今日
				@pTestModel		INT = 0, 
				@pUpdDataSource VARCHAR(50), --更新來源 spa.SetCounterRollingCheckOut/ spa.SetRollingCentreExchange/spa.SetRollingCentreExchangeV2 
				--/spa.SetAgentUpdate/spa.SetCapitalTran/SetProcessAgentTypeManualRecal/spa.ProcessAgentTypeImport/spa.SetProcessAgentAccountType
				@pUpdDataAction VARCHAR(20), --更新的Action   CHECKOUT/CHANGE_RULEGROUP/MANUAL_RECAL/MANUAL_CHG_ACCT_TYPE/DAILY_ALL_AGENT
				@pUpdDataTableName VARCHAR(50), --更新Table
				@pUpdDataTableRid BIGINT, --更新Ref Rid
				@pRemark NVARCHAR(500), --用於eAgentAccountTypeTranV2.wRemark	
				@pSysRemark NVARCHAR(1500), --系統備註, 用於記錄Log, Dev自己睇.
				@pUpdBy BIGINT, --更新者
				@pReturnResultSet CHAR(1) ='N';
		INSERT INTO #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4(pDate, TestModel, UpdDataSource, UpdDataAction, UpdDataTableName, UpdDataTableRid, Remark, SysRemark, UpdBy, ReturnResultSet)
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

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4)
		BEGIN
			SELECT @pDate = ds.pDate, @pTestModel = ds.TestModel, @pUpdDataSource =  ds.UpdDataSource, @pUpdDataAction =  ds.UpdDataAction, 
				    @pUpdDataTableName = ds.UpdDataTableName, @pUpdDataTableRid = ds.UpdDataTableRid, @pRemark =  ds.Remark, @pSysRemark =  ds.SysRemark,
					@pUpdBy =  ds.UpdBy, @pReturnResultSet =  ds.ReturnResultSet
				FROM #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4 AS ds
		END

	
		SET @pIsFmManualChangeAcctType = IIF(@pUpdDataAction = 'MANUAL_CHG_ACCT_TYPE', 'Y','N');
		SET @pIsFmManualRecal = IIF(@pUpdDataAction = 'MANUAL_RECAL', 'Y','N');
		SET @pIsManual = IIF(@pIsFmManualChangeAcctType = 'Y' OR @pIsFmManualRecal = 'Y','Y','N');
	END
	----------End Base Param------------------------------------

	INSERT INTO #sDataSet_ManualChangeAgentAccountTypeUpDownV4(wAgentCodeIn, wDate, wYearMth, wAccountTypeFm, wAccountTypeTo, wLevelDate_New, wMemberDate_New, wIsResetMemberLevelDt)
	    SELECT
			wAgentCodeIn, wDate, wYearMth, wAccountTypeFm, wAccountTypeTo, wLevelDate_New, wMemberDate_New, wIsResetMemberLevelDt
			FROM 
			OPENJSON(@pJson) 
			   WITH (
				  wAgentCodeIn VARCHAR(14),
				  wDate DATE,
				  wYearMth VARCHAR(6),
				  wAccountTypeFm VARCHAR(10),
				  wAccountTypeTo  VARCHAR(10),
				  wLevelDate_New  DATETIME2(7),
				  wMemberDate_New DATETIME2(7),
				  wIsResetMemberLevelDt CHAR(1)
			   );

	;WITH cteRule AS (
		SELECT aatudr.AccountType, RuleGade = MAX(aatudr.RuleGade),
			MemberDateAddMonth = MAX(aatudr.MemberDateAddMonth),
			LevelDateAddMonth = MAX(aatudr.LevelDateAddMonth) FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			GROUP BY aatudr.AccountType
	),cteList AS (
		SELECT ds.wAgentCodeIn, 
				ds.wDate,
				ds.wYearMth, 
				wAccountType_Org = ds.wAccountTypeFm, 
				wAccountType_New = ds.wAccountTypeTo, 
				wMemberDate_Org = aat.MemberDate,
				wLevelDate_Org = aat.LevelDate,
				wMemberDate_New = IIF(ds.wIsResetMemberLevelDt = 'Y', dbo.fnGetAcctLevelMemberDateTime(ds.wDate, NULL, ruto.MemberDateAddMonth, DEFAULT), ISNULL(ds.wMemberDate_New,aat.MemberDate)),
				wLevelDate_New =  IIF(ds.wIsResetMemberLevelDt = 'Y',dbo.fnGetAcctLevelMemberDateTime(ds.wDate, NULL, ruto.LevelDateAddMonth, DEFAULT),ISNULL(ds.wLevelDate_New,aat.LevelDate)),
				ds.wIsResetMemberLevelDt,
				aat.RollingMaxDate,
				aat.UsedRollingStartDt,
				aat.UsedRollingEndDt
			 FROM #sDataSet_ManualChangeAgentAccountTypeUpDownV4 AS ds
			 LEFT JOIN  SUNERP.dbo.AgentAccType AS aat ON ds.wAgentCodeIn = aat.AgentCodeIn
			 LEFT JOIN cteRule rufm ON ds.wAccountTypeFm = rufm.AccountType
			 LEFT JOIN cteRule ruto ON ds.wAccountTypeTo = ruto.AccountType		 
	)
	INSERT INTO #sRtnList_ManualChange( wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingUpAmt_Month_Rule, wRollingUpAmt_OneGame_Rule, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn, wRuleCheckType_New, wRuleYearMth_New, wRollingAmtHKD_Month_ExcludeUsed, wIsManual, wIsFmManualChangeAcctType, wIsFmChangeRuleGroup, wIsFmFirstCal, wIsFmManualRecal, wIsFmExpired, wRsIsUp, wRsIsDown, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, wRollingMaxDate, wUsedRollingStartDt, wUsedRollingEndDt, wOneGameRolling_RollTranNo, wLevelUsedLastRollTranNo, wSysRemark, wRecKey, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid)
	 SELECT 
				wAgentCodeIn, -- wAgentCodeIn - varchar(14)
				@sNow, -- wDate - date
				''  , -- wAgentType - varchar(15)
				''  , -- wRuleGroup - varchar(14)
				ds.wYearMth , -- wYearMth - varchar(6)
				'Y'  , -- wHasUpdate - varchar(1)
				''  , -- wIsNeedUpDown - varchar(1)
				''  , -- wIsNeedRefreshDate - varchar(1)
				''  , -- wRuleCheckType_Cal - varchar(50)
				''  , -- wYearMth_Cal - varchar(6)
				ds.wAccountType_Org  , -- wAccountType_Org - varchar(10)
				''  , -- wAccountType_Cal - varchar(10)
				ds.wAccountType_New  , -- wAccountType_New - varchar(10)
				0, -- wRollingAmtHKD_Month - numeric(18, 4)
				0, -- wRollingAmtHKD_OneGame - numeric(18, 4)
				0   , -- wRollingDay - int
				0   , -- wIOUOverDay - int
				0, -- wRollingUpAmt_Month_Rule - numeric(18, 4)
				0, -- wRollingUpAmt_OneGame_Rule - numeric(18, 4)
				0   , -- wRollingDay_In_Cal - int
				0   , -- wIOUOverDay_In_Cal - int
				ds.wMemberDate_Org, -- wMemberDate_Org - datetime2(7)
				@sNow, -- wMemberDate_Cal - datetime2(7)
				ds.wMemberDate_New, -- wMemberDate_New - datetime2(7)
				ds.wLevelDate_Org, -- wLevelDate_Org - datetime2(7)
				@sNow, -- wLevelDate_Cal - datetime2(7)
				ds.wLevelDate_New, -- wLevelDate_New - datetime2(7)
				''  , -- wAccountTypeGroup_Org - varchar(1)
				''  , -- wAccountTypeGroup_AgentType - varchar(1)
				''  , -- wAccountTypeGroup_Cal - varchar(1)
				''  , -- wAccountTypeGroup_New - varchar(1)
				0   , -- wRuleGade_Org - int
				0   , -- wRuleGade_Cal - int
				0   , -- wRuleGade_New - int
				0   , -- wComingDegradeDay - int
				NULL, -- wNeedRollingAmtHKD_OneGame_ToNextGade - numeric(18, 4)
				NULL, -- wMoreRollingAmtHKD_ToNextGade - numeric(18, 4)
				NULL, -- wThisGameMoreRollingAmtHKD_ToNextGade - numeric(18, 4)
				NULL, -- wNeedRollingAmtHKD_OneGame_ToKeepGade - numeric(18, 4)
				NULL, -- wMoreRollingAmtHKD_ToKeepGade - numeric(18, 4)
				0   , -- wNewRuleRid - bigint
				''  , -- wYearMth_CheckIn - varchar(6)
				''  , -- wRuleCheckType_New - varchar(50)
				''  , -- wRuleYearMth_New - varchar(6)
				NULL, -- wRollingAmtHKD_Month_ExcludeUsed - numeric(18, 4)
				@pIsManual, -- wIsManual - char(1)
				@pIsFmManualChangeAcctType  , -- wIsFmManualChangeAcctType - char(1)
				'' , -- wIsFmChangeRuleGroup - char(1)
				''  , -- wIsFmFirstCal - char(1)
				@pIsFmManualRecal, -- wIsFmManualRecal - char(1)
				''  , -- wIsFmExpired - char(1)
				''  , -- wRsIsUp - char(1)
				''  , -- wRsIsDown - char(1)
				''  , -- wRsIsExtendMemberDt - char(1)
				''  , -- wRsIsExtendLevelDt - char(1)
				'N'  , -- wRsIsUpdUsedRollingDt - char(1)
				''  , -- wRsIsThisMonthNearlyDown - char(1)
				ds.RollingMaxDate, -- wRollingMaxDate - datetime2(7)
				NULL, -- wUsedRollingStartDt - datetime2(7)
				NULL, -- wUsedRollingEndDt - datetime2(7)
				''  , -- wOneGameRolling_RollTranNo - varchar(14)
				''  , -- wLevelUsedLastRollTranNo - varchar(14)
				@pSysRemark , -- wSysRemark - nvarchar(1500)
				CONVERT(VARCHAR(36), NEWID()) , -- wRecKey - varchar(36)
				@pUpdDataSource , -- wUpdDataSource - varchar(50)
				@pUpdDataAction , -- wUpdDataAction - varchar(20)
				@pUpdDataTableName , -- wUpdDataTableName - varchar(50)
				@pUpdDataTableRid   -- wUpdDataTableRid - int
			 FROM cteList AS ds

	

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
			PRINT('Im BEGIN TRAN')
	        BEGIN TRAN
	    END
	
		IF EXISTS(SELECT 1 
			FROM #sRtnList_ManualChange AS ds
			INNER JOIN Rollsmary.dbo.mAgent AS ma ON ds.wAgentCodeIn = ma.wAgentCodeIn AND ds.wAccountType_Org <> ma.wAccountType)
		BEGIN	
			SET @pErrCode = 2003
			SET @pErrMsg = CONCAT(N'更新有Error,更新AcountType From 跟現在Agent的不一致, mAgent AcountType=','')
			RAISERROR(@pErrMsg,16,1);
		END

		 SET @sAgentListJson = ''
			SELECT @sAgentListJson =  (
				SELECT AgentCodeIn = ds.wAgentCodeIn
					FROM #sRtnList_ManualChange ds		
					FOR JSON PATH
			);

		  INSERT INTO #sAgentRuleGroupList_ManualChangeAgentAccountTypeUpDownV4(AgentCodeIn, RuleGroup, RuleGroupDesc,AgentLevel, HasFind)
			 EXEC SUNERP.spq.GetAgentRuleGroupV4  @sAgentListJson, 'Y'

	    UPDATE ds
			  SET ds.wRuleGroup = sarg.RuleGroup
			FROM #sRtnList_ManualChange ds
			LEFT JOIN  #sAgentRuleGroupList_ManualChangeAgentAccountTypeUpDownV4 AS sarg ON ds.wAgentCodeIn = sarg.AgentCodeIn

		
		SELECT @sCalJson = (
			       SELECT srlmc.*  
					FROM #sRtnList_ManualChange AS srlmc 
					FOR JSON PATH
				);

		SELECT @sCalBaseJson = (
			SELECT ds.pDate, ds.TestModel, ds.UpdDataSource, ds.UpdDataAction, ds.UpdDataTableName, ds.UpdDataTableRid, ds.Remark, ds.SysRemark, ds.UpdBy, ds.ReturnResultSet,
				ReturnAgentLimitParamIn = 'Y'
				FROM #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4 AS ds
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

		--SELECT @sCalJson;
		EXEC SUNERP.spa.SetProcessAgentAccTypeV4 @pBaseJson=@sCalBaseJson,
						@pJson = @sCalJson,
						@pErrCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT;


	  	IF ISNULL(@pErrMsg,'') <> ''
		BEGIN
			RAISERROR(@pErrMsg,16,1);
		END	

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			--PRINT('--Imm ROLLBACK/COMMIT---')
			--IF @pTestModel <> 0
			--BEGIN
			--	ROLLBACK
			--END
	      		COMMIT
		END
			
		--SELECT * FROM #sRtnList_ManualChange
		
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
	   	 

	IF OBJECT_ID('tempdb..#sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4') IS NOT NULL
		 DROP TABLE #sBaseDataSet_ManualChangeAgentAccountTypeUpDownV4;
	IF OBJECT_ID('tempdb..#sRtnList_ManualChange') IS NOT NULL 
		DROP TABLE #sRtnList_ManualChange;
	IF OBJECT_ID('tempdb..#sDataSet_ManualChangeAgentAccountTypeUpDownV4') IS NOT NULL
		DROP TABLE #sDataSet_ManualChangeAgentAccountTypeUpDownV4
	IF OBJECT_ID('tempdb..#sAgentRuleGroupList_ManualChangeAgentAccountTypeUpDownV4') IS NOT NULL
		DROP TABLE #sAgentRuleGroupList_ManualChangeAgentAccountTypeUpDownV4;

END
GO
