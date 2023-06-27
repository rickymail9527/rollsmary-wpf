SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_StartTeleBettingSMS](
/*
	版面:R#52776,OP#23490 第一口電投訊息(E城)

	DECLARE
		@sCustomerRID	BIGINT = 3300020144,
		@sCapitalAmt	NUMERIC(18,4) = 100000,
		@sGunner		NVARCHAR(50) = N'電投員工test1',
		@sErrCode		INT = 0,
		@sErrMsg		NVARCHAR(200)

	EXEC [apiSet].[SCM_StartTeleBettingSMS] @sCustomerRID, @sCapitalAmt, @sGunner, @sErrCode OUTPUT, @sErrMsg OUTPUT

	SELECT @sErrCode, @sErrMsg
*/
	@pCustomerRID	BIGINT,
	@pCapitalAmt	NUMERIC(18,4),
	@pGunner		NVARCHAR(50),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE @sMainCompNo		INT = 95,
			@sQueXML			XML

	BEGIN TRY
		
		IF ISNULL(@pCustomerRID,0) <= 0 OR ISNULL(@pCapitalAmt,0) <= 0 OR ISNULL(@pGunner,'') = ''
		BEGIN
			SET @pErrCode = 1000
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING'
			RAISERROR(@pErrMsg,16,1)
		END

		IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mCustomer mc WHERE mc.RowID = @pCustomerRID)
		BEGIN
			SET @pErrCode = 4003
			SET @pErrMsg = N'ERR_CUST_NOT_FOUND'
			RAISERROR(@pErrMsg,16,1)
		END

		--SELECT @sQueXML = (SELECT @pCustomerRID AS CustomerRID,
		--						  @pCapitalAmt AS CapitalAmt,
		--						  @pGunner  AS Gunner
		--				FOR XML RAW('Record'), ROOT('DataSet'));

		--EXEC [RollsMary].[spa].[SetQueProcs] 'SCMV3_START_TELEBETTING_SMS', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

		--SMS
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;


			--SELECT @sRowID = twt.RowID,
			--	@sAgentCodeIn = twt.AgentCodeIn,
			--	@sCompNo = twt.CompNo,
			--	@sCageCodeIn = twt.CageCodeIn
			--FROM dbo.TelebetWalletTran twt
			--	WHERE twt.UUID = @pUUID
			--		AND twt.SysStatus = 'O'

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_TELB_STARTBET","pRowID":' + CAST(@pCustomerRID AS VARCHAR(20)) + N',"pCageCName":null,"pCageEName":null,"pCompNo":97,"pCapitalAmt":'+ CAST(@pCapitalAmt AS VARCHAR(30))+',"pGunner":"'+@pGunner+N'","pCageCodeIn":null,"pUpdBy":null}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					97								AS CompNo,
					'MTB_TELB_STARTBET'				AS SMSType,
					@pCustomerRID					AS ReferRID,
					''								AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					0							AS CrtBy,
					GETDATE()						AS UpdDT,
					0							AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC spa.SetSMSQueProcs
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
