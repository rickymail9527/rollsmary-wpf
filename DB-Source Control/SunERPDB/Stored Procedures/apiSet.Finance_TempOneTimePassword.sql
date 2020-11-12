SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_TempOneTimePassword]
(
/*
    版面: 15.xx Temp One Time Password 臨時驗證碼
*/	
	@pRequestId  BIGINT,
	@pUpdBy      BIGINT,

	@pErrCode    INT = 0 OUTPUT ,
	@pErrMsg     NVARCHAR(200) = '' OUTPUT
	/*
	DECLARE @pErrCode INT = 0 ,
			@pErrMsg NVARCHAR(200) = '';
	EXEC [apiSet].[Finance_TempOneTimePassword] 'ny23', '99000000010006', @pErrCode OUTPUT, @pErrMsg OUTPUT;
	SELECT @pErrCode As ErrCode, @pErrMsg AS ErrMsg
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
			 @sOneTimePassword  VARCHAR(10)

	DECLARE  @sTimeOut_LimitKey    VARCHAR(50),
			 @sTimeOut_Limit       INT = 0,
			 @sFailLockTime          INT = 10, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
			 @sResetLockTime         INT = 1440

	DECLARE  @sNonceToken          VARCHAR(64) = '',			
			 @sLastUpdDT           DATETIME2(7) = @sNow, -- For Checking Update is valid
			 @sMainCompNo          INT = 0,
			 @sBaseJson            NVARCHAR(MAX);

	SET @sBaseJson = (
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
	);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';
	
	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY

		-- validate input params
		IF (ISNULL(@pRequestId,'') = '' OR ISNULL(@pUpdBy, 0) <= 0) BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR (@pErrMsg, 16, 1);
		END	

		SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @pRequestId
		IF @@ROWCOUNT = 0 BEGIN
			SET @pErrCode = 9001;
			SET @pErrMsg = N'找不到序號';
			RAISERROR (@pErrMsg, 16, 1);
		END	

		SELECT @sFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
		SELECT @sResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'

		IF EXISTS (SELECT COUNT (1)
		FROM #sApiAuthTran aat
		INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
		LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND unlockinfo.ProcessID = 'FREE_' + aatd.ProcessID
		WHERE aatd.ProcessID LIKE 'OTP_%LOCK' AND
			  unlockinfo.StartDateTime IS NULL AND (
				  (aatd.StartDateTime >= DATEADD(MINUTE, @sFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
				  (aatd.StartDateTime >= DATEADD(MINUTE, @sResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK')
			  )
		) BEGIN
			SET @pErrCode = 9045;
			SET @pErrMsg = N'賬戶已被鎖定, 請先解鎖';
			RAISERROR (@pErrMsg, 16, 1);    
		END
		
		IF EXISTS (SELECT 1 FROM #sApiAuthTran WHERE RecStatus = 'C') BEGIN				
			SET @pErrCode = 9005;
			SET @pErrMsg = N'序號已成功';
			RAISERROR (@pErrMsg, 16, 1);     
		END

		IF EXISTS (SELECT 1 FROM #sApiAuthTran WHERE RecStatus = 'F') BEGIN				
			SET @pErrCode = 9003;
			SET @pErrMsg = N'序號失效';
			RAISERROR (@pErrMsg, 16, 1);     
		END

		SELECT
			@sOneTimePassword = OneTimePassword,
			@sAgentCodeIn = AgentCodeIn,
			@sTimeOut_LimitKey = CASE WHEN PasswordType IN ('BO_TEMP_AGENT_PW', 'BO_RESET_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
									  WHEN RecType = 'SFAPPS' AND ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為120s
									  ELSE 'ONE_TIME_PWD_TIMEOUT' END --正常一次性密碼的有效時間是300s
		FROM #sApiAuthTran

		SET @sTimeOut_LimitKey = ISNULL(@sTimeOut_LimitKey, 'ONE_TIME_PWD_TIMEOUT');
		SELECT @sTimeOut_Limit = ISNULL(CAST(st.ItemValue AS INT), 0) FROM dbo.SysTable st WHERE st.ItemCode = @sTimeOut_LimitKey

		-- check request timeout 
		IF (SELECT TOP (1) DATEDIFF(SECOND, StartDateTime, @sNow) FROM dbo.FinanceAppsApiAuthTranDtl WHERE RefRowID = @pRequestId AND ProcessID = 'REQUEST') > @sTimeOut_Limit BEGIN
			SET @pErrCode = 9006;
			SET @pErrMsg = N'序號過期'
			RAISERROR (@pErrMsg, 16, 1);
		END

		DECLARE @sQueryStr NVARCHAR(MAX),
				@sApiAuthTran_Json NVARCHAR(MAX),
				@sApiAuthTranDtl_Json NVARCHAR(MAX);		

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
						'BO_RESET_OTP' AS ProcessID,
						@sNow AS StartDateTime,
						@sQueryStr AS QueryStr,
						'I' AS RecordState
				FOR JSON PATH
			);	
						 
			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,        -- nvarchar(max)
										          @pJson = @sApiAuthTranDtl_Json, -- nvarchar(max)
										          @pMainCompNo = @sMainCompNo,    -- int
										          @pReturnResultSet = 'N',        -- char(1)
										          @pErrCode = @pErrCode OUTPUT,   -- int
										          @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
			IF (@pErrCode <> 0) BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			-----------------------------------------------------------------------

			-- update OneTimePassword, RecStatus of current request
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
						ResetOTPCnt, --TOCONFIRM: count reset at BO?
						IVRFailCnt,
						'U' AS RecordState
				FROM #sApiAuthTran
				FOR JSON PATH
			);

			EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @sBaseJson,           
										       @pJson = @sApiAuthTran_Json,           
										       @pMainCompNo = @sMainCompNo,       
										       @pReturnResultSet = 'N',      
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

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,        -- nvarchar(max)
										          @pJson = @sApiAuthTranDtl_Json, -- nvarchar(max)
										          @pMainCompNo = @sMainCompNo,    -- int
										          @pReturnResultSet = 'N',        -- char(1)
										          @pErrCode = @pErrCode OUTPUT,   -- int
										          @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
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
											ActionDT = @sNow
									FOR XML RAW('Record'), ROOT('DataSet'))

				--SELECT @vXML 
				EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I', 0, 0, 'N', '', @pErrCode OUTPUT, @pErrMsg OUTPUT

				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);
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
		
END
GO
