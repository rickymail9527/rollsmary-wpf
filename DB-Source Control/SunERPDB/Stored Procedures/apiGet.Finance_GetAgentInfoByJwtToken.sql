SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentInfoByJwtToken]
(
/*
	EXEC [apiGet].[Finance_GetAgentInfoByJwtToken] @pTokenUID = '4ab82cd1-df30-4374-ae07-8212b44f5e22|1604026073'
*/
	@pTokenUID		NVARCHAR(256) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT  fart.AppsId,
			fart.AgentCodeIn,
			fart.DialCode,
			fart.Tel
	FROM  SUNERP.dbo.FinanceAppsRefreshToken fart 
	WHERE fart.TokenUID = @pTokenUID AND fart.RecStatus = 'A'
END
GO
