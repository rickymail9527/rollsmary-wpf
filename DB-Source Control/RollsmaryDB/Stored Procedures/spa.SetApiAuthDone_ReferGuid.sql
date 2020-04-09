SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetApiAuthDone_ReferGuid] (
	@pReferGuid VARCHAR(50),
	@pGUID VARCHAR(30),
	@pIsSuccess CHAR(1) = 'N',
	@pQueryStr NVARCHAR(MAX) = '',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetTransferCentre
	*/
	SET NOCOUNT ON;

	DECLARE 
		@sMainCompNo INT = 10,
		@sBeginTranCount INT = 0,
		@sXMLStr XML,
		@sRequestID BIGINT

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,@pErrMsg = '';
	
	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	--SELECT 0 RETURN;

	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			SELECT TOP 1 @sRequestID = RowID FROM dbo.eApiAuthTran eaat WHERE eaat.wReferGuid = @pReferGuid

			IF ISNULL(@sRequestID,'') <> ''
			BEGIN

			---------------------------------------------------------------------------------------------------
				-- Insert Detail
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID = @sRequestID
						,wProcessID = CASE WHEN @pIsSuccess = 'Y' THEN 'RESPONSE_SUCCESS' ELSE 'RESPONSE_FAIL' END 
						,wStartDateTime = dbo.fnUTC8Now()									
						,wQueryStr = @pQueryStr						
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN					
					RAISERROR (@pErrMsg, 16, 1);     
				END		

			---------------------------------------------------------------------------------------------------

				-- Update Header
				SET @sXMLStr = (
					SELECT
						RowID 
						,wType
						,wProcessType
						,wAgentCodeIn
						,wAgentCodeIn_Auth
						,wCurDateTime
						,wReferGuid
						,wGuid=@pGUID
						,wStatus=CASE WHEN @pIsSuccess = 'Y' THEN 'C' ELSE 'F' END 
						,wOneTimePassword						
						,wFailCnt
						,wIVRFailCnt
						,wSysFailCnt
						,wResetOTPCnt
					from 
						dbo.eApiAuthTran h
					where 
						h.RowID =@sRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);				

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END

			END
			---------------------------------------------------------------------------------------------------

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END
		if @pErrMsg<>@sCatchErrorMessage
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
						
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

END

GO
