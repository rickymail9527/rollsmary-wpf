SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[SetUnlockFinanceAppAgentTel]
(
/*
	OP#40958,R#5724,[UI] UnLock IVR & Account V2
	
	版面: Agent Summary > Get Agent Tel Lock Status 獲取戶口電話鎖定狀態


	EXEC [spq].[SetUnlockFinanceAppAgentTel] @pAgentCodeIn = '1000010856', @pDialCode = '853', @pTel = '66660000', @pLockType = 'ACCOUNT_LOCK', @pUpdBy = 0, @pErrCode = 0, @pErrMsg = ''

	EXEC [spq].[SetUnlockFinanceAppAgentTel] @pAgentCodeIn = '1000010053', @pDialCode = '86', @pTel = '99999999', @pLockType = 'OTP_LOCK', @pUpdBy = 0, @pErrCode = 0, @pErrMsg = ''
	EXEC [spq].[SetUnlockFinanceAppAgentTel] @pAgentCodeIn = '1000010053', @pDialCode = '86', @pTel = '99999999', @pLockType = 'IVR_LOCK', @pUpdBy = 0, @pErrCode = 0, @pErrMsg = ''
*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),
	@pLockType          VARCHAR(50), -- ACCOUNT_LOCK, IVR_LOCK, OTP_LOCK, OTP_RESET_LOCK
	@pUpdBy             BIGINT,
	@pAppType			VARCHAR(20), --2021 Add AppType,OP#41838

	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sTestMode			INT = 0

	DECLARE @sNonceToken        VARCHAR(64) = '',			
			@sLastUpdDT         DATETIME2(7) = @sNow,  -- For Checking Update is valid
			@sMainCompNo        INT = 0,
			@sBaseJson          NVARCHAR(MAX);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	SET @sBaseJson = (	--default base json
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
	);


	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END
	
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		BEGIN

			IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.eUsrSMSTel eust
				INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentCodeIn = eust.wAgentCodeIn
				WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
					AND eust.wDialCode = @pDialCode 
					AND eust.wTel = @pTel 
					AND eust.wType IN ('AGENT','AUTH') 
					AND ma.wStatus = 'A' 
					AND ma.wType IN ('AGENT','AUTH') 
					AND eust.wStatus <>'T'
			)
			BEGIN
				SET @pErrCode = 8004;
				SET @pErrMsg = N'ERR_TEL_NOT_EXISTS';
				RAISERROR (@pErrMsg, 16, 1); 
			END

			
			IF @pLockType = 'ACCOUNT_LOCK' BEGIN -- Apps Login

				DECLARE @sSetAppsLoginStatusJson NVARCHAR(MAX)

				SELECT TOP (1) *
				INTO #sTmpAppsLoginStatus
				FROM [dbo].FinAppLoginStatus als --OP#41838, use FinAppLoginStatus replace [FinanceAppsLoginStatus]
				WHERE DialCode = @pDialCode
				AND Tel = @pTel
				AND als.AppType = @pAppType --OP#41838, add AppType
				--AND als.AgentCodeIn = '' 
				AND (als.AppsLastLock >= als.AppsLastFreeLock OR als.AppsLastFreeLock IS NULL) 
				AND (als.AppsLastLock >= DATEADD(MINUTE, -15, @sNow) AND als.AppsLastLockContinueFailCnt = 5) OR  --鎖15分鐘，
					(als.AppsLastLock >= DATEADD(MINUTE, -30, @sNow) AND als.AppsLastLockContinueFailCnt = 8) OR  --鎖30分鐘，
					(als.AppsLastLock >= DATEADD(MINUTE, -45, @sNow) AND als.AppsLastLockContinueFailCnt = 10) OR --鎖45分鐘，
					(als.AppsLastLock >= DATEADD(MINUTE, -60, @sNow) AND als.AppsLastLockContinueFailCnt = 11) OR 
					(als.AppsLastLock >= DATEADD(YEAR, -999, @sNow) AND als.AppsLastLockContinueFailCnt = 12)
				IF @@ROWCOUNT = 0 BEGIN -- not locked
					SET @pErrCode = 8020
					SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
					RAISERROR (@pErrMsg, 16, 1);     
				END

				SET @sSetAppsLoginStatusJson = (
					SELECT DialCode,
						   Tel,
						   AppType,--AgentCodeIn, ----OP#41838, use AppType replace AgentCodeIn, ref: [apiSet].[FinApp_UnlockAgentTel]
						   CrtTimestamp,
						   AppsLoginContinueFailCnt = 0,
						   AppsLastLoginSuccess,
						   AppsLastLoginFail,
						   AppsLastLock,
						   AppsLastLockContinueFailCnt,
						   AppsLastFreeLock = @sNow,
						   AppsIdLastLogin, 
						   UpdBy = @pUpdBy,
						   UpdDT = @sNow,
						   'U' AS RecordState
					FROM #sTmpAppsLoginStatus tals
					FOR JSON PATH
				);

				SELECT DialCode,
						   Tel,
						   AppType,--AgentCodeIn, ----OP#41838, use AppType replace AgentCodeIn
						   CrtTimestamp,
						   AppsLoginContinueFailCnt = 0,
						   AppsLastLoginSuccess,
						   AppsLastLoginFail,
						   AppsLastLock,
						   AppsLastLockContinueFailCnt,
						   AppsLastFreeLock = @sNow,
						   AppsIdLastLogin, 
						   UpdBy = @pUpdBy,
						   UpdDT = @sNow,
						   'U' AS RecordState	FROM #sTmpAppsLoginStatus tals

				EXEC spa.SetFinanceAppsLoginStatus @pBaseJson = @sBaseJson,           -- nvarchar(max)
												   @pJson = @sSetAppsLoginStatusJson, -- nvarchar(max)
												   @pMainCompNo = @sMainCompNo,       -- int
												   @pErrCode = @pErrCode OUTPUT,      -- int
												   @pErrMsg = @pErrMsg OUTPUT         -- nvarchar(200) 

				IF @pErrCode <> 0 BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END
			END
			ELSE BEGIN
				DECLARE @sApiAuthTranDtl_Json   NVARCHAR(MAX),
				        @sRefRowID              BIGINT,
				        @sUnlockType            VARCHAR(50),
				        @sFailLockTime          INT = 10, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
				        @sResetLockTime         INT = 1440,
				        @sIVRFailFristLockTime  INT = 60,   --IVR密碼連續錯誤輸入3次後, 鎖住的時間(分鐘)
				        @sIVRFailSecondLockTime INT = 120, --IVR密碼連續錯誤輸入6次後, 鎖住的時間(分鐘)
				        @sIVRFailOtherLockTime  INT = 1440 --IVR密碼連續錯誤輸入6次以上及為3的倍數後, 鎖住的時間(分鐘)

				SELECT @sFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
				SELECT @sResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'
				SELECT @sIVRFailFristLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_FIRST_LOCK_TIME' 
				SELECT @sIVRFailSecondLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_SECOND_LOCK_TIME'
				SELECT @sIVRFailOtherLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_OTHER_LOCK_TIME'

				SELECT TOP (1) 
					@sRefRowID = aat.RowID
				FROM [dbo].[FinanceAppsApiAuthTran] aat
				INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
				LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
				WHERE aat.AgentCodeIn = ISNULL(@pAgentCodeIn, '') AND
					  aat.DialCode = ISNULL(@pDialCode, '') AND
					  aat.Tel = ISNULL(@pTel, '') AND
					  aat.AppType = ISNULL(@pAppType, '') AND --OP#41838, add AppType
					  aatd.ProcessID LIKE @pLockType+'%' AND 
					  unlockinfo.StartDateTime IS NULL AND (
						  (aatd.StartDateTime >= DATEADD(MINUTE, @sFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
						  (aatd.StartDateTime >= DATEADD(MINUTE, @sResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK') OR
						  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailFristLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
						  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
						  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6'))
					  )
				ORDER BY aatd.StartDateTime DESC
				IF ISNULL(@sRefRowID, 0) = 0 BEGIN 
					SET @pErrCode = 8020
					SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
					RAISERROR (@pErrMsg, 16, 1);  
				END

				SET @sUnlockType = 'FREE_' + @pLockType

				-- Create FREE_OTP_LOCK / FREE_OTP_RESET_LOCK Log
				SET @sApiAuthTranDtl_Json =	(
					SELECT 0 AS RowID,
						   @sRefRowID AS RefRowID,
						   @sUnlockType AS ProcessID,
						   @sNow AS StartDateTime,
						   '' AS QueryStr,
						   'I' AS RecordState
					FOR JSON PATH
				);			  

				EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,          -- nvarchar(max)
													  @pJson = @sApiAuthTranDtl_Json,	-- nvarchar(max)
													  @pMainCompNo = @sMainCompNo,		-- int
													  @pReturnResultSet = 'N',			-- char(1)
													  @pErrCode = @pErrCode OUTPUT,		-- int
													  @pErrMsg = @pErrMsg OUTPUT		-- nvarchar(200)
				IF @pErrCode > 0 BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
	    END

	END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0 BEGIN
                IF @xstate <> 0 ROLLBACK;
		
                -- Write Log
                EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE THROW;;
	 END CATCH

	 IF OBJECT_ID('tempdb..#sTmpAppsLoginStatus') IS NOT NULL
        DROP TABLE #sTmpAppsLoginStatus
END
GO
