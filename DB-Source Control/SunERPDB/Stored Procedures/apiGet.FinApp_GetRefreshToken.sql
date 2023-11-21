SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetRefreshToken]
(
/*
	EXEC [apiGet].[Finance_GetAgentInfoByJwtToken] @pTokenUID = '4ab82cd1-df30-4374-ae07-8212b44f5e22|1604026073'
*/
	@pAppsID		VARCHAR(80),
	@pDialCode		VARCHAR(5),
	@pTel			VARCHAR(20),
	@pTokenUID		NVARCHAR(256) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		  fart.RowID,
          fart.CrtTimestamp,
          fart.AppsId,
          fart.DialCode,
          fart.Tel,
          fart.HashKey,
          fart.DeviceName,
          fart.DeviceType,
          fart.TokenUID,
          fart.RecStatus,
          fart.IsPrivateMode,
          fart.ExpireDateTime,
          fart.ExpireReasonCd,
          fart.UpdDT 
	FROM dbo.FinAppRefreshToken fart
	WHERE fart.AppsId = @pAppsID
		AND fart.DialCode = @pDialCode
		AND fart.Tel = @pTel
		AND fart.TokenUID = @pTokenUID
END

GO
