SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentTelSysStatus]
(
/*
	版面: 15.7 Set Agent Tel SysStatus [BO] 停用/啟用戶口電話號碼

	DECLARE 	@pErrCode INT = 0,
				@pErrMsg NVARCHAR(200) = ''

	EXEC [apiSet].[Finance_SetAgentTelSysStatus] @pAgentCodeIn = '10000000015857', @pDialCode = '852', @pTel = '98765432', @pSysStatus = 'T', @pUpdBy = 3300010001, @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT
	SELECT @pErrCode, @pErrMsg
*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),
	@pSysStatus			VARCHAR(1),
	@pUpdBy				BIGINT,

	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sMainCompNo	 INT = 0,
			@sNow			 DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sTestMode	 INT = 0,     -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	        @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT  DATETIME2(7) = @sNow,  -- For Checking Update is valid
			@sBaseJson   NVARCHAR(1000);

	DECLARE @sFinanceAppsLoginInfo_Json NVARCHAR(MAX);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	SET @sBaseJson = (
	SELECT @sTestMode AS TestMode,
		   @sNonceToken AS NonceToken,
		   @sLastUpdDT AS LastUpdDT
	FOR JSON PATH
	);

	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY
		IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		-- Agent checking AgentCodeIn exist
		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn) < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR (@pErrMsg, 16, 1);
		END	

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR (@pErrMsg, 16, 1);
		END	

		IF ISNULL(@pSysStatus, '') NOT IN ('A', 'T') BEGIN
			SET @pErrCode = 8022;
			SET @pErrMsg = 'ERR_PARAM_VALUE';
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF NOT EXISTS( SELECT 1 FROM Rollsmary.dbo.eUsrSMSTel WHERE wAgentCodeIn = @pAgentCodeIn AND wDialCode = @pDialCode AND wTel = @pTel AND wSMSGrp = 'TEL_GRP_APP' AND wStatus <> 'T') BEGIN
			SET @pErrCode = 8020
			SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @pSysStatus = 'T' AND NOT EXISTS( SELECT 1 FROM SUNERP.dbo.FinanceAppsLoginInfo WHERE AgentCodeIn = @pAgentCodeIn AND DialCode = @pDialCode AND Tel = @pTel AND SysStatus IN ('A', 'I') AND IsActive = 'Y') BEGIN
			SET @pErrCode = 8014
			SET @pErrMsg = 'ERR_AGENT_IS_TERMINATE'
			RAISERROR (@pErrMsg, 16, 1);
		END 

		IF @pSysStatus = 'A' AND NOT EXISTS( SELECT 1 FROM SUNERP.dbo.FinanceAppsLoginInfo WHERE AgentCodeIn = @pAgentCodeIn AND DialCode = @pDialCode AND Tel = @pTel AND SysStatus = 'T' AND IsActive = 'Y') BEGIN
			SET @pErrCode = 8020
			SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		BEGIN
			IF @pSysStatus = 'T' BEGIN --Disable Agent Tel
				
				-- terminate appslogininfo
				SET @sFinanceAppsLoginInfo_Json = (
					SELECT  fali.DialCode,
							fali.Tel,
							fali.AgentCodeIn,
							fali.IsActive,
							fali.AppsPassword,
							fali.AppsPrivatePassword,
							fali.CrtTimestamp,
							SysStatus = 'T',
							UpdBy = @pUpdBy,
							UpdDT = @sNow,
							'U' AS  RecordState
				FROM SUNERP.dbo.FinanceAppsLoginInfo fali 
				WHERE /*AgentCodeIn = @pAgentCodeIn
				AND */ DialCode = @pDialCode 
				AND Tel = @pTel
				AND SysStatus IN ('A', 'I')
				AND IsActive = 'Y'
				FOR JSON PATH
				)

				EXEC spa.SetFinanceAppsLoginInfo @pBaseJson   = @sBaseJson,						-- nvarchar(max)
												 @pJson		  = @sFinanceAppsLoginInfo_Json,	-- nvarchar(max)
												 @pMainCompNo = @sMainCompNo,					-- int
												 @pErrCode    = @pErrCode OUTPUT,				-- int
												 @pErrMsg     = @pErrMsg OUTPUT					-- nvarchar(200)
				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

				------------------------------------------------------------------------------------------------

				-- terminate current login
				DECLARE @sFinanceAppsRefreshToken_Json NVARCHAR(MAX);
				SET @sFinanceAppsRefreshToken_Json = (
					SELECT  
						   fart.RowID,
						   fart.CrtTimestamp,
						   fart.AppsId,
						   fart.AgentCodeIn,
						   fart.DialCode,
						   fart.Tel,
						   fart.DeviceType,
						   fart.DeviceName,
						   fart.TokenUID,
						   UpdDT = @sLastUpdDT,
						   RecStatus = 'T',
						   RecordState = 'U'
					FROM dbo.FinanceAppsRefreshToken fart 
					WHERE /*AgentCodeIn = @pAgentCodeIn
					AND */  DialCode = @pDialCode 
					AND   Tel = @pTel
					AND   RecStatus = 'A'
					FOR JSON PATH
				)

				EXEC spa.SetFinanceAppsRefreshToken @pBaseJson    = @sBaseJson,					    -- nvarchar(max)
													@pJson		  = @sFinanceAppsRefreshToken_Json, -- nvarchar(max)
													@pIsReturnRID = 'N',                            -- char(1)
													@pErrCode     = @pErrCode OUTPUT,               -- int
													@pErrMsg      = @pErrMsg OUTPUT                 -- nvarchar(200)

				IF (@pErrCode <> 0) BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
			END
			ELSE BEGIN	--Re-enable Agent Tel
				
				-- activate appslogininfo
				SET @sFinanceAppsLoginInfo_Json = (
					SELECT  fali.DialCode,
							fali.Tel,
							fali.AgentCodeIn,
							fali.IsActive,
							fali.AppsPassword,
							fali.AppsPrivatePassword,
							fali.CrtTimestamp,
							SysStatus = 'A',
							UpdBy = @pUpdBy,
							UpdDT = @sNow,
							'U' AS  RecordState
				FROM SUNERP.dbo.FinanceAppsLoginInfo fali 
				WHERE /* AgentCodeIn = @pAgentCodeIn
				AND */ DialCode = @pDialCode 
				AND Tel = @pTel
				AND SysStatus = 'T'
				AND IsActive = 'Y'
				FOR JSON PATH
				)

				EXEC spa.SetFinanceAppsLoginInfo @pBaseJson   = @sBaseJson,					 -- nvarchar(max)
												 @pJson		  = @sFinanceAppsLoginInfo_Json, -- nvarchar(max)
												 @pMainCompNo = @sMainCompNo,				 -- int
												 @pErrCode    = @pErrCode OUTPUT,			 -- int
												 @pErrMsg     = @pErrMsg OUTPUT				 -- nvarchar(200)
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
            ELSE THROW;
	 END CATCH
END
GO
