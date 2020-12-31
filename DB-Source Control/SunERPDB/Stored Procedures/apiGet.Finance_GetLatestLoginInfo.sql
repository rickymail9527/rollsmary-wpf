SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetLatestLoginInfo]
(	
	/*
		Finance App
	
	*/

	-- exec [apiGet].[Finance_GetLatestLoginInfo] '853','66663300', '1000010016'

	@pDialCode		VARCHAR(50) = '',
	@pTel			VARCHAR(50) = '',
	@pAgentCodeIn	VARCHAR(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON;


	SELECT TOP 1 
	   faai.CrtTimestamp AS LoginDT,
       faai.DialCode,
       faai.Tel,
       faai.AgentCodeIn,
       faai.DeviceName,
       faai.DeviceType 
	FROM dbo.FinanceAppsAccountInfo faai
	WHERE 
		faai.ActionType = 'APPS_LOGIN' 
		AND faai.ActionStatus = 'S' 
		AND faai.DialCode = @pDialCode
		AND faai.Tel = @pTel
		AND (faai.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	ORDER BY faai.CrtTimestamp desc

END




GO
