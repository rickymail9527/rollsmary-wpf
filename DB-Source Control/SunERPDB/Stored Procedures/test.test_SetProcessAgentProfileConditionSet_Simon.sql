SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetProcessAgentProfileConditionSet_Simon]
(
   /*
	 下線戶口條件設定 保存(有通用check)
	 2019-07-10 加上UpdDataSource , UpdDataAction , UpdUUID ,RecKey
	 2019-07-11 18:00 接收公司推廣信息設定和接收現金開工信息設定同步到RollsMary相應設定
	 2019-07-12 16:30 Fix同步信息設定BUG
	 2019-07-12 18:50 Call log
	 2019-07-15 AgentProfileLog
	 2019-07-15 18:00 Fix同步信息設定BUG
	 2019-07-25 16:25:53 批額分貨幣用別的的Table, 不在這個SP處理 , 批額的SP[spa].[SetProcessAgentProfileCreditSet]
	 2019-08-04 11:47:19 MarkerReturnDay不能超過上線預設, 股東自己(ProfileTranType=''I'') 不會設置上線MarkerReturnDay
	 2019-08-04 12:30:00 停M批額的時候同步信息到RollsMary.eCreditTran的URemark和mAgentExt的wStopM
	 2019-08-05 09:15:00 加上RecStatus的判断
	 2019-08-06 18:08:00 修改MarkerReturnDay 的check,不能超過上線默認值
	 2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
	 2019-08-08 04:05:43 臨時去掉ds.ProfileTranType = 'D'的DefaultCreditDay Check, 因爲Sync不了Data
	 2019-08-09 18:54:29 Check MarkerReturnDay Logic 1.所用於比較的值就是根據罰息表股東的預設 和 其所有直屬下線的設定中的_下線/個別天數_, 然後再取最大 2.如果沒有,則HardCode 20  ***s***
	 2019-08-12 11:42:03 還原ds.ProfileTranType = 'D'的DefaultCreditDay Check
     2019-08-13 12:00:00 OP#32499，同步配對助手接觸設定到Mary
	 2019-08-14 15:40:00 Fix 同步配對助手接觸時返回RowID問題
	 2019-08-16 17:43:11 由GenAllAgentAssistantContactToApps調用時("UpdDataSource": "MARY_GEN_FIRST_TIME")時, 不Check MarkerReturnDay ,因爲僅是更新配對助手接觸 ***s***
	 2019-08-16 18:55:00 R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
     2019-09-02 14:05:37  Check回M期數时， 下线所有(最小) -->下线所有(最大)
	 2019-09-06 16:02:10 OP#33415 如股東沒有開啟股東下線功能，不應同步股東下線中的配對助手接觸和查數易中的客戶分類拒絶接觸標籤   ***s***  ***s***
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX),   
	  @pMainCompNo INT,  
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test   
	  --@pNonceToken VARCHAR(64) = NULL,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

	  /*	  
	  	 DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC  [spa].[SetProcessAgentProfileConditionSet]
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46",
			"UpdDataSource":"APPS_SC_SET_AG_CONDITION_SET",
			"IsUpdFromAPPS":"Y"
	    }',
		N'{
			"RowID": 99000000010103,
			"CrtTimestamp": "2019-06-20 11:29:27.633",
			"AgentCodeIn": "1000010180",
			"ProfileTranType": "I",
			"IsDefaultSetting": "N",
			"IsBeforeMarkerNotify": "Y",
			"IsHoldCredit": "Y",
			"MarkerReturnDay": 30,
			"IsMappingAssistantContact": "Y",
			"IsChipIOrCashNotify": "Y",
			"IsReceiveCashCheckInSMS": "Y",
			"IsReceivePromoSMS": "Y",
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
PRINT(CONCAT('SetProcessAgentProfileConditionSet',GETDATE()))
/*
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileConditionSet', -- For RowID
            @sBeginTranCount	INT = 0 ,
			@sCurrIndex			INT = 1,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sErrorInfo         NVARCHAR(150),--Error Info
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sCageYear	              VARCHAR(4),
			@sCageMonth				  VARCHAR(2),
			@sIsCanIncreaseCreditAmt  VARCHAR(1) = 'Y', --本月是否還可以調高金額
			@sMainCompNo			  INT,
			@sRtnRowID				  BIGINT

        SET @sCageYear = DATEPART(YEAR,@sNow);
		SET @sCageMonth = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2);
		SET @sMainCompNo = IIF(ISNULL(@pMainCompNo,0) = 0,10, @pMainCompNo)
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource  VARCHAR(50),
			@sUUID VARCHAR(30),
			@sUpdDataAction INT=1,
			@sIsUpdFromAPPS VARCHAR(1) ;

			SET @sUUID = RollsMary.dbo.fnGetGuid(@sMainCompNo,'APC')
		SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileConditionSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) ,
			UpdDataSource VARCHAR(50),
			IsUpdFromAPPS VARCHAR(1) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileConditionSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource=ISNULL(ds.UpdDataSource,''),
				@sIsUpdFromAPPS = ISNULL(ds.IsUpdFromAPPS,'')
			FROM #sBaseDataSet_SetProcessAgentProfileConditionSet ds
		END
		---------- END Base Param------------------------------------

		CREATE  TABLE #sDataSet_SetProcessAgentProfileConditionSet(RowNum BIGINT,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
			IsBeforeMarkerNotify VARCHAR(1), 
			IsHoldCredit VARCHAR(1), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), RecStatus CHAR(1), 
			RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));
        --2019-07-10 UI/API直接更新的列表
		CREATE  TABLE #sDataSet_SetProcessAgentProfileConditionSet_Update(RowNum BIGINT,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
			IsBeforeMarkerNotify VARCHAR(1), 
			IsHoldCredit VARCHAR(1), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), RecStatus CHAR(1), 
			RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));
        
		INSERT INTO #sDataSet_SetProcessAgentProfileConditionSet
			(RowNum ,
			RowID , 
			CrtTimestamp , 
			AgentCodeIn , 
			ProfileTranType , 
			IsDefaultSetting , 
			IsBeforeMarkerNotify,
			IsHoldCredit, 
			MarkerReturnDay, 
			IsMappingAssistantContact, 
			IsChipIOrCashNotify, 
			IsReceiveCashCheckInSMS , 
			IsReceivePromoSMS , 
			RecStatus, 
			UpdBy, 
			UpdDT, 
			RecordState)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
			RowID , 
			CrtTimestamp , 
			AgentCodeIn , 
			ProfileTranType , 
			IsDefaultSetting , 
			IsBeforeMarkerNotify, 
			IsHoldCredit, 
			MarkerReturnDay, 
			IsMappingAssistantContact, 
			IsChipIOrCashNotify, 
			IsReceiveCashCheckInSMS , 
			IsReceivePromoSMS , 
			RecStatus, 
			UpdBy, 
			UpdDT, 
			RecordState
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), IsBeforeMarkerNotify VARCHAR(1), IsHoldCredit VARCHAR(1), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), 
			 IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));    
       
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--Check Field AgentCodeIn  IN  dbo.mAgent
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet ds
																LEFT JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I')
															 WHERE ma.wAgentCodeIn IS NULL)
				BEGIN
					IF EXISTS(SELECT 1
					   FROM #sDataSet_SetProcessAgentProfileConditionSet ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T')
					BEGIN
						SELECT TOP 1 @sErrorInfo  = CONCAT('wAgentCodeIn=',ma.wAgentCodeIn)
							FROM #sDataSet_SetProcessAgentProfileConditionSet ds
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

            --Check Field  ProfileTranType IN  I/D
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(ProfileTranType,'')  NOT IN ('D','I') )
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'ProfileTranType Must be I/D'
				RAISERROR(@pErrMsg,16,1);
			END

			--Check Field  IsBeforeMarkerNotify  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsBeforeMarkerNotify,'') NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsBeforeMarkerNotify Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			

			
			--Check Field  IsHoldCredit  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsHoldCredit,'') NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsHoldCredit Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			
			--Check Field  IsMappingAssistantContact  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsMappingAssistantContact,'') NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsMappingAssistantContact Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			
			--Check Field  IsChipIOrCashNotify  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsChipIOrCashNotify,'')  NOT IN ('Y','N') )
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsChipIOrCashNotify Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			
			--Check Field  IsReceiveCashCheckInSMS  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsReceiveCashCheckInSMS,'')  NOT IN ('Y','N') )
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsReceiveCashCheckInSMS Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			
			--Check Field  IsReceivePromoSMS  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsReceivePromoSMS,'')  NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsReceivePromoSMS Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END
			
			--Check Field  IsDefaultSetting  IN  Y/N
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(IsDefaultSetting,'')  NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'IsDefaultSetting Must be Y/N'
				RAISERROR(@pErrMsg,16,1);
			END

			--Check Field RecStatus  IN  A/T 
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet WHERE  ISNULL(RecStatus,'') NOT IN ('A','T'))	
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'RecStatus Must be A/T';
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet ds LEFT JOIN dbo.AgentProfileConditionSet ap ON ds.AgentCodeIn = ap.AgentCodeIn AND ds.ProfileTranType = ap.ProfileTranType AND ap.RecStatus = 'A' WHERE ds.RecordState = 'I' AND ap.RowID IS NOT NULL)
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'AgentProfileConditionSet 已經有數據存在,不能重複插入'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet ds LEFT JOIN dbo.AgentProfileConditionSet ap ON ds.RowID = ap.RowID WHERE ds.RecordState = 'U' AND ap.RowID IS NULL)
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'RowID Not Exist in db'
				RAISERROR(@pErrMsg,16,1);
			END
			--2019-08-04 11:47:19 MarkerReturnDay不能超過上線預設, 股東自己(ProfileTranType=''I'') 不會設置上線MarkerReturnDay
			/*
			 2019-08-09 18:54:29 Check MarkerReturnDay Logic 
			 1.所用於比較的值就是根據罰息表股東的預設 和 其所有直屬下線的設定中的_下線/個別天數, 然後再取最大 
			 2.如果沒有,則HardCode 20  ***s***
			 2019-08-16 17:43:11 由GenAllAgentAssistantContactToApps調用時("UpdDataSource": "MARY_GEN_FIRST_TIME")時, 不Check MarkerReturnDay,因爲僅是更新配對助手接觸 ***s***
			*/
			IF ISNULL(@sUpdDataSource,'') <> 'MARY_GEN_FIRST_TIME' AND  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet ds 
								INNER JOIN  RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn
								--INNER JOIN dbo.AgentProfileConditionSet ap ON ma.wUpLvlAgentCodeIn = ap.AgentCodeIn AND  ap.ProfileTranType = 'D' AND ap.RecStatus = 'A' 
								--股東
								LEFT JOIN (
									   SELECT wAgentCodeIn_Share,MAX(wCreditDay) AS wCreditDay 
									   FROM [RollsMary].dbo.eIOUPenaltySet 
									   WHERE wStatus = 'O'
									   GROUP BY wAgentCodeIn_Share
								) ps ON ps.wAgentCodeIn_Share = ma.wUpLvlAgentCodeIn
								--下線所有
								LEFT JOIN  	 (SELECT subma.wUpLvlAgentCodeIn, MAX(wCreditDay) AS  wCreditDay FROM  --2019-09-02 14:05:37  Check回M期數时， 下线所有(最小) -->下线所有(最大) ***s***
									[RollsMary].dbo.eIOUPenaltySet ps
									INNER JOIN Rollsmary.dbo.mAgent subma ON ps.wAgentCodeIn = subma.wAgentCodeIn 
									WHERE ps.wStatus = 'O'
									GROUP BY subma.wUpLvlAgentCodeIn) AS psall ON psall.wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
						WHERE ds.ProfileTranType = 'I' AND [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N' AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(
													 (CASE WHEN (ps.wAgentCodeIn_Share IS NULL AND psall.wUpLvlAgentCodeIn IS NULL) THEN 20 ELSE	(CASE WHEN ISNULL(ps.wCreditDay,0) > ISNULL(psall.wCreditDay,0) THEN ps.wCreditDay ELSE psall.wCreditDay END) END), 20) )  --AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(ap.MarkerReturnDay,0)) 
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'回M數期不應超過上線股東預設值/自己的預設值'
				DECLARE @sResultJson NVARCHAR(max)
				SELECT @sResultJson = (SELECT ps.wCreditDay AS DefaultUplvlCreditDay,psall.wCreditDay AS defaultAllCreditDay,ds.MarkerReturnDay AS ThisMarkerReturnDay, ds.* FROM #sDataSet_SetProcessAgentProfileConditionSet ds 
								INNER JOIN  RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn
									--股東
								LEFT JOIN (
									   SELECT wAgentCodeIn_Share,MAX(wCreditDay) AS wCreditDay 
									   FROM [RollsMary].dbo.eIOUPenaltySet 
									   WHERE wStatus = 'O'
									   GROUP BY wAgentCodeIn_Share
								) ps ON ps.wAgentCodeIn_Share = ma.wUpLvlAgentCodeIn
								--下線所有
								LEFT JOIN  	 (SELECT subma.wUpLvlAgentCodeIn, MAX(wCreditDay) AS  wCreditDay FROM  
									[RollsMary].dbo.eIOUPenaltySet ps
									INNER JOIN Rollsmary.dbo.mAgent subma ON ps.wAgentCodeIn = subma.wAgentCodeIn 
									WHERE ps.wStatus = 'O'
									GROUP BY subma.wUpLvlAgentCodeIn) AS psall ON psall.wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
						WHERE ds.ProfileTranType = 'I' AND [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N' AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(
													 (CASE WHEN (ps.wAgentCodeIn_Share IS NULL AND psall.wUpLvlAgentCodeIn IS NULL) THEN 20 ELSE	(CASE WHEN ISNULL(ps.wCreditDay,0) > ISNULL(psall.wCreditDay,0) THEN ps.wCreditDay ELSE psall.wCreditDay END) END), 20) 
						FOR JSON PATH);
				PRINT(@sResultJson);
				
				RAISERROR(@pErrMsg,16,1);
			END

			-- 2019-08-12 11:42:03 還原ds.ProfileTranType = 'D'的DefaultCreditDay Check
			--2019-08-16 17:43:11 由GenAllAgentAssistantContactToApps調用時("UpdDataSource": "MARY_GEN_FIRST_TIME")時, 不Check MarkerReturnDay,因爲僅是更新配對助手接觸  ***s***
			IF ISNULL(@sUpdDataSource,'') <> 'MARY_GEN_FIRST_TIME' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSet ds 
								LEFT JOIN (
									   SELECT wAgentCodeIn_Share,MAX(wCreditDay) AS wCreditDay --2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
									   FROM [RollsMary].dbo.eIOUPenaltySet 
									   WHERE wStatus = 'O'
									   GROUP BY wAgentCodeIn_Share
								) ps ON ps.wAgentCodeIn_Share = ds.AgentCodeIn
						WHERE ds.ProfileTranType = 'D'   AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(ps.wCreditDay,20) )  --AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(ap.MarkerReturnDay,0)) 
			BEGIN
			    SET @pErrCode = 1002;
				SELECT @sErrorInfo = ISNULL(ps.wCreditDay,20) FROM #sDataSet_SetProcessAgentProfileConditionSet ds 
								LEFT JOIN (
									   SELECT wAgentCodeIn_Share,MAX(wCreditDay) AS wCreditDay --2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
									   FROM [RollsMary].dbo.eIOUPenaltySet 
									   WHERE wStatus = 'O'
									   GROUP BY wAgentCodeIn_Share
								) ps ON ps.wAgentCodeIn_Share = ds.AgentCodeIn
						WHERE ds.ProfileTranType = 'D'   AND ISNULL(ds.MarkerReturnDay,0) > ISNULL(ps.wCreditDay,20);

				SET @pErrMsg = CONCAT(N'回M數期不應超過股東預設值,',@sErrorInfo);
				RAISERROR(@pErrMsg,16,1);
			END





			

			--22019-07-25 16:21:40沒有記錄更改,不用更新
			 IF NOT  EXISTS(SELECT 1 FROM 
			  	    #sDataSet_SetProcessAgentProfileConditionSet ds
							   LEFT JOIN dbo.AgentProfileConditionSet apcs ON ds.RowID = apcs.RowID AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType 
							   AND ds.IsDefaultSetting = apcs.IsDefaultSetting AND ds.IsBeforeMarkerNotify = apcs.IsBeforeMarkerNotify 
							   AND ds.IsHoldCredit = apcs.IsHoldCredit AND ds.MarkerReturnDay = apcs.MarkerReturnDay 
							   AND ds.IsMappingAssistantContact = apcs.IsMappingAssistantContact AND ds.IsChipIOrCashNotify = apcs.IsChipIOrCashNotify
							   AND ds.IsReceiveCashCheckInSMS = apcs.IsReceiveCashCheckInSMS AND ds.IsReceivePromoSMS = apcs.IsReceivePromoSMS
                              WHERE ds.RecordState IN('I','D') OR apcs.RowID IS  NULL )--沒有新增, 並且要更新的完成一致
				BEGIN
					  PRINT('Not Need Update')
				END 
				ELSE
                BEGIN
				    INSERT INTO #sDataSet_SetProcessAgentProfileConditionSet_Update(   
					    RowNum, RowID,CrtTimestamp, AgentCodeIn, ProfileTranType,
						IsDefaultSetting, IsBeforeMarkerNotify,
						IsHoldCredit,MarkerReturnDay,IsMappingAssistantContact,IsChipIOrCashNotify,IsReceiveCashCheckInSMS,
						IsReceivePromoSMS,RecStatus,RecKey, UpdDataSource, UpdDataAction,UpdUUID,UpdBy,UpdDT,RecordState)
					SELECT ds.RowNum,
					    ds.RowID,
						apcs.CrtTimestamp, 
						ds.AgentCodeIn, 
						ds.ProfileTranType,
						ds.IsDefaultSetting, 
						ds.IsBeforeMarkerNotify,
						ds.IsHoldCredit,
						ds.MarkerReturnDay,
						ds.IsMappingAssistantContact,
						ds.IsChipIOrCashNotify,
						ds.IsReceiveCashCheckInSMS,
						ds.IsReceivePromoSMS,
						ds.RecStatus,
						RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE apcs.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
						UpdDataSource = @sUpdDataSource,
						UpdDataAction = 1,--直接更新
						UpdUUID = @sUUID,
						ds.UpdBy,
						apcs.UpdDT,
						ds.RecordState
						FROM  #sDataSet_SetProcessAgentProfileConditionSet ds
						LEFT JOIN  dbo.AgentProfileConditionSet apcs ON apcs.RowID = ds.RowID 
				END

			--2019-07-10 處理批額修改Logic
			--2019-07-10 CreditAction='UPDATE_CREDITAMT'時, 要傳CreditActionAmt,  
			SELECT  tem.RowNum,RowID = ISNULL(ap.RowID,0), ISNULL(ap.CrtTimestamp,@sNow) AS CrtTimestamp, tem.AgentCodeIn, tem.ProfileTranType, tem.IsDefaultSetting, 
					tem.IsBeforeMarkerNotify, 
				    tem.IsHoldCredit, tem.MarkerReturnDay, tem.IsMappingAssistantContact, tem.IsChipIOrCashNotify, tem.IsReceiveCashCheckInSMS, 
					tem.IsReceivePromoSMS, tem.RecStatus,tem.RecKey,tem.UpdDataSource,tem.UpdDataAction,tem.UpdUUID,tem.UpdBy, tem.UpdDT, tem.RecordState,
					ISNULL(ap.MarkerReturnDay,0) AS OrgMarkerReturnDay --記錄下改之前的回M數期，發SMS用(R#61423,OP#32467，股東下線設定 - 個人設天期 SMS)
			INTO #sDataSet_SetProcessAgentProfileConditionSetLogic
			FROM #sDataSet_SetProcessAgentProfileConditionSet_Update tem
			LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ap.RowID = tem.RowID 
					


			DECLARE @sProcessJson NVARCHAR(MAX);	
            SELECT @sProcessJson =  (SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn, ProfileTranType, IsDefaultSetting, 
					IsBeforeMarkerNotify, 
					IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, IsReceiveCashCheckInSMS, 
					IsReceivePromoSMS,RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
			FROM #sDataSet_SetProcessAgentProfileConditionSetLogic 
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
            SELECT  @sOldJson=(SELECT apcs.RowID, apcs.CrtTimestamp, apcs.AgentCodeIn, apcs.ProfileTranType, apcs.IsDefaultSetting, 
					apcs.IsBeforeMarkerNotify, 
					apcs.IsHoldCredit, apcs.MarkerReturnDay, apcs.IsMappingAssistantContact, apcs.IsChipIOrCashNotify, apcs.IsReceiveCashCheckInSMS, 
					apcs.IsReceivePromoSMS,apcs.RecStatus, apcs.RecKey, apcs.UpdDataSource, apcs.UpdDataAction, apcs.UpdUUID, apcs.UpdBy, apcs.UpdDT,
					ds.RecordState
					FROM dbo.AgentProfileConditionSet apcs
					LEFT JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds ON ds.RowID = apcs.RowID
					WHERE ds.RecordState = 'U'
					FOR JSON PATH
					);
            ----------***End Log Param***--------------------------------------

			EXEC [spa].[SetAgentProfileConditionSet] @pBaseJson, @sProcessJson, 0 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			----------***Log WriteLog***--------------------------------------
            --Update RowID When RecordState = 'I'
			UPDATE ds
				    SET ds.RowID = apcs.RowID
				  FROM #sDataSet_SetProcessAgentProfileConditionSetLogic ds
				  INNER JOIN  dbo.AgentProfileConditionSet apcs ON ds.RecKey = apcs.RecKey
				  WHERE ds.RecordState = 'I'
            SELECT  @sNewJson=(SELECT ds.RowNum, ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn, ds.ProfileTranType, ds.IsDefaultSetting, 
					ds.IsBeforeMarkerNotify, 
					ds.IsHoldCredit, ds.MarkerReturnDay, ds.IsMappingAssistantContact, ds.IsChipIOrCashNotify, ds.IsReceiveCashCheckInSMS, 
					ds.IsReceivePromoSMS,ds.RecStatus, ds.RecKey, ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT,
					ds.RecordState
					FROM  #sDataSet_SetProcessAgentProfileConditionSetLogic ds 
					FOR JSON PATH
					);

            EXEC spa.WriteAgentProfileLog @pBaseJson =@pBaseJson, -- nvarchar(max)
										   @pRecBaseJson = @sRecBaseJson, -- nvarchar(max)
										   @pOldJson = @sOldJson, -- nvarchar(max)
										   @pNewJson = @sNewJson, -- nvarchar(max)
										   @pMainCompNo = @sMainCompNo, -- int
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			 	IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END				   
				----------***END Log WriteLog***-----------------------------------
				

			
			--2019-07-11 接收公司推廣信息設定和接收現金開工信息設定同步到RollsMary相應設定  --------------------------
			CREATE TABLE #sDataSet_SyncSMSSet (
			    RowID       BIGINT,     
				AgentCodeIn VARCHAR(14),
				OutputType VARCHAR(10),
				IsReceivePromoSMS VARCHAR(1),   
				UsrSMSGroupSetStatus VARCHAR(1),
				IsReceiveCashCheckInSMS VARCHAR(1),
				RollSMSUnderAgent VARCHAR(1)
		    )
			IF EXISTS(SELECT 1 FROM  #sDataSet_SetProcessAgentProfileConditionSetLogic WHERE ProfileTranType = 'I' AND RecStatus = 'A')
		    BEGIN
			    -- 獨立設定
				;WITH cteSMSGrpOutputType AS (
				  SELECT wSMSGrp = 'SMS_GRP_PROMO',wOutputType = 'APP_UO'
				  UNION ALL 
				  SELECT wSMSGrp = 'SMS_GRP_PROMO',wOutputType = 'SMS_UO'
				)
				INSERT INTO #sDataSet_SyncSMSSet
				SELECT ISNULL(us.RowID,0) AS RowID,ds.AgentCodeIn,st.wOutputType AS OutputType,ISNULL(ap.IsReceivePromoSMS,ISNULL(aplvl.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS,  
				       (CASE ISNULL(us.wStatus,'') WHEN 'A' THEN 'Y' WHEN 'T' THEN 'N' ELSE '' END) AS UsrSMSGroupSetStatus,
					   ISNULL(ap.IsReceiveCashCheckInSMS,ISNULL(aplvl.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS,
					   ISNULL(ae.wRollSMSUnderAgent,'N') AS RollSMSUnderAgent
				FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
			          INNER JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds ON ds.AgentCodeIn = ma.wAgentCodeIn
					  LEFT JOIN dbo.AgentProfileConditionSet ap ON ap.AgentCodeIn = ma.wAgentCodeIn AND ap.ProfileTranType = ds.ProfileTranType AND ap.IsDefaultSetting = 'N' AND ap.RecStatus = 'A'
					  LEFT JOIN dbo.AgentProfileConditionSet aplvl ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn AND aplvl.ProfileTranType = 'D' AND aplvl.RecStatus = 'A'
					  INNER JOIN cteSMSGrpOutputType st ON 1=1
					  LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us ON ma.wAgentCodeIn = us.wAgentCodeIn AND us.wSMSGrp = st.wSMSGrp AND us.wOutputType = st.wOutputType
					  INNER JOIN RollsMary.dbo.mAgentExt ae  ON ma.wAgentCodeIn = ae.wAgentCodeIn
					  WHERE ds.ProfileTranType = 'I'  
					  AND ds.RecStatus = 'A'
					  AND(  ISNULL(ap.IsReceivePromoSMS,ISNULL(aplvl.IsReceivePromoSMS,'N')) <> (CASE ISNULL(us.wStatus,'') WHEN 'A' THEN 'Y' WHEN 'T' THEN 'N' ELSE '' END) 
					     OR ISNULL(ap.IsReceiveCashCheckInSMS,ISNULL(aplvl.IsReceiveCashCheckInSMS,'N')) <> ISNULL(ae.wRollSMSUnderAgent,'N'))
			END

			IF EXISTS(SELECT 1 FROM  #sDataSet_SetProcessAgentProfileConditionSetLogic WHERE ProfileTranType = 'D') 
			BEGIN
			     -- 下線設定
				;WITH cteDownSet AS (
					SELECT ma.wAgentCodeIn, ISNULL(ap.IsReceivePromoSMS,ISNULL(aplvl.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, ISNULL(ap.IsReceiveCashCheckInSMS,ISNULL(aplvl.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS
					FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
					INNER JOIN  #sDataSet_SetProcessAgentProfileConditionSetLogic ds ON ma.wUpLvlAgentCodeIn = ds.AgentCodeIn AND ds.ProfileTranType = 'D'
					LEFT JOIN dbo.AgentProfileConditionSet ap WITH(NOLOCK)
								ON ap.AgentCodeIn = ma.wAgentCodeIn
								AND ap.RecStatus = 'A'
								AND ap.ProfileTranType = 'I'
								AND ap.IsDefaultSetting = 'N'
					LEFT JOIN dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
								ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
								AND aplvl.RecStatus = 'A'
								AND aplvl.ProfileTranType = 'D'
					WHERE  ds.ProfileTranType = 'D'  
						AND ds.RecStatus = 'A'
					    AND ma.wType = 'AGENT'
						AND ma.wStatus IN ('A','I')
						AND ma.wIsShareGrp = ''
				),cteSMSGrpOutputType AS (
				  SELECT wSMSGrp = 'SMS_GRP_PROMO',wOutputType = 'APP_UO'
				  UNION ALL 
				  SELECT wSMSGrp = 'SMS_GRP_PROMO',wOutputType = 'SMS_UO'
				)
				INSERT INTO #sDataSet_SyncSMSSet
				SELECT ISNULL(us.RowID,0) AS RowID,ds.wAgentCodeIn AS AgentCodeIn,st.wOutputType AS OutputType,ds.IsReceivePromoSMS,(CASE ISNULL(us.wStatus,'') WHEN 'A' THEN 'Y' WHEN 'T' THEN 'N' ELSE '' END) AS UsrSMSGroupSetStatus,
				       ds.IsReceiveCashCheckInSMS ,ISNULL(ae.wRollSMSUnderAgent,'N') AS RollSMSUnderAgent
				FROM cteDownSet ds 
				INNER JOIN cteSMSGrpOutputType st ON 1=1
				LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us ON ds.wAgentCodeIn = us.wAgentCodeIn AND us.wSMSGrp = st.wSMSGrp AND us.wOutputType = st.wOutputType
				LEFT JOIN RollsMary.dbo.mAgentExt ae  ON ds.wAgentCodeIn = ae.wAgentCodeIn
				WHERE ds.IsReceivePromoSMS <> (CASE ISNULL(us.wStatus,'') WHEN 'A' THEN 'Y' WHEN 'T' THEN 'N' ELSE '' END) OR ds.IsReceiveCashCheckInSMS <> ISNULL(ae.wRollSMSUnderAgent,'N')
			END

			DECLARE @sProcessXML XML;
			IF EXISTS(SELECT 1 FROM #sDataSet_SyncSMSSet WHERE IsReceivePromoSMS <> UsrSMSGroupSetStatus) BEGIN
			  --同步接收公司推廣信息設定到RollsMary
			   SET @sProcessXml  = (
			    SELECT ss.RowID, wSMSGrp = 'SMS_GRP_PROMO', ss.AgentCodeIn AS wAgentCodeIn, us.wCustomerRid, ss.OutputType AS wOutputType, 
				CASE WHEN ss.IsReceivePromoSMS = 'Y' THEN 'A' ELSE 'T' END AS wStatus, RecordState = CASE WHEN ss.RowID = 0 THEN 'I' ELSE 'U' END
				FROM  #sDataSet_SyncSMSSet ss 
				LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us ON ss.RowID = us.RowID
				WHERE ss.IsReceivePromoSMS <> ss.UsrSMSGroupSetStatus
				FOR XML RAW('Record'),ROOT('DataSet'))

				EXEC [RollsMary].spa.SetUsrSMSGroupSet @sProcessXml,@sMainCompNo,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT, 'N'
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END

			--個人化設定和Mary的接收下線訊息（轉碼數和上下數）意義已經不同，不可以同步
			--IF EXISTS(SELECT 1 FROM #sDataSet_SyncSMSSet WHERE IsReceiveCashCheckInSMS <> RollSMSUnderAgent) BEGIN
			-- --同步接收現金開工信息設定到RollsMary
			--   SELECT @sProcessXML = (SELECT wAgentCodeIn, wOutsideCreditRemark, wIntroducerCredit, wStopM, wStopMRecoverCount, wStopSettleTran, wCreditBlackList, wLastSettleDt, wLastOverdueSettleDt, wExpCreditAmt, wStopExp, 
			--          wExpAutoPay, wMarketLevelType, wAccAppFormData, wAccAppFormSignRID, wSmallAmount, wRollSMSUnderAgent = CASE WHEN wRollSMSUnderAgent = 'Y' THEN 'N' ELSE 'Y' END, 
			--		  wDownloadSunCityApp, wSubscribeSunCity, wIntroSunChat, wDoNotDistrubList, wCardValidFrom, wFirstChoiceMessage, 
			--		  wMembershipClubRemark, wInternalUse, wPlaceOfIssue, wBindingSunAppTel, wUpdBy, wUpdDt, wIsSupremacy, wStoreOutPeriodLimit, wStoreOutPeriodLimitAmt, wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt, wIsManualAgentType, 
			--		  wIsPatron, wIsMDCount, wMDAdjust, wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList, wAgentTypeRemark, wExtGrpProfitRate, wIsExtGrp, wLabelCashSecretPlay, wLabelCreditSecretPlay, wLabelIsFreeMargin, wIsFamous, 
			--		  wSunAppTransferLimit, wIsSpecApprovedCredit, wProvinceCode, wCityCode, wCountyCode, wStreetCode, wIsCompRelate, wAgentCodeIn_CompRelate, wStatusRecoverCount, wFollowByUsrID, wAuRemark, wAuRemarkValue, wIsSpecialCreateAcct, 
			--		  wSpecialCreateDept, wSpecialCreateContent, wIsSpecialCreateQualified, wOtherLineGrpStoreNegative, wOtherLineGrpStoreNegativeAmt
			--		  FROM RollsMary.dbo.mAgentExt ae 
			--		  WHERE ae.wAgentCodeIn IN (SELECT AgentCodeIn FROM #sDataSet_SyncSMSSet WHERE IsReceiveCashCheckInSMS <> RollSMSUnderAgent)
			--		  FOR XML RAW('Record'),ROOT('DataSet'))
   --             EXEC RollsMary.[spa].[SetAgentExt] @sProcessXML,'U',@sMainCompNo, @pReturnResultSet,'',@pErrCode OUTPUT, @pErrMsg OUTPUT

			--	IF @pErrCode > 0 BEGIN
			--		RAISERROR (@pErrMsg, 16, 1);
			--	END
			--END
			------------同步SMS設定END----------------------

			------------Begin 停M批額的時候同步信息到RollsMary.eCreditTran的URemark和mAgentExt的wStopM，直接call [RollsMary].[spa].[SetCreditTran] 就可以了,不需要call SetAgentCreditInsert是因為裡面Diff的logic不需要，並且會出現嵌套3層的bug----------------------

			IF EXISTS(SELECT 1 FROM  #sDataSet_SetProcessAgentProfileConditionSetLogic WHERE ProfileTranType = 'I' AND RecStatus = 'A')
		    BEGIN
				DECLARE @sCreditTranXML XML
				 
				CREATE TABLE #SetProcessAgentProfileConditionSet_CreditTran(
					wRowNum BIGINT IDENTITY(1,1),
					RowID BIGINT,wCompNo int,wCageCodeIn VARCHAR(14),wCurDateTime DATETIME2(7),wAgentCodeIn VARCHAR(14),
	                wType VARCHAR(10),wCreditDay int,wCreditAmt NUMERIC(18, 4),wCapitalAmt NUMERIC(18, 4),wMthInterestAmt NUMERIC(18, 4),
	                wPercent NUMERIC(18, 4),wGuarantorCodeIn VARCHAR(14),wCreateDate DATE,wRemark NVARCHAR(500),wUpdBy BIGINT,
	                wUpdDt DATETIME2(7),wCreditCapitalAmt NUMERIC(18, 4),wStatus CHAR(1),wURemark VARCHAR(20),wMasterCasinoCreditAmt NUMERIC(18, 4),
	                wCashLoanAmt NUMERIC(18, 4),wCreditAmtYellow NUMERIC(18, 4),wCreditAmtForeign NUMERIC(18, 4),wCreditYellow_Type VARCHAR(2),wCreditForeign_Type VARCHAR(2),
	                wCreditAmtDiff NUMERIC(18, 4),wCapitalAmtDiff NUMERIC(18, 4),wMthInterestAmtDiff NUMERIC(18, 4),wCreditCapitalAmtDiff NUMERIC(18, 4),wMasterCasinoCreditAmtDiff NUMERIC(18, 4),
	                wCashLoanAmtDiff NUMERIC(18, 4),wCreditAmtYellowDiff NUMERIC(18, 4),wCreditAmtForeignDiff NUMERIC(18, 4),wURemarkDiff VARCHAR(20),wCreditYellow_TypeDiff VARCHAR(2),
	                wCreditForeign_TypeDiff VARCHAR(2),wIOUContractNo NVARCHAR(50),wAuthBy BIGINT,wLocationGrp VARCHAR(15),wCurrCode VARCHAR(3),
	                wExpiryDateTime DATETIME2(7),wForeignCapitalAmt NUMERIC(18, 4),wForeignCapitalAmtDiff NUMERIC(18, 4),wFxRate NUMERIC(12, 6),wShareDate DATE, wCreditExpiryDate DATE,
					wExtGrpCreditAmt NUMERIC(18, 4),wExtGrpCreditAmtDiff NUMERIC(18, 4), wCentralCreditUpdBy BIGINT, wCentralCreditUpdDt DATETIME2(7), wCreditPresetAmt NUMERIC(18,4),
					wPokerCreditAmt NUMERIC(18, 4), wPokerCreditAmtDiff NUMERIC(18, 4), wIsSyncAgentProfileConditionSet VARCHAR(1)
				)

				INSERT INTO #SetProcessAgentProfileConditionSet_CreditTran
				(
				    RowID,
				    wCompNo,
				    wCageCodeIn,
				    wCurDateTime,
				    wAgentCodeIn,
				    wType,
				    wCreditDay,
				    wCreditAmt,
				    wCapitalAmt,
				    wMthInterestAmt,
				    wPercent,
				    wGuarantorCodeIn,
				    wCreateDate,
				    wRemark,
				    wUpdBy,
				    wUpdDt,
				    wCreditCapitalAmt,
				    wStatus,
				    wURemark,
				    wMasterCasinoCreditAmt,
				    wCashLoanAmt,
				    wCreditAmtYellow,
				    wCreditAmtForeign,
				    wCreditYellow_Type,
				    wCreditForeign_Type,
				    wCreditAmtDiff,
				    wCapitalAmtDiff,
				    wMthInterestAmtDiff,
				    wCreditCapitalAmtDiff,
				    wMasterCasinoCreditAmtDiff,
				    wCashLoanAmtDiff,
				    wCreditAmtYellowDiff,
				    wCreditAmtForeignDiff,
				    wURemarkDiff,
				    wCreditYellow_TypeDiff,
				    wCreditForeign_TypeDiff,
				    wIOUContractNo,
				    wAuthBy,
				    wLocationGrp,
				    wCurrCode,
				    wExpiryDateTime,
				    wForeignCapitalAmt,
				    wForeignCapitalAmtDiff,
				    wFxRate,
				    wShareDate,
				    wCreditExpiryDate,
				    wExtGrpCreditAmt,
				    wExtGrpCreditAmtDiff,
				    wCentralCreditUpdBy,
				    wCentralCreditUpdDt,
				    wCreditPresetAmt,
				    wPokerCreditAmt,
				    wPokerCreditAmtDiff,
					wIsSyncAgentProfileConditionSet
				)
				SELECT 0 AS RowID,
					   ect.wCompNo,
					   ect.wCageCodeIn,
					   ect.wCurDateTime,
					   ect.wAgentCodeIn,
					   ect.wType,
					   ect.wCreditDay,
					   ect.wCreditAmt,
					   ect.wCapitalAmt,
					   ect.wMthInterestAmt,
					   ect.wPercent,
					   ect.wGuarantorCodeIn,
					   ect.wCreateDate,
					   ect.wRemark,
					   ISNULL(ds.UpdBy,1000000000) AS wUpdBy,
					   @sNow AS wUpdDt,
					   ect.wCreditCapitalAmt,
					   ect.wStatus,
					   IIF(ds.IsHoldCredit = 'Y',IIF(ect.wURemark LIKE '%CIOU%','PAUSE,CIOU','PAUSE'),IIF(ect.wURemark LIKE '%CIOU%','CIOU','')) AS wURemark,
					   ect.wMasterCasinoCreditAmt,
					   ect.wCashLoanAmt,
					   ect.wCreditAmtYellow,
					   ect.wCreditAmtForeign,
					   ect.wCreditYellow_Type,
					   ect.wCreditForeign_Type,
					   0 AS wCreditAmtDiff,
					   0 AS wCapitalAmtDiff,
					   0 AS wMthInterestAmtDiff,
					   0 AS wCreditCapitalAmtDiff,
					   0 AS wMasterCasinoCreditAmtDiff,
					   0 AS wCashLoanAmtDiff,
					   0 AS wCreditAmtYellowDiff,
					   0 AS wCreditAmtForeignDiff,
					   NULL AS wURemarkDiff,
					   NULL AS wCreditYellow_TypeDiff,
					   NULL AS wCreditForeign_TypeDiff,
					   ect.wIOUContractNo,
					   1000000000 AS wAuthBy,
					   ect.wLocationGrp,
					   ect.wCurrCode,
					   ect.wExpiryDateTime,
					   ect.wForeignCapitalAmt,
					   0 AS wForeignCapitalAmtDiff,
					   ect.wFxRate,
					   ect.wShareDate,
					   ect.wCreditExpiryDate,
					   ect.wExtGrpCreditAmt,
					   0 AS wExtGrpCreditAmtDiff,
					   ect.wCentralCreditUpdBy,
					   ect.wCentralCreditUpdDt,
					   ect.wCreditPresetAmt,
					   ect.wPokerCreditAmt,
					   0 AS wPokerCreditAmtDiff,
					   'Y' AS wIsSyncAgentProfileConditionSet
				FROM #sDataSet_SetProcessAgentProfileConditionSetLogic ds
				INNER JOIN RollsMary.dbo.eCreditTran ect ON ect.wAgentCodeIn = ds.AgentCodeIn
				WHERE ds.ProfileTranType = 'I' AND
					  ds.RecStatus = 'A' AND
					  ect.wStatus = 'O' AND
					  ((ect.wURemark NOT LIKE '%PAUSE%' AND ds.IsHoldCredit = 'Y') OR
					   (ect.wURemark LIKE '%PAUSE%' AND ds.IsHoldCredit = 'N'))
	
				SET @sCurrIndex = 1
				SELECT @sRecCount = COUNT(*)
				FROM #SetProcessAgentProfileConditionSet_CreditTran

				WHILE @sCurrIndex <= @sRecCount
				BEGIN
					SET @sCreditTranXML = (SELECT ct.*
										   FROM #SetProcessAgentProfileConditionSet_CreditTran ct
										   WHERE ct.wRowNum = @sCurrIndex
										   FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [RollsMary].[spa].[SetCreditTran] @pXML = @sCreditTranXML,                   -- xml
					                                       @pActionType = 'I',              -- char(1)
					                                       @pMainCompNo = @sMainCompNo,               -- int
					                                       @pNonceToken = '',              -- varchar(64)
					                                       @pRtnTable = '',                -- char(1)
					                                       @pRtnRowID = @sRtnRowID OUTPUT, -- bigint
					                                       @pErrCode = @pErrCode OUTPUT,   -- int
					                                       @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

					SET @sCurrIndex = @sCurrIndex + 1;
				END
			END

			------------End 停M批額的時候同步信息到RollsMary.eCreditTran的URemark和mAgentExt的wStopM，直接call [RollsMary].[spa].[SetCreditTran] 就可以了,不需要call SetAgentCreditInsert是因為裡面Diff的logic不需要，並且會出現嵌套3層的bug------------------------
			IF @sTestMode = 999
			BEGIN
				SELECT * FROM #sDataSet_SetProcessAgentProfileConditionSetLogic;
					SELECT ds.AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn 
					FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
					INNER JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds 
									ON ds.AgentCodeIn = ma.wAgentCodeIn AND ds.ProfileTranType = 'I' 
					WHERE ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' AND dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'I'有可能是股東或下線 -->股東
							OR ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ma.wUpLvlAgentCodeIn,'N') ='Y')))--ProfileTranType = 'I'有可能是股東或下線 -->下線

			SELECT ma.wAgentCodeIn AS AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn  
					FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
					INNER JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds 
								   ON ds.AgentCodeIn = ma.wUpLvlAgentCodeIn AND ds.ProfileTranType = 'D' AND ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND ma.wIsShareGrp = ''
					WHERE (dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'D'時是股東

			END

			--------2019-08-12 OP#32499，同步配對助手接觸設定到Mary(IsMappingAssistantContact)
			---2019-09-06 16:02:10 OP#33415 如股東沒有開啟股東下線功能，不應同步股東下線中的配對助手接觸和查數易中的客戶分類拒絶接觸標籤   ***s***
			;WITH cteAllSyncAgent AS (
				 SELECT AgentCodeIn,UpLvlAgentCodeIn FROM  (
					SELECT ds.AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn 
					FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
					INNER JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds 
									ON ds.AgentCodeIn = ma.wAgentCodeIn AND ds.ProfileTranType = 'I' 
					WHERE ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' AND dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'I'有可能是股東或下線 -->股東
							OR ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ma.wUpLvlAgentCodeIn,'N') ='Y')))--ProfileTranType = 'I'有可能是股東或下線 -->下線
					UNION ALL
					SELECT ma.wAgentCodeIn AS AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn  
					FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
					INNER JOIN #sDataSet_SetProcessAgentProfileConditionSetLogic ds 
								   ON ds.AgentCodeIn = ma.wUpLvlAgentCodeIn AND ds.ProfileTranType = 'D' AND ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND ma.wIsShareGrp = ''
					WHERE (dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'D'時是股東
				  ) AS da 
				  GROUP BY AgentCodeIn,UpLvlAgentCodeIn
			)
			SELECT ISNULL(mi.RowID,0) AS RowID, sa.AgentCodeIn AS wAgentCodeIn, wDeptRid = dm.RowID, wType = 'DENY_CONTACT',
			       ISNULL(ap.IsMappingAssistantContact,ISNULL(aplvl.IsMappingAssistantContact,'N')) AS wValue,
				   wCurDateTime =ISNULL(mi.wCurDateTime,@sNow), wUpdBy = 1000000000, wUpdDt = @sNow, wRemark = N'股東下線設定',
				   RecordState = CASE WHEN ISNULL(mi.RowID,0) = 0 THEN 'I' ELSE 'U' END
			INTO #sDataSet_SyncAssistantContact
			FROM cteAllSyncAgent sa WITH(NOLOCK) 
			LEFT JOIN dbo.AgentProfileConditionSet ap ON ap.AgentCodeIn = sa.AgentCodeIn AND ap.ProfileTranType = 'I' AND ap.IsDefaultSetting = 'N' AND ap.RecStatus = 'A'
			LEFT JOIN dbo.AgentProfileConditionSet aplvl ON aplvl.AgentCodeIn = sa.UpLvlAgentCodeIn AND aplvl.ProfileTranType = 'D' AND aplvl.RecStatus = 'A'
			INNER JOIN RollsMary.dbo.mDepartment dm On dm.wCode = 'HOUSEKEEPER' AND dm.wActive = 'A' 
			LEFT JOIN RollsMary.dbo.mAgentIdentity mi ON mi.wAgentCodeIn = sa.AgentCodeIn AND mi.wDeptRid = dm.RowID AND mi.wType = 'DENY_CONTACT'
			WHERE ISNULL(mi.wValue,'N') <> ISNULL(ap.IsMappingAssistantContact,ISNULL(aplvl.IsMappingAssistantContact,'N'))

			IF @sTestMode = 999
			BEGIN
				SELECT *,UpdateType = 'SYNC' FROM  #sDataSet_SyncAssistantContact
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SyncAssistantContact)
			BEGIN
				--DECLARE @sRtnSetAgentIdentity TABLE (
				--  RowID BIGINT
				--)
			    SET @sProcessXml  = (SELECT *,UpdateType = 'SYNC' FROM  #sDataSet_SyncAssistantContact FOR XML RAW('Record'),ROOT('DataSet'))
				-- INSERT INTO @sRtnSetAgentIdentity(RowID)
				EXEC [RollsMary].[spa].[SetAgentIdentity] @sProcessXml,@sMainCompNo,'N',NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END
			---------END 同步配對助手接觸設定到Mary  --------------------

			--------Begin 2019-08-16 R#61423,OP#32467，股東下線設定 - 個人設天期 SMS--------------------------------------------------------------------------------
			IF @sIsUpdFromAPPS = 'Y' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileConditionSetLogic ds WHERE ds.OrgMarkerReturnDay <> ds.MarkerReturnDay) 
			BEGIN
				-- APPS修改才需要發SMS
				DECLARE @vSMSXML XML,
					    @sNextCageYearMonth VARCHAR(6);

				SELECT @sNextCageYearMonth = [RollsMary].[dbo].[fnGetNextCageYearMonth]();

				SELECT @vSMSXML= (SELECT ds.RowID, 
										 ds.OrgMarkerReturnDay AS FromMarkerReturnDay,
										 ds.MarkerReturnDay AS ToMarkerReturnDay,
										 @sNextCageYearMonth AS YearMth
								  FROM #sDataSet_SetProcessAgentProfileConditionSetLogic ds
								  FOR XML RAW('Record'), ROOT('DataSet'))

				--select @vXML
				EXEC [RollsMary].[spa].[SetQueProcs] 'AGENTPROFILECONDITIONSET_MARKERRETURNDAY_SMS', @vSMSXML, @pErrCode OUTPUT, @pErrMsg OUTPUT

				IF @pErrCode <> 0 
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END 
			--------End 2019-08-16 R#61423,OP#32467，股東下線設定 - 個人設天期 SMS--------------------------------------------------------------------------------

			--DECLARE @sProcessJson NVARCHAR(MAX);	
            --SELECT @sProcessJson =  (SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn, ProfileTranType, IsDefaultSetting, 
			--		IsBeforeMarkerNotify, CreditAmt, CreditAmtTemp, CreditStatus, CurrCode,
			--		IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, IsReceiveCashCheckInSMS, 
			--		IsReceivePromoSMS, RecStatus = 'A', UpdBy, UpdDT, RecordState
			--FROM #sDataSet_SetProcessAgentProfileConditionSet 
			--FOR JSON PATH);

			--EXEC [spa].[SetAgentProfileConditionSet] @pBaseJson,@sProcessJson, @pMainCompNo ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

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
                    EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
		
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileConditionSet') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetProcessAgentProfileConditionSet;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileConditionSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileConditionSet;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileConditionSetLogic') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileConditionSetLogic;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileConditionSet_Update') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileConditionSet_Update;
		IF OBJECT_ID('tempdb..#sDataSet_SyncSMSSet') IS NOT NULL
            DROP TABLE #sDataSet_SyncSMSSet;
		IF OBJECT_ID('tempdb..#SetProcessAgentProfileConditionSet_CreditTran') IS NOT NULL
            DROP TABLE #SetProcessAgentProfileConditionSet_CreditTran;
		IF OBJECT_ID('tempdb..#sDataSet_SyncAssistantContact') IS NOT NULL
            DROP TABLE #sDataSet_SyncAssistantContact;
END
GO
