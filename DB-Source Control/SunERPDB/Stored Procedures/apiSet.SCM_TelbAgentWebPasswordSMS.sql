SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_TelbAgentWebPasswordSMS](
/*
	版面:R#52777,OP#23490, 代理登入密碼（代理戶口）（E城）
	2019-07-17 新SCM系統才發

	DECLARE
		@sAgentCodeIn	VARCHAR(14) = '1000031235',
		@sErrCode		INT = 0,
		@sErrMsg		NVARCHAR(200)

	EXEC [apiSet].[SCM_TelbAgentWebPasswordSMS] @sAgentCodeIn, @sErrCode OUTPUT, @sErrMsg OUTPUT

	SELECT @sErrCode, @sErrMsg
*/
	@pAgentCodeIn	VARCHAR(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE @sMainCompNo		INT = 95,
			@sQueXML			XML,
			@sProcsType			VARCHAR(50)

	BEGIN TRY
		IF EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'ON_TELB' AND mst.wValue = 'Y') --新SCM系統才發
		BEGIN
			IF ISNULL(@pAgentCodeIn,'') = ''
			BEGIN
				SET @pErrCode = 1000
				SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING'
				RAISERROR(@pErrMsg,16,1)
			END

			IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn)
			BEGIN
				SET @pErrCode = 4003
				SET @pErrMsg = N'ERR_AGENT_NOT_FOUND'
				RAISERROR(@pErrMsg,16,1)
			END

			SELECT @sQueXML = (SELECT @pAgentCodeIn AS AgentCodeIn
							FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [RollsMary].[spa].[SetQueProcs] 'SCMV3_TELB_AGENT_WEBPW_SMS', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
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
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	--*/
END 
GO
