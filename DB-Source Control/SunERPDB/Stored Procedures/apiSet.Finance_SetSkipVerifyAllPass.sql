SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetSkipVerifyAllPass]
(
	/*
		版面: APPS API, 跳過一次性密碼認證的確認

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
		EXEC [apiSet].[Finance_SetSkipVerifyAllPass]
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

	--SELECT 0 
	--RETURN 
	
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
			DECLARE 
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

			SELECT 
				   @sTimeOut_LimitKey = CASE WHEN ProcessType IN ('BO_TEMP_AGENT_PW', 'BO_RESET_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
											 WHEN RecType = 'SFAPPS' AND ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為120s
											 ELSE 'ONE_TIME_PWD_TIMEOUT' END, --正常一次性密碼的有效時間是300s
				   @sOneTimePassword_ByRequest = OneTimePassword, 
				   @sOTPFailCnt_ByRequest = FailCnt, 
				   @sIVRFailCnt_ByRequest = IVRFailCnt
			FROM #sApiAuthTran

			SELECT @sSysFailCnt_ByRequest = COUNT(1)
			FROM #sApiAuthTranDtl
			WHERE ProcessID = 'RESPONSE_ERROR'

			SET @sRecTypeLicenseKey = CASE WHEN @sRecType = 'SFAPPS' THEN 'FINANCEAPPS_API_LICENSE_KEY'
									  ELSE 'ERROR_LICENSE_KEY' END;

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
