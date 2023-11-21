SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetUserLoginPassword]
(
/*
    版面: 

	/*
		DECLARE @pErrCode int =0 ,
				@pErrMsg NVARCHAR(2000) ='';
		DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
		exec [apiSet].[FinApp_SetUserLoginPassword] '1000032330', 
		'13530000000','JnQRHMbqNJ6Ipfofq5V4','MACAU',
		@pErrCode output ,@pErrMsg output;
		select @pErrCode As pErrCode, @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.FinanceAppsLoginInfo WHERE AppsLastLoginSuccess >=@sNow ORDER BY AppsLastLoginSuccess DESC
	*/
*/
	@pDialCode VARCHAR(5),
	@pTel varchar(20),
	@pNewAppsPassword VARCHAR(100),
	@pAppType VARCHAR(20),  --2021 Add AppType -kim 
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

		IF ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' OR ISNULL(@pNewAppsPassword,'') = ''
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
							 eust.wType IN ('AGENT','AUTH') AND
							 ma.wStatus IN ('A', 'I') AND
							 ma.wType IN ('AGENT','AUTH') AND
							 eust.wStatus <> 'T')
		BEGIN
			SET @pErrCode = 8007;
			SET @pErrMsg = 'ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT';
			RAISERROR(@pErrMsg,16,1);
		END

		IF (SELECT TOP(1) 
				ali.SysStatus
			FROM  dbo.FinAppLoginInfo ali   
			WHERE ali.DialCode = @pDialCode 
			AND   ali.Tel = @pTel ) = 'T' --AND ali.AppType = @pAppType
        BEGIN
			SET @pErrCode = 8014;
			SET @pErrMsg = N'ERR_AGENT_IS_TERMINATE';
			RAISERROR(@pErrMsg,16,1);
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN
			DECLARE @sFinAppLoginInfo_Json NVARCHAR(MAX);

			IF EXISTS (SELECT TOP 1 1 
					   FROM dbo.FinAppLoginInfo ali  
					   WHERE ali.DialCode = @pDialCode AND
						     ali.Tel = @pTel)
			BEGIN
				-- 密碼跟電話號碼 不跟電話+AGENT
				SET @sFinAppLoginInfo_Json =	(
					SELECT ali.DialCode,
						   ali.Tel,
						   CASE WHEN ali.IsActive = 'N' THEN 'Y' ELSE ali.IsActive END AS IsActive, -- 當原本的綁定在 BO 刪除後, dbo.FinAppLoginInfo 還會存在Data 及IsActive = 'N', 之後再次綁定時需要把IsActive 改做 "Y", 否則用戶不能成功激活
						   AppsPassword = @pNewAppsPassword,
						   ali.AppsPrivatePassword,
						   ali.CrtTimestamp,
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
					       'U' AS  RecordState
				FROM dbo.FinAppLoginInfo ali 
				WHERE ali.DialCode = @pDialCode 
					  AND ali.Tel = @pTel 
					  --AND ali.AppType = @pAppType
					  --AND ali.AgentCodeIn = @pAgentCodeIn          
				FOR JSON PATH
				)
			END
			ELSE BEGIN
				SET @sFinAppLoginInfo_Json =	(
					SELECT DialCode = @pDialCode,
						   Tel = @pTel,
						   IsActive = 'Y',
						   AppsPassword = @pNewAppsPassword,
						   AppsPrivatePassword = '',
						   CrtTimestamp = @sNow,
						   UpdBy = @sUpdBy,
						   UpdDT = @sNow,
						   RecordState = 'I'
				FOR JSON PATH
			)	
			END 

           EXEC spa.SetFinAppLoginInfo @pBaseJson = @sBaseJson,      -- nvarchar(max)
									 @pJson = @sFinAppLoginInfo_Json,   -- nvarchar(max)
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
