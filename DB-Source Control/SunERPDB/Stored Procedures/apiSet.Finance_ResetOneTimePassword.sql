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
	@pSysSource VARCHAR(80),
	@pRequestId BIGINT,
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
	/*
	DECLARE @pErrCode int =0 ,
			@pErrMsg NVARCHAR(2000) ='';
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
	exec [apiSet].[Finance_ResetOneTimePassword] 'cc944270-fa49-404b-b602-1473f6e117dd', 'SFAPPS','99000000010006',
	 @pErrCode output ,@pErrMsg output;
	select @pErrCode As pErrCode, @pErrMsg AS ErrMsg

	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;;
	
	DECLARE  @sBeginTranCount	INT = 0 ,
		     @sTestMode  INT = 0,
		     @sNow	DATETIME2 = dbo.fnUTC8Now(),
			 @sDialCode VARCHAR(5),
			 @sTel VARCHAR(20),
			 @sAgentCodeIn VARCHAR(14),
			 @sAgentCodeIn_Auth VARCHAR(14),
		     @sFailInTime INT ,--一次性密碼在設定的次數內輸出的錯誤密碼，會暫時停止交易/密碼核實
	         @sFailLockTime INT , --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
			 @sMaxFailCnt INT, --一次性密碼最大失敗次數
		     @sLicenseKey VARCHAR(50);

	DECLARE @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = @sNow,  -- For Checking Update is valid
			@sMainCompNo INT = 0,
			@sBaseJson NVARCHAR(MAX);

	SET @sBaseJson =	(
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
		);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		--------------Checking --------------------------------------
		SET @sLicenseKey = CASE WHEN @pSysSource = 'SFAPPS' THEN 'FINANCEAPPS_API_LICENSE_KEY'
							ELSE 'ERR_NOT_SUPPORT_TYPE' END

		SELECT @sFailInTime = st.ItemValue FROM dbo.SysTable st WHERE st.ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_IN_TIME' --超過指定 x 次數
		SELECT @sFailLockTime = st.ItemValue FROM dbo.SysTable st WHERE st.ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME' --超過指定時間 y 分鐘 
		SELECT @sMaxFailCnt = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_MAX_CONTINUE_FAIL'

		SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @pRequestId

		SELECT @sDialCode = DialCode, @sTel = Tel, @sAgentCodeIn = AgentCodeIn, @sAgentCodeIn_Auth = IIF(ISNULL(AgentCodeIn_Auth,'') = '',AgentCodeIn,AgentCodeIn_Auth) 
		FROM #sApiAuthTran

		IF ( ISNULL(@pLicenseKey,'') = '' OR ISNULL(@pSysSource,'') = '' OR ISNULL(@pRequestId,'') = '')
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		IF NOT EXISTS (SELECT 1	FROM dbo.SysTable st WhERE st.ItemCode = @sLicenseKey  AND st.ItemValue = @pLicenseKey )
		BEGIN
			SET @pErrCode = 8001;
			SET @pErrMsg = N'ERR_LICENSE_KEY_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END		   

		IF NOT EXISTS (SELECT 1 FROM #sApiAuthTran)
		BEGIN
			SET @pErrCode = 9001;
			SET @pErrMsg = N'找不到序號';
			RAISERROR(@pErrMsg,16,1);
		END	
		
		IF EXISTS (SELECT 1 FROM #sApiAuthTran WHERE RecStatus='C')
		BEGIN				
			SET @pErrCode = 9005;
			SET @pErrMsg = N'序號已成功';
			RAISERROR (@pErrMsg, 16, 1);     
		END

		--Account Lock
		IF EXISTS(SELECT 1 
				  FROM dbo.FinanceAppsApiAuthTranDtl aatd
				  INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID
				  WHERE aatd.StartDateTime >= DATEADD(MINUTE,@sFailLockTime * -1,@sNow) AND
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
			RAISERROR (@pErrMsg, 16, 1);
		END

		--------------Checking End--------------------------------------
		---------Check Request Time-Out Limit---------------------------
		DECLARE @sMaxRetry INT,
				@sCurRetry INT;

		SELECT @sMaxRetry = ItemValue FROM dbo.SysTable WHERE ItemCode ='ONE_TIME_PWD_MAX_RESET'
		SELECT @sCurRetry = ISNULL(ResetOTPCnt,0) FROM #sApiAuthTran

		IF @sMaxRetry <= @sCurRetry
		BEGIN
			SET @pErrCode = 9015;
			SET @pErrMsg = N'重設一性次數已超出上限, 上限為 ' + CONVERT(VARCHAR(5),@sMaxRetry) + N' 次';
			RAISERROR (@pErrMsg, 16, 1);
		END

		BEGIN
            -- Get Request ID's Info
			DECLARE @sQueryStr NVARCHAR(max)

			--Random Number (100000 to 999999)
			DECLARE @sPwd VARCHAR(30) = ''
			DECLARE @Random INT;			
			DECLARE @sMinNo INT
			DECLARE @sMaxNo INT;			
			SET @sMinNo = 100000 ---- The lowest random number
			SET @sMaxNo = 999999 ---- The highest random number	

			ReGen:			
			SELECT @Random = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)
			--------------------------------------------------------------------------
			SET @sPwd = cast(@Random AS VARCHAR)

			-- Checking Repeated Password
			IF EXISTS(SELECT 1 FROM #sApiAuthTran WHERE OneTimePassword = @sPwd) 
			BEGIN			
				GOTO ReGen
			END

			--Insert Data
			BEGIN
				--Insert Data Into ApiAuthTranDtl
				DECLARE @sApiAuthTran_Json NVARCHAR(MAX),
					    @sApiAuthTranDtl_Json NVARCHAR(MAX);

				SET @sQueryStr = (
				   SELECT ISNULL(@sPwd,'')  AS OneTimePassword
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
						 
				EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,             -- nvarchar(max)
										   @pJson = @sApiAuthTranDtl_Json,                 -- nvarchar(max)
										   @pMainCompNo = @sMainCompNo,             -- int
										   @pReturnResultSet = 'N',       -- char(1)
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------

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

				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------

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
						  
				EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,             -- nvarchar(max)
										   @pJson = @sApiAuthTranDtl_Json,                 -- nvarchar(max)
										   @pMainCompNo = @sMainCompNo,             -- int
										   @pReturnResultSet = 'N',       -- char(1)
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				-----------------------------------------------------------------------
				--發一次性密碼SMS
				IF EXISTS(SELECT 1 FROM #sApiAuthTran WHERE DialCode <> '' AND Tel <> '')
				BEGIN
					DECLARE @sSMSXML XML,
							@sSMSJsonRequest NVARCHAR(MAX)

					SELECT @sSMSXML= (SELECT RowID = 0,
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
					EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I',0,0,'N','', @pErrCode OUTPUT, @pErrMsg OUTPUT

					IF @pErrCode <> 0 
					BEGIN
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
		
END







GO
