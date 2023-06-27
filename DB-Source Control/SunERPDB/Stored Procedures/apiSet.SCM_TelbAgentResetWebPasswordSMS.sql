SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_TelbAgentResetWebPasswordSMS](
/*
	版面: 2019-07-31 R#60822,重發代理登入密碼（代理戶口）（E城）

	DECLARE
		@sAgentCodeIn	VARCHAR(14) = '1000031235',
		@sErrCode		INT = 0,
		@sErrMsg		NVARCHAR(200)

	EXEC [apiSet].[SCM_TelbAgentResetWebPasswordSMS] @sAgentCodeIn, @sErrCode OUTPUT, @sErrMsg OUTPUT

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
		--IF EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'ON_TELB' AND mst.wValue = 'Y') --新SCM系統才發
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

			--SELECT @sQueXML = (SELECT @pAgentCodeIn AS AgentCodeIn
			--				FOR XML RAW('Record'), ROOT('DataSet'));

			--EXEC [RollsMary].[spa].[SetQueProcs] 'SCMV3_TELB_AGENT_RESET_WEBPW_SMS', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

			--SMS
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;

			DECLARE @sVarUpdBy VARCHAR(14) = CAST(1000000000 AS VARCHAR(14))

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_TELB_AGENT_RESET_WEBPW","pAgentCodeIn":"' + @pAgentCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					97								AS CompNo,
					'MTB_TELB_AGENT_RESET_WEBPW'	AS SMSType,
					cast(@pAgentCodeIn AS bigint)	AS ReferRID,
					''								AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					1000000000						AS CrtBy,
					GETDATE()						AS UpdDT,
					1000000000						AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC SUNERP.spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = 97,
				@pTestMode = 0,
				@pIsReturnRID = 'N',
				@pNonceToken = '',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
			--end sms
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
