SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetRequest] (
	@pRequestID BIGINT,
	@pAppType VARCHAR(20)  --2021 Add AppType -kim 
	)
AS
BEGIN
	/*
		SunFinance API 
		1.9.* Set Verify All Pass - Get Request By RequestID 

		EXEC apiGet.Finance_GetRequest 99000000010003,'MACAU' -- bigint 
	*/
	SET NOCOUNT ON;
	
	SELECT aatd.QueryStr,
		ma.wIVRPwd,
		aat.RecStatus,
		aat.ProcessType
	FROM dbo.FinanceAppsApiAuthTran aat
	INNER JOIN dbo.FinanceAppsApiAuthTranDtl aatd ON aat.RowID = aatd.RefRowID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = CASE WHEN ISNULL(aat.AgentCodeIn_Auth, '') = '' 
	                                                        THEN aat.AgentCodeIn ELSE aat.AgentCodeIn_Auth END
	WHERE  aat.RowID = @pRequestID AND  aatd.ProcessID = 'REQUEST'	
	--AND aat.AppType = @pAppType --2021 Add AppType -kim 
END


GO
