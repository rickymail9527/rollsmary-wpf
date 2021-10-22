SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetLatestLoginInfo]
(	
	/*
		Finance App 1.20 Get Latest Login Info  獲取最新登錄的最新資料
	*/
	-- exec [apiGet].[Finance_GetLatestLoginInfo] '853', '66663300', '1000010016'

	@pDialCode		VARCHAR(5) = '',
	@pTel			VARCHAR(20) = '',
	@pAgentCodeIn	VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAccountInfo AS (
		SELECT TOP (2) 
		   faai.CrtTimestamp AS LoginDT,
		   faai.DialCode,
		   faai.Tel,
		   faai.AgentCodeIn,
		   ROW_NUMBER() OVER(ORDER BY faai.CrtTimestamp desc) AS RowID
		FROM dbo.FinanceAppsAccountInfo faai
		WHERE 
			faai.ActionType = 'APPS_LOGIN' 
			AND faai.ActionStatus = 'S' 
			AND faai.DialCode = @pDialCode
			AND faai.Tel = @pTel
			AND (faai.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		ORDER BY faai.CrtTimestamp DESC
	)
	SELECT cteAccountInfo.LoginDT,
           cteAccountInfo.DialCode,
           cteAccountInfo.Tel,
           cteAccountInfo.AgentCodeIn
	FROM cteAccountInfo WHERE cteAccountInfo.RowID = 2

END




GO
