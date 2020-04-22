SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSMSWithIOUWarn](
	@pSmsXML		XML,
	@pSmsMsgXML		XML,
	@pSmsTelDtlXML	XML,
	@pIOUWarnXML    XML, --發送SMS后需要把eIOUWarn中的狀態改成 I(發送中)
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount		INT = 0

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    EXEC [spa].[SetProcessSMS] @pSmsXML,@pSmsMsgXML,@pSmsTelDtlXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg

		--改變sp
		EXEC [spa].[SetProcessIOUWarn] @pIOUWarnXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
RETURN 0
GO
