SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentLoginActive]
(
/*
    版面: 

	/*
		DECLARE @pErrCode int =0 ,
				@pErrMsg NVARCHAR(2000) ='';
		DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
		exec [apiSet].[Finance_SetAgentLoginActive] '1000032330', '86 ',
		'13530000000',
		@pErrCode output ,@pErrMsg output;
		select @pErrCode As pErrCode, @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.FinanceAppsLoginInfo WHERE AppsLastLoginSuccess >=@sNow ORDER BY AppsLastLoginSuccess DESC
	*/
*/
	@pAgentCodeIn VARCHAR(14),
	@pDialCode VARCHAR(5),
	@pTel varchar(20),
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
	DECLARE @sBeginTranCount	INT = 0,
	        @sMainCompNo INT = 0,
		    @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sUpdBy BIGINT = 100000001; --Apps交易 经手人

	DECLARE @sNewAppsPassword VARCHAR(100)

	DECLARE @sTestMode	INT = 0,
	        @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = @sNow,  -- For Checking Update is valid
			@sBaseJson NVARCHAR(MAX);

	SET @sBaseJson = (
		SELECT @sTestMode AS TestMode,
			   @sNonceToken AS NonceToken,
			   @sLastUpdDT AS LastUpdDT
		FOR JSON PATH
		);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';


	BEGIN TRY

		IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' 
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END	

		IF NOT EXISTS (SELECT 1 
					   FROM Rollsmary.dbo.eUsrSMSTel eust 
					   INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn 
					   WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
							 eust.wDialCode = @pDialCode AND
							 eust.wTel = @pTel AND
							 eust.wAgentCodeIn = @pAgentCodeIn AND
							 eust.wType IN ('AGENT','AUTH') AND
							 ma.wStatus = 'A' AND
							 ma.wType IN ('AGENT','AUTH') AND
							 eust.wStatus <> 'T')
		BEGIN
			SET @pErrCode = 8007;
			SET @pErrMsg = 'ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT';
			RAISERROR(@pErrMsg,16,1);
		END

		IF (SELECT ali.IsActive 
			FROM  dbo.FinanceAppsLoginInfo ali   
			WHERE ali.DialCode = @pDialCode AND
				  ali.Tel = @pTel AND
				  ali.AgentCodeIn = @pAgentCodeIn) = 'N' 
        BEGIN
			SET @pErrCode = 8014;
			SET @pErrMsg = N'ERR_AGENT_IS_TERMINATE';
			RAISERROR(@pErrMsg,16,1);
		END

		IF (
		--Get Same Password from dialCode + Tel
			SELECT TOP 1 ISNULL(ali.AppsPassword, '')
			FROM dbo.FinanceAppsLoginInfo ali  
			WHERE ali.DialCode = @pDialCode 
				AND ali.Tel = @pTel  
				AND ali.AppsPassword <> ''
			) = ''
		BEGIN
			SET @pErrCode = 8014;
			SET @pErrMsg = N'ERR_AGENT_IS_TERMINATE';
			RAISERROR(@pErrMsg,16,1);
		END
		ELSE 
		BEGIN
			--Get Same Password from dialCode + Tel
			SELECT TOP 1 @sNewAppsPassword = ali.AppsPassword
			FROM dbo.FinanceAppsLoginInfo ali  
			WHERE ali.DialCode = @pDialCode 
				AND ali.Tel = @pTel  
				AND ali.AppsPassword <> ''
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		BEGIN
			DECLARE @sFinanceAppsLoginInfo_Json NVARCHAR(MAX);

			IF EXISTS (SELECT 1 
					   FROM dbo.FinanceAppsLoginInfo ali  
					   WHERE ali.DialCode = @pDialCode AND
						     ali.Tel = @pTel AND
							 ali.AgentCodeIn = @pAgentCodeIn)
			BEGIN
				SET @sFinanceAppsLoginInfo_Json =	(
					SELECT ali.DialCode,
						   ali.Tel,
						   ali.AgentCodeIn,
						   ali.IsActive,
						   AppsPassword = @sNewAppsPassword,
						   ali.AppsPrivatePassword,
						   ali.CrtTimestamp,
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
					       'U' AS  RecordState
				FROM dbo.FinanceAppsLoginInfo ali 
				WHERE ali.DialCode = @pDialCode AND
					  ali.Tel = @pTel AND
					  ali.AgentCodeIn = @pAgentCodeIn          
				FOR JSON PATH
				)
			END
			ELSE BEGIN
				SET @sFinanceAppsLoginInfo_Json =	(
					SELECT DialCode = @pDialCode,
						   Tel = @pTel,
						   AgentCodeIn = @pAgentCodeIn,
						   IsActive = 'Y',
						   AppsPassword = @sNewAppsPassword,
						   AppsPrivatePassword = '',
						   CrtTimestamp = @sNow,
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
						   RecordState = 'I'
				FOR JSON PATH
			)	
			END 

           EXEC spa.SetFinanceAppsLoginInfo @pBaseJson = @sBaseJson,      -- nvarchar(max)
									 @pJson = @sFinanceAppsLoginInfo_Json,   -- nvarchar(max)
									 @pMainCompNo = @sMainCompNo,             -- int
									 @pErrCode = @pErrCode OUTPUT, -- int
									 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200) 
		END 

		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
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
END
GO
