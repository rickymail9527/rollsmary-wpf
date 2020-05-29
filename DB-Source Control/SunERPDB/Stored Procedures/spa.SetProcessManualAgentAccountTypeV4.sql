SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessManualAgentAccountTypeV4]
(
/*
 版面： 查數易->手動編輯會籍->保存
 舊版([Rollsmary].[spa].[SetProcessAgentAccountType])
 OP#35292  [新會籍] 手動編輯會籍功能優化

*/
	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

/*
DECLARE @pErrCode INT, @pErrMsg NVARCHAR(200);
EXEC spa.SetProcessManualAgentAccountTypeV4 @pBaseJson=N'[{"TestModel":0,"UpdDataSource":"PopupAgentAccountTypeDtlViewModel",
			"UpdDataAction":"MANUAL_CHG_ACCT_TYPE","SysRemark":"#AgentAccountTypeDtlViewModel#","UpdBy":0,"ReturnResultSet":"N"}]', -- nvarchar(max)
    @pJson=N'[{"AgentCodeIn":"10000000020958","AccountType_Org":"A02","AccountType_New":"N01","LevelDate_Org":"2020-05-31T00:00:00",
		"MemberDate_Org":"2020-06-30T00:00:00","LevelDate_Extend_Type":"SELECT_MONTH","LevelDate_New_YearMth":"202003",
		"MemberDate_Extend_Type":"SELECT_MONTH","MemberDate_New_YearMth":"202001",
		"SpecApprovalType":"INTERNAL_CONDITION","Remark":""}]', 
    @pErrCode=@pErrCode OUTPUT, -- int
    @pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)

SELECT @pErrCode, @pErrMsg		

DECLARE @pErrCode INT, @pErrMsg NVARCHAR(200);
EXEC spa.SetProcessManualAgentAccountTypeV4 @pBaseJson=N'[{"TestModel":1,"UpdDataSource":"PopupAgentAccountTypeDtlViewModel",
			"UpdDataAction":"MANUAL_CHG_ACCT_TYPE","SysRemark":"#AgentAccountTypeDtlViewModel#","UpdBy":0,"ReturnResultSet":"N"}]', -- nvarchar(max)
    @pJson=N'[{"AgentCodeIn":"10000000020958","AccountType_Org":"A02","AccountType_New":"G03","LevelDate_Org":"2020-05-31T00:00:00",
		"MemberDate_Org":"2020-06-30T00:00:00","LevelDate_Extend_Type":"SELECT_MONTH","LevelDate_New_YearMth":"202009",
		"MemberDate_Extend_Type":"SELECT_MONTH","MemberDate_New_YearMth":"202007",
		"SpecApprovalType":"INTERNAL_CONDITION","Remark":"華哥特批"}]', 
    @pErrCode=@pErrCode OUTPUT, -- int
    @pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)

SELECT @pErrCode, @pErrMsg		

	
*/
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @sResult TABLE (
			AgentCodeIn VARCHAR(14),
			ChkIsValid VARCHAR(1) , 
			ChkErrMsg NVARCHAR(500),
			ChkIsValidAccountType VARCHAR(1),
			ChkIsValidRemark VARCHAR(1) , --備註不能爲NULL
			ChkIsValidLevelDate VARCHAR(1),
			ChkIsValidMemberDate  VARCHAR(1),
			AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
			AccountType_New  VARCHAR(10),--會員級別(新)  A02
			LevelDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			RsLevelDate_New DATETIME2(7),
			MemberDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			RsMemberData_New DATETIME2(7), 
			LevelDate_Extend_Type  VARCHAR(20),--級別延伸時間 --AGENT_TYPE/SELECT_MONTH
			LevelDate_New_YearMth VARCHAR(6), --級別日期(新)月日 202006
			MemberDate_Extend_Type  VARCHAR(20),--會籍延伸時間 --AGENT_TYPE/SELECT_MONTH
			MemberDate_New_YearMth VARCHAR(6),--會籍日期(新)月日  202006
			SpecApprovalType VARCHAR(30), --	特批標示  INTERNAL_CONDITION  
			Remark  NVARCHAR(500), --備註	
			RsRuleGroup VARCHAR(10),
			RsGradeUpRank INT
			)     
		SELECT * FROM @sResult; RETURN
	*/
	--------------***Part01***  Declare Variable &  Create Temp Table-------------------------------------------
	BEGIN
		DECLARE @sCalBaseJson					NVARCHAR(MAX),
				@sCalJson						NVARCHAR(max),
				@sAgentListJson				    NVARCHAR(max),	
				@sResultJson					NVARCHAR(max),				
				@sBeginTranCount			INT = 0,
				@sNow                       DATETIME2(7) = dbo.fnUTC8Now(),
				@sCurYearMth			    VARCHAR(6)
	
		DECLARE @pTestModel INT = 0;

		SET @sCurYearMth = FORMAT(@sNow,'yyyyMM');

		SET @sBeginTranCount = @@trancount;

			
		CREATE TABLE #sBaseDataSet_spmaat (
			  TestModel	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(20),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
		   );	
 
		--傳過來的Json
 		CREATE TABLE #sDataSet_spmaat(
			  --Json
			  AgentCodeIn VARCHAR(14),
			  AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
			  AccountType_New  VARCHAR(10),--會員級別(新)  A02
			  LevelDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			  MemberDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			  LevelDate_Extend_Type  VARCHAR(20),--級別延伸時間 --AGENT_TYPE/SELECT_MONTH
			  LevelDate_New_YearMth VARCHAR(6), --級別日期(新)月日 202006
			  MemberDate_Extend_Type  VARCHAR(20),--會籍延伸時間 --AGENT_TYPE/SELECT_MONTH
			  MemberDate_New_YearMth VARCHAR(6),--會籍日期(新)月日  202006
			  SpecApprovalType VARCHAR(30), --	特批標示  INTERNAL_CONDITION  
			  Remark  NVARCHAR(500) --備註	 
		   );

		--返回的Result
		CREATE TABLE #sResult_spmaat(
			  --Json
			  AgentCodeIn VARCHAR(14),
			  AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
			  AccountType_New  VARCHAR(10),--會員級別(新)  A02
			  LevelDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			  MemberDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			  LevelDate_Extend_Type  VARCHAR(20),--級別延伸時間 --AGENT_TYPE/SELECT_MONTH
			  LevelDate_New_YearMth VARCHAR(6), --級別日期(新)月日 202006
			  MemberDate_Extend_Type  VARCHAR(20),--會籍延伸時間 --AGENT_TYPE/SELECT_MONTH
			  MemberDate_New_YearMth VARCHAR(6),--會籍日期(新)月日  202006
			  SpecApprovalType VARCHAR(30), --	特批標示  INTERNAL_CONDITION  
			  Remark  NVARCHAR(500), --備註	 
			  --根據參數計算出來的， 或從DB上取出來的
			  RsLevelDate_New DATETIME2(7),
			  RsMemberData_New DATETIME2(7),
			  			   
			  RsRuleGroup VARCHAR(14),
			  RsGradeUpRank INT,
			  ChkIsValid VARCHAR(1) DEFAULT('Y'), 
			  ChkErrMsg NVARCHAR(500), 
			  ChkIsValidAgent VARCHAR(1) DEFAULT('Y'),
			  ChkIsValidAccountType VARCHAR(1) DEFAULT('Y'),
			  ChkIsValidRemark VARCHAR(1) DEFAULT('Y'), --備註不能爲NULL
			  ChkIsValidLevelDate VARCHAR(1)   DEFAULT('Y'),
			  ChkIsValidMemberDate  VARCHAR(1) DEFAULT('Y')
		);


		--取得現時Agent的RuleGroup， 用于判斷AccountTypeFm &  AccountTypeTo
		CREATE TABLE #sAgentRuleGroup_spmaat (
			 AgentCodeIn VARCHAR(14),
			 RuleGroup		VARCHAR(14)
		);

		--取得自動延伸日期的信息
		CREATE TABLE #sAgentAccTypeRule_spmaat (
			AccountType VARCHAR(10),
			RuleGade INT,
			MemberDateAddMonth INT,
			LevelDateAddMonth INT 
		);

	END

	----------Base Param------------------------------------
	BEGIN
		INSERT INTO #sBaseDataSet_spmaat(TestModel, UpdDataSource, UpdDataAction, SysRemark, UpdBy, ReturnResultSet)
		   SELECT TestModel, UpdDataSource, UpdDataAction, SysRemark, UpdBy, ReturnResultSet
			FROM OPENJSON(@pBaseJson) 
			WITH (
			  TestModel	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(20),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
			);


		INSERT INTO #sDataSet_spmaat(AgentCodeIn, AccountType_Org, AccountType_New, LevelDate_Org, MemberDate_Org, LevelDate_Extend_Type, LevelDate_New_YearMth, MemberDate_Extend_Type, MemberDate_New_YearMth, SpecApprovalType, Remark)
			SELECT AgentCodeIn, AccountType_Org, AccountType_New, LevelDate_Org, MemberDate_Org, LevelDate_Extend_Type, LevelDate_New_YearMth, MemberDate_Extend_Type, MemberDate_New_YearMth, SpecApprovalType, Remark
				FROM OPENJSON(@pJson)
				WITH(
				  AgentCodeIn VARCHAR(14),
				  AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
				  AccountType_New  VARCHAR(10),--會員級別(新)  A02
				  LevelDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
				  MemberDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
				  LevelDate_Extend_Type  VARCHAR(20),--級別延伸時間 --AGENT_TYPE/SELECT_MONTH
				  LevelDate_New_YearMth VARCHAR(6), --級別日期(新)月日 202006
				  MemberDate_Extend_Type  VARCHAR(20),--會籍延伸時間 --AGENT_TYPE/SELECT_MONTH
				  MemberDate_New_YearMth VARCHAR(6),--會籍日期(新)月日  202006
				  SpecApprovalType VARCHAR(30), --	特批標示  INTERNAL_CONDITION  
				  Remark  NVARCHAR(500) --備註	  
				);


		INSERT INTO #sResult_spmaat(AgentCodeIn, AccountType_Org, AccountType_New, LevelDate_Org, MemberDate_Org, LevelDate_Extend_Type, LevelDate_New_YearMth, MemberDate_Extend_Type, MemberDate_New_YearMth, SpecApprovalType, Remark)
			SELECT AgentCodeIn, AccountType_Org, AccountType_New, LevelDate_Org, MemberDate_Org, LevelDate_Extend_Type, LevelDate_New_YearMth, MemberDate_Extend_Type, MemberDate_New_YearMth, SpecApprovalType, Remark
				FROM #sDataSet_spmaat AS ds;

		SELECT @pTestModel = bdss.TestModel FROM #sBaseDataSet_spmaat bdss

	END

	-------Init Data
	BEGIN
		--
		INSERT INTO #sAgentAccTypeRule_spmaat(AccountType, RuleGade, MemberDateAddMonth, LevelDateAddMonth)
			SELECT aatudr.AccountType, RuleGade = MAX(aatudr.RuleGade),
					MemberDateAddMonth = MAX(aatudr.MemberDateAddMonth),
					LevelDateAddMonth = MAX(aatudr.LevelDateAddMonth) 
				FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
					GROUP BY aatudr.AccountType;


		SET @sAgentListJson = '';
		SET @sResultJson = '';

		SELECT @sAgentListJson =  (
				SELECT ds.AgentCodeIn
					FROM #sDataSet_spmaat ds		
					FOR JSON PATH
			);

	   EXEC SUNERP.spq.GetAgentRuleGroupV4 @pAgentList=@sAgentListJson, -- nvarchar(max)
	       @pIsManual = 'Y', -- char(1)
	       @pRtnResult = 'N', -- char(1)
	       @pResultJson = @sResultJson OUTPUT; -- nvarchar(max)


		INSERT INTO #sAgentRuleGroup_spmaat(AgentCodeIn, RuleGroup)
			SELECT AgentCodeIn, RuleGroup
				FROM OPENJSON(@sResultJson)
				WITH(
					AgentCodeIn VARCHAR(14),
					RuleGroup	VARCHAR(14)
				);

	   
	   UPDATE ds
		  SET ds.RsGradeUpRank =  SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(sar.RuleGroup, ds.AccountType_Org, ds.AccountType_New),
			  ds.RsRuleGroup = sar.RuleGroup
		FROM #sResult_spmaat AS ds
		INNER JOIN #sAgentRuleGroup_spmaat AS sar ON sar.AgentCodeIn = ds.AgentCodeIn;

		

	END

	--Check
	BEGIN
		
		--Check AgentCodeIn
		UPDATE ds
			 SET  ds.ChkIsValidAgent = 'Y',
				ds.ChkErrMsg = N'戶口不存在'
			FROM #sResult_spmaat AS ds
			LEFT JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ds.AgentCodeIn
			WHERE ma.RowID IS NULL;

		
		--Check AccountType
	    UPDATE ds
		  SET ds.ChkIsValidAccountType =  'N',
		      ds.ChkErrMsg  =  CONCAT((CASE WHEN ds.RsRuleGroup = 'GAMBLER' THEN N'尊悅' WHEN  ds.RsRuleGroup = 'AGENT'  THEN N'尊盈' WHEN ds.RsRuleGroup = 'SHARE'  THEN N'尊皇' ELSE ds.RsRuleGroup END),
									N'級別不能設置爲', ds.AccountType_New, ';' ,ds.ChkErrMsg)
		FROM #sResult_spmaat AS ds	
		WHERE ds.RsGradeUpRank = -2;

		 UPDATE ds
		  SET ds.ChkIsValidAccountType =  'N',
		      ds.ChkErrMsg  =  CONCAT(N'原層級不一致,請刷新后再試 ',ds.AccountType_Org,N', DB:', ma.wAccountType, ',' ,ds.ChkErrMsg)
		FROM #sResult_spmaat AS ds	
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ds.AgentCodeIn
		WHERE ma.wAccountType <> ds.AccountType_Org



		--Check Remark備註
		UPDATE ds
			SET ds.ChkIsValidRemark = 'N',
				ds.ChkErrMsg = CONCAT(N'必須要有備註;',ds.ChkErrMsg)
			FROM #sResult_spmaat AS ds
			WHERE ISNULL(ds.Remark, '') = '';

			
		--Check  ChkIsValidLevelDate
		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(N'級別日期: 延伸日期限制, 不能延期到 ',ds.LevelDate_New_YearMth,';' ,ds.ChkErrMsg)
			FROM #sResult_spmaat AS ds
			WHERE  ISNULL(ds.LevelDate_New_YearMth,'')  <> '' AND  ds.LevelDate_New_YearMth < @sCurYearMth;		
		
		--如果這個戶口, 是 A01, S01, N01, G01 便不能選擇, 因為他們沒有任何級別日期可以延

		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(ds.AccountType_New,N'不能選擇級別日期, 因為沒有任何級別日期可以延 ',ds.LevelDate_New_YearMth,';' ,ds.ChkErrMsg)
			FROM #sResult_spmaat AS ds
			WHERE  ds.AccountType_New IN('A01','S01','N01','G01') AND  (ISNULL(ds.LevelDate_Extend_Type,'')  <> '' OR  ISNULL(ds.LevelDate_New_YearMth, '') <> ''); 


			
		--Check  ChkIsValidLevelDate
		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(N'會籍日期：延伸日期限制, 不能延期到 ',ds.MemberDate_New_YearMth,';' ,ds.ChkErrMsg)
			FROM #sResult_spmaat AS ds
			WHERE  ISNULL(ds.MemberDate_New_YearMth,'')  <> '' AND  ds.MemberDate_New_YearMth < @sCurYearMth;


		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(N'層級日期， 不能大于會籍日期, 層級日期:',ds.LevelDate_New_YearMth,N', 會籍日期:',ds.MemberDate_New_YearMth,';' ,ds.ChkErrMsg)
			FROM #sResult_spmaat AS ds
			WHERE  ds.LevelDate_Extend_Type = 'SELECT_MONTH' AND ds.MemberDate_Extend_Type = 'SELECT_MONTH' AND  ds.LevelDate_New_YearMth > ds.MemberDate_New_YearMth;



		--總ChkIsValid
		UPDATE ds
			SET ds.ChkIsValid = IIF(ds.ChkIsValidAccountType = 'Y' AND ChkIsValidRemark = 'Y' AND ChkIsValidLevelDate = 'Y' AND ChkIsValidMemberDate = 'Y' AND ChkIsValidAgent = 'Y','Y','N')
			FROM #sResult_spmaat AS ds;

	END


	---Check了基本的之後， Update一下
	UPDATE srs
		SET srs.LevelDate_Extend_Type = IIF(srs.AccountType_New IN('A01', 'S01', 'N01', 'G01'), '',srs.LevelDate_Extend_Type),
			srs.MemberDate_Extend_Type = IIF(srs.AccountType_New IN('S01','S02', 'N01'), '',srs.MemberDate_Extend_Type)
		 FROM #sResult_spmaat AS srs

	--更新LevelDate
	UPDATE srs
		SET srs.RsLevelDate_New = CASE 	WHEN srs.AccountType_New IN('A01', 'S01', 'N01', 'G01') THEN '2099-12-31 23:59:59.0000000'
									   WHEN srs.LevelDate_Extend_Type = '' THEN aat.LevelDate 
									  WHEN srs.LevelDate_Extend_Type = 'AGENT_TYPE' THEN Rollsmary.dbo.fnGetAcctLevelMemberDateTime(@sNow, NULL, saatr.LevelDateAddMonth, DEFAULT)
									  WHEN srs.LevelDate_Extend_Type = 'SELECT_MONTH' THEN   Rollsmary.dbo.fnGetAcctLevelMemberDateTime(null,srs.LevelDate_New_YearMth,0,DEFAULT) ELSE aat.LevelDate END
		 FROM #sResult_spmaat AS srs
		 LEFT JOIN dbo.AgentAccType AS aat ON aat.AgentCodeIn = srs.AgentCodeIn
		 LEFT JOIN #sAgentAccTypeRule_spmaat AS saatr ON saatr.AccountType = srs.AccountType_New;

	--更新MemberData
	--如果佢地改左個夠級日期, 會籍日期應該係用個個最新既級別日期再延
	UPDATE srs
		SET   srs.RsMemberData_New = CASE WHEN srs.AccountType_New IN('S01','S02', 'N01') THEN '2099-12-31 23:59:59.0000000'
		  							  WHEN srs.MemberDate_Extend_Type = '' THEN IIF(srs.AccountType_New NOT IN('A01', 'S01', 'N01', 'G01') AND srs.RsLevelDate_New > aat.MemberDate, srs.RsLevelDate_New,aat.MemberDate) 
									  WHEN srs.MemberDate_Extend_Type = 'AGENT_TYPE' THEN Rollsmary.dbo.fnGetAcctLevelMemberDateTime(IIF(srs.LevelDate_Extend_Type = 'SELECT_MONTH',srs.RsLevelDate_New,@sNow), NULL, saatr.MemberDateAddMonth, DEFAULT)
									  WHEN srs.MemberDate_Extend_Type = 'SELECT_MONTH' THEN  Rollsmary.dbo.fnGetAcctLevelMemberDateTime(null,srs.MemberDate_New_YearMth,0,DEFAULT) ELSE aat.MemberDate END
		 FROM #sResult_spmaat AS srs
		 LEFT JOIN dbo.AgentAccType AS aat ON aat.AgentCodeIn = srs.AgentCodeIn
		 LEFT JOIN #sAgentAccTypeRule_spmaat AS saatr ON saatr.AccountType = srs.AccountType_New;


	
	UPDATE  rs
			SET rs.ChkIsValid = 'N', 
				rs.ChkErrMsg = CONCAT(N'層級，層級日期，會籍日期都沒有改變，請更新后再操作！',rs.ChkErrMsg)
		FROM #sResult_spmaat rs
		WHERE rs.AccountType_Org = rs.AccountType_New AND rs.MemberDate_Org  = rs.RsMemberData_New AND rs.LevelDate_Org = rs.RsLevelDate_New


	IF EXISTS (SELECT * FROM #sResult_spmaat AS srs WHERE srs.ChkIsValid = 'N')
	BEGIN
		SELECT @pErrCode = 1002;
		SELECT TOP 1 @pErrMsg = srs.ChkErrMsg FROM #sResult_spmaat AS srs WHERE srs.ChkIsValid = 'N' AND ISNULL(srs.ChkErrMsg,'') <> '';
		
	
	END 
	ELSE	
	BEGIN

		 DECLARE @sUpdDataTableRid BIGINT = 0;
			SELECT @sUpdDataTableRid = ma.RowID 
				FROM Rollsmary.dbo.mAgent AS ma 
				INNER JOIN #sResult_spmaat AS srs ON srs.AgentCodeIn = ma.wAgentCodeIn;

			SET @sCalBaseJson = ''
			SET @sCalJson = ''
			SELECT @sCalBaseJson = (
						SELECT pDate = @sNow, TestModel = sbdss.TestModel, UpdDataSource ,
								UpdDataAction = 'MANUAL_CHG_ACCT_TYPE', UpdDataTableName = 'mAgent', UpdDataTableRid = @sUpdDataTableRid,
								SysRemark = CONCAT(N'#RF109手動編輯會籍 AgentCodeIn=',  @sUpdDataTableRid),
								ReturnResultSet = 'Y'
								FROM #sBaseDataSet_spmaat AS sbdss
								FOR JSON PATH
					);

			SELECT @sCalJson = (
				SELECT srs.AgentCodeIn,
						wDate = @sNow, 
						 srs.AccountType_Org, srs.AccountType_New, srs.LevelDate_Org, srs.MemberDate_Org, 
						srs.SpecApprovalType, srs.Remark, srs.RsLevelDate_New AS LevelDate_New, srs.RsMemberData_New AS MemberDate_New
						FROM #sResult_spmaat AS srs
					FOR JSON PATH				
			);

		    IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END


			EXEC spa.SetProcessBaseManualAgentAccountTypeV4 @pBaseJson=@sCalBaseJson, -- nvarchar(max)
			    @pJson=@sCalJson, -- nvarchar(max)
			    @pErrCode=@pErrCode OUTPUT, -- int
			    @pErrMsg=@pErrMsg OUTPUT; -- nvarchar(200)	
				
									
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				PRINT('--SetProcess COMMIT 1002---')
				IF @pTestModel <> 0
					ROLLBACK
				ELSE
		      		COMMIT
			END		

	END	

	SELECT  ds.AgentCodeIn, ds.ChkIsValid, ds.ChkErrMsg, ds.ChkIsValidAccountType, ds.ChkIsValidRemark, ds.ChkIsValidLevelDate, ds.ChkIsValidMemberDate,
			ds.AccountType_Org, ds.AccountType_New, ds.LevelDate_Org, ds.RsLevelDate_New, ds.MemberDate_Org, ds.RsMemberData_New, ds.LevelDate_Extend_Type, 
			ds.LevelDate_New_YearMth, ds.MemberDate_Extend_Type, ds.MemberDate_New_YearMth, ds.SpecApprovalType, ds.Remark,ds.RsRuleGroup, ds.RsGradeUpRank 
		FROM #sResult_spmaat AS ds;


	IF OBJECT_ID('tempdb..#sBaseDataSet_spmaat') IS NOT NULL
		DROP TABLE #sBaseDataSet_spmaat;
	IF OBJECT_ID('tempdb..#sDataSet_spmaat') IS NOT NULL
		DROP TABLE #sDataSet_spmaat;
	IF OBJECT_ID('tempdb..#sAgentRuleGroup_spmaat') IS NOT NULL
		DROP TABLE #sAgentRuleGroup_spmaat;
	IF OBJECT_ID('tempdb..#sResult_spmaat') IS NOT NULL
		DROP TABLE #sResult_spmaat;


END
GO
