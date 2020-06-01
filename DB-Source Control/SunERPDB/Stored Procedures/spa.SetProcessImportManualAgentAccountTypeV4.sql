SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessImportManualAgentAccountTypeV4]
(
/*
 版面： 查數易->手動編輯會籍->匯入
 匯入功能， 跟[spa].[SetProcessManualAgentAccountTypeV4]手動編輯一樣， 參數不同。
 參考  ([Rollsmary].[spa].[SetProcessAgentAccountType])
 OP#35292  [新會籍] 手動編輯會籍功能優化

*/
	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

/*
DECLARE @pErrCode INT, @pErrMsg NVARCHAR(200);
DECLARE @pJson NVARCHAR(max);
SELECT @pJson = (SELECT TOP 1  AgentCode_Old = ma.wAgentCode_Old, aat.AccountType AS AccountType_Org, 
		aat.AccountType AS AccountType_New, LevelDate_ExtendMonth = 1,MemberDate_ExtendMonth = 1,SpecApprovalTypeTitle = N'華哥特批', Remark = N'黑卡，需老闆特批'
	FROM SUNERP.dbo.AgentAccType AS aat INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aat.AgentCodeIn FOR JSON PATH
);
EXEC spa.SetProcessImportManualAgentAccountTypeV4 @pBaseJson=N'[{"TestMode":0,"UpdDataSource":"AgentAccountTypeImportViewModel",
			"UpdDataAction":"MANUAL_CHG_ACCT_TYPE","SysRemark":"#AgentAccountTypeDtlViewModel#","UpdBy":0,"ReturnResultSet":"N"}]', -- nvarchar(max)
    @pJson=@pJson, 
    @pErrCode=@pErrCode OUTPUT, -- int
    @pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)

SELECT @pErrCode, @pErrMsg		

	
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
				@sResultJson					NVARCHAR(max),				
				@sBeginTranCount			INT = 0,
				@sNow                       DATETIME2(7) = dbo.fnUTC8Now(),
				@sCurYearMth			    VARCHAR(6);
		
		DECLARE @sAccTypeTranV2Json 	 NVARCHAR(MAX),--用于取eAgentAccountTypeTranV2交易記錄Json
				@sAccTypeLogJson 		 NVARCHAR(MAX), --用于取SUNERP.dbo.AgentAccTypeLog的Json
				@sUpdateHasErrorCount	INT = 0;
		
		DECLARE @pTestMode	INT = 0,
				@pUpdBy BIGINT = 0;

		SET @sCurYearMth = FORMAT(@sNow,'yyyyMM');

		SET @sBeginTranCount = @@trancount;

			
		CREATE TABLE #sBaseDataSet_spimaat (
			  TestMode	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(20),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
		   );	
 
		--傳過來的Json
 		CREATE TABLE #sDataSet_spimaat(
			  --Json
			  AgentCode_Old  NVARCHAR(20),
			  AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
			  AccountType_New  VARCHAR(10),--會員級別(新)  A02
			  LevelDate_ExtendMonth INT ,--級別延伸時間(月)  e.g. 1
			  MemberDate_ExtendMonth INT, --會籍延伸日期(月) e.g. 1 
			  SpecApprovalTypeTitle NVARCHAR(50), --	特批標示 標題  e.g. 華哥特批  
			  Remark  NVARCHAR(500) --備註	 
		   );

		--返回的Result
		CREATE TABLE #sResult_spimaat(
			  --Json
			  AgentCodeIn VARCHAR(14),
			  AgentCode_Old  NVARCHAR(20),
			  AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
			  AccountType_New  VARCHAR(10),--會員級別(新)  A02
			  LevelDate_ExtendMonth INT ,--級別延伸時間(月)  e.g. 1
			  MemberDate_ExtendMonth INT, --會籍延伸日期(月) e.g. 1 
			  SpecApprovalTypeTitle NVARCHAR(50), --	特批標示 標題  e.g. 華哥特批  
			  Remark  NVARCHAR(500), --備註	
			  --根據參數計算出來的， 或從DB上取出來的
			  LevelDate_New DATETIME2(7),
			  MemberData_New DATETIME2(7),	
			  SpecApprovalType VARCHAR(30), --	特批標示  INTERNAL_CONDITION  	
			  --DB拿出來
			  LevelDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30
			  MemberDate_Org DATETIME2(7),--級別日期(舊)  2020-05-30	  			   
			  RuleGroup VARCHAR(14),
			  GradeUpRank INT,
			  ChkIsValid VARCHAR(1) DEFAULT('Y'), 
			  ChkErrMsg NVARCHAR(500), 
			  ChkIsValidAgent VARCHAR(1) DEFAULT('Y'),
			  ChkIsValidAccountType VARCHAR(1) DEFAULT('Y'),
			  ChkIsValidRemark VARCHAR(1) DEFAULT('Y'), --備註不能爲NULL
			  ChkIsValidLevelDate VARCHAR(1)   DEFAULT('Y'),
			  ChkIsValidMemberDate  VARCHAR(1) DEFAULT('Y')
		);


		--取得現時Agent的RuleGroup， 用于判斷AccountTypeFm &  AccountTypeTo
		CREATE TABLE #sAgentRuleGroup_spimaat (
			 AgentCodeIn VARCHAR(14),
			 RuleGroup		VARCHAR(14)
		);

		--取得自動延伸日期的信息
		CREATE TABLE #sAgentAccTypeRule_spimaat (
			AccountType VARCHAR(10),
			RuleGade INT,
			MemberDateAddMonth INT,
			LevelDateAddMonth INT 
		);

	END

	----------Base Param------------------------------------
	BEGIN
		INSERT INTO #sBaseDataSet_spimaat(TestMode, UpdDataSource, UpdDataAction, SysRemark, UpdBy, ReturnResultSet)
		   SELECT TestMode, UpdDataSource, UpdDataAction, SysRemark, UpdBy, ReturnResultSet
			FROM OPENJSON(@pBaseJson) 
			WITH (
			  TestMode	INT,
			  UpdDataSource VARCHAR(50),
			  UpdDataAction VARCHAR(20),
			  SysRemark NVARCHAR(1500),
			  UpdBy BIGINT,
			  ReturnResultSet CHAR(1)
			);


		INSERT INTO #sDataSet_spimaat(AgentCode_Old, AccountType_Org, AccountType_New, LevelDate_ExtendMonth, MemberDate_ExtendMonth, SpecApprovalTypeTitle, Remark)
			SELECT AgentCode_Old, AccountType_Org, AccountType_New, LevelDate_ExtendMonth, MemberDate_ExtendMonth, SpecApprovalTypeTitle, Remark
				FROM OPENJSON(@pJson)
				WITH(
				   AgentCode_Old  NVARCHAR(20),
				   AccountType_Org VARCHAR(10),--會員級別(舊)  A03  UI上從DB Load Data時，要放AccountType到一個臨時Value裏面
				   AccountType_New  VARCHAR(10),--會員級別(新)  A02
				   LevelDate_ExtendMonth INT ,--級別延伸時間(月)  e.g. 1
				   MemberDate_ExtendMonth INT, --會籍延伸日期(月) e.g. 1 
				   SpecApprovalTypeTitle NVARCHAR(50), --	特批標示 標題  e.g. 華哥特批  
				   Remark  NVARCHAR(500) --備註	
				);


		INSERT INTO #sResult_spimaat(AgentCode_Old, AccountType_Org, AccountType_New, LevelDate_ExtendMonth, MemberDate_ExtendMonth, SpecApprovalTypeTitle, Remark)
			SELECT AgentCode_Old, AccountType_Org, AccountType_New, LevelDate_ExtendMonth, MemberDate_ExtendMonth, TRIM(SpecApprovalTypeTitle), Remark
				FROM #sDataSet_spimaat AS ds;

	  IF EXISTS(SELECT 1 FROM #sBaseDataSet_spimaat bdss)
	  BEGIN
			SELECT @pTestMode = bdss.TestMode,
					@pUpdBy = bdss.UpdBy
				FROM #sBaseDataSet_spimaat bdss;
	  END

	END

	-------Init Data
	BEGIN
		
		UPDATE srs
			SET srs.AgentCodeIn = ma.wAgentCodeIn
		FROM #sResult_spimaat AS srs
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCode_Old = srs.AgentCode_Old AND ma.wType = 'AGENT';

		INSERT INTO #sAgentAccTypeRule_spimaat(AccountType, RuleGade, MemberDateAddMonth, LevelDateAddMonth)
			SELECT aatudr.AccountType, RuleGade = MAX(aatudr.RuleGade),
					MemberDateAddMonth = MAX(aatudr.MemberDateAddMonth),
					LevelDateAddMonth = MAX(aatudr.LevelDateAddMonth) 
				FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
					GROUP BY aatudr.AccountType;


		SET @sAgentListJson = '';
		SET @sResultJson = '';

		SELECT @sAgentListJson =  (
				SELECT ds.AgentCodeIn
					FROM #sResult_spimaat ds		
					FOR JSON PATH
			);

	   EXEC SUNERP.spq.GetAgentRuleGroupV4 @pAgentList=@sAgentListJson, -- nvarchar(max)
	       @pIsManual = 'Y', -- char(1)
	       @pRtnResult = 'N', -- char(1)
	       @pResultJson = @sResultJson OUTPUT; -- nvarchar(max)


		INSERT INTO #sAgentRuleGroup_spimaat(AgentCodeIn, RuleGroup)
			SELECT AgentCodeIn, RuleGroup
				FROM OPENJSON(@sResultJson)
				WITH(
					AgentCodeIn VARCHAR(14),
					RuleGroup	VARCHAR(14)
				);

	   --GradeUpRank 是升級(1)或降級(-1)或平級(0) 或 AccountTypeTo不屬於RuleGroup(-2)
	   UPDATE ds
		  SET ds.GradeUpRank =  SUNERP.dbo.fnGetAccountTypeFmToGradeUpRankV4(sar.RuleGroup, ds.AccountType_Org, ds.AccountType_New),
			  ds.RuleGroup = sar.RuleGroup
		FROM #sResult_spimaat AS ds
		INNER JOIN #sAgentRuleGroup_spimaat AS sar ON sar.AgentCodeIn = ds.AgentCodeIn;

		--ACCTYPE_SPEC_APPROVAL_TYPE 升級或平級
		--ACCTYPE_SPEC_APPROVAL_DN_TYPE 降級
		UPDATE srs
			SET srs.SpecApprovalType = lui.RecCode
		FROM #sResult_spimaat AS srs
		INNER JOIN	SUNERP.dbo.LookUpItem AS lui ON lui.Title = srs.SpecApprovalTypeTitle
		WHERE srs.GradeUpRank >= 0 AND  lui.RecType = 'ACCTYPE_SPEC_APPROVAL_TYPE' ;

		UPDATE srs
			SET srs.SpecApprovalType = lui.RecCode
		FROM #sResult_spimaat AS srs
		INNER JOIN	SUNERP.dbo.LookUpItem AS lui ON lui.Title = srs.SpecApprovalTypeTitle
		WHERE srs.GradeUpRank =  -1 AND  lui.RecType = 'ACCTYPE_SPEC_APPROVAL_DN_TYPE';

		UPDATE srs
			SET srs.LevelDate_Org = aat.LevelDate,
				srs.MemberDate_Org = aat.MemberDate,
				srs.LevelDate_New = CASE  WHEN srs.AccountType_New IN('A01', 'S01', 'N01', 'G01') THEN '2099-12-31 23:59:59.0000000'
										  WHEN srs.LevelDate_ExtendMonth = 0 THEN aat.LevelDate 										
										  WHEN srs.LevelDate_ExtendMonth > 0 THEN 
										  		Rollsmary.dbo.fnGetAcctLevelMemberDateTime(IIF(CAST(aat.LevelDate AS DATE) = '2099-12-31',@sNow,aat.LevelDate),null,srs.LevelDate_ExtendMonth,DEFAULT)
										  ELSE aat.LevelDate END,
			   srs.MemberData_New = CASE  WHEN srs.AccountType_New IN('S01','S02', 'N01') THEN '2099-12-31 23:59:59.0000000'
			   							WHEN srs.MemberDate_ExtendMonth = 0 THEN aat.MemberDate 
										  WHEN srs.MemberDate_ExtendMonth > 0 THEN Rollsmary.dbo.fnGetAcctLevelMemberDateTime(IIF(CAST(aat.MemberDate AS DATE) = '2099-12-31',@sNow,aat.MemberDate),null,srs.MemberDate_ExtendMonth,DEFAULT)
										  ELSE aat.MemberDate END
		 FROM #sResult_spimaat AS srs
		 LEFT JOIN dbo.AgentAccType AS aat ON aat.AgentCodeIn = srs.AgentCodeIn
		 LEFT JOIN #sAgentAccTypeRule_spimaat AS saatr ON saatr.AccountType = srs.AccountType_New;
		

	END

	--Check
	BEGIN
		
		--Check AgentCodeIn
		UPDATE ds
			 SET  ds.ChkIsValidAgent = 'N',
				ds.ChkErrMsg = N'戶口不存在'
			FROM #sResult_spimaat AS ds
			WHERE ISNULL(ds.AgentCodeIn,'') = '';

		
		--Check AccountType
	    UPDATE ds
		  SET ds.ChkIsValidAccountType =  'N',
		      ds.ChkErrMsg  =  CONCAT((CASE WHEN ds.RuleGroup = 'GAMBLER' THEN N'尊悅' WHEN  ds.RuleGroup = 'AGENT'  THEN N'尊盈' WHEN ds.RuleGroup = 'SHARE'  THEN N'尊皇' ELSE ds.RuleGroup END),
									N'級別不能設置爲', ds.AccountType_New, ';' ,ds.ChkErrMsg)
		FROM #sResult_spimaat AS ds	
		WHERE ds.GradeUpRank = -2;

		 UPDATE ds
		  SET ds.ChkIsValidAccountType =  'N',
		      ds.ChkErrMsg  =  CONCAT(N'原層級不一致,請刷新后再試 ',ds.AccountType_Org,N', DB:', ma.wAccountType, ',' ,ds.ChkErrMsg)
		FROM #sResult_spimaat AS ds	
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ds.AgentCodeIn
		WHERE ma.wAccountType <> ds.AccountType_Org;



		 UPDATE ds
		  SET ds.ChkIsValidAccountType =  'N',
		      ds.ChkErrMsg  =  CONCAT(N'原層級數據異常, mAgent.wAccountType:',ma.wAccountType,N', AgentAccType.AccountType:', aat.AccountType, ',' ,ds.ChkErrMsg)
		FROM #sResult_spimaat AS ds	
		INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ds.AgentCodeIn
		INNER JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ds.AgentCodeIn
		WHERE ma.wAccountType <> aat.AccountType;




		--Check Remark備註
		UPDATE ds
			SET ds.ChkIsValidRemark = 'N',
				ds.ChkErrMsg = CONCAT(N'必須要有備註;',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE ISNULL(ds.Remark, '') = '';

			
		--Check  ChkIsValidLevelDate
		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(N'層級日期， 不能大于會籍日期',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE   ds.LevelDate_New > ds.MemberData_New  AND CAST(ds.LevelDate_New AS DATE) <> '2099-12-31'


		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(N'級別日期延長不能小于0,',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE  ds.LevelDate_ExtendMonth < 0 ;

		
		UPDATE ds
			SET ds.ChkIsValidMemberDate = 'N',
				ds.ChkErrMsg = CONCAT(N'會籍日期延長不能小于0,',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE  ds.MemberDate_ExtendMonth < 0 ;

		--如果這個戶口, 是 A01, S01, N01, G01 便不能選擇, 因為他們沒有任何級別日期可以延
 			
		--Check  ChkIsValidLevelDate
		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(ds.AccountType_New,N'沒有任何級別日期可以延(現時級別日期延伸',ds.LevelDate_ExtendMonth,N'月), ',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE   ds.LevelDate_ExtendMonth <> 0 AND ds.AccountType_New IN('A01', 'S01', 'N01', 'G01');


		UPDATE ds
			SET ds.ChkIsValidLevelDate = 'N',
				ds.ChkErrMsg = CONCAT(ds.AccountType_New,N'沒有任何會籍日期可以延(現時會籍日期延伸',ds.MemberDate_ExtendMonth,N'月), ',ds.ChkErrMsg)
			FROM #sResult_spimaat AS ds
			WHERE   ds.MemberDate_ExtendMonth <> 0 AND ds.AccountType_New IN('S01','S02', 'N01');

		--總ChkIsValid
		UPDATE ds
			SET ds.ChkIsValid = IIF(ds.ChkIsValidAccountType = 'Y' AND ChkIsValidRemark = 'Y' AND ChkIsValidLevelDate = 'Y' AND ChkIsValidMemberDate = 'Y' AND ChkIsValidAgent = 'Y','Y','N')
			FROM #sResult_spimaat AS ds;

	END
	IF EXISTS (SELECT * FROM #sResult_spimaat AS srs WHERE srs.ChkIsValid = 'N')
	BEGIN
		SELECT @pErrCode = 1002;
		SELECT TOP 1 @pErrMsg = srs.ChkErrMsg FROM #sResult_spimaat AS srs WHERE srs.ChkIsValid = 'N' AND ISNULL(srs.ChkErrMsg,'') <> '';
		
	
	END 
	ELSE	
	BEGIN

		DECLARE @pImportKey 		VARCHAR(50) = '',
				@sBatchNo 			BIGINT = 0,
				@sImportKeyCount 	INT = 0,
				@pTotalImportData 	INT = 0,
				@pImportOrgData 	NVARCHAR(max),
				@pImportPreData 	NVARCHAR(MAX),
				@pImportData 		NVARCHAR(MAX);

		SELECT @sImportKeyCount = COUNT(*) FROM dbo.AgentAccTypeImport aati WITH(NOLOCK);
		SELECT @pTotalImportData = COUNT(1) FROM #sResult_spimaat rs;
		SELECT @pImportKey = CONCAT('AATI', RIGHT('00000'+ CAST(@sImportKeyCount AS VARCHAR(10)),5),'_',FORMAT(@sNow, 'yyyyMMdd_'),RIGHT(CONCAT('000',CAST(RAND()* 10000 AS INT)),4),'_',RIGHT(CONCAT('000',@pTotalImportData),4));
		

		 DECLARE @sUpdDataTableRid BIGINT = 0;
			SELECT @sUpdDataTableRid = ma.RowID 
				FROM Rollsmary.dbo.mAgent AS ma 
				INNER JOIN #sResult_spimaat AS srs ON srs.AgentCodeIn = ma.wAgentCodeIn;

			SET @sCalBaseJson = ''
			SET @sCalJson = ''
			SELECT @sCalBaseJson = (
						SELECT pDate = @sNow, TestMode = @pTestMode, UpdDataSource ,
								UpdDataAction = 'MANUAL_CHG_ACCT_TYPE', UpdDataTableName = 'AgentAccTypeImport', UpdDataTableRid = 0,
								SysRemark = CONCAT(N'Import #RF209手動編輯會籍,ImportKey__',  @pImportKey, '__'),
								ReturnResultSet = 'Y'
								FROM #sBaseDataSet_spimaat AS sbdss
								FOR JSON PATH
					);

			SELECT @sCalJson = (
				SELECT srs.AgentCodeIn,
						wDate = @sNow, 
						 srs.AccountType_Org, srs.AccountType_New, srs.LevelDate_Org, srs.MemberDate_Org, 
						srs.SpecApprovalType, srs.Remark, srs.LevelDate_New AS LevelDate_New, srs.MemberData_New AS MemberDate_New
						FROM #sResult_spimaat AS srs
					FOR JSON PATH				
			);

		    BEGIN TRAN

				EXEC spa.SetProcessBaseManualAgentAccountTypeV4 @pBaseJson=@sCalBaseJson, -- nvarchar(max)
				    @pJson=@sCalJson, -- nvarchar(max)
				    @pErrCode=@pErrCode OUTPUT, -- int
				    @pErrMsg=@pErrMsg OUTPUT; -- nvarchar(200)	

				 PRINT(@sCalBaseJson)
				 PRINT(@sCalJson)
				 PRINT(@pTestMode)

			
				SELECT TOP 1 @sBatchNo = aatl.BatchNo  FROM SUNERP.dbo.AgentAccTypeLog aatl WHERE aatl.SysRemark LIKE '%ImportKey__'+ @pImportKey +'__%';

				SELECT @sAccTypeTranV2Json = (
							SELECT eaattv.RowID,eaattv.wAgentCodeIn,eaattv.wAccountTypeTo, eaattv.wMemberDate, eaattv.wLevelDate FROM RollsMary.dbo.eAgentAccountTypeTranV2 AS eaattv WHERE eaattv.wBatchNo = @sBatchNo
							FOR JSON PATH
						);	
						
				SELECT @sAccTypeLogJson = (
						SELECT aatl.AgentCodeIn, aatl.HasUpdate,aatl.UpdateHasError, aatl.UpdateErrorRemark
							FROM sunerp.dbo.AgentAccTypeLog aatl
							WHERE aatl.BatchNo = @sBatchNo
							FOR JSON PATH
					);	
					
				SELECT @sUpdateHasErrorCount = COUNT(1)  FROM sunerp.dbo.AgentAccTypeLog aatl WHERE aatl.BatchNo = @sBatchNo AND aatl.UpdateHasError = 'Y';					

				SELECT @pImportOrgData = @pJson;
				SELECT @pImportPreData = (SELECT * FROM #sResult_spimaat rs FOR JSON PATH);
				SELECT @pImportData = (
						SELECT rs.AgentCodeIn, aattv.RowID AS RefRid, rs.AgentCode_Old, rs.AccountType_Org, rs.AccountType_New, rs.LevelDate_ExtendMonth, rs.MemberDate_ExtendMonth, rs.SpecApprovalTypeTitle, 
						rs.Remark, rs.LevelDate_New, rs.MemberData_New, 
						rs.SpecApprovalType, rs.LevelDate_Org, rs.MemberDate_Org, rs.RuleGroup, rs.GradeUpRank, rs.ChkIsValid, 
						rs.ChkErrMsg, rs.ChkIsValidAgent, rs.ChkIsValidAccountType, rs.ChkIsValidRemark, rs.ChkIsValidLevelDate, rs.ChkIsValidMemberDate 
							FROM #sResult_spimaat rs
							INNER JOIN RollsMary.dbo.eAgentAccountTypeTranV2 aattv ON aattv.wAgentCodeIn = rs.AgentCodeIn
							WHERE aattv.wBatchNo = @sBatchNo
							FOR JSON PATH
					);


				INSERT INTO dbo.AgentAccTypeImport (CrtTimestamp, UpdBy, ImportKey, BatchNo, TotalImportData, ImportOrgData, ImportPreData, ImportData)
					VALUES (@sNow, @pUpdBy, @pImportKey, @sBatchNo, @pTotalImportData, ISNULL(@pImportOrgData,''), ISNULL(@pImportPreData,''), ISNULL(@pImportData,''));	
					
			IF @pTestMode = 0
				COMMIT
			ELSE
				ROLLBACK
				
		
		--有Error時， 寫入#sResult_spimaat
		IF @sUpdateHasErrorCount > 0
		BEGIN
			CREATE TABLE #sAgentAccTypeLog_spimaat (
				AgentCodeIn VARCHAR(14),
				HasUpdate VARCHAR(1),
				UpdateHasError CHAR(1),
				UpdateErrorRemark NVARCHAR(500)
			);

			INSERT INTO #sAgentAccTypeLog_spimaat (AgentCodeIn, HasUpdate, UpdateHasError, UpdateErrorRemark)
				SELECT AgentCodeIn, HasUpdate, UpdateHasError, UpdateErrorRemark
					FROM OPENJSON(@sAccTypeLogJson)
					WITH(
						AgentCodeIn VARCHAR(14),
						HasUpdate VARCHAR(1),
						UpdateHasError CHAR(1),
						UpdateErrorRemark NVARCHAR(500)
					);

			UPDATE ds
					SET ds.ChkIsValid = 'N', 
						ds.ChkErrMsg = LEFT(aatls.UpdateErrorRemark, 100)
				FROM #sResult_spimaat ds
				INNER JOIN #sAgentAccTypeLog_spimaat aatls ON aatls.AgentCodeIn = ds.AgentCodeIn
				WHERE aatls.UpdateHasError = 'Y' 

		END 		

	END	

	SELECT  ds.AgentCodeIn, ds.AgentCode_Old, ma.wCName AS AgentCName,
			ds.ChkIsValid, ds.ChkErrMsg, ds.AccountType_Org, ds.AccountType_New, ds.LevelDate_ExtendMonth, ds.MemberDate_ExtendMonth, 
			ds.SpecApprovalTypeTitle, ds.Remark, ds.LevelDate_New, ds.MemberData_New, ds.SpecApprovalType, ds.LevelDate_Org, ds.MemberDate_Org, ds.RuleGroup, ds.GradeUpRank,
			ds.ChkIsValidAgent, ds.ChkIsValidAccountType, ds.ChkIsValidRemark, ds.ChkIsValidLevelDate, ds.ChkIsValidMemberDate
		FROM #sResult_spimaat AS ds
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ds.AgentCodeIn


	IF OBJECT_ID('tempdb..#sBaseDataSet_spimaat') IS NOT NULL
		DROP TABLE #sBaseDataSet_spimaat;
	IF OBJECT_ID('tempdb..#sDataSet_spimaat') IS NOT NULL
		DROP TABLE #sDataSet_spimaat;
	IF OBJECT_ID('tempdb..#sAgentRuleGroup_spimaat') IS NOT NULL
		DROP TABLE #sAgentRuleGroup_spimaat;
	IF OBJECT_ID('tempdb..#sResult_spimaat') IS NOT NULL
		DROP TABLE #sResult_spimaat;
    IF OBJECT_ID('tempdb..#sAgentAccTypeLog_spimaat') IS NOT NULL
		DROP TABLE #sAgentAccTypeLog_spimaat;


END
GO
