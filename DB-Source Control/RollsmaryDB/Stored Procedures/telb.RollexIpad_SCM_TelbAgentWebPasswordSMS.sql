SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[RollexIpad_SCM_TelbAgentWebPasswordSMS](
/*
	版面:新SCM系統，Ipad通過Rollex.Web開戶的時候要發送代理登入密碼SMS

	DECLARE
		@sAgentCodeIn	VARCHAR(14) = '1000031235'

	EXEC [telb].[RollexIpad_SCM_TelbAgentWebPasswordSMS] @sAgentCodeIn
*/
	@pAgentCodeIn	VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE @sMainCompNo		INT = 95,
			@sErrCode				INT,
			@sErrMsg			NVARCHAR(200)

	BEGIN TRY
		EXEC SUNERP.apiSet.SCM_TelbAgentWebPasswordSMS @pAgentCodeIn = @pAgentCodeIn,           -- varchar(14)
		                                               @pErrCode = @sErrCode OUTPUT, -- int
		                                               @pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)
		IF @sErrCode <> 0 
		BEGIN
			RAISERROR (@sErrMsg, 16, 1);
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
			
	    IF ISNULL(@sErrCode, 0) = 0 BEGIN
	        SET @sErrCode = 999;
	    END
	    SET @sErrMsg = CONCAT(@sErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@sErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
END 
GO
