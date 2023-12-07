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
		N'{"TestMode":0,"NonceToken":"","LastUpdDT":"2020-11-12T03:48:42.3277201Z"}',
		N'{"LicenseKey":"2AF5A105-84B9-4669-BD5E-8961DD623586",
		   "RecType":"SFAPPS",
		   "ProcessType":"APPS_TEL_FIRST_LOGIN",
		   "AppsId":"30DAEE0D-9176-4FFD-8054-1ABD3EE50046",
		   "DialCode":"853",
		   "Tel":"62352001",
		   "AgentCodeIn":null,
		   "AgentCodeIn_Auth":null,
		   "RequestID":99000000011088,
		   "OneTimePassword":"123456",
		   "IVRPassword":"",
		   "QueryStr":"{\"licenseKey\":\"2AF5A105-84B9-4669-BD5E-8961DD623586\",\"sysSource\":\"SFAPPS\",\"sysFunction\":\"APPS_TEL_FIRST_LOGIN\",\"appsId\":\"30DAEE0D-9176-4FFD-8054-1ABD3EE50046\",\"dialCode\":\"853\",\"tel\":\"62352001\",\"agentCodeIn\":null,\"agentCodeInAuth\":null,\"requestId\":99000000011088,\"appsPassword\":\"12321\",\"oneTimePassword\":\"123456\",\"ivrPassword\":null,\"newIvrPassword\":null,\"appsPrivatePassword\":null,\"newAppsPrivatePassword\":null,\"deviceName\":null,\"deviceType\":null,\"actionType\":null,\"oldAppsPassword\":null,\"newAppsPassword\":null}',
		99,'MACAU', @pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

	*/
	  @pBaseJson   NVARCHAR(MAX), --TestMode, NonceToken & LastUpdDT
      @pJson       NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  
	  @pAppType    VARCHAR(20),  --2021 Add AppType -kim 
      @pErrCode    INT = 0 OUTPUT ,
      @pErrMsg     NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
    DECLARE @sBeginTranCount	INT = 0 ,          
			@sNow		        DATETIME2 = dbo.fnUTC8Now(),

			@sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken		VARCHAR(64) = '',			 
			@sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid

			@sLicenseKey        VARCHAR(100), 
			@sRecType           VARCHAR(10), 
			@sProcessType       VARCHAR(50), 
			@sAppsId            VARCHAR(80), 
			@sDialCode          VARCHAR(5), 
			@sTel               VARCHAR(20), 
			@sAgentCodeIn       VARCHAR(14),
			@sAgentCodeIn_Auth  VARCHAR(14),
			@sRequestID         BIGINT,
			@sOneTimePassword   VARCHAR(10),
			@sIVRPassword       VARCHAR(64),
			@sQueryStr          NVARCHAR(MAX),

			@sProcessID         VARCHAR(50) = 'RESPONSE_CHECKING_PASS',
			@sExecErrCode       INT = 0,
			@sExecErrMsg        NVARCHAR(500) = ''

	
	DECLARE @sIVRProcessType TABLE (
		ProcessType varchar(50)
	)
	INSERT @sIVRProcessType (ProcessType) 
	SELECT                   [value] FROM string_split('SET_TELEBETTRAN_FUND_CONFIRM,IVR_PARTIAL,IVR_VERIFY,IVR_CHANGE,SET_TRANSFER_CENTRE,SET_AGENT_AUTH,SET_PIT_REQUEST,SET_PIT_REQUEST_NON_CHECKIN,RESET_PRIVATE_PASSWORD,SET_AGENT_PRIVATE_PERM,SET_PRIVATE_PASSWORD,UPDATE_AGENT_AUTH', ',')

    SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
    SET @pErrMsg = '';

	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY
		--sp log
		DECLARE @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @sSpName, @pBaseJson, @pJson, @pErrCode, @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT	

		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		SELECT TOP (1) 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode   INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT  DATETIME2(7)
		) ds

		SELECT TOP (1) 
			@sLicenseKey = ISNULL(ds.LicenseKey,''),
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
		FROM OPENJSON(@pJson) 		
		WITH (
			LicenseKey       VARCHAR(100), 
			RecType          VARCHAR(10), 
			ProcessType      VARCHAR(50), 
			AppsId           VARCHAR(80), 
			DialCode         VARCHAR(5), 
			Tel              VARCHAR(20), 
			AgentCodeIn      VARCHAR(14), 
			AgentCodeIn_Auth VARCHAR(14), 
			RequestID        BIGINT,
			OneTimePassword  VARCHAR(10),
			IVRPassword      VARCHAR(64),
			QueryStr         NVARCHAR(MAX)
		) ds
		IF @@ROWCOUNT = 0  OR ISNULL(@sLicenseKey, '') = '' OR ISNULL(@sRecType, '') = '' OR ISNULL(@sProcessType, '') = '' OR ISNULL(@sRequestID, 0) = 0 BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR (@pErrMsg, 16, 1);
		END
		
		--load config
		DECLARE @sCheckIVR                    VARCHAR(1) = 'N', 
				@sFailOrError                 VARCHAR(2) = 'E', -- E = Error | IF = IVR Fail | OF = OneTime Password Fail
											      
				@sRecTypeLicenseKey           VARCHAR(100),
											      
				@sTimeOut_LimitKey            VARCHAR(50),  
											      
				@sTimeOut_Limit               INT = 0,
				@sOTPMaxFailCnt               INT = 5,
				@sOTPFailInTime               INT = 30,   --一次性密碼允許失敗的時間範圍
				@sOTPFailLockTime             INT = 30,   --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，鎖住的時間(分鐘)
				@sOTPResetLockTime            INT = 30,   --一次性密碼在設定的時間(分鐘)範圍內由於多次重發，鎖住的時間(分鐘)
				@sIVRFailFirstLockTime        INT = 60,   --IVR密碼連續錯誤輸入3次後, 鎖住的時間(分鐘)
				@sIVRFailSecondLockTime       INT = 120,  --IVR密碼連續錯誤輸入6次後, 鎖住的時間(分鐘)
				@sIVRFailOtherLockTime        INT = 1440, --IVR密碼連續錯誤輸入6次以上及為3的倍數後, 鎖住的時間(分鐘)

				@sOneTimePassword_ByRequest   VARCHAR(10),
				@sOTPFailCnt_ByRequest        INT = 0,
				@sIVRFailCnt_ByRequest        INT = 0,
				@sSysFailCnt_ByRequest        INT = 0,
				@sFailCnt_ByAgent             INT = 0,
				@sFailCnt_ByAgent_IVR         INT = 0,

				@sSuperOneTimePasswordForTest VARCHAR(10), --Super Password Only For Test
				--@sPasswordType                VARCHAR(10) = '',

				@sApiAuthTran_Json            NVARCHAR(MAX),
				@sApiAuthTranDtl_Json         NVARCHAR(MAX)

		SET @sRecTypeLicenseKey = CASE WHEN @sRecType = 'SFAPPS' THEN 'FINANCEAPPS_API_LICENSE_KEY'
									   WHEN @sRecType = 'PBX_API' AND @sProcessType = 'APPS_FORGOT_PASSWORD' THEN 'FINANCEAPPS_API_LICENSE_KEY' -- use FINANCEAPPS_API_LICENSE_KEY as APPS_FORGOT_PASSWORD in this stage is called from SF Apps
									   ELSE 'ERR_NOT_SUPPORT'
								  END;

		IF NOT EXISTS(SELECT 1 FROM dbo.SysTable WHERE ItemCode = @sRecTypeLicenseKey AND ItemValue = @sLicenseKey) BEGIN
			SET @pErrCode = 8001;
			SET @pErrMsg = 'ERR_LICENSE_KEY_NOT_FOUND';
			RAISERROR (@pErrMsg, 16, 1);				
		END

		IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wStatus IN ('A', 'I'))  AND ISNULL(@sAgentCodeIn,'') <> '' 
		BEGIN
			SET @pErrCode = 6000;
			SET @pErrMsg = 'ERR_ACCOUNT_NOT_FOUND';
			RAISERROR(@pErrMsg, 16, 1);		
		END

		-- select related records into temp table 
		SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @sRequestID 
		SELECT * INTO #sApiAuthTranDtl FROM dbo.FinanceAppsApiAuthTranDtl WHERE RefRowID = @sRequestID
																		   

		SELECT @sCheckIVR = IIF(RecType = 'SFAPPS' AND ProcessType IN (SELECT ProcessType FROM @sIVRProcessType), 'Y', 'N'),
			   @sTimeOut_LimitKey = CASE WHEN ProcessType IN ('BO_TEMP_AGENT_PW', 'BO_RESET_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
                                         WHEN RecType = 'PBX_API' AND ProcessType IN ('APPS_FORGOT_PASSWORD') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為180s
				                         WHEN RecType = 'SFAPPS' AND ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD', 'FIRST_LOGIN_RESET_PW') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為120s
				                         ELSE 'ONE_TIME_PWD_TIMEOUT' END, --正常一次性密碼的有效時間是300s
			   @sOneTimePassword_ByRequest = OneTimePassword, 
			   @sOTPFailCnt_ByRequest = FailCnt, 
			   @sIVRFailCnt_ByRequest = IVRFailCnt,
			   @sSysFailCnt_ByRequest = SysFailCnt
		FROM #sApiAuthTran

		SET @sTimeOut_LimitKey = ISNULL(@sTimeOut_LimitKey, 'ONE_TIME_PWD_TIMEOUT')
		SELECT @sTimeOut_Limit = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sTimeOut_LimitKey
		SELECT @sOTPMaxFailCnt = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_MAX_CONTINUE_FAIL'
		SELECT @sOTPFailInTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_IN_TIME'
		SELECT @sOTPFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
		SELECT @sOTPResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'
		SELECT @sIVRFailFirstLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_FIRST_LOCK_TIME'
		SELECT @sIVRFailSecondLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_SECOND_LOCK_TIME'
		SELECT @sIVRFailOtherLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_OTHER_LOCK_TIME'

		SELECT @sSuperOneTimePasswordForTest = ItemValue FROM dbo.SysTable WHERE ItemCode = 'SUPER_ONE_TIME_PWD_FOR_TEST'

		--Check Error
		BEGIN
			
			IF NOT EXISTS(SELECT 1 FROM #sApiAuthTran) BEGIN
				SET @pErrCode = 9001;
				SET @pErrMsg = N'找不到序號';
				RAISERROR (@pErrMsg, 16, 1);	
			END

			IF NOT EXISTS(SELECT 1 FROM #sApiAuthTran WHERE RecType = @sRecType AND ProcessType = @sProcessType) BEGIN
				SET @pErrCode = 9002;
				SET @pErrMsg = N'類型與序號不符';
				RAISERROR (@pErrMsg, 16, 1);	
			END
			
			IF EXISTS(SELECT 1 FROM #sApiAuthTranDtl WHERE ProcessID = 'RESPONSE_SUCCESS') BEGIN
				SET @pErrCode = 9005;
				SET @pErrMsg = N'序號已成功'
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF (SELECT TOP 1 DATEDIFF(SECOND,StartDateTime,@sNow) FROM #sApiAuthTranDtl WHERE ProcessID = 'REQUEST') > @sTimeOut_Limit BEGIN
				SET @pErrCode = 9006;
				SET @pErrMsg = N'序號過期'
				RAISERROR (@pErrMsg, 16, 1);
			END
			
			IF EXISTS(SELECT 1 FROM #sApiAuthTran WHERE RecStatus = 'F') BEGIN
				SET @pErrCode = 9003;
				SET @pErrMsg = N'序號失效'
				RAISERROR (@pErrMsg, 16, 1);
			END

			--為了進一步認證請求和認證的前後信息是否一致，不一致拋異常，如果沒有傳參數的話，默認是不做處理，即用回請求的信息
			IF ISNULL(@sDialCode,'') <> '' OR ISNULL(@sTel,'') <> '' OR ISNULL(@sAgentCodeIn,'') <> '' OR ISNULL(@sAgentCodeIn_Auth,'') <> '' BEGIN
				IF NOT EXISTS(SELECT 1
							  FROM #sApiAuthTran 
							  WHERE (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '') AND
									(Tel = @sTel OR ISNULL(@sTel,'') = '') AND
									(AgentCodeIn = @sAgentCodeIn OR ISNULL(@sAgentCodeIn,'') = '') AND
									(AgentCodeIn_Auth = @sAgentCodeIn_Auth OR ISNULL(@sAgentCodeIn_Auth,'') = ''))
				BEGIN
					SET @pErrCode = 9004;
					SET @pErrMsg = N'請求和認證前後的信息不一致';
					RAISERROR (@pErrMsg, 16, 1);
                END

				--為了判斷是否鎖住
				SELECT @sAgentCodeIn_Auth = IIF(ISNULL(AgentCodeIn_Auth,'') = '', AgentCodeIn, AgentCodeIn_Auth) 
				FROM #sApiAuthTran
			END
			ELSE BEGIN
				SELECT @sDialCode = DialCode,
					   @sTel = Tel,
					   @sAgentCodeIn = AgentCodeIn,
					   @sAgentCodeIn_Auth = IIF(ISNULL(AgentCodeIn_Auth,'') = '',AgentCodeIn, AgentCodeIn_Auth) 
				FROM #sApiAuthTran
			END
						
			-- select last active record of each kind of lock
			SELECT
				aat.RowID,
				aat.ProcessType,  
				aatd.ProcessID,
				aat.CrtTimestamp,
				aatd.StartDateTime,
				ROW_NUMBER() OVER (
					PARTITION BY CASE WHEN aatd.ProcessID LIKE 'IVR_LOCK%' THEN 'IVR_LOCK' ELSE aatd.ProcessID END
					ORDER BY aatd.StartDateTime DESC
				) AS rn
			INTO #sTelLocks
			FROM [dbo].[FinanceAppsApiAuthTran] aat
			INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID --AND aat.RecStatus <> 'C'
			LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
			WHERE (
						-- 戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
						(aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
				      	(aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
						(aatd.ProcessID = 'OTP_LOCK' OR aatd.ProcessID = 'OTP_RESET_LOCK') --IVR才check AgentCodeIn
				  ) AND 
				  aat.AppType = @pAppType AND --2021 Add AppType -kim 
				  (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '') AND 
				  aatd.ProcessID LIKE '%LOCK%' AND aatd.ProcessID NOT LIKE 'FREE_%_LOCK' AND 
				  unlockinfo.StartDateTime IS NULL AND (
					(aatd.StartDateTime >= DATEADD(MINUTE, @sOTPFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
					(aatd.StartDateTime >= DATEADD(MINUTE, @sOTPResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK') OR
					(
						((aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailFirstLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
						(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
						(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6'))) 
						AND @sCheckIVR = 'Y') 
					)
			
			-- 賬戶已被鎖定, 請稍後再試, 將於XX:XX:XX後解鎖 (OTP_LOCK/IVR_LOCK) , 一次性密碼請求過於頻繁，請XXX秒後重試 (OTP_RESET_LOCK)
			DECLARE @sLastLockTime DATETIME2(7), 
			        @sLockType VARCHAR(50),
					@sLockTime INT
			SELECT TOP (1) @sLastLockTime = StartDateTime, @sLockType = ProcessID FROM #sTelLocks ORDER BY StartDateTime DESC
			IF @sLastLockTime IS NOT NULL BEGIN
				SET @sLockTime = CASE WHEN @sLockType = 'OTP_LOCK' THEN @sOTPFailLockTime
									  WHEN @sLockType = 'OTP_RESET_LOCK' THEN @sOTPResetLockTime
									  WHEN @sLockType = 'IVR_LOCK_3' THEN @sIVRFailFirstLockTime
				                      WHEN @sLockType = 'IVR_LOCK_6' THEN @sIVRFailSecondLockTime
						              ELSE @sIVRFailOtherLockTime END
				SET @pErrCode = CASE WHEN @sLockType = 'OTP_RESET_LOCK' THEN 9043 ELSE 9044 END;
				SET @pErrMsg = CONVERT(VARCHAR(5), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sLockTime, @sLastLockTime)));
				RAISERROR (@pErrMsg, 16, 1);
			END 

			-- Create REQUEST_CHECKING Log
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					   @sRequestID AS RefRowID,
					   'REQUEST_CHECKING' AS ProcessID,
					   @sNow AS StartDateTime,
					   @sQueryStr AS QueryStr,
					   'I' AS RecordState
				FOR JSON PATH
			);			  

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @pBaseJson,         -- nvarchar(max)
			                                      @pJson = @sApiAuthTranDtl_Json,  -- nvarchar(max)
			                                      @pMainCompNo = @pMainCompNo,     -- int
			                                      @pReturnResultSet = 'N',         -- char(1)
			                                      @pErrCode = @pErrCode OUTPUT,    -- int
			                                      @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
			IF (@pErrCode <> 0)	BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--IF @pErrCode = 0 AND @sOTPFailCnt_ByRequest >= @sOTPMaxFailCnt
			--BEGIN
			--	SET @pErrCode = 9007;
			--	SET @pErrMsg = N'一次性密碼驗證失敗已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@sOTPMAXRETRY_LIMIT) + N' 次';
			--END

			-- Check password 
			IF @pErrCode = 0 AND ISNULL(@sOneTimePassword,'') = '' AND @sOneTimePassword_ByRequest <> '' BEGIN
				SET @sFailOrError = 'OF' -- OTP Fail
				SET @pErrCode = 9011;
				SET @pErrMsg = N'請輸入一次性密碼';
			END

			IF @pErrCode = 0 AND (@sOneTimePassword <> @sOneTimePassword_ByRequest AND (@sOneTimePassword <> CASE WHEN EXISTS(SELECT 1 FROM dbo.SysTable WHERE ItemCode = 'IS_ENABLE_SUPER_ONE_TIME_PWD') THEN @sSuperOneTimePasswordForTest ELSE '' END)) BEGIN
				SET @sFailOrError = 'OF' -- OTP Fail
				SET @pErrCode = 9013;
				SET @pErrMsg = N'一次性密碼驗證失敗';
			END

			IF @pErrCode = 0 AND ISNULL(@sIVRPassword,'') = '' AND @sCheckIVR = 'Y'	BEGIN
				SET @sFailOrError = 'IF' -- IVR Fail
				SET @pErrCode = 9012;
				SET @pErrMsg = N'請輸入IVR密碼';
			END

			IF @pErrCode = 0 AND NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Auth AND ma.wIVRPwd = @sIVRPassword) AND @sCheckIVR = 'Y' BEGIN
				SET @sFailOrError = 'IF' -- IVR Fail
				SET @pErrCode = 9014;
				SET @pErrMsg = N'IVR密碼驗證失敗';
			END

			-- If OTP failed, check if need to be locked
			IF @sFailOrError = 'OF' AND @pErrCode NOT IN (9009) BEGIN -- 9009 = OTP Lock
				-- check if continuous failed 5 times
				;WITH cteFailCnt_Source AS (
					SELECT TOP (6) aatd.ProcessID
					FROM dbo.FinanceAppsApiAuthTranDtl aatd
					INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
					WHERE 
						  aat.AppType = @pAppType AND --2021 Add AppType -kim 
						  aatd.StartDateTime >= DATEADD(MINUTE, @sOTPFailInTime * -1,@sNow) AND
						  aatd.ProcessID IN ('RESPONSE_FAIL', 'RESPONSE_CHECKING_PASS', 'FREE_OTP_LOCK') AND
						  aat.RecType = 'SFAPPS' AND 
						  (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '')
					ORDER BY aatd.StartDateTime DESC
				), cteFailCnt AS(
					SELECT cfcs.ProcessID, COUNT(1) AS Cnt
					FROM cteFailCnt_Source cfcs
					GROUP BY cfcs.ProcessID
				)

				SELECT @sFailCnt_ByAgent = cfc.Cnt
				FROM cteFailCnt cfc
				WHERE cfc.ProcessID = 'RESPONSE_FAIL'

				IF @sOTPMaxFailCnt < @sFailCnt_ByAgent BEGIN
					SET @sProcessID = 'OTP_LOCK';
					SET @pErrCode = 9009;
					SET @pErrMsg = N'一次性動態密碼失敗並超出重試限制 (5次), 請於10分鐘後重試';
				END
			END

			--  If IVR failed, check if need to be locked
			IF @sFailOrError = 'IF' AND @pErrCode NOT IN (9010) BEGIN -- 9010 = IVR Lock
				DECLARE @sLastSuccess DATETIME2(7) 
				DECLARE @sLastLockProcessID VARCHAR(30)

				SELECT TOP (1) 
					@sLastSuccess = aatd.StartDateTime,
					@sLastLockProcessID = aatd.ProcessID
				FROM dbo.FinanceAppsApiAuthTranDtl aatd
				INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
				WHERE (
						aatd.ProcessID = 'RESPONSE_CHECKING_PASS' OR 
				        aatd.ProcessID = 'FREE_IVR_LOCK' OR
						((aatd.StartDateTime < DATEADD(MINUTE, @sIVRFailFirstLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
						(aatd.StartDateTime < DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
						(aatd.StartDateTime < DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6')))
				      ) AND

					  aat.AppType = @pAppType AND--2021 Add AppType -kim 

					  --只係CHECK IVR 相關的 DATA
					  IIF(aat.RecType = 'SFAPPS' AND aat.ProcessType IN (SELECT ProcessType FROM @sIVRProcessType), 'Y', 'N') = 'Y' AND 
					  (
						 --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
						 ((aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
						 (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '')) AND
						 (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '')
					  ) 
				ORDER BY aatd.StartDateTime DESC
				SET @sLastSuccess = ISNULL(@sLastSuccess,'');

				SELECT 
					@sFailCnt_ByAgent_IVR = COUNT(1)
				FROM dbo.FinanceAppsApiAuthTranDtl aatd
				INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
				WHERE aatd.StartDateTime >= @sLastSuccess AND
					  aat.AppType = @pAppType AND --2021 Add AppType -kim 
					  aatd.ProcessID = 'RESPONSE_FAIL_IVR' AND
					  (
					  	  --戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
					  	  (aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
					  	  (aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR
					  	  (aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' AND ISNULL(@sAgentCodeIn_Auth,'') = '')
					  )
					  
				SET @sFailCnt_ByAgent_IVR += 1
				IF @sLastLockProcessID LIKE 'IVR_LOCK_%' BEGIN
					SET @sFailCnt_ByAgent_IVR += CONVERT(INT, REPLACE(@sLastLockProcessID, 'IVR_LOCK_', ''))
				END
				
				IF @sFailCnt_ByAgent_IVR > 0 AND @sFailCnt_ByAgent_IVR % 3 = 0 
				BEGIN
					SET @sProcessID = 'IVR_LOCK_' + CONVERT(VARCHAR(2), @sFailCnt_ByAgent_IVR)
					SET @pErrCode = 9010
					SET @pErrMsg = N'交易認證密碼失敗并超出重試限制 (3次), 賬戶已被鎖定';
				END


				IF @sFailCnt_ByAgent_IVR >= 9
				BEGIN
					-----------------------------------------------------------------------
					--IVR LOCK SMS
					
					DECLARE @sSMSXML XML,
							@sSMSErrorNum INT ,
							@sSMSErrorMessage NVARCHAR(4000);

					SELECT @sSMSXML = (SELECT RowID = 0,
												CompNo = 97,
												SMSType = 'SFV2_IVR_LOCK',
												ReferRID = 0,
												UUID = '',
												JsonRequest = CONCAT(N'{"pSMSType":"SFV2_IVR_LOCK","pAgentCodeIn":"', @sAgentCodeIn, '"}'),
												JsonContent = '',
												RecStatus= 'O',
												CrtDT = @sNow,
												CrtBy = 1000000000,
												UpdBy = 1000000000,
												UpdDt = @sNow,
												Response = '',
												Priority = 1, --因為有時間限制，所以優先發
												ActionDT = @sNow
										FOR XML RAW('Record'), ROOT('DataSet'))

					--SELECT @vXML 
					EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I', 0, 0, 'N', '', @sSMSErrorNum OUTPUT, @sSMSErrorMessage OUTPUT

					IF (@sSMSErrorNum <> 0) BEGIN
						RAISERROR (@sSMSErrorMessage, 16, 1);
					END
					-----------------------------------------------------------------------
				END



			END

			-- possible errors: 9009, 9010, 9011, 9012, 9013, 9014
			IF @pErrCode <> 0 BEGIN
				SET @sProcessID = CASE WHEN @sProcessID = 'OTP_LOCK' OR @sProcessID LIKE 'IVR_LOCK_%' THEN @sProcessID
								  ELSE 
									CASE WHEN @sFailOrError = 'OF' THEN 'RESPONSE_FAIL' 
									     WHEN @sFailOrError = 'IF' THEN 'RESPONSE_FAIL_IVR' 
									     ELSE 'RESPONSE_ERROR' END 
								  END 
				SET @sQueryStr = CONCAT('@pErrCode:',@pErrCode,',@pErrMsg:',@pErrMsg);
			END

		END

		--Insert Data
		BEGIN
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					   @sRequestID AS RefRowID,
					   @sProcessID AS ProcessID,
					   DATEADD(MICROSECOND,1,@sNow) AS StartDateTime,
					   @sQueryStr AS QueryStr,
					   'I' AS RecordState
				FOR JSON PATH
			);			  

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                      @pJson = @sApiAuthTranDtl_Json,      -- nvarchar(max)
			                                      @pMainCompNo = @pMainCompNo,         -- int
			                                      @pReturnResultSet = 'N',             -- char(1)
			                                      @pErrCode = @sExecErrCode OUTPUT,    -- int
			                                      @pErrMsg = @sExecErrMsg OUTPUT       -- nvarchar(200)
			IF (@sExecErrCode <> 0) BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END

			-- update failCnt, ivrFailCnt, sysFailCnt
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
					   saat.RecStatus,
					   FailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'OF' THEN @sOTPFailCnt_ByRequest + 1 ELSE saat.FailCnt END,
					   SysFailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'E' THEN @sSysFailCnt_ByRequest + 1 ELSE saat.SysFailCnt END,
					   saat.ResetOTPCnt,
					   IVRFailCnt = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' THEN @sIVRFailCnt_ByRequest + 1 ELSE saat.IVRFailCnt END ,
					   saat.AppType, --2021 Add AppType
					   RecordState = 'U'
				FROM #sApiAuthTran saat
				FOR JSON PATH
			);

			EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                   @pJson = @sApiAuthTran_Json,         -- nvarchar(max)
			                                   @pMainCompNo = @pMainCompNo,         -- int
			                                   @pReturnResultSet = 'N',             -- char(1)
											  -- @pAppType = @pAppType, --2021 Add AppType -kim 
			                                   @pErrCode = @sExecErrCode OUTPUT,    -- int
			                                   @pErrMsg = @sExecErrMsg OUTPUT       -- nvarchar(200)
			IF (@sExecErrCode <> 0)	BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END

			----------------------------------------------------------------------------------------------------
			/* SELECT @pErrCode = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @sIVRMaxRetry_Limit THEN '99999'
									ELSE @pErrCode END,
				   @pErrMsg = CASE WHEN @pErrCode <> 0 AND @sFailOrError = 'IF' AND @sIVRFailCnt_ByRequest + 1 >= @sIVRMaxRetry_Limit THEN N'IVR密碼驗證失敗'
								   ELSE @pErrMsg END
			FROM dbo.FinanceAppsApiAuthTran eaat 
			WHERE eaat.RowID = @sRequestID AND 
				  eaat.RecStatus <> 'O'  --TOCONFIRM: currently no recStatus = 'F' */
			----------------------------------------------------------------------------------------------------
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0	BEGIN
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

	IF OBJECT_ID('tempdb..#sApiAuthTran') IS NOT NULL
		DROP TABLE #sApiAuthTran;
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl;
	IF OBJECT_ID('tempdb..#sTelLocks') IS NOT NULL
		DROP TABLE #sTelLocks;

END;


GO
