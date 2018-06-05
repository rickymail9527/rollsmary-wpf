SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsEasyBetDailySum] (
	@pDate			DATE = NULL,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
	/*
		exec [spa].[SetQueProcsEasyBetDailySum] '2017-08-11', 0, ''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @vXML			XML,
			@sAgentCodeIn	VARCHAR(14),
			@sCount			INT = 0,
			@sID			INT = 0 

	IF (@pDate IS NULL)
	BEGIN 
		SET @pDate = GETDATE()
	END
	
	BEGIN TRY
		SET @sID = @sID + 1;
		-- Loop AgentCodeIn to add queue process
		SELECT @vXML= (SELECT 
						   	@pDate as pDate
						FOR XML RAW('Record'), ROOT('DataSet'))

		--select @vXML
		EXEC [spa].[SetQueProcs] 'SUNPEOPLEDAILYEASYBETSMS', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
		IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
