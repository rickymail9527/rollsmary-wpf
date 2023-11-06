SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppsApiAuthDone] (
	@pRequestID BIGINT = 0,
	@pUUID VARCHAR(30),
	@pIsSuccess CHAR(1) = 'N',
	@pQueryStr NVARCHAR(MAX) = '',
	@pAppType VARCHAR(20), --2021 Add AppType -kim 
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
	)
AS
BEGIN
	/*
	版面: API
	*/
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
		    @sNow	DATETIME2 = dbo.fnUTC8Now();

	DECLARE @sNonceToken VARCHAR(64) = '',
	        @sTestMode INT =0,			
			@sLastUpdDT datetime2(7) = @sNow,  -- For Checking Update is valid
			@sMainCompNo INT = 0,
			@sBaseJson NVARCHAR(MAX);

	SET @sBaseJson = (
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
		);

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,@pErrMsg = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		-- Insert Detail
		DECLARE @sApiAuthTranDtl_Json NVARCHAR(MAX);

		SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					@pRequestID AS RefRowID,
					CASE WHEN @pIsSuccess = 'Y' THEN 'RESPONSE_SUCCESS' WHEN @pIsSuccess = 'L' THEN 'RESPONSE_LOG' ELSE 'RESPONSE_FAIL' END  AS ProcessID,
					@sNow AS StartDateTime,
					@pQueryStr AS QueryStr,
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

		IF	@pIsSuccess <> 'L'
		BEGIN

			DECLARE @sApiAuthTran_Json NVARCHAR(MAX);

			SET @sApiAuthTran_Json = (
				SELECT aat.RowID,
					aat.RecType,
					aat.ProcessType,
					aat.AgentCodeIn,
					aat.DialCode,
					aat.Tel,
					aat.AgentCodeIn_Auth,
					aat.CrtTimestamp,
					aat.ReferGuid,
					UUID = IIF(ISNULL(@pUUID,'')  = '',aat.UUID,@pUUID),
					aat.OneTimePassword,
					aat.PasswordType,
					CASE WHEN @pIsSuccess = 'Y' THEN 'C' ELSE 'F' END  AS RecStatus,
					aat.FailCnt,
					aat.SysFailCnt,
					aat.ResetOTPCnt,
					aat.IVRFailCnt,
					@pAppType AS AppType,
					'U' AS RecordState
				   FROM dbo.FinanceAppsApiAuthTran aat
				   WHERE aat.RowID = @pRequestID
				   FOR JSON PATH
			)

			EXEC spa.SetFinanceAppsApiAuthTran @pBaseJson = @sBaseJson,           
									@pJson = @sApiAuthTran_Json,           
									@pMainCompNo = @sMainCompNo,       
									@pReturnResultSet = 'N',      
									--@pAppType = @pAppType, --2021 Add AppType -kim 
									@pErrCode = @pErrCode OUTPUT, 
									@pErrMsg = @pErrMsg OUTPUT  
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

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
