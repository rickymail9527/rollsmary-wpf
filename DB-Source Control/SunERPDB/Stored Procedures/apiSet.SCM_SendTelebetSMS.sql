SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_SendTelebetSMS](
/*
	版面:R#54757,OP#23490 重發密碼(代理戶口/電投戶口)（E城）
		 R#54659,OP#23490, 重設密碼(代理戶口/電投戶口)（E城）
		 R#54658,OP#23490, 新增客人(代理戶口/電投戶口)（E城）

	DECLARE
		@sCustomerRID	BIGINT = 3300020144,
		@sSMSType		VARCHAR(20) = 'ResendPw',
		@sErrCode		INT = 0,
		@sErrMsg		NVARCHAR(200)

	EXEC [apiSet].[SCM_SendTelebetSMS] @sCustomerRID, @sSMSType, @sErrCode OUTPUT, @sErrMsg OUTPUT

	SELECT @sErrCode, @sErrMsg
*/
	@pCustomerRID	BIGINT,
	@pSMSType		VARCHAR(20), --ResendPw (重發密碼) / ResetPw (重設密碼)/ CreateLogin (新增客人)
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
		
		IF ISNULL(@pCustomerRID,0) <= 0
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

		IF @pSMSType NOT IN ('ResendPw','ResetPw','CreateLogin')
		BEGIN
			SET @pErrCode = 4004
			SET @pErrMsg = N'ERR_SMSTYPE_NOT_EXISTS'
			RAISERROR(@pErrMsg,16,1)
		END

		IF(@pSMSType = 'ResendPw')
		BEGIN
			SET @sProcsType = 'SCMV3_TELB_RESENDPW_SMS'
		END
		ELSE IF(@pSMSType = 'ResetPw')
		BEGIN
			SET @sProcsType = 'SCMV3_TELB_RESETPW_SMS'
		END
		ELSE IF(@pSMSType = 'CreateLogin')
		BEGIN
			SET @sProcsType = 'SCMV3_TELB_NEWCUSTOMER_SMS'
		END

		SELECT @sQueXML = (SELECT @pCustomerRID AS CustomerRID
						FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [RollsMary].[spa].[SetQueProcs] @sProcsType, @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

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
