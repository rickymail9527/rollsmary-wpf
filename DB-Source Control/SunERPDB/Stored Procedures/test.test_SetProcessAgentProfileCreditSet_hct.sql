SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[test_SetProcessAgentProfileCreditSet_hct]
(
/*
	 批額設定 OP#31878 

	 2019-07-24 15:48:30 批額另建Table,按新Logic處理  IsUpdFromAPPS=Y時, 直接更新已審批的批額,但不改變原APPS申請的記錄及待審批狀態
	 2019-07-25 18:47:05 批額Logic修改, 修改U可簽額時的生成記錄
	 2019-07-29 16:23:19 去掉多餘的Return Value &   Fix AgentProfileCreditSet.AgentProfileCreditSetRID
	 2019-07-29 17:10:30 AgentProfileCreditSetHist寫入時加上RecStatus = 'A'
	 2019-07-31 15:40:00 OP#31878,如果有更新批額，同步到Mary U可簽額
	 2019-08-02 12:00:00 Fix 同步U可簽額,返回其他內容的問題
	 2019-08-02 17:08:43 Fix審批時重複Call會寫入兩條Hist的Bug  ***s***
	 2019-08-04 11:46:00 不要改变wIOUContractNo
	 2019-08-05 22:29:25 修改U可簽額時, 不用T掉原來的, React查詢時要去掉IsUpdFromAPPS = 'N'的
	 2019-08-06 00:01:07 1.Mary修改的 = APPS申請的, 則直接將APPS的申請變爲完成, 2.Mary修改的 > APPS申請的,不用變 ***s***
	 2019-08-06 17:33 處理Mary修改批额CNY為100後，app修改批額CNY100批額表中的數據未更新
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX),   
	  @pMainCompNo INT,  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
/*
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC [spa].[SetProcessAgentProfileCreditSet]
	N'{
		"TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-21 11:33:23.46",
		"UpdDataSource":"APPS_SC_SET_AG_CONDITION_SET",
		"IsUpdFromAPPS":"Y"
	}',
	N'{
		"RowID": 99000000010025,
		"CrtTimestamp": "2019-06-20 11:29:27.633",
		"AgentCodeIn": "1000010180",
		"CurrCode":"HKD",		
		"CreditAction":"UPDATE_CREDITAMT",
		"CreditActionAmt":800,
		"CreditAmt": "0",
		"CreditAmtTemp": "0",
		"CreditSetHistRID": 0,
		"CreditSetHistRemark":"",
		"CreditStatus": "O",	
		"RecStatus": "A",
		"UpdBy": 0,
		"UpdDT": "2019-06-23 11:29:27.633",
		"RecordState":"U"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
  

*/
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

/*

-----------------------------------------
有參考了未加批額Table(AgentProfileCreditSet)前的SP[spa].[SetProcessAgentProfileCreditSet]
2019-07-10 處理批額修改Logic，從api層移到這裡
2019-07-11 更新批額 Json加多兩個Field:CreditAction, CreditActionAmt & Hist的處理 ***s***
-2019-07-11 19:00 多次調整時, 如果此次比審批的低,就可以直接通過CreditStatus=C,每次金額改時, 都新增一條(爲了發sms用RollsMary.spq.GetSMSAgentProfileConditionSetCredit)
2019-07-12 17:00 批額Logic調整, 每個月只最能調高一次(e.g.300-->500),後面的批額都不能超過這一次(500) & 加上要大於初始的值才算調高
2019-07-12 18:50 Call log  2019-07-15 AgentProfileLog
	 ----------------------------------------------------------------


2019-07-11 批額主要Logic  ***s***
Logic Part1:外面傳CreditAction & CreditActionAmt進來,其他Field都從db上取,或用初始值
Logic part2:裏面處理時加上CreditHistRecordState='I/U', I時是要新增Hist的, U時是要修改Hist的(要經過必要的Check,不能簡單判斷)


***Logic Part1***
CreditAction: UPDATE_CREDITAMT/APPROVED/NOT_APPROVED/NONE 
Case1: CreditAction = UPDATE_CREDITAMT
	1.1[spa].[Action_SetAgentProfileCondSet]  @sProfileTranType= 'I'時  改CreditAmt  UI:SunERP-股東下線設定-下線
	1.2[apiSet].[SUN_SetAgentProfileDownConditionSet] 改CreditAmt UI:SUNAPI 18.6.3 下線獨立戶口設置 
		CreditAction: UPDATE_CREDITAMT,  
		CreditActionAmt=ds.CreditAmt(UI上傳過來的金額)
		修改時其他CreditAmt/CreditAmtTemp/CreditStatus已經根據RowID從db取最新
		新增時CreditAmt=0, CreditAmtTemp=0,CreditStatus='O'
		要傳CreditActionAmt,
		會更新CreditAmt/CreditAmtTemp這兩個之中的一個,  
		CreditStatus="O"時,會直接更新的CreditAmtTemp,因爲原本就是未審批,那麼就直接更新原來的value(改Hist)
		CreditStatus='C'時,會分兩個Case, 一個是升高CreditAmt,一個是調低CreditAmt
		CreditStatus="R"時,暫時更新CreditAmtTemp(因爲這個Case暫時未出現)
		所有的更新都要考慮CreditStatus的情況, 

Case2: CreditAction = APPROVED/NOT_APPROVED
	2.1 [spa].[Action_SetDownLvlAgentProfileConditionSetCredit] UI:SunERP-股東下線設定-貸款處理->批准或不批准
	CreditAction: APPROVED/NOT_APPROVED
	CreditActionAmt=0(不用傳,因爲沒改)
	其他CreditAmt/CreditAmtTemp/CreditStatus已經根據RowID從db取最新


Case3: CreditAction = NONE
	3.1[spa].[Action_SetAgentProfileCondSet] @sProfileTranType= 'D'時不改Credit UI:SunERP-股東下線設定-下線戶口條件設定,
	3.2[spa].[Action_SetAgentProfileSelfConditionSet] 不會改Credit UI:SunERP-股東下線設定-本戶
	3.3[apiSet].[SUN_SetAgentProfileConditionSet]  不會改Credit UI: SUNAPI 18.3.1 下線戶口條件設定 --> 不會改Credit
	3.4[apiSet].[SUN_SetAgentProfileSelfConditionSet]  不會改Credit UI:SUNAPI 18.6.2 本戶戶口設定

	修改時其他CreditAmt/CreditAmtTemp/CreditStatus已經根據RowID從db取最新
	新增時CreditAmt=0, CreditAmtTemp=0,CreditStatus='O'

***Logic Part2***
CreditHistRecordState VARCHAR(1),--I/U/'', 
CreditHist會根據外面傳入的CreditAction, CreditActionAmt以及對比db現時的Value來決定是否Insert/Update,或不用改

*/

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileCreditSet', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sErrorInfo         NVARCHAR(150),--Error Info
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sCageYear	              VARCHAR(4),
			@sCageMonth				  VARCHAR(2),
			@sIsCanIncreaseCreditAmt  VARCHAR(1) = 'Y', --本月是否還可以調高金額
			@sCurrIndex               INT = 0;

        SET @sCageYear = DATEPART(YEAR,@sNow);
		SET @sCageMonth = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2);
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource  VARCHAR(50),
			@sIsUpdFromAPPS VARCHAR(1),
			@sUUID VARCHAR(30),
			@sUpdDataAction INT=1 ;

			SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'APC')
		SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileCreditSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) ,
			UpdDataSource VARCHAR(50),
			IsUpdFromAPPS VARCHAR(1)
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileCreditSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource = ISNULL(ds.UpdDataSource,''),
				@sIsUpdFromAPPS = ISNULL(ds.IsUpdFromAPPS,'')
			FROM #sBaseDataSet_SetProcessAgentProfileCreditSet ds
		END
		---------- END Base Param------------------------------------

		CREATE  TABLE #sDataSet_SetProcessAgentProfileCreditSet(RowNum BIGINT,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), CurrCode VARCHAR(3), 
			CreditAction VARCHAR(30),--APPROVED/NOT_APPROVED/UPDATE_CREDITAMT/NONE
			CreditActionAmt NUMERIC(18,4),--UPDATE_CREDITAMT時, 要傳CreditActionAmt,  可能會更新CreditAmt/CreditAmtTemp,  CreditStatus='C'時,更新CreditAmt,,否則更新的是CreditAmtTemp
			CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4),
			CreditSetHistRID BIGINT, CreditSetHistRemark NVARCHAR(500),
			CreditHistRecordState VARCHAR(1),--I/U/''
			CreditStatus VARCHAR(1),  RecStatus CHAR(1), 
			RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));
        --2019-07-10 UI/API直接更新的列表
		CREATE  TABLE #sDataSet_SetProcessAgentProfileCreditSet_Update(RowNum BIGINT,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), CurrCode VARCHAR(3), 
			CreditAction VARCHAR(30),--APPROVED/NOT_APPROVED/UPDATE_CREDITAMT/NONE
			CreditActionAmt NUMERIC(18,4),--UPDATE_CREDITAMT時, 要傳CreditActionAmt,  可能會更新CreditAmt/CreditAmtTemp,  CreditStatus='C'時,更新CreditAmt,,否則更新的是CreditAmtTemp
			CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4),
			CreditSetHistRID BIGINT, CreditSetHistRemark NVARCHAR(500),
			CreditHistRecordState VARCHAR(1),--I/U/''
			CreditStatus VARCHAR(1),  RecStatus CHAR(1), 
			RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));

			--SELECT RowNum, RowID, CrtTimestamp, AgentCodeIn, CurrCode, CreditAction, CreditActionAmt, CreditAmt, CreditAmtTemp, CreditSetHistRID, 
			--	CreditSetHistRemark,  CreditStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState 
			--FROM #sDataSet_SetProcessAgentProfileCreditSet_Update
        
		INSERT INTO #sDataSet_SetProcessAgentProfileCreditSet
			(RowNum, RowID, CrtTimestamp, AgentCodeIn, CurrCode, CreditAction, CreditActionAmt, CreditAmt, CreditAmtTemp, CreditSetHistRID, 
				CreditSetHistRemark,  CreditStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState )
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
			RowID, CrtTimestamp, AgentCodeIn, CurrCode, CreditAction, CreditActionAmt, CreditAmt, CreditAmtTemp, CreditSetHistRID, 
				CreditSetHistRemark,  CreditStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState 
        FROM    
			OPENJSON(@pJson)		
		WITH (
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), CurrCode VARCHAR(3), 
			CreditAction VARCHAR(30),
			CreditActionAmt NUMERIC(18,4),
			CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4),
			CreditSetHistRID BIGINT, CreditSetHistRemark NVARCHAR(500),
			CreditStatus VARCHAR(1),  RecStatus CHAR(1), 
			RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));   
       
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--Check Field AgentCodeIn  IN  dbo.mAgent
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet ds
																LEFT JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I')
															 WHERE ma.wAgentCodeIn IS NULL)
				BEGIN
					IF EXISTS(SELECT 1
					   FROM #sDataSet_SetProcessAgentProfileCreditSet ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T')
					BEGIN
						SELECT TOP 1 @sErrorInfo  = CONCAT('wAgentCodeIn=',ma.wAgentCodeIn)
							FROM #sDataSet_SetProcessAgentProfileCreditSet ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T'
						SET @pErrMsg = CONCAT(N'不能修改, Agent Status=T, ',@sErrorInfo) ;
					END
					ELSE
					BEGIN
						SET @pErrMsg = N'AgentCodeIn Not Exist';
					END
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
				END


			
			--Check Field  CreditStatus  IN  O/C/R
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet WHERE  CreditStatus NOT IN ('O','C','R'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'CreditStatus Must be O/C/R'
				RAISERROR(@pErrMsg,16,1);
			END
	

			--Check Field RecStatus  IN  A/T 
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet WHERE  ISNULL(RecStatus,'') NOT IN ('A','T'))	
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'RecStatus Must be A/T';
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet ds LEFT JOIN dbo.AgentProfileCreditSet ap ON ds.AgentCodeIn = ap.AgentCodeIn AND ds.CurrCode = ap.CurrCode 
								AND ap.RecStatus = 'A' WHERE ds.RecordState = 'I' AND ap.RowID IS NOT NULL)
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'AgentProfileCreditSet 已經有數據存在,不能重複插入'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet ds LEFT JOIN dbo.AgentProfileCreditSet ap ON ds.RowID = ap.RowID WHERE ds.RecordState = 'U' AND ap.RowID IS NULL)
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'RowID Not Exist in db'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet ds LEFT JOIN dbo.AgentProfileCreditSet ap ON ds.RowID = ap.RowID WHERE ds.RecordState = 'U' AND ds.CurrCode <> ap.CurrCode)
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'貨幣不能修改'
				RAISERROR(@pErrMsg,16,1);
			END

			--審批過的不能再審批

			  IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSet ds INNER JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID = apcs.RowID
			  WHERE ds.CreditAction IN ('APPROVED','NOT_APPROVED') AND apcs.CreditStatus = 'C')
			  BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'審批過的不能再審批了'
				RAISERROR(@pErrMsg,16,1);
			  END

			--根據CreditAction: APPROVED/NOT_APPROVED/UPDATE_CREDITAMT/NONE時來更新Value
			--未批準的就直接更新CreditAmtTemp(不用加多Hist)
			--2019-07-11多次調整時, 如果此次比審批的低,就可以直接通過CreditStatus=C,每次金額改時, 都新增一條(爲了發sms用RollsMary.spq.GetSMSAgentProfileConditionSetCredit)
			IF @sIsUpdFromAPPS = 'Y'
			BEGIN
				IF @sTestMode = 999
				BEGIN
					SELECT @sIsUpdFromAPPS AS sIsUpdFromAPPS
					SELECT  (CASE WHEN ds.CreditActionAmt <> ISNULL(apcs.CreditAmtTemp,0)  THEN  'I' ELSE '' END)--新增
				  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
				  LEFT JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID  = apcs.RowID AND ds.RecordState = 'U'
				  WHERE ds.CreditAction = 'UPDATE_CREDITAMT' AND ds.CreditStatus = 'O'
				END 

				--APPS 新增時
				UPDATE ds
					SET ds.CreditAmt =  0,				    
						ds.CreditAmtTemp  = ds.CreditActionAmt ,	
						ds.CreditStatus =  'O',			     
						ds.CreditHistRecordState = 'I'--新增
				  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
				  WHERE ds.CreditAction = 'UPDATE_CREDITAMT' AND ds.RecordState = 'I'

				--APP 修改時
				UPDATE ds
					SET ds.CreditAmt =  (CASE WHEN ds.CreditActionAmt <= ISNULL(apcs.CreditAmt,0) THEN ds.CreditActionAmt ELSE apcs.CreditAmt END),				    
						ds.CreditAmtTemp  =  (CASE WHEN ds.CreditActionAmt <= ISNULL(apcs.CreditAmt,0) THEN 0 ELSE ds.CreditActionAmt END),	
						ds.CreditStatus = (CASE WHEN ds.CreditActionAmt <= ISNULL(apcs.CreditAmt,0) THEN 'C' ELSE apcs.CreditStatus END),			     
						 ds.CreditHistRecordState = (CASE WHEN ds.CreditActionAmt <> ISNULL(apcs.CreditAmtTemp,0)  THEN  'I' ELSE '' END)--新增
				  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
					INNER JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID  = apcs.RowID 
				  WHERE ds.CreditAction = 'UPDATE_CREDITAMT' AND ds.RecordState = 'U' AND apcs.CreditStatus = 'O'  --跟DB的Status2019-07-25 14:55:38
				 --已經批准的情況有些不同, 如果調高,肯定要再批準,要改CreditStatus C--> O, 要加多Hist
				UPDATE ds
					SET  ds.CreditAmt  =  IIF(ds.CreditActionAmt > apcs.CreditAmt,apcs.CreditAmt,ds.CreditActionAmt),
						 ds.CreditAmtTemp = IIF(ds.CreditActionAmt > apcs.CreditAmt,ds.CreditActionAmt,0),
						 ds.CreditStatus = IIF(ds.CreditActionAmt > apcs.CreditAmt,'O','C'),
						 ds.CreditHistRecordState = IIF(ds.CreditActionAmt = apcs.CreditAmt,'','I')
				  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
				  INNER JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID  = apcs.RowID --已經批準過的一定是有記錄的,所以可以Join
				  WHERE ds.CreditAction = 'UPDATE_CREDITAMT' AND ds.RecordState = 'U' AND apcs.CreditStatus = 'C'  --改爲跟DB的Status 2019-07-25 14:55:38
			END
			ELSE
            BEGIN

				--2019-07-24 17:55:10 Mary更新U可簽額時, 直接更新已經批額的金額
				--當前最高批額=已經批額的金額是多少 = U可簽額是多少
				---2019-07-24 17:57:48*****************************
				UPDATE ds
					SET ds.CreditAmt = ds.CreditActionAmt ,		
					    ds.CreditAmtTemp = (CASE WHEN ds.RecordState = 'I' THEN 0 WHEN ds.CreditActionAmt = ISNULL(apcs.CreditAmtTemp,0) THEN 0 ELSE apcs.CreditAmtTemp END),
						ds.CreditStatus = (CASE WHEN ds.RecordState = 'I' THEN 'C' WHEN ds.CreditActionAmt = ISNULL(apcs.CreditAmtTemp,0) THEN 'C'  ELSE apcs.CreditStatus END),
						ds.CreditHistRecordState = (CASE WHEN ds.CreditActionAmt <> ISNULL(apcs.CreditAmt,0)  THEN  'I' ELSE '' END)--新增

				  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
				  LEFT JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID  = apcs.RowID AND ds.RecordState = 'U'
				  WHERE ds.CreditAction = 'UPDATE_CREDITAMT' 
			END



			--批准或不批準
			UPDATE ds
				SET ds.CreditStatus = 'C',
				    ds.CreditAmt  =  (CASE ds.CreditAction WHEN 'APPROVED' THEN  apcs.CreditAmtTemp ELSE apcs.CreditAmt END),
					ds.CreditAmtTemp = 0,
					ds.CreditHistRecordState = 'U'
			  FROM #sDataSet_SetProcessAgentProfileCreditSet ds
			  INNER JOIN  dbo.AgentProfileCreditSet apcs ON ds.RowID = apcs.RowID
			  WHERE ds.CreditAction IN('APPROVED','NOT_APPROVED')

			--2019-07-24 16:26:02因爲有TranLog, 有更新記錄的才需要Save
			 IF NOT  EXISTS(SELECT 1 FROM 
			  	    #sDataSet_SetProcessAgentProfileCreditSet ds
							   LEFT JOIN dbo.AgentProfileCreditSet  apcs ON ds.RowID = apcs.RowID AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.CurrCode = apcs.CurrCode 
							   AND ds.CreditAmt = apcs.CreditAmt AND ds.CreditAmtTemp = apcs.CreditAmtTemp 
							   AND ds.CreditStatus = apcs.CreditStatus 
                              WHERE ds.RecordState IN('I','D') OR apcs.RowID IS  NULL )--沒有新增, 並且要更新的完成一致
				BEGIN
				        --2019-08-06 17:33 處理Mary修改批额CNY為100後，app修改批額CNY100批額表中的數據未更新
						IF EXISTS(	SELECT  1
						FROM #sDataSet_SetProcessAgentProfileCreditSet ds
						INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON ds.AgentCodeIn = apcsh.AgentCodeIn AND ds.CurrCode = apcsh.CurrCode
						WHERE ds.CreditStatus = 'C' AND apcsh.CreditStatus = 'C' AND apcsh.RecStatus = 'A' AND apcsh.IsUpdFromAPPS = 'N' AND apcsh.CageYear = @sCageYear AND apcsh.CageMonth = @sCageMonth
							 AND ISNULL(ds.CreditAmt,0) = ISNULL(apcsh.CreditAmt,0) AND @sIsUpdFromAPPS = 'Y')
						BEGIN 
						      IF NOT EXISTS (SELECT  1  FROM  AgentProfileCreditSetHist apcsh
							                 INNER JOIN #sDataSet_SetProcessAgentProfileCreditSet ds   ON ds.AgentCodeIn = apcsh.AgentCodeIn AND ds.CurrCode = apcsh.CurrCode 
											 WHERE  ds.CreditStatus = 'C' AND apcsh.CreditStatus = 'C' AND apcsh.RecStatus = 'A' AND apcsh.IsUpdFromAPPS = 'Y'  AND ISNULL(ds.CreditAmt,0) = ISNULL(apcsh.CreditAmt,0)
											        AND apcsh.CageYear = @sCageYear AND apcsh.CageMonth = @sCageMonth AND @sIsUpdFromAPPS = 'Y' )
							 BEGIN
						      DECLARE @sProcessJson_Hist NVARCHAR(MAX);
							  SELECT @sProcessJson_Hist =  (
										SELECT   RowID = 0,
											apcsh.AgentProfileCreditSetRID,
											apcsh.AgentCodeIn,
											apcsh.CageYear,
											apcsh.CageMonth,
											apcsh.CurrCode, 
											IsUpdFromAPPS = 'Y',
											apcsh.OrgCreditAmt,
											apcsh.CreditAmt,
											CreditStatus  = 'C', 
											'' AS Remark ,
											RecStatus = 'A',
											RecKey=CONVERT(VARCHAR(36),NEWID()),
											UpdBy = 0, 
											UpdDT=@sNow,
											RecordState = 'I' 
									FROM #sDataSet_SetProcessAgentProfileCreditSet ds
									INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON ds.AgentCodeIn = apcsh.AgentCodeIn AND ds.CurrCode = apcsh.CurrCode
									WHERE ds.CreditStatus = 'C' AND apcsh.CreditStatus = 'C' AND apcsh.RecStatus = 'A' AND apcsh.IsUpdFromAPPS='N' AND apcsh.CageYear = @sCageYear AND apcsh.CageMonth = @sCageMonth
										 AND ISNULL(ds.CreditAmt,0) = ISNULL(apcsh.CreditAmt,0) AND @sIsUpdFromAPPS = 'Y'
								FOR JSON PATH);

								IF @sTestMode = 999
								BEGIN
									 SELECT  @sProcessJson_Hist AS CreditSetHist
								END

								EXEC [spa].[SetAgentProfileCreditSetHist] @pBaseJson, @sProcessJson_Hist, 0,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

								IF @pErrCode > 0 BEGIN
									RAISERROR (@pErrMsg, 16, 1);
								END
						    END 
						END 

				END 
				ELSE
                BEGIN
				    INSERT INTO #sDataSet_SetProcessAgentProfileCreditSet_Update(   
					    RowNum, RowID, CrtTimestamp, AgentCodeIn, CurrCode, CreditAction, CreditActionAmt, CreditAmt, CreditAmtTemp, CreditSetHistRID, CreditSetHistRemark,
						 CreditStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT,CreditHistRecordState, RecordState)
					SELECT ds.RowNum,
					    ds.RowID,
						apcs.CrtTimestamp, 
						ds.AgentCodeIn, 
						ds.CurrCode, 
						ds.CreditAction, 
						ds.CreditActionAmt, 
						ds.CreditAmt, 
						ds.CreditAmtTemp, 
						ds.CreditSetHistRID, 
						ds.CreditSetHistRemark,
						ds.CreditStatus,
						ds.RecStatus,
						RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE apcs.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
						UpdDataSource = @sUpdDataSource,
						UpdDataAction = 1,--直接更新
						UpdUUID = @sUUID,
						ds.UpdBy,
						apcs.UpdDT,
						ds.CreditHistRecordState,
						ds.RecordState
						FROM  #sDataSet_SetProcessAgentProfileCreditSet ds
						LEFT JOIN  dbo.AgentProfileCreditSet apcs ON apcs.RowID = ds.RowID 
				END

			--2019-07-10 處理批額修改Logic
			--2019-07-10 CreditAction='UPDATE_CREDITAMT'時, 要傳CreditActionAmt,  
			SELECT  tem.RowNum,RowID = ISNULL(ap.RowID,0), ISNULL(ap.CrtTimestamp,@sNow) AS CrtTimestamp, tem.AgentCodeIn, 
					tem.CreditAction,
					tem.CreditActionAmt,
					Remark = tem.CreditSetHistRemark,
					tem.CreditHistRecordState,
					--CreditAmt = ISNULL(CASE WHEN tem.CreditStatus ='C' OR tem.CreditStatus ='T' THEN tem.CreditAmt ELSE ap.CreditAmt END,0), 
					CreditAmt = tem.CreditAmt,--2019-07-11 前面已經處理
					OrgCreditAmt = ISNULL(ap.CreditAmt, 0), 
					CreditAmtTemp = tem.CreditAmtTemp,--2019-07-11 前面已經處理
					--CreditAmtTemp = ISNULL(CASE WHEN tem.CreditStatus ='C' OR tem.CreditStatus ='T' THEN ap.CreditAmtTemp ELSE tem.CreditAmt END,0), 
					OrgCreditAmtTemp = ISNULL(ap.CreditAmtTemp, 0), 
					CreditSetHistRID = ISNULL(ap.CreditSetHistRID,0),
					tem.CreditStatus,tem.CurrCode,  tem.RecStatus,tem.RecKey,tem.UpdDataSource,tem.UpdDataAction,tem.UpdUUID,tem.UpdBy, tem.UpdDT, tem.RecordState
			INTO #sDataSet_SetProcessAgentProfileCreditSetLogic
			FROM #sDataSet_SetProcessAgentProfileCreditSet_Update tem
			LEFT JOIN [dbo].[AgentProfileCreditSet] ap ON ap.RowID = tem.RowID 

			IF @sIsUpdFromAPPS = 'Y' --如果是APP的,才需要Check批額調高的情況
			BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetProcessAgentProfileCreditSetLogic
				SET @sCurrIndex = 1;
				WHILE @sCurrIndex <= @sRecCount BEGIN
				   --只有CreditAction = 'UPDATE_CREDITAMT' 才會更新批額
					IF EXISTS ( SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSetLogic
								WHERE  RecordState = 'U' --AND CreditStatus = 'O', 
									AND CreditAction = 'UPDATE_CREDITAMT' AND RowNum = @sCurrIndex)
					BEGIN
						--存在调高过的情况一定是：本月有调高过金额，并且调高后的金额大于一开始本月的金额，  如果本次要调高的金额大于曾经调高过的金额，不给过
						;WITH cteCurMonthOrgCreditAmt AS (
							SELECT TOP 1 apcsh.OrgCreditAmt AS  OrgCreditAmt,  --初始值,要大於初始的值才算調高 2019-07-12
								apcsh.AgentCodeIn,
								apcsh.CurrCode
							FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
							INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = ds.AgentCodeIn AND apcsh.CurrCode = ds.CurrCode
							WHERE apcsh.CreditStatus = 'C' AND
									apcsh.RecStatus = 'A' AND
									apcsh.IsUpdFromAPPS = 'Y' AND 
									apcsh.CageYear = @sCageYear AND
									apcsh.CageMonth = @sCageMonth AND 
									ds.RowNum = @sCurrIndex 
							ORDER BY apcsh.CrtTimestamp
						),
						cteCurMonthStartCreditAmt AS(
							SELECT TOP 1 apcsh.CreditAmt AS  MaxCreditAmt,  --因爲只能調高一次, 所以取第一次調高的, 不用取最大 2019-07-12
								apcsh.AgentCodeIn,
								apcsh.CurrCode
							FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
							INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = ds.AgentCodeIn AND apcsh.CurrCode = ds.CurrCode
							INNER JOIN  cteCurMonthOrgCreditAmt org ON org.AgentCodeIn = ds.AgentCodeIn AND org.CurrCode = ds.CurrCode
							WHERE apcsh.CreditStatus = 'C' AND
									apcsh.RecStatus = 'A' AND
									apcsh.IsUpdFromAPPS = 'Y' AND 
									apcsh.CageYear = @sCageYear AND
									apcsh.CageMonth = @sCageMonth AND 
									apcsh.CreditAmt > apcsh.OrgCreditAmt AND 
									apcsh.CreditAmt > org.OrgCreditAmt AND --要大於初始的值才算調高
									ds.RowNum = @sCurrIndex 
							ORDER BY apcsh.CrtTimestamp
						)
						SELECT @sIsCanIncreaseCreditAmt =  'N'
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
						INNER JOIN cteCurMonthStartCreditAmt ccmsca ON ccmsca.AgentCodeIn = ds.AgentCodeIn AND ccmsca.CurrCode = ds.CurrCode
						INNER JOIN dbo.AgentProfileCreditSet apcs ON ds.AgentCodeIn = apcs.AgentCodeIn AND ds.CurrCode = apcs.CurrCode AND apcs.RecStatus = 'A'
						WHERE ds.CreditActionAmt > ccmsca.MaxCreditAmt AND ---2019-07-12 每月只能調高一次
							  ds.CreditActionAmt > apcs.CreditAmt AND --升額才需要Check
							  ds.RowNum = @sCurrIndex

						--一個月只可以調高一次
						IF @sIsCanIncreaseCreditAmt = 'N'
						BEGIN --以下是爲了msg提示, 跟上面的Code是一樣的
							DECLARE @sMaxCreditAmtStr NVARCHAR(50);

							;WITH cteCurMonthOrgCreditAmt AS (
							SELECT TOP 1 apcsh.OrgCreditAmt AS  OrgCreditAmt,  --初始值,要大於初始的值才算調高 2019-07-12
								apcsh.AgentCodeIn,
								apcsh.CurrCode
							FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
							INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = ds.AgentCodeIn AND apcsh.CurrCode = ds.CurrCode
							WHERE apcsh.CreditStatus = 'C' AND
									apcsh.RecStatus = 'A' AND
									apcsh.IsUpdFromAPPS = 'Y' AND 
									apcsh.CageYear = @sCageYear AND
									apcsh.CageMonth = @sCageMonth AND 
									ds.RowNum = @sCurrIndex 
							ORDER BY apcsh.CrtTimestamp
							),
							cteCurMonthStartCreditAmt AS(
								SELECT TOP 1 apcsh.CreditAmt AS  MaxCreditAmt,  --因爲只能調高一次, 所以取第一次調高的, 不用取最大 2019-07-12
									apcsh.AgentCodeIn,
									apcsh.CurrCode
								FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
								INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = ds.AgentCodeIn AND apcsh.CurrCode = ds.CurrCode
								INNER JOIN  cteCurMonthOrgCreditAmt org ON org.AgentCodeIn = ds.AgentCodeIn AND org.CurrCode = ds.CurrCode
								WHERE apcsh.CreditStatus = 'C' AND
										apcsh.RecStatus = 'A' AND
										apcsh.IsUpdFromAPPS = 'Y' AND 
										apcsh.CageYear = @sCageYear AND
										apcsh.CageMonth = @sCageMonth AND 
										apcsh.CreditAmt > apcsh.OrgCreditAmt AND 
										apcsh.CreditAmt > org.OrgCreditAmt AND --要大於初始的值才算調高
										ds.RowNum = @sCurrIndex 
								ORDER BY apcsh.CrtTimestamp
							)
							 SELECT TOP 1 @sMaxCreditAmtStr = CONCAT(N'[最高可調到:',ccmsca.MaxCreditAmt,']')
							FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
							INNER JOIN cteCurMonthStartCreditAmt ccmsca ON ccmsca.AgentCodeIn = ds.AgentCodeIn AND ccmsca.CurrCode = ds.CurrCode
							WHERE ds.CreditActionAmt > ccmsca.MaxCreditAmt AND ---2019-07-12 每月只能調高一次
								  ds.RowNum = @sCurrIndex	
		
							SET  @pErrCode = 1001;
							SET  @pErrMsg = CONCAT(N'調高批額設定只限每月一次,',@sMaxCreditAmtStr, N' 現時調',(SELECT CONCAT(OrgCreditAmt,'-->',CreditActionAmt)   FROM #sDataSet_SetProcessAgentProfileCreditSetLogic WHERE RowNum = @sCurrIndex),N'不通過');
							RAISERROR(@pErrMsg,16,1);
						END

						--2019-07-11 上面已經處理了
						--批額沒變化不需要保存到CreditAmtTemp
						--UPDATE #sDataSet_SetProcessAgentProfileCreditSetLogic 
						--SET CreditAmt = IIF(CreditAmt >= CreditAmtTemp,CreditAmtTemp, CreditAmt),
						--	CreditAmtTemp = IIF(CreditAmt >= CreditAmtTemp,0,CreditAmtTemp),  --調低金額或者不變，CreditAmtTemp = 0
						--	CreditStatus = IIF(CreditAmt >= CreditAmtTemp,'C','O') --調低金額或者不變，CreditStatus = 'C', 否則為O
						--WHERE RowNum = @sCurrIndex
					END
					SET @sCurrIndex = @sCurrIndex + 1;
				END	

				IF @sTestMode = 999
				BEGIN
					 SELECT 'Base',*  FROM #sBaseDataSet_SetProcessAgentProfileCreditSet
					 SELECT 'CreditSet',* FROM #sDataSet_SetProcessAgentProfileCreditSet
					  SELECT 'Update',*  FROM #sDataSet_SetProcessAgentProfileCreditSet_Update
					 SELECT 'Logic',* FROM #sDataSet_SetProcessAgentProfileCreditSetLogic

				END
			END

			DECLARE @sProcessJson NVARCHAR(MAX);	
            SELECT @sProcessJson =  (SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn,  CreditAction, CreditActionAmt, Remark, CreditHistRecordState,
			CreditAmt, OrgCreditAmt, CreditAmtTemp, OrgCreditAmtTemp,CreditSetHistRID, CreditStatus, CurrCode, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
			FROM #sDataSet_SetProcessAgentProfileCreditSetLogic 
			FOR JSON PATH);

			--2019-07-12 18:50 Call log
			----------***Log Param***--------------------------------------
			DECLARE @sRecBaseJson NVARCHAR(max), --Log Header: SpName,UpdUUID,UpdDataSource,LogGroup,UpdPlatform,RecTable
				        @sOldJson NVARCHAR(MAX),
						@sNewJson NVARCHAR(MAX),
						@sRecSpName VARCHAR(100) = OBJECT_NAME(@@PROCID);
            SELECT @sRecBaseJson = (
					SELECT SpName = @sRecSpName, UpdUUID = @sUUID, UpdDataSource = @sUpdDataSource
						FOR JSON PATH							
				);
            SELECT  @sOldJson=(SELECT apcs.RowID, apcs.CrtTimestamp, apcs.AgentCodeIn, apcs.CurrCode, apcs.CreditAmt, apcs.CreditAmtTemp, 
					apcs.CreditSetHistRID, apcs.CreditStatus, apcs.RecStatus, apcs.RecKey, apcs.UpdBy, apcs.UpdDT,
					ds.RecordState
					FROM dbo.AgentProfileCreditSet apcs
					LEFT JOIN #sDataSet_SetProcessAgentProfileCreditSetLogic ds ON ds.RowID = apcs.RowID
					WHERE ds.RecordState = 'U'
					FOR JSON PATH
					);
            ----------***End Log Param***--------------------------------------

			EXEC [spa].[SetAgentProfileCreditSet] @pBaseJson, @sProcessJson, 0 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--2019-07-30 OP#31878,如果有更新批額，同步到Mary U可簽額
			IF (@sIsUpdFromAPPS <> 'N')
			BEGIN
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSetLogic csl 
							LEFT JOIN dbo.AgentProfileCreditSet cs ON csl.AgentCodeIn = cs.AgentCodeIn AND csl.CurrCode = cs.CurrCode
							LEFT JOIN RollsMary.dbo.eCreditTran ct ON ct.wAgentCodeIn = csl.AgentCodeIn AND ct.wCurrCode = csl.CurrCode AND ct.wStatus  = 'O' 
							WHERE cs.CreditStatus = 'C' AND  cs.RecStatus = 'A' AND cs.CreditAmt <> ISNULL(ct.wCreditCapitalAmt,0)) BEGIN
					DECLARE @sSetAgentCreditReturn TABLE (
					   wAgentCodeIn   VARCHAR(14),
					   wIouContractNo NVARCHAR(50)
					);
	                DECLARE @sProcessXML XML;
					SET @sProcessXML = (SELECT RowID = 0, ISNULL(ct.wCompNo,10) AS wCompNo, ISNULL(ct.wCageCodeIn,'1000000001') AS wCageCodeIn, ISNULL(ct.wCurDateTime,@sNow) AS wCurDateTime, csl.AgentCodeIn AS wAgentCodeIn, 
						ISNULL(ct.wType,'LONGTERM') AS wType, ISNULL(ct.wCreditDay,15) AS wCreditDay, ISNULL(ct.wCreditAmt,0) AS wCreditAmt, ISNULL(ct.wCapitalAmt,0) AS wCapitalAmt, ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt, 
						ISNULL(ct.wPercent,0) AS wPercent, ISNULL(ct.wGuarantorCodeIn,0) AS wGuarantorCodeIn, ISNULL(ct.wCreateDate,@sNow) AS wCreateDate, ISNULL(ct.wRemark,'') AS wRemark, 
						wUpdBy = 1000000000, wUpdDt = @sNow, wCreditCapitalAmt = ISNULL(cs.CreditAmt, 0), wStatus = 'O', ISNULL(ct.wURemark,'') AS wURemark, ISNULL(ct.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt, 
						ISNULL(ct.wCashLoanAmt,0) AS wCashLoanAmt, ISNULL(ct.wCreditAmtYellow,0) AS wCreditAmtYellow, ISNULL(ct.wCreditAmtForeign,0) AS wCreditAmtForeign , ISNULL(ct.wCreditYellow_Type,'1') AS wCreditYellow_Type, ISNULL(ct.wCreditForeign_Type,'1') AS wCreditForeign_Type, 
						wCreditAmtDiff = 0, wCapitalAmtDiff = 0, wMthInterestAmtDiff = 0, wCreditCapitalAmtDiff = ISNULL(cs.CreditAmt, 0) - ISNULL(ct.wCreditCapitalAmt,0), wMasterCasinoCreditAmtDiff = 0, wCashLoanAmtDiff = 0, wCreditAmtYellowDiff = 0, wCreditAmtForeignDiff = 0, 
						wURemarkDiff = NULL, wCreditYellow_TypeDiff = NULL, wCreditForeign_TypeDiff = NULL, ct.wIOUContractNo, wAuthBy = 1000000000, ISNULL(ct.wLocationGrp,'mac01') AS wLocationGrp, csl.CurrCode AS wCurrCode, wExpiryDateTime = NULL, 
						ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt, wForeignCapitalAmtDiff = 0, ct.wFxRate, ct.wShareDate, ct.wCreditExpiryDate, ISNULL(ct.wExtGrpCreditAmt,0) AS wExtGrpCreditAmt, wExtGrpCreditAmtDiff = 0, ct.wCentralCreditUpdBy, ct.wCentralCreditUpdDt, 
						ISNULL(ct.wCreditPresetAmt,0) AS wCreditPresetAmt, ISNULL(ct.wPokerCreditAmt,0) AS wPokerCreditAmt, wPokerCreditAmtDiff = 0
					FROM #sDataSet_SetProcessAgentProfileCreditSetLogic csl 
					LEFT JOIN dbo.AgentProfileCreditSet cs ON csl.AgentCodeIn = cs.AgentCodeIn AND csl.CurrCode = cs.CurrCode AND cs.CreditStatus = 'C' AND  cs.RecStatus = 'A'
					LEFT JOIN RollsMary.dbo.eCreditTran ct ON ct.wAgentCodeIn = csl.AgentCodeIn AND ct.wCurrCode = csl.CurrCode AND ct.wStatus  = 'O' 
					WHERE ISNULL(cs.CreditAmt, 0) <> ISNULL(ct.wCreditCapitalAmt,0)
					 FOR XML RAW('Record'), ROOT('DataSet'))
					--select @sProcessXML
					INSERT INTO @sSetAgentCreditReturn(wAgentCodeIn,wIouContractNo)
					EXEC [RollsMary].[spa].[SetAgentCreditInsert] @pXML = @sProcessXML,@pActionType = 'I',@pMainCompNo = 10,@pNonceToken = '',@pErrCode = @pErrCode OUTPUT,@pErrMsg = @pErrMsg OUTPUT
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END
			END

			----------***Log WriteLog***--------------------------------------
            --Update RowID When RecordState = 'I'
			UPDATE ds
				    SET ds.RowID = apcs.RowID
				  FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
				  INNER JOIN  dbo.AgentProfileCreditSet apcs ON ds.RecKey = apcs.RecKey
				  WHERE ds.RecordState = 'I'
            SELECT  @sNewJson=(SELECT ds.RowNum, ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn, ds.CreditAction, ds.CreditActionAmt, ds.Remark, ds.CreditHistRecordState, 
					ds.CreditAmt, ds.OrgCreditAmt, ds.CreditAmtTemp, ds.OrgCreditAmtTemp, ds.CreditStatus, ds.CurrCode, 
					 ds.RecStatus, ds.RecKey, ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT, ds.RecordState
					FROM  #sDataSet_SetProcessAgentProfileCreditSetLogic ds 
					FOR JSON PATH
					);

            EXEC spa.WriteAgentProfileLog @pBaseJson =@pBaseJson, -- nvarchar(max)
										   @pRecBaseJson = @sRecBaseJson, -- nvarchar(max)
										   @pOldJson = @sOldJson, -- nvarchar(max)
										   @pNewJson = @sNewJson, -- nvarchar(max)
										   @pMainCompNo = @pMainCompNo, -- int
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			 	IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END				   
				----------***END Log WriteLog***-----------------------------------


			IF EXISTS (SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSetLogic WHERE  CreditHistRecordState IN('I','U'))--AND (CreditAmtTemp <> OrgCreditAmtTemp OR CreditAmt <> OrgCreditAmt))
			BEGIN
				--批額變化的时候，update原先RecStatus为A-->T，并新增一条RecStatus为A的到Hist
				--SELECT @sProcessJson =  (
				SELECT *
				INTO #sDataSet_SetProcessAgentProfileCreditSet_Hist
				FROM (
				    --2019-08-05 22:29:25 修改U可簽額時, 不用T掉原來的, React查詢時要去掉IsUpdFromAPPS = 'N'的
					--Mary 修改U可簽額->先T掉原來的
					--2019-08-06 00:01:07 1.Mary修改的 = APPS申請的, 則直接將APPS的申請變爲完成, 2.Mary修改的 > APPS申請的,不用變 ***s***
	
					SELECT    apcsh.RowID,
								apcsh.AgentProfileCreditSetRID,
								apcsh.AgentCodeIn,
								apcsh.CurrCode, 
								apcsh.IsUpdFromAPPS,
								apcsh.CageYear,
								apcsh.CageMonth,
								apcsh.OrgCreditAmt,
								apcsh.CreditAmt,
								CreditStatus  = 'C', 
								apcsh.Remark ,
								RecStatus = 'A',
								apcsh.RecKey,--每一行Record RecKey都不同, 可以用於新增後找回RowID
								UpdBy = 0, 
								RecordState = 'U' 
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
						INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON ds.AgentCodeIn = apcsh.AgentCodeIn AND ds.CurrCode = apcsh.CurrCode
						WHERE ds.CreditHistRecordState = 'I' AND apcsh.CreditStatus = 'O' AND apcsh.RecStatus = 'A' --AND apcsh.CageYear = @sCageYear AND apcsh.CageMonth = @sCageMonth
							 AND ISNULL(ds.CreditAmt,0) = ISNULL(apcsh.CreditAmt,0)
							AND @sIsUpdFromAPPS = 'N' --Mary 修改U可簽額
					UNION
	
					--Mary 修改U可簽額 ->新增一條C, 查詢時要去掉IsUpdFromAPPS = 'N'的
					SELECT RowID=0,
								RowID AS AgentProfileCreditSetRID,
								AgentCodeIn,
								CurrCode, 
								@sIsUpdFromAPPS AS IsUpdFromAPPS,
								CageYear= @sCageYear,
								CageMonth= @sCageMonth,
								OrgCreditAmt,
								CreditAmt,
								CreditStatus = 'C', 
								Remark = N'',
								RecStatus = 'A',
								RecKey =  CONVERT(VARCHAR(36),NEWID()),--每一行Record RecKey都不同, 可以用於新增後找回RowID
								UpdBy = 0, 
								RecordState = 'I' 
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic 
						WHERE CreditHistRecordState = 'I' 
							AND @sIsUpdFromAPPS = 'N' --Mary 修改U可簽額
						UNION 
						/*
						修改U可簽額時, 也不用新增
						--Mary 修改U可簽額->新增一條O
						SELECT    RowID = 0,
									apcsh.AgentProfileCreditSetRID,
									apcsh.AgentCodeIn,
									apcsh.CurrCode, 
									apcsh.IsUpdFromAPPS,
									apcsh.CageYear,
									apcsh.CageMonth,
									OrgCreditAmt = ds.CreditAmt,
									apcsh.CreditAmt,
									apcsh.CreditStatus , 
									apcsh.Remark ,
									RecStatus = 'A',
									RecKey =  CONVERT(VARCHAR(36),NEWID()),--每一行Record RecKey都不同, 可以用於新增後找回RowID
									UpdBy = 0, 
									RecordState = 'I' 
							FROM #sDataSet_SetProcessAgentProfileCreditSetLogic ds
							INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON ds.AgentCodeIn = apcsh.AgentCodeIn AND ds.CurrCode = apcsh.CurrCode
							WHERE ds.CreditHistRecordState = 'I' AND apcsh.CreditStatus = 'O' AND apcsh.RecStatus = 'A' --AND apcsh.CageYear = @sCageYear AND apcsh.CageMonth = @sCageMonth
								AND @sIsUpdFromAPPS = 'N' --Mary 修改U可簽額
						UNION
						*/
						---I時爲新增, 如果有舊的要將其變爲T
						SELECT apcsh.RowID,
								tdfs.RowID AS AgentProfileCreditSetRID,
								apcsh.AgentCodeIn,
								apcsh.CurrCode,
								@sIsUpdFromAPPS AS IsUpdFromAPPS,
								apcsh.CageYear,
								apcsh.CageMonth,
								apcsh.OrgCreditAmt,
								apcsh.CreditAmt,
								apcsh.CreditStatus,
								apcsh.Remark,
								'T' AS RecStatus,
								RecKey =  apcsh.RecKey,--每一行Record RecKey都不同, 可以用於新增後找回RowID
								apcsh.UpdBy,
								'U' AS RecordState
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic tdfs
						INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = tdfs.AgentCodeIn AND apcsh.CurrCode = tdfs.CurrCode
						WHERE  tdfs.CreditHistRecordState = 'I'
							AND apcsh.CreditStatus = 'O' 
							AND apcsh.RecStatus = 'A' 
							AND @sIsUpdFromAPPS = 'Y'  --APPS
						UNION
						SELECT RowID=0,
								RowID AS AgentProfileCreditSetRID,
								AgentCodeIn,
								CurrCode, 
								@sIsUpdFromAPPS AS IsUpdFromAPPS,
								CageYear= @sCageYear,
								CageMonth= @sCageMonth,
								OrgCreditAmt,
								CreditAmt = IIF(CreditStatus = 'C',CreditAmt,CreditAmtTemp), 
								CreditStatus, 
								Remark = N'',
								RecStatus='A',
								RecKey =  CONVERT(VARCHAR(36),NEWID()),--每一行Record RecKey都不同, 可以用於新增後找回RowID
								UpdBy = 0, 
								RecordState='I' 
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic 
						WHERE CreditHistRecordState = 'I' 
							AND @sIsUpdFromAPPS = 'Y' --APPS
					---U時僅爲修改, 如果要修改時, 不存在, 則新增
					UNION
					--審批的更新   2019-08-02 17:08:43 Fix審批時重複Call會寫入兩條Hist的Bug  ***s***
					SELECT apcsh.RowID,
								AgentProfileCreditSetRID =  tdfs.RowID ,
								AgentCodeIn = ISNULL(apcsh.AgentCodeIn,tdfs.AgentCodeIn),
								CurrCode = ISNULL(apcsh.CurrCode,tdfs.CurrCode),
								IIF(apcsh.RowID IS NULL,@sIsUpdFromAPPS,apcsh.IsUpdFromAPPS)  AS IsUpdFromAPPS,
								CageYear = ISNULL(apcsh.CageYear,@sCageYear),
								CageMonth = ISNULL(apcsh.CageMonth,@sCageMonth),
								OrgCreditAmt = ISNULL(apcsh.OrgCreditAmt,tdfs.OrgCreditAmt),
								CreditAmt =IIF(tdfs.CreditAction = 'NOT_APPROVED',
													ISNULL(apcsh.CreditAmt,tdfs.CreditAmt), 
													IIF(tdfs.CreditStatus = 'C',tdfs.CreditAmt,tdfs.CreditAmtTemp)),
								CreditStatus = IIF(tdfs.CreditAction = 'NOT_APPROVED', 'R', tdfs.CreditStatus),
								Remark = tdfs.Remark,
								'A' AS RecStatus,
								RecKey =  IIF(apcsh.RowID IS NULL,CONVERT(VARCHAR(36),NEWID()),apcsh.RecKey),--每一行Record RecKey都不同, 可以用於新增後找回RowID
								UpdBy = ISNULL(apcsh.UpdBy,tdfs.UpdBy),
								IIF(apcsh.RowID IS NULL,'I','U') AS RecordState
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic tdfs
						INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = tdfs.AgentCodeIn AND apcsh.CurrCode = tdfs.CurrCode AND  apcsh.CreditStatus = 'O' AND apcsh.RecStatus = 'A'
						WHERE tdfs.CreditAction IN('APPROVED','NOT_APPROVED') AND  tdfs.CreditHistRecordState = 'U' -- APPS改批額度或審批都會改動到, 但Mary修改U可簽額是不會的, 所以不用加上@sIsUpdFromAPPS = 'Y'的Filter
					UNION
					--不是審批的更新
					SELECT RowID = ISNULL(apcsh.RowID,0),
								AgentProfileCreditSetRID =  tdfs.RowID ,
								AgentCodeIn = ISNULL(apcsh.AgentCodeIn,tdfs.AgentCodeIn),
								CurrCode = ISNULL(apcsh.CurrCode,tdfs.CurrCode),
								IIF(apcsh.RowID IS NULL,@sIsUpdFromAPPS,apcsh.IsUpdFromAPPS)  AS IsUpdFromAPPS,
								CageYear = ISNULL(apcsh.CageYear,@sCageYear),
								CageMonth = ISNULL(apcsh.CageMonth,@sCageMonth),
								OrgCreditAmt = ISNULL(apcsh.OrgCreditAmt,tdfs.OrgCreditAmt),
								CreditAmt = IIF(tdfs.CreditStatus = 'C',tdfs.CreditAmt,tdfs.CreditAmtTemp),
								CreditStatus = tdfs.CreditStatus,
								apcsh.Remark,
								'A' AS RecStatus,
								RecKey =  IIF(apcsh.RowID IS NULL,CONVERT(VARCHAR(36),NEWID()),apcsh.RecKey),--每一行Record RecKey都不同, 可以用於新增後找回RowID
								UpdBy = ISNULL(apcsh.UpdBy,tdfs.UpdBy),
								IIF(apcsh.RowID IS NULL,'I','U') AS RecordState
						FROM #sDataSet_SetProcessAgentProfileCreditSetLogic tdfs
						LEFT JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.AgentCodeIn = tdfs.AgentCodeIn AND apcsh.CurrCode = tdfs.CurrCode AND  apcsh.CreditStatus = 'O' AND apcsh.RecStatus = 'A'
						WHERE ISNULL(tdfs.CreditAction,'') NOT IN('APPROVED','NOT_APPROVED') AND  tdfs.CreditHistRecordState = 'U' -- APPS改批額度或審批都會改動到, 但Mary修改U可簽額是不會的, 所以不用加上@sIsUpdFromAPPS = 'Y'的Filter
											        
										
					) apcshnew ;

				SELECT @sProcessJson =  (
								SELECT *
								FROM #sDataSet_SetProcessAgentProfileCreditSet_Hist
								FOR JSON PATH);
			
	            IF @sTestMode = 999
				BEGIN
					 SELECT  @sProcessJson AS CreditSetHist
				END
				EXEC [spa].[SetAgentProfileCreditSetHist] @pBaseJson, @sProcessJson, 0,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				 --Update  CreditSetHistRID;
				UPDATE apcs
						SET apcs.CreditSetHistRID = apcsh.RowID
					FROM dbo.AgentProfileCreditSet apcs
					INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON apcs.RowID = apcsh.AgentProfileCreditSetRID AND apcs.CurrCode = apcsh.CurrCode
					INNER JOIN  #sDataSet_SetProcessAgentProfileCreditSet_Hist ds ON apcsh.RecKey = ds.RecKey
					WHERE apcs.CreditStatus = 'O' AND  apcsh.RecStatus = 'A' AND apcsh.IsUpdFromAPPS = 'Y' AND apcsh.CreditStatus = 'O' AND ISNULL(apcs.CreditSetHistRID,0) <> ISNULL(apcsh.RowID,0);

				UPDATE apcs
						SET apcs.CreditSetHistRID = apcsh.RowID
					FROM dbo.AgentProfileCreditSet apcs
					INNER JOIN  dbo.AgentProfileCreditSetHist apcsh ON apcs.RowID = apcsh.AgentProfileCreditSetRID AND apcs.CurrCode = apcsh.CurrCode
					INNER JOIN  #sDataSet_SetProcessAgentProfileCreditSet_Hist ds ON apcsh.RecKey = ds.RecKey
					WHERE apcs.CreditStatus = 'C' AND  apcsh.RecStatus = 'A' AND apcsh.CreditStatus = 'C' AND ISNULL(apcs.CreditSetHistRID,0) <> ISNULL(apcsh.RowID,0) AND apcs.CreditAmt = apcsh.CreditAmt;

				IF @sIsUpdFromAPPS = 'Y' OR EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCreditSetLogic tdfs WHERE tdfs.CreditAction = 'NOT_APPROVED') -- APPS修改才需要發SMS
				BEGIN
					--2019-07-08 R#59991, OP#30680, 有新的批額要處理會發SunPeople訊息到信貸部的群組中
					--2019-07-29 R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
					DECLARE @vSMSXML XML
					SELECT @vSMSXML= (SELECT apcsh.RowID,apcsh.CreditStatus
									  FROM #sDataSet_SetProcessAgentProfileCreditSetLogic tdfs
									  INNER JOIN dbo.AgentProfileCreditSet apcs ON apcs.RowID = tdfs.RowID
									  INNER JOIN dbo.AgentProfileCreditSetHist apcsh ON apcsh.RowID = apcs.CreditSetHistRID
									  WHERE (tdfs.CreditAction = 'UPDATE_CREDITAMT' AND --只有UPDATE_CREDITAMT才有機會更新CreditAmt/CreditAmtTemp
											 (tdfs.CreditAmtTemp <> tdfs.OrgCreditAmtTemp OR
											 tdfs.CreditAmt <> tdfs.OrgCreditAmt)) OR
											tdfs.CreditAction = 'NOT_APPROVED' --取消也需要發SMS

									  FOR XML RAW('Record'), ROOT('DataSet'))

					--select @vXML
					EXEC [RollsMary].[spa].[SetQueProcs] 'AGENTPROFILECREDITSET_SMS', @vSMSXML, @pErrCode OUTPUT, @pErrMsg OUTPUT

					IF @pErrCode <> 0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END 
		    END
			
			--DECLARE @sProcessJson NVARCHAR(MAX);	
            --SELECT @sProcessJson =  (SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn, ProfileTranType, IsDefaultSetting, 
			--		IsBeforeMarkerNotify, CreditAmt, CreditAmtTemp, CreditStatus, CurrCode,
			--		IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, IsReceiveCashCheckInSMS, 
			--		IsReceivePromoSMS, RecStatus = 'A', UpdBy, UpdDT, RecordState
			--FROM #sDataSet_SetProcessAgentProfileCreditSet 
			--FOR JSON PATH);

			--EXEC [spa].[SetAgentProfileCreditSet] @pBaseJson,@sProcessJson, @pMainCompNo ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH

		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCreditSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileCreditSet;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCreditSetLogic') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileCreditSetLogic;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCreditSet_Update') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileCreditSet_Update;
		IF OBJECT_ID('tempdb..#sDataSet_SyncSMSSet') IS NOT NULL
            DROP TABLE #sDataSet_SyncSMSSet;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCreditSet_Hist') IS NOT NULL
			DROP TABLE #sDataSet_SetProcessAgentProfileCreditSet_Hist;
END
GO
