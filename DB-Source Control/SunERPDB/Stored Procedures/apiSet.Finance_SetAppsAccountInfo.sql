SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetAppsAccountInfo]
(
	/*
		exec [apiSet].[Finance_SetAppsAccountInfo] '853', '123456789','99000000010048',  'PW_AUTH', 'F', 'MACAU', 0,'0' , 0

	*/
	@pDialCode		VARCHAR(50) = '',
	@pTel			VARCHAR(50) = '',
	@pAgentCodeIn	VARCHAR(50) = '',
	@pActionType	NVARCHAR(50) = '',
	@pActionStatus	NVARCHAR(1) = '',
	@pAppType		VARCHAR(20), --2021 Add AppType -kim 
	@pErrCode		INT = 0	OUTPUT,
	@pErrMsg		NVARCHAR(1000) = '' OUTPUT,
	@pReturnRID		BIGINT = 0 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sTransInfoJsonData	NVARCHAR(MAX),
	        @sNow               DATETIME2 = dbo.fnUTC8Now();
	
	/* dbml */
	IF 1 = 0 BEGIN
		SELECT @pReturnRID
	END

	SET @sTransInfoJsonData = (
		SELECT
			wRowID = 0,
			wDialCode = @pDialCode,
			wTel = @pTel,
			wAgentCodeIn = @pAgentCodeIn,
			wActionType =  @pActionType,
			wActionStatus = @pActionStatus,
			wRefRid = 0,
			wAppType = @pAppType	--2021 Add AppType	
		FOR JSON PATH
	);
	
	----------------Login SMS-------------------------------------------------------------------------------
	DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
		    @sXML_RelatedAgentSMSQue XML;

	SET @sJsonSMSQueRequest
		= N'{"pSMSType":"AGENT_LOGIN","pCompNo":95,"pAgentCodeIn":"'+@pAgentCodeIn+'","pDialCode":"'+@pDialCode+'","pTel":"'+@pTel+'","pUpdDT":"' + CAST(@sNow AS VARCHAR(50)) + N'"}';
		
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
			@sNow						AS CrtDT,
			0								AS CrtBy,
			@sNow						AS UpdDT,
			0								AS UpdBy,
			''								AS Response,
			5								AS Priority,
			@sNow						AS ActionDT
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

	--SELECT @sTransInfoJsonData

	EXEC spa.SetProcessFinanceAppsAccountInfo @pActionType = 'SET_ACC_ACTION_HIST',               -- char(30)
											  @pJsonData = @sTransInfoJsonData,                -- nvarchar(max)
											 -- @pAppType = @pAppType, --2021 Add AppType -kim 
											  @pErrCode = @pErrCode OUTPUT,    -- int
											  @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
											  @pReturnRID = @pReturnRID OUTPUT-- bigint
	
	SELECT @pReturnRID
						
END
GO
