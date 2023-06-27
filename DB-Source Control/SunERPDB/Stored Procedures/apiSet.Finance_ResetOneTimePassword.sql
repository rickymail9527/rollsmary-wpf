SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_ResetOneTimePassword]
(
/*
    版面: 1.10 Reset One Time Password 重設一次性密碼
*/	
	@pLicenseKey VARCHAR(100),
	@pSysSource  VARCHAR(80),
	@pRequestId  BIGINT,
	@pAppType	 VARCHAR(20), --2021 Add AppType
	@pErrCode    INT = 0 OUTPUT ,
	@pErrMsg     NVARCHAR(200) = '' OUTPUT
	/*
	DECLARE @pErrCode int = 0 ,
			@pErrMsg NVARCHAR(2000) = '';
	EXEC [apiSet].[Finance_ResetOneTimePassword] '2AF5A105-84B9-4669-BD5E-8961DD623586', 'SFAPPS','99000000012941','INTERNATIONAL',
		@pErrCode OUTPUT, @pErrMsg OUTPUT;
	SELECT @pErrCode As pErrCode, @pErrMsg AS ErrMsg
	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;;
	
	DECLARE  @sBeginTranCount   INT = 0 ,
		     @sTestMode         INT = 0,
		     @sNow	            DATETIME2 = dbo.fnUTC8Now(),

			 @sAgentCodeIn      VARCHAR(14),
			 @sDialCode         VARCHAR(5),
			 @sTel              VARCHAR(20),
			 @sAgentCodeIn_Auth VARCHAR(14),
			 @sRecStatus        CHAR(1),
			 @sOneTimePassword  VARCHAR(10),
			 @sRecType           VARCHAR(10), 
			 @sProcessType       VARCHAR(50), 
			 @sLicenseKey       VARCHAR(50)

	DECLARE	 @sTimeOut_LimitKey         VARCHAR(50),
			 @sTimeOut_Limit            INT = 0,
	         @sFailLockTime             INT = 10, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
	         @sResetLockTime            INT = 1440,
	         @sResetInTime              INT = 1440,
			 @sLastSuccessTime          DATETIME2(7) = '',
			 @sLastFreeOTPResetLockTime DATETIME2(7) = ''

	DECLARE @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT DATETIME2(7) = @sNow, -- For Checking Update is valid
			@sMainCompNo INT = 0,
			@sBaseJson NVARCHAR(MAX);

	SET @sBaseJson = (
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
	);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

		-- validate input params
		IF (ISNULL(@pLicenseKey,'') = '' OR ISNULL(@pSysSource,'') = '' OR ISNULL(@pRequestId,'') = '') BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sLicenseKey = CASE WHEN @pSysSource = 'SFAPPS' THEN 'FINANCEAPPS_API_LICENSE_KEY'
		                        ELSE 'ERR_NOT_SUPPORT' END

		IF NOT EXISTS (SELECT 1	FROM dbo.SysTable st WhERE st.ItemCode = @sLicenseKey AND st.ItemValue = @pLicenseKey) BEGIN
			SET @pErrCode = 8001;
			SET @pErrMsg = N'ERR_LICENSE_KEY_NOT_FOUND';
			RAISERROR (@pErrMsg, 16, 1);
		END		   		
		
		SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @pRequestId 
		AND AppType = @pAppType  --2021 Add AppType

		IF @@ROWCOUNT = 0 BEGIN
			SET @pErrCode = 9001;
			SET @pErrMsg = N'找不到序號';
			RAISERROR (@pErrMsg, 16, 1);
		END	
		
		SELECT
			@sRecStatus = RecStatus, 
			@sOneTimePassword = OneTimePassword,
			@sAgentCodeIn = AgentCodeIn,
			@sDialCode = DialCode,
			@sTel = Tel,
			@sRecType = RecType,
			@sProcessType = ProcessType,
			@sAgentCodeIn_Auth = AgentCodeIn_Auth,
			@sTimeOut_LimitKey = CASE WHEN ProcessType IN ('BO_TEMP_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
									  WHEN RecType = 'SFAPPS' AND ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD', 'BO_RESET_AGENT_PW') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為120s
									  ELSE 'ONE_TIME_PWD_TIMEOUT' END --正常一次性密碼的有效時間是300s
		FROM #sApiAuthTran
		IF @sRecStatus = 'C' BEGIN
			SET @pErrCode = 9005;
			SET @pErrMsg = N'序號已成功';
			RAISERROR (@pErrMsg, 16, 1);     
		END
		/*
		IF (@sRecType = 'SFAPPS' AND @sProcessType IN ('BO_TEMP_AGENT_PW','BO_RESET_AGENT_PW')) OR (@sRecType = 'PBX_API' AND @sProcessType IN ('APPS_FORGOT_PASSWORD')) BEGIN
			DECLARE 
				@sTempPWDTimeout		int,
				@sLoginPWDTimeout		int
				SELECT @sTempPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
				SELECT @sLoginPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為180s
				IF EXISTS(SELECT TOP(1) * FROM [SUNERP].[dbo].[FinanceAppsApiAuthTran] faat INNER JOIN [SUNERP].[dbo].[FinanceAppsApiAuthTranDtl] aatd ON faat.RowID = aatd.RefRowID WHERE faat.DialCode = @sDialCode AND faat.Tel = @sTel AND faat.RecStatus = 'O' 
				AND ((faat.RecType = 'SFAPPS' AND faat.ProcessType IN ('BO_TEMP_AGENT_PW','BO_RESET_AGENT_PW')) OR (faat.RecType = 'PBX_API' AND faat.ProcessType IN ('APPS_FORGOT_PASSWORD')))
				AND aatd.StartDateTime > CASE WHEN faat.ProcessType = 'BO_TEMP_AGENT_PW' THEN DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow) ELSE DATEADD(SECOND, -1 * @sLoginPWDTimeout, @sNow) END ORDER BY faat.CrtTimestamp DESC)  
				BEGIN
					SET @pErrCode = 8045;
					SET @pErrMsg = 'ERR_VALID_OTP_EXIST';
					RAISERROR(@pErrMsg, 16, 1);	
				END
		END
		*/
		/*
		-- check request timeout
		SET @sTimeOut_LimitKey = ISNULL(@sTimeOut_LimitKey, 'ONE_TIME_PWD_TIMEOUT');
		SELECT @sTimeOut_Limit = ISNULL(CAST(st.ItemValue AS INT), 0) FROM dbo.SysTable st WHERE st.ItemCode = @sTimeOut_LimitKey

		IF (SELECT TOP (1) DATEDIFF(SECOND, StartDateTime, @sNow) FROM [dbo].[FinanceAppsApiAuthTranDtl] WHERE RefRowID = @pRequestId AND ProcessID = 'REQUEST') > @sTimeOut_Limit BEGIN
			SET @pErrCode = 9006;
			SET @pErrMsg = N'序號過期'
			RAISERROR (@pErrMsg, 16, 1);
		END
		*/

		SELECT @sFailLockTime = ISNULL(CAST(st.ItemValue AS INT), 0) FROM dbo.SysTable st WHERE st.ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME' -- 10mins
		SELECT @sResetLockTime = ISNULL(CAST(st.ItemValue AS INT), 0) FROM dbo.SysTable st WHERE st.ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME' -- 24hrs
		SELECT @sResetInTime = ISNULL(CAST(st.ItemValue AS INT), 0) FROM dbo.SysTable st WHERE st.ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_IN_TIME' -- 24hrs

		SELECT -- active OTP_LOCK/OTP_RESET_LOCK
			aatd.ProcessID,
			aatd.StartDateTime
		INTO #sOTPLocks
		FROM [dbo].[FinanceAppsApiAuthTran] aat
		INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
		LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND unlockinfo.ProcessID = 'FREE_'+aatd.ProcessID
		WHERE (aat.AppType = @pAppType  --2021 Add AppType
				AND  aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '') AND 
				aatd.ProcessID LIKE 'OTP_%LOCK' AND 
				unlockinfo.StartDateTime IS NULL AND (
					(aatd.StartDateTime >= DATEADD(MINUTE, @sFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
					(aatd.StartDateTime >= DATEADD(MINUTE, @sResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK')
				)

		IF EXISTS (SELECT 1 FROM #sOTPLocks WHERE ProcessID = 'OTP_LOCK') BEGIN
			SET @pErrCode = 9009;
			SET @pErrMsg = N'戶口因失敗次數過多,已鎖定';
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- check if OTP_RESET_LOCK exists, if yes, return err 9043 & time remain
		DECLARE @sLastResetLockTime DATETIME2(7)
		SELECT TOP (1) @sLastResetLockTime = StartDateTime FROM #sOTPLocks otpl WHERE ProcessID = 'OTP_RESET_LOCK' ORDER BY StartDateTime DESC
		IF @sLastResetLockTime IS NOT NULL BEGIN 
			SET @pErrCode = 9043; -- N'重發一次性驗證碼超過6次後, 電話會被LOCK'
			SET @pErrMsg = CONVERT(VARCHAR(5), DATEDIFF(SECOND, @sNow, DATEADD(SECOND, @sResetLockTime, @sLastResetLockTime))); --lock time remain, max 24 hrs
			RAISERROR (@pErrMsg, 16, 1);
		END
		
		DECLARE @sQueryStr NVARCHAR(MAX),
				@sApiAuthTran_Json NVARCHAR(MAX),

				@sApiAuthTranDtl_Json NVARCHAR(MAX);		

		DECLARE @sMaxRetry INT,	@sCurRetry INT;
		SELECT @sMaxRetry = ItemValue FROM dbo.SysTable WHERE ItemCode ='ONE_TIME_PWD_MAX_RESET' -- 5
		
		SELECT aat.*, aatd.ProcessID, StartDateTime
		INTO #sApiAuthTranDtl
		FROM [dbo].[FinanceAppsApiAuthTran] aat
		INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID
		WHERE aat.DialCode = @sDialCode AND aat.Tel = @sTel AND ISNULL(@sDialCode,'') <> '' AND ISNULL(@sTel,'') <> '' 
		AND aat.AppType = @pAppType  --2021 Add AppType

		-- 24小時內連續重發6次 而中間無成功就鎖
		SELECT Top (1) 
			@sLastSuccessTime = StartDateTime 
		FROM #sApiAuthTranDtl
		WHERE RecStatus = 'C' AND ProcessID = 'RESPONSE_CHECKING_PASS'
		ORDER BY StartDateTime DESC

		SELECT Top (1) 
			@sLastFreeOTPResetLockTime = StartDateTime 
		FROM #sApiAuthTranDtl
		WHERE ProcessID = 'FREE_OTP_RESET_LOCK'
		ORDER BY StartDateTime DESC

		SELECT @sCurRetry = COUNT(1) 
		FROM #sApiAuthTranDtl aatd
		WHERE aatd.ProcessID = 'RESET_OTP' AND 
		      aatd.StartDateTime >= DATEADD(MINUTE, @sResetInTime * -1, @sNow) AND --24小時內重發OTP超過6次後, 電話會被LOCK
			  aatd.StartDateTime >= @sLastSuccessTime AND --成功後重新計算次數
		      aatd.StartDateTime >= @sLastFreeOTPResetLockTime --解鎖後重新計算次數
		IF @sMaxRetry < @sCurRetry	BEGIN
			SET @pErrCode = 9015;
			SET @pErrMsg = N'重發次數到達上限，請24小時後重試';

			SET @sQueryStr = CONCAT('@pErrCode:',@pErrCode,',@pErrMsg:',@pErrMsg);
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
						@pRequestId AS RefRowID,
						'OTP_RESET_LOCK' AS ProcessID,
						@sNow AS StartDateTime,
						@sQueryStr AS QueryStr,
						'I' AS RecordState
				FOR JSON PATH
			);	
						 
			DECLARE @sExecErrCode       INT = 0,
					@sExecErrMsg        NVARCHAR(500) = ''
			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,           -- nvarchar(max)
										          @pJson = @sApiAuthTranDtl_Json,    -- nvarchar(max)
										          @pMainCompNo = @sMainCompNo,       -- int
										          @pReturnResultSet = 'N',           -- char(1)
										          @pErrCode = @sExecErrCode OUTPUT,  -- int
										          @pErrMsg = @sExecErrMsg OUTPUT     -- nvarchar(200)
			IF (@sExecErrCode <> 0) BEGIN
				RAISERROR (@sExecErrMsg, 16, 1);     
			END
		END 
		ELSE BEGIN
			-- Generate random OTP (100000 to 999999)
			DECLARE @sPwd VARCHAR(10) = ''
			DECLARE @sRandom INT, @sMinNo INT, @sMaxNo INT;			
			SET @sMinNo = 100000 ---- The lowest random number
			SET @sMaxNo = 999999 ---- The highest random number	

			ReGen:			
			SELECT @sRandom = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)
			SET @sPwd = CAST(@sRandom AS VARCHAR)

			-- Check repeated password
			IF (@sOneTimePassword = @sPwd) BEGIN			
				GOTO ReGen
			END

			-- insert RESET_OTP record into ApiAuthTranDtl
			BEGIN

				-- Example: '[{"OneTimePassword":"123456"}]'
				SET @sQueryStr = (
				   SELECT ISNULL(@sPwd, '')  AS OneTimePassword
				   FOR JSON PATH
				);

				SET @sApiAuthTranDtl_Json =	(
					SELECT 0 AS RowID,
						   @pRequestId AS RefRowID,
						   'RESET_OTP' AS ProcessID,
						   @sNow AS StartDateTime,
						   @sQueryStr AS QueryStr,
						   'I' AS RecordState
					FOR JSON PATH
				);	
						 
				EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,       -- nvarchar(max)
										              @pJson = @sApiAuthTranDtl_Json,-- nvarchar(max)
										              @pMainCompNo = @sMainCompNo,   -- int
										              @pReturnResultSet = 'N',       -- char(1)
										              @pErrCode = @pErrCode OUTPUT,  -- int
										              @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------

				-- update OneTimePassword, RecStatus, ResetOTPCnt of current request
				SET @sApiAuthTran_Json = (
					SELECT RowID,
						   RecType,
						   ProcessType,
						   AgentCodeIn,
						   DialCode,
						   Tel,
						   AgentCodeIn_Auth,
						   CrtTimestamp,
						   ReferGuid,
						   UUID,
						   @sPwd AS OneTimePassword,
						   PasswordType,
						   'O' AS RecStatus,
						   FailCnt,
						   SysFailCnt,
						   ISNULL(ResetOTPCnt, 0) + 1 AS ResetOTPCnt,
						   IVRFailCnt,
						   AppType, 
						   'U' AS RecordState
					FROM #sApiAuthTran
					FOR JSON PATH
				);

				EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @sBaseJson,           
										           @pJson = @sApiAuthTran_Json,           
										           @pMainCompNo = @sMainCompNo,       
										           @pReturnResultSet = 'N',      
									--			   @pAppType = @pAppType,  --2021 Add AppType
										           @pErrCode = @pErrCode OUTPUT, 
										           @pErrMsg = @pErrMsg OUTPUT    
				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------

				-- update StartDateTime of current request detail
				SET @sApiAuthTranDtl_Json =	(
					SELECT aatd.RowID,
						   aatd.RefRowID,
						   aatd.ProcessID,
						   @sNow AS StartDateTime,
						   aatd.QueryStr,
						   'U' AS RecordState
					FROM dbo.FinanceAppsApiAuthTranDtl aatd
					WHERE aatd.RefRowID = @pRequestID AND
						  aatd.ProcessID = 'REQUEST'
					FOR JSON PATH
				);	

				EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,       -- nvarchar(max)
										              @pJson = @sApiAuthTranDtl_Json,-- nvarchar(max)
										              @pMainCompNo = @sMainCompNo,   -- int
										              @pReturnResultSet = 'N',       -- char(1)
										              @pErrCode = @pErrCode OUTPUT,  -- int
										              @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------
				--重發一次性密碼SMS
				IF EXISTS(SELECT 1 FROM #sApiAuthTran WHERE DialCode <> '' AND Tel <> '') BEGIN
					DECLARE @sSMSXML XML
					SELECT @sSMSXML = (SELECT RowID = 0,
											  CompNo = 97,
											  SMSType = 'SFV2_ONETIME_PASSWORD',
											  ReferRID = 0,
											  UUID = '',
											  JsonRequest = CONCAT(N'{"pSMSType":"SFV2_ONETIME_PASSWORD","pRequestId":"', @pRequestId, '","pAgentCodeIn":"', @sAgentCodeIn, '"}'),
											  JsonContent = '',
											  RecStatus= 'O',
											  CrtDT = @sNow,
											  CrtBy = 1000000000,
											  UpdBy = 1000000000,
											  UpdDt = @sNow,
											  Response = '',
											  Priority = 1, --因為有時間限制，所以優先發
											  ActionDT = @sNow,
											  FailCount = 0
									  FOR XML RAW('Record'), ROOT('DataSet'))

					--SELECT @vXML 
					EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I', 0, 0, 'N', '', @pErrCode OUTPUT, @pErrMsg OUTPUT

					IF (@pErrCode <> 0) BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END
				
			END	
		END 	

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
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	 IF OBJECT_ID('tempdb..#sApiAuthTran') IS NOT NULL
		DROP TABLE #sApiAuthTran;
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl') IS NOT NULL
		DROP TABLE #sApiAuthTranDtl;
	IF OBJECT_ID('tempdb..#sOTPLocks') IS NOT NULL
		DROP TABLE #sOTPLocks;
		
END
GO
