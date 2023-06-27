SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsCFAgentChipInt](
/*

*/
	@pRebateApplicationRid	BIGINT,
	@pErrCode					INT = 0 OUTPUT,
	@pErrMsg					NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE @sMainCompNo		INT = 95,
			@sQueXML			XML

	BEGIN TRY
		IF NOT EXISTS(SELECT 1 
		FROM dbo.RebateApplication ra
		WHERE ra.RowID = @pRebateApplicationRid)
		BEGIN
			SET @pErrCode = 1000
			SET @pErrMsg = N'ERR_SMSTYPE_NOT_EXISTS'
			RAISERROR(@pErrMsg,16,1)
		END

		SELECT @sQueXML = (
						SELECT @pRebateApplicationRid AS RebateApplicationRid
						FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [RollsMary].[spa].[SetQueProcs] 'CF_AGENT_CHIPINT', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;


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
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	--*/
END 

SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
