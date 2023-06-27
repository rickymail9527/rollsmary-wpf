SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetProcessAppsLoginInfoDtl]
(
	/*
		版面: SFAPPS API, Log住不同形式登入的內容
				DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		exec [apiSet].[FinApp_SetProcessAppsLoginInfoDtl]
		N'{"TestMode":0,"NonceToken":"","LastUpdDT":"2021-06-16T03:45:24.7734072Z"}',
		N'{"AppsId":"30DAEE0D-9176-4FFD-8054-1ABD3EE50046","DialCode":"853","Tel":"66660000","LoginStatus":"FAIL","ApiName":"setVerifyAllPass","ApiRequestStr":"{\"licenseKey\":\"2AF5A105-84B9-4669-BD5E-8961DD623586\",\"sysSource\":\"SFAPPS\",\"sysFunction\":\"APPS_TEL_FIRST_LOGIN\",\"appsId\":\"30DAEE0D-9176-4FFD-8054-1ABD3EE50046\",\"dialCode\":\"853\",\"tel\":\"66660000\",\"agentCodeIn\":null,\"agentCodeInAuth\":null,\"requestId\":99000000012916,\"appsPassword\":\"123456\",\"oneTimePassword\":\"0000000\",\"ivrPassword\":null,\"newIvrPassword\":null,\"appsPrivatePassword\":null,\"newAppsPrivatePassword\":null,\"actionType\":null,\"oldAppsPassword\":null,\"newAppsPassword\":null,\"appType\":\"INTERNATIONAL\"}","ErrCode":8009,"ErrMsg":"ERR_INCORRECT_PASSWORD"}',
		0,
		'INTERNATIONAL',
		0,
		''
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

	*/	
	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
	@pAppType VARCHAR(20),  --2021 Add AppType -kim 
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;;
	
	DECLARE  @sBeginTranCount	INT = 0,
			 @sNow				DATETIME2(7) = dbo.fnUTC8Now(),
			 @sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			 @sNonceToken		VARCHAR(64) = '',			 
			 @sLastUpdDT		DATETIME2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			 @sUpdBy			BIGINT = 100000001; --Apps交易 经手人
		

	SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
    SET @pErrMsg = '';

    --------------------CREATE  TABLE  ------------------------------
	CREATE TABLE #sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl(
		AppsId VARCHAR(80), 
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		LoginStatus VARCHAR(50), 
		ApiName VARCHAR(100), 
		ApiRequestStr  VARCHAR(MAX),
		ErrCode INT,
		ErrMsg NVARCHAR(200)
	);        

	CREATE TABLE #sTmpAppsLoginStatus(
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		CrtTimestamp DATETIME2(7),
        AppsLoginContinueFailCnt INT,
		AppsLastLoginSuccess DATETIME2(7),
		AppsLastLoginFail DATETIME2(7),
		AppsLastLock DATETIME2(7),
		AppsLastLockContinueFailCnt INT,
		AppsLastFreeLock DATETIME2(7),
		AppsIdLastLogin VARCHAR(80),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		AppType  VARCHAR(20), --2021 Add AppType -kim 
		RecordState VARCHAR(1)
	)
	--------------------CREATE  TABLE  END---------------------------

	INSERT INTO #sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl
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

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds
	END

	INSERT INTO #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl
	(
	    AppsId, 
		DialCode, 
		Tel, 
		LoginStatus, 
		ApiName, 
		ApiRequestStr,
		ErrCode,
		ErrMsg
	)
	SELECT AppsId, 
		   DialCode, 
		   Tel, 
		   LoginStatus, 
		   ApiName, 
		   ApiRequestStr,
		   ErrCode,
		   ErrMsg
	FROM OPENJSON(@pJson) 		
	WITH (
		AppsId VARCHAR(80), 
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		LoginStatus VARCHAR(50), 
		ApiName VARCHAR(100), 
		ApiRequestStr  VARCHAR(MAX),
		ErrCode INT,
		ErrMsg NVARCHAR(200)
	);



	BEGIN TRY

		IF NOT EXISTS (SELECT 1 FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl)
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		IF (SELECT COUNT(1) FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl) > 1
		BEGIN
			SET @pErrCode = 8011;
			SET @pErrMsg = N'ERR_ONLY_CAN_UPDATE_ONE_RECORD';
			RAISERROR(@pErrMsg,16,1);
		END

		

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl
				  WHERE ISNULL(AppsId,'') = '' OR
						ISNULL(DialCode,'') = '' OR 
						ISNULL(Tel,'') = '' OR
						ISNULL(LoginStatus,'') = '' OR
						ISNULL(ApiName,'') = '' OR
						ISNULL(ApiRequestStr,'') = '' OR
						ErrCode IS NULL OR
						ErrMsg IS NULL
				  )
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END	


		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		INSERT INTO #sTmpAppsLoginStatus
		(
		    DialCode,
		    Tel,
		    CrtTimestamp,
		    AppsLoginContinueFailCnt,
		    AppsLastLoginSuccess,
		    AppsLastLoginFail,
		    AppsLastLock,
		    AppsLastLockContinueFailCnt,
		    AppsLastFreeLock,
		    AppsIdLastLogin,
			UpdBy,
		    UpdDT,
			AppType,
		    RecordState
		)
		SELECT als.DialCode,
		       als.Tel,
		       als.CrtTimestamp,
		       als.AppsLoginContinueFailCnt,
		       als.AppsLastLoginSuccess,
		       als.AppsLastLoginFail,
		       als.AppsLastLock,
		       als.AppsLastLockContinueFailCnt,
		       als.AppsLastFreeLock,
		       als.AppsIdLastLogin,
			   als.UpdBy,
		       als.UpdDT,
			   als.AppType,
		       'U' AS RecordState
		FROM dbo.FinAppLoginStatus als
		INNER JOIN #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds ON ds.DialCode = als.DialCode AND ds.Tel = als.Tel
		where als.AppType = @pAppType --2021 Add AppType -kim 



		--AppsLoginStatus不存在記錄，需要Insert一條
		IF NOT EXISTS(SELECT 1 FROM #sTmpAppsLoginStatus)
		BEGIN
			INSERT INTO #sTmpAppsLoginStatus
			(
			    DialCode,
			    Tel,
			    CrtTimestamp,
			    AppsLoginContinueFailCnt,
			    AppsLastLoginSuccess,
			    AppsLastLoginFail,
			    AppsLastLock,
			    AppsLastLockContinueFailCnt,
			    AppsLastFreeLock,
			    AppsIdLastLogin,
				UpdBy,
			    UpdDT,
				AppType,
			    RecordState
			)
			SELECT ds.DialCode,
				   ds.Tel,
				   CrtTimestamp = @sNow,
				   0,
				   NULL,
				   NULL,
				   NULL,
				   0,
				   NULL,
				   NULL,
				   @sUpdBy,
				   UpdDT = @sNow,
				   AppType = @pAppType,
				   RecordState = 'I'
			FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds
		END



		DECLARE @sLastLockTime DATETIME2(7), 
			    @sFailCount INT,
				@sLockTime INT
		SELECT TOP(1)
			@sLastLockTime = tals.AppsLastLock,
			@sFailCount = tals.AppsLastLockContinueFailCnt
		FROM #sTmpAppsLoginStatus tals
		WHERE tals.AppsLoginContinueFailCnt >= 5 AND
		tals.AppsLastLockContinueFailCnt >= 5 AND
		(tals.AppsLastLock >= tals.AppsLastFreeLock OR tals.AppsLastFreeLock IS NULL) AND
		(	
			/* UE - OLD VERSION */
			--如果存在密碼錯誤的情況下，需要判斷是否需要LOCK，LOCK的情況如下：
			--1.入錯密碼5次，  鎖15分鐘
			--2.再入錯密碼3次，鎖30分鐘
			--3.再入錯密碼2次，鎖45分鐘
			--4.再入錯密碼1次，鎖60分鐘
			--5.再入錯密碼1次，鎖75分鐘
			--6.再入錯密碼1次，鎖90分鐘
			--7.其後再入錯密發1次，上次之時間再加15分鐘
			-- (tals.AppsLastLock >= DATEADD(MINUTE,-15,@sNow) AND tals.AppsLastLockContinueFailCnt = 5) OR
			--  (tals.AppsLastLock >= DATEADD(MINUTE,-30,@sNow) AND tals.AppsLastLockContinueFailCnt = 8) OR
			--  (tals.AppsLastLock >= DATEADD(MINUTE,-45,@sNow) AND tals.AppsLastLockContinueFailCnt = 10) OR
			--  (tals.AppsLastLock >= DATEADD(MINUTE,((AppsLoginContinueFailCnt - 10) * 15 + 45) * (-1),@sNow) AND tals.AppsLastLockContinueFailCnt > 10) 
						 
			/* SunFinanceApps @08-OCTOBER-2020 */ 
			--輸入登陸密碼錯誤5次 (Total 5次)，鎖15分鐘，
			--再入錯密碼3次 (Total 8次)，鎖30分鐘
			--再入錯密碼2次 (Total 10次)，鎖45分鐘
			--再入錯密碼1次 (Total 11次)，鎖60分鐘
			--再入錯密碼1次 就鎖了賬號，需要客人致電賬房進行IVR認證才能修改
			(tals.AppsLastLock >= DATEADD(MINUTE,-15,@sNow) AND tals.AppsLastLockContinueFailCnt = 5) OR  --鎖15分鐘，
			(tals.AppsLastLock >= DATEADD(MINUTE,-30,@sNow) AND tals.AppsLastLockContinueFailCnt = 8) OR  --鎖30分鐘，
			(tals.AppsLastLock >= DATEADD(MINUTE,-45,@sNow) AND tals.AppsLastLockContinueFailCnt = 10) OR --鎖45分鐘，
			(tals.AppsLastLock >= DATEADD(MINUTE,-60,@sNow) AND tals.AppsLastLockContinueFailCnt = 11) OR 
			(tals.AppsLastLock >= DATEADD(YEAR,-999,@sNow) AND tals.AppsLastLockContinueFailCnt = 12)
		)
		ORDER BY tals.AppsLastLock DESC



		IF @sLastLockTime IS NOT NULL BEGIN
			SET @sLockTime = CASE WHEN @sFailCount = 5  THEN 15
								  WHEN @sFailCount = 8  THEN 30
								  WHEN @sFailCount = 10 THEN 45
				                  WHEN @sFailCount = 11 THEN 60 END
			SET @pErrCode = 8012;
			SET @pErrMsg = CASE WHEN @sFailCount <= 11 THEN CONVERT(VARCHAR(6), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sLockTime, @sLastLockTime)))
			                    ELSE CONVERT(VARCHAR(6), 999999) END;

			

			INSERT INTO dbo.FinAppLoginInfoDtl(
				CrtTimestamp, 
				AppsId, 
				DialCode, 
				Tel, 
				LoginStatus, 
				ApiName, 
				ApiRequestStr,
                SysStatus,
				ErrCode,
				ErrMsg,
				AppType --2021 Add AppType -kim 
			)
			SELECT @sNow AS CrtTimestamp,
				   ds.AppsId, 
				   ds.DialCode, 
				   ds.Tel, 
				   'FAIL' AS LoginStatus, 
				   ds.ApiName, 
				   ds.ApiRequestStr,
                   'A' AS SysStatus,
				   @pErrCode AS ErrCode,
				   @pErrMsg AS ErrMsg,
				   @pAppType --2021 Add AppType -kim 

			FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds
		END
		ELSE
		BEGIN
			INSERT INTO dbo.FinAppLoginInfoDtl(
				CrtTimestamp, 
				AppsId, 
				DialCode, 
				Tel, 
				LoginStatus, 
				ApiName, 
				ApiRequestStr,
                SysStatus,
				ErrCode,
				ErrMsg,
				AppType --2021 Add AppType -kim 
			)
			SELECT @sNow AS CrtTimestamp,
				   ds.AppsId, 
				   ds.DialCode, 
				   ds.Tel, 
				   ds.LoginStatus, 
				   ds.ApiName, 
				   ds.ApiRequestStr,
                   'A' AS SysStatus,
				   ds.ErrCode,
				   ds.ErrMsg,
				   @pAppType --2021 Add AppType -kim 
			FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds

			DECLARE @sAppsLoginContinueFailCnt INT = 0,
					@sSetAppsLoginStatusJson NVARCHAR(MAX),
					@sExecErrcode INT = 0,
					@sExecErrMsg NVARCHAR(20) = ''
			
			/* UE - OLD VERSION */
			--如果存在密碼錯誤的情況下，需要判斷是否需要LOCK，LOCK的情況如下：
			--1.入錯密碼5次，  鎖15分鐘
			--2.再入錯密碼3次，鎖30分鐘
			--3.再入錯密碼2次，鎖45分鐘
			--4.再入錯密碼1次，鎖60分鐘
			--5.再入錯密碼1次，鎖75分鐘
			--6.再入錯密碼1次，鎖90分鐘
			--7.其後再入錯密發1次，上次之時間再加15分鐘

			/* SunFinanceApps @08-OCTOBER-2020 */ 
			--輸入登陸密碼錯誤5次，鎖15分鐘，
			--再入錯密碼3次 (Total 8次)，鎖30分鐘
			--再入錯密碼2次 (Total 10次)，鎖45分鐘
			--再入錯密碼1次 (Total 11次)，鎖60分鐘
			--再入錯密碼1次 就鎖了賬號，需要客人致電賬房進行IVR認證才能修改

			IF EXISTS(SELECT 1 
					  FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl
					  WHERE LoginStatus = 'FAIL' AND
							ErrCode = 8009 AND
							ErrMsg = 'ERR_INCORRECT_PASSWORD')
			BEGIN
				SELECT @sAppsLoginContinueFailCnt = tals.AppsLoginContinueFailCnt + 1
				FROM #sTmpAppsLoginStatus tals

				IF @sAppsLoginContinueFailCnt >= 5
				BEGIN
					--Add LoginStatus=ACCOUNT_LOCK Into AppsLoginInfoDtl
					IF @sAppsLoginContinueFailCnt IN (5,8,10) OR @sAppsLoginContinueFailCnt > 10
					BEGIN
						INSERT INTO dbo.FinAppLoginInfoDtl(
							CrtTimestamp, 
							AppsId, 
							DialCode, 
							Tel, 
							LoginStatus, 
							ApiName, 
							ApiRequestStr,
                            SysStatus,
							ErrCode,
							ErrMsg,
							AppType --2021 Add AppType -kim 
						)
						SELECT @sNow AS CrtTimestamp,
							   ds.AppsId, 
							   ds.DialCode, 
							   ds.Tel, 
							   CONCAT('ACCOUNT_LOCK_',CONVERT(VARCHAR(20),@sAppsLoginContinueFailCnt)) AS LoginStatus, 
							   ds.ApiName, 
							   ds.ApiRequestStr,
                               'A' AS SysStatus,
							   0 AS ErrCode,
							   '' AS ErrMsg,
							   @pAppType --2021 Add AppType -kim 
						FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl ds
						SET @sLockTime = CASE WHEN @sAppsLoginContinueFailCnt = 5  THEN 15
								              WHEN @sAppsLoginContinueFailCnt = 8  THEN 30
								              WHEN @sAppsLoginContinueFailCnt = 10 THEN 45
				                              WHEN @sAppsLoginContinueFailCnt = 11 THEN 60 END
						SET @pErrCode = 8013;
						SET @pErrMsg = CASE WHEN @sAppsLoginContinueFailCnt <= 11 THEN CONVERT(VARCHAR(6), DATEDIFF(SECOND, @sNow, DATEADD(MINUTE, @sLockTime, @sNow)))
						                    ELSE CONVERT(VARCHAR(6), 999999) END;
					END
				END
				
				SET @sSetAppsLoginStatusJson = (
					SELECT tals.DialCode ,
						   tals.Tel,
						   tals.CrtTimestamp,
						   AppsLoginContinueFailCnt = tals.AppsLoginContinueFailCnt + 1,
						   tals.AppsLastLoginSuccess,
						   AppsLastLoginFail = @sNow,
						   AppsLastLock = IIF((tals.AppsLoginContinueFailCnt + 1) IN (5,8,10) OR (tals.AppsLoginContinueFailCnt + 1) > 10,DATEADD(MICROSECOND,1,@sNow),tals.AppsLastLock),
						   AppsLastLockContinueFailCnt = IIF((tals.AppsLoginContinueFailCnt + 1) IN (5,8,10) OR (tals.AppsLoginContinueFailCnt + 1) > 10,tals.AppsLoginContinueFailCnt + 1,tals.AppsLastLockContinueFailCnt),
						   tals.AppsLastFreeLock,
						   tals.AppsIdLastLogin, 
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
						   tals.AppType,
						   tals.RecordState
					FROM #sTmpAppsLoginStatus tals
					FOR JSON PATH
				);



				EXEC spa.SetFinAppLoginStatus @pBaseJson = @pBaseJson,      -- nvarchar(max)
										    @pJson = @sSetAppsLoginStatusJson,   -- nvarchar(max)
										    @pMainCompNo = @pMainCompNo,             -- int
											--@pAppType = @pAppType, --2021 Add AppType -kim 
										    @pErrCode = @sExecErrcode OUTPUT, -- int
										    @pErrMsg = @sExecErrMsg OUTPUT    -- nvarchar(200) 

				IF @sExecErrcode <> 0
				BEGIN
					SET @pErrCode = @sExecErrcode;
					SET @pErrMsg = @sExecErrMsg;
					RAISERROR(@sExecErrMsg,16,1);
				END
			END
			ELSE IF EXISTS(SELECT 1 
						   FROM #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl
						   WHERE LoginStatus = 'SUCCESS')
			BEGIN
				SET @sSetAppsLoginStatusJson = (
					SELECT tals.DialCode ,
						   tals.Tel,
						   tals.CrtTimestamp,
						   AppsLoginContinueFailCnt = 0,
						   AppsLastLoginSuccess = @sNow,
						   tals.AppsLastLoginFail,
						   tals.AppsLastLock,
						   tals.AppsLastLockContinueFailCnt,
						   tals.AppsLastFreeLock,
						   tals.AppsIdLastLogin, 
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
						    tals.AppType,
						   tals.RecordState
					FROM #sTmpAppsLoginStatus tals
					FOR JSON PATH
				);



				EXEC spa.SetFinAppLoginStatus @pBaseJson = @pBaseJson,      -- nvarchar(max)
										    @pJson = @sSetAppsLoginStatusJson,   -- nvarchar(max)
										    @pMainCompNo = @pMainCompNo,  
										--	@pAppType = @pAppType, --2021 Add AppType -kim -- int
										    @pErrCode = @sExecErrcode OUTPUT, -- int
										    @pErrMsg = @sExecErrMsg OUTPUT    -- nvarchar(200) 

				IF @sExecErrcode <> 0
				BEGIN
					SET @pErrCode = @sExecErrcode;
					SET @pErrMsg = @sExecErrMsg;
					RAISERROR(@sExecErrMsg,16,1);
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
				EXEC spa.WriteJsonSpLog  @sProcedureName, @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
			END;
		ELSE
			THROW;  
	END CATCH

    IF OBJECT_ID('tempdb..#sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl') IS NOT NULL
        DROP TABLE #sBaseDataSet_FinanceApps_SetProcessAppsLoginInfoDtl

    IF OBJECT_ID('tempdb..#sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl') IS NOT NULL
        DROP TABLE #sDataSet_FinanceApps_SetProcessAppsLoginInfoDtl;

	IF OBJECT_ID('tempdb..#sTmpAppsLoginStatus') IS NOT NULL
        DROP TABLE #sTmpAppsLoginStatus;
		
END



GO
