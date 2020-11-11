SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetVerifyAllPass]
(
	/*
		版面: APPS API, 一次性密碼認證

		Remark:參考sp:[RollsMary].[apiSet].[SC_SetVerifyAllPass]

		--ProcessID List----------------------

		--REQUEST					--原Request
		--REQUEST_CHECKING			--要求檢查
		--RESPONSE_CHECKING_PASS	--檢查成功
		--RESPONSE_SUCCESS			--REQUEST 完成
		--RESPONSE_FAIL				--檢查失敗
		--RESPONSE_ERROR			--檢查錯誤 - 不當失敗..
		--RESET_OTP					--重設ONETIME PASSWORD
		--ACCOUNT_LOCK				--Agent 一定時間內連續失敗次數多於設定
		--------------------------------------

		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[Finance_SetVerifyAllPass]
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"LicenseKey": "cc944270-fa49-404b-b602-1473f6e117dd",
			"RecType": "SFAPPS",
			"ProcessType": "TEL_ONETIME_LOGIN",
			"AppsId":"d1886858f3f94b44885476e84924d11509382f14",
			"DialCode":"853",
			"Tel":"62880000",
			"AgentCodeIn":null,
			"AgentCodeIn_Auth":null,
			"RequestID":99000000010005,
			"OneTimePassword":388080,
			"IVRPassword":null,
			"QueryStr": "{\"licenseKey\":\"cc944270-fa49-404b-b602-1473f6e117dd\",\"sysSource\":\"SFAPPS\",\"sysFunction\":\"TEL_ONETIME_LOGIN\",\"appsId\":\"d1886858f3f94b44885476e84924d11509382f14\",\"dialCode\":\"853\",\"tel\":\"62880000\",\"agentCodeIn\":null,\"agentCodeInAuth\":null}"}'
			,0,@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS

BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
    DECLARE @sBeginTranCount	INT = 0 ,          
			@sCurDateTime				DATETIME2 = dbo.fnUTC8Now(),

			@sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken		VARCHAR(64) = '',			 
			@sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid

			@sLicenseKey VARCHAR(100), 
			@sRecType VARCHAR(10), 
			@sProcessType VARCHAR(50), 
			@sAppsId VARCHAR(80), 
			@sDialCode VARCHAR(5), 
			@sTel VARCHAR(20), 
			@sAgentCodeIn VARCHAR(14),
			@sAgentCodeIn_Auth VARCHAR(14),
			@sRequestID BIGINT,
			@sOneTimePassword VARCHAR(10),
			@sIVRPassword VARCHAR(64),
			@sQueryStr NVARCHAR(MAX),

			@sProcessID VARCHAR(50) = 'RESPONSE_CHECKING_PASS',
			@sExecErrCode INT = 0,
			@sExecErrMsg NVARCHAR(500) = ''
			
    SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
    SET @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_FINANCEAPPS_SetVerifyAllPass(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_FINANCEAPPS_SetVerifyAllPass(
		RowNum BIGINT,
		LicenseKey VARCHAR(100), 
		RecType VARCHAR(10), 
		ProcessType VARCHAR(50), 
		AppsId VARCHAR(80), 
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		AgentCodeIn VARCHAR(14), 
		AgentCodeIn_Auth VARCHAR(14), 
		RequestID BIGINT,
		OneTimePassword VARCHAR(10),
		IVRPassword VARCHAR(64),
		QueryStr NVARCHAR(MAX)
	); 

	INSERT INTO #sBaseDataSet_FINANCEAPPS_SetVerifyAllPass
	(
	    TestMode,
	    NonceToken,
	    LastUpdDT
	)
	SELECT TestMode, 
		   NonceToken, 
		   LastUpdDT 
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_FINANCEAPPS_SetVerifyAllPass ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_FINANCEAPPS_SetVerifyAllPass ds
	END

	INSERT INTO #sDataSet_FINANCEAPPS_SetVerifyAllPass
	(
	    LicenseKey,
	    RecType,
	    ProcessType,
	    AppsId,
	    DialCode,
	    Tel,
	    AgentCodeIn,
		AgentCodeIn_Auth,
		RequestID,
		OneTimePassword,
		IVRPassword,
		QueryStr
	)
	SELECT LicenseKey,
		   RecType,
		   ProcessType,
		   AppsId,
		   DialCode,
		   Tel,
		   AgentCodeIn,
		   AgentCodeIn_Auth,
		   RequestID,
		   OneTimePassword,
		   IVRPassword,
		   QueryStr
	FROM OPENJSON(@pJson) 		
	WITH (
		LicenseKey VARCHAR(100), 
		RecType VARCHAR(10), 
		ProcessType VARCHAR(50), 
		AppsId VARCHAR(80), 
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		AgentCodeIn VARCHAR(14),
		AgentCodeIn_Auth VARCHAR(14),
		RequestID BIGINT,
		OneTimePassword VARCHAR(10),
		IVRPassword VARCHAR(64),
		QueryStr NVARCHAR(MAX)
	);

	IF EXISTS(SELECT 1 FROM #sDataSet_FINANCEAPPS_SetVerifyAllPass ds)
	BEGIN
		SELECT TOP 1 @sLicenseKey = ISNULL(ds.LicenseKey,''),
					 @sRecType = ISNULL(ds.RecType,''),
					 @sProcessType = ISNULL(ds.ProcessType,''),
					 @sAppsId = ISNULL(ds.AppsId,''),
					 @sDialCode = ISNULL(ds.DialCode,''),
					 @sTel = ISNULL(ds.Tel,''),
					 @sAgentCodeIn = ISNULL(ds.AgentCodeIn,''),
					 @sAgentCodeIn_Auth = ISNULL(ds.AgentCodeIn_Auth,''),
					 @sRequestID = ISNULL(ds.RequestID,''),
					 @sOneTimePassword = ISNULL(ds.OneTimePassword,''),
					 @sIVRPassword = ISNULL(ds.IVRPassword,''),
					 @sQueryStr = ISNULL(ds.QueryStr,'')
		FROM #sDataSet_FINANCEAPPS_SetVerifyAllPass ds
	END
	   
    BEGIN TRY
		--sp log
		DECLARE @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @sSpName, @pBaseJson, @pJson, @pErrCode, @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT	

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		
		--load config
		BEGIN
			DECLARE @sCheckIVR VARCHAR(1) = 'N', 
					@sFailOrError VARCHAR(2) = 'E', -- E = Error | IF = IVR Fail | OF = OneTime Password Fail

					@sRecTypeLicenseKey VARCHAR(100),

					@sTimeOut_LimitKey VARCHAR(50),
					@sOTPMaxRetry_LimitKey VARCHAR(50),
					@sIVRMaxRetry_LimitKey VARCHAR(50),
					@sMaxFailCntKey VARCHAR(50),
					@sFailInTimeKey VARCHAR(50),
					@sFailLockTimeKey VARCHAR(50),
			
					@sTimeOut_Limit INT = 0,
					@sOTPMaxRetry_Limit INT = 0,
					@sIVRMaxRetry_Limit INT = 0,
					@sMaxFailCnt INT = 5,
					@sFailInTime INT = 30, --一次性密碼允許失敗的時間範圍
					@sFailLockTime INT = 30, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，鎖住的時間(分鐘)
			
					@sOneTimePassword_ByRequest VARCHAR(10),
					@sOTPFailCnt_ByRequest INT = 0,
					@sIVRFailCnt_ByRequest INT = 0,
					@sSysFailCnt_ByRequest INT = 0,
					@sFailCnt_ByAgent INT = 0,

					@sSuperOneTimePasswordForTest VARCHAR(10), --Super Password Only For Test
					@sPasswordType VARCHAR(10) = '',

					@sApiAuthTran_Json NVARCHAR(MAX),
					@sApiAuthTranDtl_Json NVARCHAR(MAX)

			SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @sRequestID
			SELECT * INTO #sApiAuthTranDtl FROM dbo.FinanceAppsApiAuthTranDtl WHERE RefRowID = @sRequestID

			SELECT @sCheckIVR = IIF(RecType = 'SFAPPS' AND ProcessType IN ('SET_TELEBETTRAN_FUND_CONFIRM','IVR_PARTIAL','IVR_RESET','IVR_CHANGE'),'Y','N'),
				   @sTimeOut_LimitKey = CASE WHEN PasswordType IN( 'BO_TEMP_AGENT_PW', 'BO_RESET_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
											 WHEN RecType = 'SFAPPS' AND ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為120s
											 ELSE 'ONE_TIME_PWD_TIMEOUT' END, --正常一次性密碼的有效時間是300s
				   @sOneTimePassword_ByRequest = OneTimePassword, 
				   @sOTPFailCnt_ByRequest = FailCnt, 
				   @sIVRFailCnt_ByRequest = IVRFailCnt
			FROM #sApiAuthTran

			SELECT @sSysFailCnt_ByRequest = COUNT(1)
			FROM #sApiAuthTranDtl
			WHERE ProcessID = 'RESPONSE_ERROR'

			SET @sRecTypeLicenseKey = CASE
                              WHEN @sRecType = 'SFAPPS' THEN
                                  'FINANCEAPPS_API_LICENSE_KEY'
                              WHEN @sRecType = 'PBX_API' AND @sProcessType = 'APPS_FORGOT_PASSWORD' THEN
                                  'FINANCEAPPS_API_LICENSE_KEY' -- use FINANCEAPPS_API_LICENSE_KEY as APPS_FORGOT_PASSWORD in this stage is called from SF Apps
                              ELSE
                                  'ERROR_LICENSE_KEY'
                          END;

			SET @sTimeOut_LimitKey = ISNULL(@sTimeOut_LimitKey,'ONE_TIME_PWD_TIMEOUT');
			SET @sOTPMaxRetry_LimitKey = 'ONE_TIME_PWD_MAX_RETRY';
			SET @sIVRMaxRetry_LimitKey = 'IVR_PWD_MAX_RETRY';
			SET @sMaxFailCntKey = 'ONE_TIME_PWD_MAX_CONTINUE_FAIL';
			SET @sFailInTimeKey = 'ONE_TIME_PWD_CONTINUE_FAIL_IN_TIME';
			SET @sFailLockTimeKey = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME';
			
			SELECT @sTimeOut_Limit = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sTimeOut_LimitKey
			SELECT @sOTPMaxRetry_Limit = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sOTPMaxRetry_LimitKey
			SELECT @sIVRMaxRetry_Limit = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sIVRMaxRetry_LimitKey
			SELECT @sMaxFailCnt = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sMaxFailCntKey
			SELECT @sFailInTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sFailInTimeKey
			SELECT @sFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sFailLockTimeKey

			SELECT @sSuperOneTimePasswordForTest = ItemValue FROM dbo.SysTable WHERE ItemCode = 'SUPER_ONE_TIME_PWD_FOR_TEST'
		END	

		--Check Error
		BEGIN
			IF NOT EXISTS(SELECT 1 FROM #sDataSet_FINANCEAPPS_SetVerifyAllPass ds) OR ISNULL(@sLicenseKey,'') = '' OR ISNULL(@sRecType,'') = '' OR ISNULL(@sProcessType,'') = '' OR ISNULL(@sRequestID,0) = 0
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END

			IF NOT EXISTS(SELECT 1 FROM dbo.SysTable WHERE ItemCode = @sRecTypeLicenseKey AND ItemValue = @sLicenseKey)
			BEGIN
				SET @pErrCode = 8001;
				SET @pErrMsg = 'ERR_LICENSE_KEY_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);				
			END

			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wStatus = 'A' AND ma.wType = 'AGENT') AND ISNULL(@sAgentCodeIn,'') <> ''
			BEGIN
				SET @pErrCode = 4004;
				SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);		
			END

			IF NOT EXISTS(SELECT 1 FROM #sApiAuthTranDtl)
			BEGIN
				SET @pErrCode = 9001;
				SET @pErrMsg = N'找不到序號';
				RAISERROR(@pErrMsg,16,1);	
			END

			IF NOT EXISTS(SELECT 1 FROM #sApiAuthTran WHERE RecType = @sRecType AND ProcessType = @sProcessType)
			BEGIN
				SET @pErrCode = 9002;
				SET @pErrMsg = N'類型與序號不符';
				RAISERROR(@pErrMsg,16,1);	
			END

			DECLARE @sMaxRetry INT,@sCurRetry INT;
			SELECT @sMaxRetry = ItemValue FROM dbo.SysTable WHERE ItemCode ='ONE_TIME_PWD_MAX_RESET'
			SELECT @sCurRetry = ISNULL(ResetOTPCnt,0) FROM #sApiAuthTran
			IF @sMaxRetry <= @sCurRetry
			BEGIN
				SET @pErrCode = 9023;
				SET @pErrMsg = N'因多次重設序號一次性密碼,序號已失效';
				RAISERROR (@pErrMsg, 16, 1);
			END


			IF (SELECT RecStatus FROM #sApiAuthTran) = 'F'
			BEGIN
				SET @pErrCode = 9003;
				SET @pErrMsg = N'序號失效';
				RAISERROR(@pErrMsg,16,1);	
			END

			

			--為了進一步認證請求和認證的前後信息是否一致，不一致拋異常，如果沒有傳參數的話，默認是不做處理，即用回請求的信息
			IF ISNULL(@sDialCode,'') <> '' OR ISNULL(@sTel,'') <> '' OR ISNULL(@sAgentCodeIn,'') <> '' OR ISNULL(@sAgentCodeIn_Auth,'') <> ''
			BEGIN
				IF NOT EXISTS(SELECT 1
							  FROM #sApiAuthTran 
							  WHERE (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '') AND
									(Tel = @sTel OR ISNULL(@sTel,'') = '') AND
									(AgentCodeIn = @sAgentCodeIn OR ISNULL(@sAgentCodeIn,'') = '') AND
									(AgentCodeIn_Auth = @sAgentCodeIn_Auth OR ISNULL(@sAgentCodeIn_Auth,'') = ''))
				BEGIN
					SET @pErrCode = 9004;
					SET @pErrMsg = N'請求和認證前後的信息不一致';
					RAISERROR(@pErrMsg,16,1);
                END

				--為了判斷是否鎖住
				SELECT @sAgentCodeIn_Auth = IIF(ISNULL(AgentCodeIn_Auth,'') = '',AgentCodeIn,AgentCodeIn_Auth) 
				FROM #sApiAuthTran
			END
			ELSE
			BEGIN
				SELECT @sDialCode = DialCode,
					   @sTel = Tel,
					   @sAgentCodeIn = AgentCodeIn,
					   @sAgentCodeIn_Auth = IIF(ISNULL(AgentCodeIn_Auth,'') = '',AgentCodeIn,AgentCodeIn_Auth) 
				FROM #sApiAuthTran
			END

			--Create REQUEST_CHECKING Log
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					   @sRequestID AS RefRowID,
					   'REQUEST_CHECKING' AS ProcessID,
					   @sCurDateTime AS StartDateTime,
					   @sQueryStr AS QueryStr,
					   'I' AS RecordState
				FOR JSON PATH
			);			  

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                           @pJson = @sApiAuthTranDtl_Json,                 -- nvarchar(max)
			                           @pMainCompNo = @pMainCompNo,             -- int
			                           @pReturnResultSet = 'N',       -- char(1)
			                           @pErrCode = @pErrCode OUTPUT, -- int
			                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			IF @pErrCode = 0 AND EXISTS(SELECT 1 FROM #sApiAuthTranDtl WHERE ProcessID = 'RESPONSE_SUCCESS')
			BEGIN
				SET @pErrCode = 9005;
				SET @pErrMsg = N'序號已成功'
			END

			IF @pErrCode = 0 AND (SELECT TOP 1 DATEDIFF(SECOND,StartDateTime,@sCurDateTime) FROM #sApiAuthTranDtl WHERE ProcessID = 'REQUEST') > @sTimeOut_Limit
			BEGIN
				SET @pErrCode = 9006;
				SET @pErrMsg = N'序號過期'
			END

			IF @pErrCode = 0 AND @sOTPFailCnt_ByRequest >= @sOTPMaxRetry_Limit
			BEGIN
				SET @pErrCode = 9007;
				SET @pErrMsg = N'一次性密碼驗證失敗已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@sOTPMAXRETRY_LIMIT) + N' 次';
			END

			IF @pErrCode = 0 AND @sIVRFailCnt_ByRequest >= @sIVRMaxRetry_Limit
			BEGIN
				SET @pErrCode = 9008;
				SET @pErrMsg = N'IVR密碼驗證失敗已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@sIVRMaxRetry_Limit) + N' 次';
			END

			--Account Lock
			IF @pErrCode = 0 AND EXISTS(SELECT 1 
										FROM dbo.FinanceAppsApiAuthTranDtl aatd
										INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
										WHERE aatd.StartDateTime >= DATEADD(MINUTE,@sFailLockTime * -1,@sCurDateTime) AND
											  aatd.ProcessID = 'ACCOUNT_LOCK' AND
											  (
												 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
												 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
												 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
                                                 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
											  )
										)
			BEGIN
				SET @pErrCode = 9009;
				SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
			END

			--IVR Account Lock------------------------------
			DECLARE @sFreeAgentLock DATETIME2(7)
			SELECT TOP 1 @sFreeAgentLock = aatd.StartDateTime
			FROM dbo.FinanceAppsApiAuthTranDtl aatd
			INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID 
			WHERE (
					 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
					 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
					 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
					 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
				  ) AND
				  aatd.ProcessID = 'FREE_ACCOUNT_LOCK'
			ORDER BY aatd.StartDateTime DESC

			SET @sFreeAgentLock = ISNULL(@sFreeAgentLock,'1900-01-01')

			IF @pErrCode = 0 AND EXISTS(SELECT 1
				                        FROM dbo.FinanceAppsApiAuthTranDtl aatd 
										INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
										WHERE (
												 (aatd.StartDateTime >= DATEADD(HOUR,-1,@sCurDateTime) AND aatd.ProcessID = 'ACCOUNT_LOCK_3') OR
                                                 (aatd.StartDateTime >= DATEADD(HOUR,-2,@sCurDateTime) AND aatd.ProcessID = 'ACCOUNT_LOCK_6') OR
												 (aatd.StartDateTime >= DATEADD(HOUR,-3,@sCurDateTime) AND aatd.ProcessID = 'ACCOUNT_LOCK_9') OR
												 (aatd.StartDateTime >= DATEADD(HOUR,-4,@sCurDateTime) AND aatd.ProcessID = 'ACCOUNT_LOCK_12') OR
												 (aatd.ProcessID = 'ACCOUNT_LOCK_15')
											  ) AND
											  aatd.StartDateTime >= @sFreeAgentLock AND
											  (
												 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
												 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
												 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
                                                 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
											  )
										)
			BEGIN
				SET @pErrCode = 9010;
				SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
			END

			--Password
			IF @pErrCode = 0 AND ISNULL(@sOneTimePassword,'') = '' AND @sOneTimePassword_ByRequest <> ''
			BEGIN
				SET @sFailOrError = 'OF'
				SET @pErrCode = 9011;
				SET @pErrMsg = N'請輸入一次性密碼';
			END

			IF @pErrCode = 0 AND ISNULL(@sIVRPassword,'') = '' AND @sCheckIVR = 'Y'
			BEGIN
				SET @sFailOrError = 'IF'
				SET @pErrCode = 9012;
				SET @pErrMsg = N'請輸入IVR密碼';
			END

			IF @pErrCode = 0 AND (@sOneTimePassword <> @sOneTimePassword_ByRequest AND @sOneTimePassword <> ISNULL(@sSuperOneTimePasswordForTest,''))
			BEGIN
				SET @sFailOrError = 'OF'
				SET @pErrCode = 9013;
				SET @pErrMsg = N'一次性密碼驗證失敗';
			END

			IF @pErrCode = 0 AND NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Auth AND ma.wIVRPwd = @sIVRPassword) AND @sCheckIVR = 'Y'
			BEGIN
				SET @sFailOrError = 'IF'
				SET @pErrCode = 9014;
				SET @pErrMsg = N'IVR密碼驗證失敗';
			END

			--OneTime Password Fail
			IF @pErrCode <> 9009
			BEGIN
				;WITH cteFailCnt_Source AS (
					SELECT TOP (@sMaxFailCnt) aatd.ProcessID
					FROM dbo.FinanceAppsApiAuthTranDtl aatd
					INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
					WHERE aatd.StartDateTime >= DATEADD(MINUTE,@sFailInTime * -1,@sCurDateTime) AND
						  aatd.ProcessID IN ('RESPONSE_FAIL', 'RESPONSE_CHECKING_PASS') AND
						  (
							 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
							 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
							 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
							 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
						  )
					ORDER BY aatd.StartDateTime DESC
				),cteFailCnt AS(
					SELECT cfcs.ProcessID,COUNT(1) AS Cnt
					FROM cteFailCnt_Source cfcs
					GROUP BY cfcs.ProcessID
				)

				SELECT @sFailCnt_ByAgent = cfc.Cnt
				FROM cteFailCnt cfc
				WHERE cfc.ProcessID = 'RESPONSE_FAIL'

				IF @sFailCnt_ByAgent >= @sMaxFailCnt
				BEGIN
					SET @sProcessID = 'ACCOUNT_LOCK';
					SET @pErrCode = 9009;
					SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
				END
			END

			--IVR Fail
			IF @pErrCode <> 9009
			BEGIN
				DECLARE @sLastSuccess DATETIME2(7), 
					    @sFailCnt_ByAgent_IVR INT = 0

				SELECT aatd.StartDateTime
				INTO #sApiAuthTranDtl_LastSuccess
				FROM dbo.FinanceAppsApiAuthTranDtl aatd
				INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
				WHERE (aatd.ProcessID = 'RESPONSE_CHECKING_PASS' OR aatd.ProcessID LIKE N'ACCOUNT_LOCK_%') AND
					  (
						 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
						 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
						 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
						 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
					  )

				SELECT TOP 1 @sLastSuccess = aatdls.StartDateTime
				FROM #sApiAuthTranDtl_LastSuccess aatdls
				ORDER BY aatdls.StartDateTime DESC

				SET @sLastSuccess = ISNULL(@sLastSuccess,'2010-01-01');

				;WITH cteFailCnt_Source AS (
					SELECT TOP (@sMaxFailCnt) aatd.ProcessID
					FROM dbo.FinanceAppsApiAuthTranDtl aatd
					INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
					WHERE aatd.StartDateTime >= @sLastSuccess AND
						  aatd.ProcessID = 'RESPONSE_FAIL_IVR' AND
						  (
						     --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
							 (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
							 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
							 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
						  )
					ORDER BY aatd.StartDateTime DESC
				),cteFailCnt AS(
					SELECT cfcs.ProcessID, COUNT(1) AS Cnt
					FROM cteFailCnt_Source cfcs
					GROUP BY cfcs.ProcessID
				)

				SELECT @sFailCnt_ByAgent_IVR = ISNULL(cfc.Cnt,0)
				FROM cteFailCnt cfc
				WHERE cfc.ProcessID = 'RESPONSE_FAIL_IVR'

				IF @sFailCnt_ByAgent_IVR IN (3,6,9,12,15)
				BEGIN
					SET @sProcessID = 'ACCOUNT_LOCK_' + CONVERT(VARCHAR(2),@sFailCnt_ByAgent_IVR)
					SET @pErrCode = 9010
					SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
				END
			END

			IF @pErrCode <> 0
			BEGIN
				SET @sProcessID = CASE WHEN @sProcessID like 'ACCOUNT_LOCK%' THEN @sProcessID ELSE CASE WHEN @sFailOrError = 'OF' THEN 'RESPONSE_FAIL' WHEN @sFailOrError = 'IF' THEN 'RESPONSE_FAIL_IVR' ELSE 'RESPONSE_ERROR' END END 
				SET @sQueryStr = CONCAT('@pErrCode:',@pErrCode,',@pErrMsg:',@pErrMsg);
			END

			
		END

		--Insert Data
		BEGIN
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					   @sRequestID AS RefRowID,
					   @sProcessID AS ProcessID,
					   DATEADD(MICROSECOND,1,@sCurDateTime) AS StartDateTime,
					   @sQueryStr AS QueryStr,
					   'I' AS RecordState
				FOR JSON PATH
			);			  

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                           @pJson = @sApiAuthTranDtl_Json,                 -- nvarchar(max)
			                           @pMainCompNo = @pMainCompNo,             -- int
			                           @pReturnResultSet = 'N',       -- char(1)
			                           @pErrCode = @sExecErrCode OUTPUT, -- int
			                           @pErrMsg = @sExecErrMsg OUTPUT    -- nvarchar(200)
			
			IF (@sExecErrCode <> 0)
			BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END

			SET @sApiAuthTran_Json = (
				SELECT saat.RowID,
					   saat.RecType,
					   saat.ProcessType,
					   saat.AgentCodeIn,
					   saat.DialCode,
					   saat.Tel,
					   saat.AgentCodeIn_Auth,
					   saat.CrtTimestamp,
					   saat.ReferGuid,
					   saat.UUID,
					   saat.OneTimePassword,
					   saat.PasswordType,
					   RecStatus = CASE WHEN  @sProcessID LIKE 'ACCOUNT_LOCK%' THEN 'F'
										WHEN @pErrCode <> 0 AND @sFailOrError = 'OF' AND @sOTPFailCnt_ByRequest + 1 >= @sOTPMaxRetry_Limit THEN 'F'
										WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @sIVRMaxRetry_Limit THEN 'F' 
										WHEN @pErrCode <> 0 AND @sFailOrError = 'E' THEN 'F' 
									ELSE saat.RecStatus END,
					   FailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'OF' THEN @sOTPFailCnt_ByRequest + 1 ELSE saat.FailCnt END,
					   SysFailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'E' THEN @sSysFailCnt_ByRequest + 1 ELSE saat.SysFailCnt END,
					   saat.ResetOTPCnt,
					   IVRFailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' THEN @sIVRFailCnt_ByRequest + 1 ELSE saat.IVRFailCnt END ,
					   RecordState = 'U'
				FROM #sApiAuthTran saat
				FOR JSON PATH
			);

			EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                        @pJson = @sApiAuthTran_Json,                 -- nvarchar(max)
			                        @pMainCompNo = @pMainCompNo,             -- int
			                        @pReturnResultSet = 'N',       -- char(1)
			                        @pErrCode = @sExecErrCode OUTPUT, -- int
			                        @pErrMsg = @sExecErrMsg OUTPUT    -- nvarchar(200)
			
			IF (@sExecErrCode <> 0)
			BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END

			----------------------------------------------------------------------------------------------------
			SELECT @pErrCode = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @sIVRMaxRetry_Limit THEN '99999'
									ELSE @pErrCode END,
				   @pErrMsg = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @sIVRMaxRetry_Limit THEN N'IVR密碼驗證失敗'
							  ELSE @pErrMsg END
			FROM dbo.FinanceAppsApiAuthTran eaat 
			WHERE eaat.RowID = @sRequestID AND 
				  eaat.RecStatus <> 'O'
			----------------------------------------------------------------------------------------------------
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN
			IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log	
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

				--Log Json SP Param  ***s***
				EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
            END;
        ELSE
            THROW;             			
                              
    END CATCH;

    IF OBJECT_ID('tempdb..#sBaseDataSet_FINANCEAPPS_SetVerifyAllPass') IS NOT NULL
        DROP TABLE #sBaseDataSet_FINANCEAPPS_SetVerifyAllPass;
	IF OBJECT_ID('tempdb..#sDataSet_FINANCEAPPS_SetVerifyAllPass') IS NOT NULL
		DROP TABLE #sDataSet_FINANCEAPPS_SetVerifyAllPass;
	IF OBJECT_ID('tempdb..#sApiAuthTran') IS NOT NULL
		DROP TABLE #sApiAuthTran;
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl;
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl_LastSuccess') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl_LastSuccess;
		
END;

GO
