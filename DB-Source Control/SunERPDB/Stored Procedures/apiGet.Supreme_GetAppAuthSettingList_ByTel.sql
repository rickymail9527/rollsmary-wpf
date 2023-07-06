SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetAppAuthSettingList_ByTel]
(
	/*
		OP#44724, 新增設定APP 授權人 ... 及授權使用APP功能 
		Get授權用戶設定List

		exec apiGet.Supreme_GetAppAuthSettingList_ByTel '1000010859', '852', '88881014'
	*/
	@pAgentCodeIn		VARCHAR(14) = '',
	@pDialCode			VARCHAR(5) = '',
	@pTel				VARCHAR(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		saas.AppAuthAgentCodeIn,
		saas.AuthName,
        saas.AppAuthDialCode,
        saas.AppAuthTel        
	FROM dbo.SupremeAppAuthSetting saas
	INNER JOIN dbo.SupremeAppAuthSettingDtl saasd
		ON saasd.AppAuthAgentCodeIn = saas.AppAuthAgentCodeIn
		AND saasd.AppAuthDialCode = saas.AppAuthDialCode
		AND saasd.AppAuthTel = saas.AppAuthTel
	WHERE 
		saasd.AgentCodeIn = @pAgentCodeIn
		AND saasd.DialCode = @pDialCode
		AND saasd.Tel = @pTel
		AND saas.RecStatus = 'A'
		AND saasd.RecStatus = 'A'
	ORDER BY saas.CrtTimestamp

END
GO
