SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetRequestId]
(
	/*
		版面: OP#36912, 一次性密碼請求

		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC  [apiSet].[FinApp_SetRequestId] 
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"LicenseKey": "2AF5A105-84B9-4669-BD5E-8961DD623586",
			"RecType": "SFAPPS",
			"ProcessType": "TEL_ONETIME_LOGIN",
			"AppsId":"d1886858f3f94b44885476e84924d11509382f14",
			"DialCode":"853",
			"Tel":"12345678",
			"AgentCodeIn":null,
			"AgentCodeIn_Auth":null,
			"ReferGuid":"",
			"PasswordType":null,
			"QueryStr": "{\"licenseKey\":\"cc944270-fa49-404b-b602-1473f6e117dd\",\"sysSource\":\"SFAPPS\",\"sysFunction\":\"TEL_ONETIME_LOGIN\",\"appsId\":\"d1886858f3f94b44885476e84924d11509382f14\",\"dialCode\":\"853\",\"tel\":\"62880000\",\"agentCodeIn\":null,\"agentCodeInAuth\":null,\"guid\":null,\"verifyDigits\":null,,\"passwordType\":null}"
			}'
			,0,'Y','MACAU',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	  @pBaseJson        NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson            NVARCHAR(MAX) ,    
	  @pMainCompNo      INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
	  @pAppType         VARCHAR(20),  --2021 Add AppType -kim 
      @pErrCode         INT = 0 OUTPUT ,
      @pErrMsg          NVARCHAR(200) OUTPUT
)
AS

BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RequestId  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

    DECLARE @sBeginTranCount	INT = 0 ,          
			@sNow				DATETIME2 = dbo.fnUTC8Now(),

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
			@sReferGuid         VARCHAR(50),
			@sQueryStr          NVARCHAR(MAX),
			@sPasswordType      VARCHAR(10),

			@sRecTypeLicenseKey VARCHAR(100),
			@sOTPFailLockTime       INT, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
			@sOTPResetLockTime      INT,
			@sIVRFailFirstLockTime  INT,
			@sIVRFailSecondLockTime INT,
			@sIVRFailOtherLockTime  INT,
			@sCheckIVR              VARCHAR(1) = 'N' 

	DECLARE @sIVRProcessType TABLE (
		ProcessType varchar(50)
	)
	INSERT @sIVRProcessType (ProcessType) 
	SELECT                   [value] FROM string_split('SET_TELEBETTRAN_FUND_CONFIRM,IVR_PARTIAL,IVR_VERIFY,IVR_CHANGE,SET_TRANSFER_CENTRE,SET_AGENT_AUTH,SET_PIT_REQUEST,SET_PIT_REQUEST_NON_CHECKIN,RESET_PRIVATE_PASSWORD,SET_AGENT_PRIVATE_PERM,SET_PRIVATE_PASSWORD,UPDATE_AGENT_AUTH,IVR_PIN_VERIFY,IVR_PIN_RESET,FIRST_LOGIN_RESET_PW', ',')

    SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
    SET @pErrMsg = '';

	--DBML
	IF 1 = 0 BEGIN
		SELECT CONVERT(bigint, 0) AS RequestId	
	END

	BEGIN TRY
		--sp log
		DECLARE @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @sSpName, @pBaseJson, @pJson, @pErrCode, @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT	

		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;	

		SELECT TOP (1)
			@sTestMode = ISNULL(baseJson.TestMode, 0),
			@sNonceToken = ISNULL(baseJson.NonceToken, ''),
			@sLastUpdDT = ISNULL(baseJson.LastUpdDT, dbo.fnUTC8Now())
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7)
		) baseJson

		SELECT TOP (1)
			@sLicenseKey = ISNULL(ds.LicenseKey,''),
			@sRecType = ISNULL(ds.RecType,''),
			@sProcessType = ISNULL(ds.ProcessType,''),
			@sAppsId = ISNULL(ds.AppsId,''),
			@sDialCode = ISNULL(ds.DialCode,''),
			@sTel = ISNULL(ds.Tel,''),
			@sAgentCodeIn = ISNULL(ds.AgentCodeIn,''),
			@sAgentCodeIn_Auth = ISNULL(ds.AgentCodeIn_Auth,''),
			@sReferGuid = ISNULL(ds.ReferGuid,''),
			@sPasswordType = ISNULL(ds.PasswordType,''),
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
			ReferGuid        VARCHAR(50),
			PasswordType     VARCHAR(10),
			QueryStr         NVARCHAR(MAX)
		) ds
		IF @@ROWCOUNT = 0 OR ISNULL(@sLicenseKey,'') = '' OR ISNULL(@sRecType,'') = '' OR ISNULL(@sProcessType,'') = '' BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg, 16, 1);
		END
	
		BEGIN

			SET @sRecTypeLicenseKey = CASE WHEN @sRecType = 'SFAPPS' THEN 'FINANCEAPPS_API_LICENSE_KEY'
			                               WHEN @sRecType = 'PBX_API' THEN 'PBX_API_LICENSE_KEY'
										   ELSE 'ERR_NOT_SUPPORT'
									  END;
			
			IF NOT EXISTS(SELECT 1 FROM dbo.SysTable WHERE ItemCode = @sRecTypeLicenseKey AND ItemValue = @sLicenseKey) BEGIN
				SET @pErrCode = 8001;
				SET @pErrMsg = 'ERR_LICENSE_KEY_NOT_FOUND';
				RAISERROR(@pErrMsg, 16, 1);				
			END

			IF ISNULL(@sPasswordType, '') NOT IN ('', 'TEMP') BEGIN
				SET @pErrCode = 8022;
				SET @pErrMsg = N'ERR_PARAM_VALUE';
				RAISERROR(@pErrMsg, 16, 1);
			END

			IF @sPasswordType = 'TEMP' AND NOT(@sRecType = 'SFAPPS' AND @sProcessType IN ('TEL_ONETIME_LOGIN','TEL_FORGOT_PASSWORD')) BEGIN
				SET @pErrCode = 8026;
				SET @pErrMsg = N'ERR_CURR_ACTION_NOT_SUPPORT_TEMP_PASSWORD';
				RAISERROR(@pErrMsg, 16, 1);
			END

			--IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wStatus = 'A' AND ma.wType = 'AGENT') AND ISNULL(@sAgentCodeIn,'') <> '' BEGIN
			--	SET @pErrCode = 4004;
			--	SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			--	RAISERROR(@pErrMsg, 16, 1);		
			--END

			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wStatus IN ('A', 'I')) AND ISNULL(@sAgentCodeIn,'') <> ''
			BEGIN
				SET @pErrCode = 6000;
				SET @pErrMsg = 'ERR_ACCOUNT_NOT_FOUND';
				RAISERROR(@pErrMsg, 16, 1);		
			END

			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Auth AND ma.wStatus IN ('A', 'I') AND ma.wType = 'AUTH') AND ISNULL(@sAgentCodeIn_Auth,'') <> '' BEGIN
				SET @pErrCode = 8002;
				SET @pErrMsg = 'ERR_AUTH_NOT_FOUND';
				RAISERROR(@pErrMsg, 16, 1);		
			END

			IF (@sRecType = 'SFAPPS' AND @sProcessType IN ('BO_TEMP_AGENT_PW','BO_RESET_AGENT_PW')) OR (@sRecType = 'PBX_API' AND @sProcessType IN ('APPS_FORGOT_PASSWORD')) BEGIN
				DECLARE 
					@sTempPWDTimeout		int,
					@sLoginPWDTimeout		int
					SELECT @sTempPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
					SELECT @sLoginPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為180s
					IF EXISTS(SELECT TOP(1) * FROM [SUNERP].[dbo].[FinanceAppsApiAuthTran] faat INNER JOIN [SUNERP].[dbo].[FinanceAppsApiAuthTranDtl] aatd ON faat.RowID = aatd.RefRowID 
					WHERE faat.DialCode = @sDialCode AND faat.Tel = @sTel AND faat.RecStatus = 'O' 
					AND faat.AppType = @pAppType --2021 Add AppType -kim 
					AND ((faat.RecType = 'SFAPPS' AND faat.ProcessType IN ('BO_TEMP_AGENT_PW','BO_RESET_AGENT_PW')) OR (faat.RecType = 'PBX_API' AND faat.ProcessType IN ('APPS_FORGOT_PASSWORD')))
					AND aatd.StartDateTime > CASE WHEN faat.ProcessType = 'BO_TEMP_AGENT_PW' THEN DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow) ELSE DATEADD(SECOND, -1 * @sLoginPWDTimeout, @sNow) END ORDER BY faat.CrtTimestamp DESC)  
					BEGIN
						SET @pErrCode = 8045;
						SET @pErrMsg = 'ERR_VALID_OTP_EXIST';
						RAISERROR(@pErrMsg, 16, 1);	
					END
			END

			IF NOT EXISTS(SELECT 1
				FROM Rollsmary.dbo.mAgent ag
				INNER JOIN Rollsmary.dbo.mAgent auth ON auth.wUpLvlAgentCodeIn = ag.wAgentCodeIn
				WHERE ag.wAgentCodeIn = @sAgentCodeIn AND
					ag.wType = 'AGENT' AND 
					ag.wStatus IN ('A', 'I') AND
					auth.wAgentCodeIn = @sAgentCodeIn_Auth AND
					auth.wType = 'AUTH' AND
					auth.wStatus = 'A') AND
			        ISNULL(@sAgentCodeIn_Auth,'') <> ''
			BEGIN
				SET @pErrCode = 8003;
				SET @pErrMsg = 'ERR_NO_RELATION_BETWEEN_AGENT_AND_AUTH';
				RAISERROR(@pErrMsg, 16, 1);	
			END

			IF @sRecType = 'SFAPPS' AND @sProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD','SET_TELEBETTRAN_FUND_CONFIRM') BEGIN
				IF ISNULL(@sAppsId,'') = '' OR ISNULL(@sDialCode,'') = '' OR ISNULL(@sTel,'') = '' BEGIN
					SET @pErrCode = 1000;
					SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
					RAISERROR(@pErrMsg, 16, 1);
				END

				IF NOT EXISTS(SELECT 1 
							  FROM Rollsmary.dbo.eUsrSMSTel eust
							  INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
							  WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
									eust.wDialCode = @sDialCode AND
									eust.wTel = @sTel AND
									eust.wType IN ('AGENT','AUTH') AND
									ma.wStatus IN ('A', 'I') AND
									ma.wType IN ('AGENT','AUTH') AND
									eust.wStatus <>'T'
							  )
				BEGIN
					SET @pErrCode = 8004;
					SET @pErrMsg = N'ERR_TEL_NOT_EXISTS';
					RAISERROR(@pErrMsg, 16, 1);
				END

				IF @sProcessType = 'TEL_ONETIME_LOGIN' BEGIN
					--只要有戶口密碼設置成功後，就不可以再用一次性密碼登錄
					IF EXISTS(SELECT 1 
							  FROM dbo.FinAppLoginInfo ali
							  WHERE ali.DialCode = @sDialCode AND
									ali.Tel = @sTel AND
									ali.IsActive = 'Y'
									--ali.AppType = @pAppType --2021 Add AppType -kim 
									)
					BEGIN
						SET @pErrCode = 8010;
						SET @pErrMsg = N'ERR_TEL_EXISTS_PASSWORD_CANNOT_ONETIME_LOGIN';
						RAISERROR(@pErrMsg, 16, 1);
					END
				END
			END

			-- Check if OTP_LOCK/OTP_RESET_LOCK
			SELECT @sOTPFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
			SELECT @sOTPResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'
			SELECT @sIVRFailFirstLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_FIRST_LOCK_TIME'
			SELECT @sIVRFailSecondLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_SECOND_LOCK_TIME'
			SELECT @sIVRFailOtherLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_OTHER_LOCK_TIME'

			DECLARE @sProcessID VARCHAR(50) = '',
			        @sLastOTPLockTime DATETIME2(7),
					@sLastIVRLockTime DATETIME2(7),
					@sIVRLockTime INT

			SELECT TOP (1) 
				@sProcessID = aatd.ProcessID,
				@sLastOTPLockTime = aatd.StartDateTime
			FROM [dbo].[FinanceAppsApiAuthTran] aat
			INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
			LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
			WHERE aat.DialCode = ISNULL(@sDialCode, '') AND
				  aat.AppType = @pAppType AND--2021 Add AppType -kim 
				  aat.Tel = ISNULL(@sTel, '') AND
				  aatd.ProcessID LIKE 'OTP_%LOCK' AND 
				  unlockinfo.StartDateTime IS NULL AND (
					(aatd.StartDateTime >= DATEADD(MINUTE, @sOTPFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
					(aatd.StartDateTime >= DATEADD(MINUTE, @sOTPResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK')
				  )
			ORDER BY aatd.StartDateTime DESC
			IF @sProcessID = 'OTP_LOCK' BEGIN
				SET @pErrCode = 9044;
				SET @pErrMsg = CONVERT(VARCHAR(5), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sOTPFailLockTime, @sLastOTPLockTime))); --lock time remain, max 10 mins
				RAISERROR(@pErrMsg, 16, 1);
			END
			IF @sProcessID = 'OTP_RESET_LOCK' BEGIN
				SET @pErrCode = 9043;
				SET @pErrMsg = CONVERT(VARCHAR(5), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sOTPResetLockTime, @sLastOTPLockTime))); --lock time remain, max 10 mins
				RAISERROR(@pErrMsg, 16, 1);
			END

			SELECT @sCheckIVR = IIF(@sRecType = 'SFAPPS' AND @sProcessType IN (SELECT ProcessType FROM @sIVRProcessType), 'Y', 'N')
			IF @sCheckIVR = 'Y' BEGIN
				SELECT
					@sProcessID = aatd.ProcessID,
					@sLastIVRLockTime = aatd.StartDateTime
				FROM [dbo].[FinanceAppsApiAuthTran] aat
				INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID --AND aat.RecStatus <> 'C'
				LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
				WHERE (		
							-- 戶口，授權人，中其中一個記錄算一次， 電話特別處理(AgentCodeIn為空的時候才需要判斷)(注意：@sAgentCodeIn_Auth 如果為空的話事會用AgentCodeIn的，前面已經處理)
				      		((aat.AgentCodeIn = @sAgentCodeIn_Auth AND aat.AgentCodeIn_Auth = '' AND ISNULL(@sAgentCodeIn_Auth,'') <> '') OR 
				      		(aat.AgentCodeIn_Auth = @sAgentCodeIn_Auth AND ISNULL(@sAgentCodeIn_Auth,'') <> '')) AND
				      		(aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '')
						) AND 
						aat.AppType = @pAppType AND--2021 Add AppType -kim 	
						aatd.ProcessID LIKE 'IVR_LOCK%' AND 
						unlockinfo.StartDateTime IS NULL AND (
							(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailFirstLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
							(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
							(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6'))
						)
				ORDER BY aatd.StartDateTime DESC
				IF @sProcessID <> '' BEGIN
					SET @sIVRLockTime = CASE WHEN @sProcessID = 'IVR_LOCK_3' THEN @sIVRFailFirstLockTime
											 WHEN @sProcessID = 'IVR_LOCK_6' THEN @sIVRFailSecondLockTime
											 ELSE @sIVRFailOtherLockTime END
					SET @pErrCode = 9044;
					SET @pErrMsg = CONVERT(VARCHAR(5), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sIVRLockTime, @sLastIVRLockTime)));
					RAISERROR(@pErrMsg, 16, 1);
				END
			END 

		END

		--Generate One Time Password
		BEGIN
			DECLARE @sPwd VARCHAR(6) = '',
				    @sRandom INT,			
					@sMinNo INT,
					@sMaxNo INT;

			IF @sDialCode = '853' AND @sTel = '44444440' BEGIN
				SET @sPwd = '444444'
			END
			ELSE BEGIN
				SET @sMinNo = 100000 ---- The lowest random number
				SET @sMaxNo = 999999 ---- The highest random number
				SELECT @sRandom = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)

				SET @sPwd = CAST(@sRandom AS VARCHAR)
			END
		END
		
		--Insert Data
		DECLARE @sApiAuthTran_Json NVARCHAR(MAX)

		--Disable previous request by update recStatus to 'F'
		SET @sApiAuthTran_Json = (
			SELECT         RowID,
					        RecType,
					        ProcessType,
					        AgentCodeIn,
					        DialCode,
					        Tel,
					        AgentCodeIn_Auth,
					        CrtTimestamp,
					        ReferGuid,
					        UUID,
					        OneTimePassword,
					        PasswordType,
					        'F' AS RecStatus,
					        FailCnt,
					        SysFailCnt,
					        ResetOTPCnt,
					        IVRFailCnt,
							aat.AppType,
					        'U' AS RecordState
			FROM dbo.FinanceAppsApiAuthTran aat
			WHERE aat.AgentCodeIn = ISNULL(@sAgentCodeIn,'') AND
					aat.DialCode = ISNULL(@sDialCode,'') AND
					aat.Tel = ISNULL(@sTel,'') AND 
					aat.AgentCodeIn_Auth = ISNULL(@sAgentCodeIn_Auth,'') AND
				    aat.RecStatus = 'O' AND
					aat.AppType = @pAppType --2021 Add AppType -kim 
			FOR JSON PATH
		);

		--Insert Data Into ApiAuthTran
		CREATE TABLE #sApiAuthTran_ReturnRowID(
			RowID  BIGINT
		)

		SET @sApiAuthTran_Json = (
			SELECT 0 AS RowID,
					@sRecType AS RecType,
					@sProcessType AS ProcessType,
					@sAgentCodeIn AS AgentCodeIn,
					@sDialCode AS DialCode,
					@sTel AS Tel,
					@sAgentCodeIn_Auth AS AgentCodeIn_Auth,
					@sNow AS CrtTimestamp,
					@sReferGuid AS ReferGuid,
					'' AS UUID,
					@sPwd AS OneTimePassword,
					@sPasswordType AS PasswordType,
					'O' AS RecStatus,
					0 AS FailCnt,
					0 AS SysFailCnt,
					0 AS ResetOTPCnt,
					0 AS IVRFailCnt,
					@pAppType AS AppType, --2021 Add AppType -kim 
					'I' AS RecordState
			FOR JSON PATH
		);

		INSERT INTO #sApiAuthTran_ReturnRowID
		(
			RowID
		)
		EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @pBaseJson,      -- nvarchar(max)
			                                @pJson = @sApiAuthTran_Json,  -- nvarchar(max)
			                                @pMainCompNo = @pMainCompNo,  -- int
			                                @pReturnResultSet = 'Y',      -- char(1)
											--@pAppType = @pAppType,		  -- varchar(20) --2021 Add AppType -kim 
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF (@pErrCode <> 0) BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	
		
		--Insert Data Into ApiAuthTranDtl
		DECLARE @sApiAuthTranRowID    BIGINT,
				@sApiAuthTranDtl_Json NVARCHAR(MAX)
		
		SELECT TOP(1) @sApiAuthTranRowID = RowID FROM #sApiAuthTran_ReturnRowID

		IF ISNULL(@sApiAuthTranRowID, 0) = 0 BEGIN
			SET @pErrCode = 8006
			SET @pErrMsg = N'ERR_FAIL_TO_GEN_REQUESTID'
			RAISERROR (@pErrMsg, 16, 1);
		END
			
		SET @sApiAuthTranDtl_Json =	(
			SELECT 0 AS RowID,
					@sApiAuthTranRowID AS RefRowID,
					'REQUEST' AS ProcessID,
					@sNow AS StartDateTime,
					@sQueryStr AS QueryStr,
					'I' AS RecordState
			FOR JSON PATH
		);	
			
		CREATE TABLE #sApiAuthTranDtl_ReturnRowID(
			RowID  BIGINT
		)

		INSERT INTO #sApiAuthTranDtl_ReturnRowID
		(
			RowID
		)
		EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                        @pJson = @sApiAuthTranDtl_Json,      -- nvarchar(max)
			                        @pMainCompNo = @pMainCompNo,         -- int
			                        @pReturnResultSet = 'Y',             -- char(1)
			                        @pErrCode = @pErrCode OUTPUT,        -- int
			                        @pErrMsg = @pErrMsg OUTPUT           -- nvarchar(200)
			
		IF (@pErrCode <> 0)	BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END

		--發一次性密碼SMS
		IF ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' BEGIN
			DECLARE @sSMSXML XML
			DECLARE @sHashKey VARCHAR(50)

			SELECT @sHashKey = fart.HashKey 
			FROM dbo.FinAppRefreshToken fart
			WHERE fart.DialCode = @sDialCode
				AND fart.Tel = @sTel
				AND fart.RecStatus = 'A'
				AND fart.AppType = @pAppType --2021 Add AppType -kim 

			SELECT @sSMSXML= (SELECT RowID = 0,
										CompNo = 97,
										SMSType = 'SFV2_ONETIME_PASSWORD',
										ReferRID = 0,
										UUID = '',
										JsonRequest = CONCAT(N'{"pSMSType":"SFV2_ONETIME_PASSWORD","pRequestId":"', @sApiAuthTranRowID, '","pAgentCodeIn":"', '', '","pOTPHashKey":"', ISNULL(@sHashKey, ''), '"}'),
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
			EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I',0,0,'N','', @pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode <> 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		IF @pReturnResultSet = 'Y' BEGIN
			SELECT @sApiAuthTranRowID AS RequestId	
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
                SET @pErrCode = 70001;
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

	IF OBJECT_ID('tempdb..#sApiAuthTran_ReturnRowID') IS NOT NULL
		DROP TABLE #sApiAuthTran_ReturnRowID;
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl_ReturnRowID') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl_ReturnRowID;
		

END;

















GO
