SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetTelAgentList]
(
/*
	EXEC [apiGet].[FinApp_GetTelAgentList] @pDialCode = '852', @pTel = '12345678'
*/
	@pDialCode VARCHAR(5),
	@pTel      VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Get all agents that binding param phone num for apps login
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		ISNULL(ma.wCName, '') AS CName,
		ISNULL(ma.wAgentCode_Display, '') AS AgentCode_Display,
		ISNULL(ma.wType, '') AS Type, 
		ISNULL(ma.wAuthIdentity, '') AS AuthIdentity,
		mlu.wTitle AS AuthIdentityLookup
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	OUTER APPLY (
		SELECT TOP(1)
			wTitle
		FROM RollsMary.dbo.mLookUp pmlu 
		WHERE pmlu.wType = 'AUTH_IDENT'
		AND ISNULL(pmlu.wCode, '') <> ''
		AND CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END = ma.wType AND CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END = ISNULL(ma.wAuthIdentity, '')
	) mlu
	WHERE eust.wDialCode = @pDialCode
	AND eust.wTel = @pTel
	AND ma.wStatus = 'A'

END
GO
