SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[Finance_SetAppsAccountInfo]
(
	/*
		exec [spq].[Finance_SetAppsAccountInfo] '853', '123456789','99000000010048',  'PW_AUTH', 'F', 'ANDROID', 'ACS iPhone', 0,'0' , 0

	*/
	@pDialCode		VARCHAR(50) = '',
	@pTel			VARCHAR(50) = '',
	@pAgentCodeIn	VARCHAR(50) = '',
	@pActionType	NVARCHAR(50) = '',
	@pActionStatus	NVARCHAR(1) = '',
	@pDeviceType	NVARCHAR(50) = '',
	@pDeviceName	NVARCHAR(50) = '',


	@pErrCode		INT = 0	 OUTPUT,
	@pErrMsg		NVARCHAR(1000) OUTPUT,
	@pReturnRID		BIGINT = 0 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @pTransInfoJsonData				NVARCHAR(MAX);
	
	/* dbml */
	--SELECT @pReturnRID
	--RETURN

	SET @pTransInfoJsonData =  (
			SELECT
					wRowID = 0,
					wDialCode = @pDialCode,
					wTel = @pTel,
					wAgentCodeIn = @pAgentCodeIn,
					wActionType =  @pActionType,
					wActionStatus = @pActionStatus,
					wRefRid = 0,
					wDeviceName = @pDeviceName,
					wDeviceType = @pDeviceType
			FOR JSON PATH
		);

		----------------Login SMS-------------------------------------------------------------------------------
		DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
		@sXML_RelatedAgentSMSQue XML;

		SET @sJsonSMSQueRequest
			= N'{"pSMSType":"AGENT_LOGIN","pAgentCodeIn":"'+@pAgentCodeIn+'","pDialCode":"'+@pDialCode+'","pTel":"'+@pTel+'","pUpdDT":"' + CAST(GETDATE() AS VARCHAR(50)) + N'"}';
		
		SET @sXML_RelatedAgentSMSQue =
		(
			SELECT --TOP 1
				0								AS RowID,
				95								AS CompNo,
				'AGENT_LOGIN'					AS SMSType,
				0								AS ReferRID,
				''								AS UUID,
				@sJsonSMSQueRequest				AS JsonRequest,
				''								AS JsonContent,
				'O'								AS RecStatus,
				GETDATE()						AS CrtDT,
				0								AS CrtBy,
				GETDATE()						AS UpdDT,
				0								AS UpdBy,
				''								AS Response,
				5								AS Priority,
				GETDATE()						AS ActionDT
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		
		EXEC spa.SetSMSQueProcs
			@pXML = @sXML_RelatedAgentSMSQue,
			@pActionType = 'I',
			@pMainCompNo = 99,
			@pTestMode = 0,
			@pIsReturnRID = 'N',
			@pNonceToken = '',
			@pErrCode = 0,
			@pErrMsg = '';
		----------------Login SMS-------------------------------------------------------------------------------

		SELECT @pTransInfoJsonData

		EXEC spa.SetProcessFinanceAppsAccountInfo @pActionType = 'SET_ACC_ACTION_HIST',               -- char(30)
													@pJsonData = @pTransInfoJsonData,                -- nvarchar(max)
													@pErrCode = @pErrCode OUTPUT,    -- int
													@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
													@pReturnRID = @pReturnRID OUTPUT-- bigint
	
	SELECT @pReturnRID
						
END
--SELECT '[Finance_SetAppsAccountInfo]' , @pErrMsg, @pReturnRID
GO
