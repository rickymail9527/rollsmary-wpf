SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetRequest] (
	@pRequestID BIGINT
	)
AS
BEGIN
	/*
		版面: APPS API, 1.9 出碼要求-電投 IVR密碼 
	*/
	SET NOCOUNT ON;

	
	SELECT aatd.QueryStr,
		ma.wIVRPwd
	FROM dbo.FinanceAppsApiAuthTran aat
	INNER JOIN dbo.FinanceAppsApiAuthTranDtl aatd ON aat.RowID = aatd.RefRowID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = CASE WHEN ISNULL(aat.AgentCodeIn_Auth, '') = '' 
	                                                        THEN aat.AgentCodeIn ELSE aat.AgentCodeIn_Auth END
	WHERE  aat.RowID = @pRequestID AND  aatd.ProcessID = 'REQUEST'	
END


GO
