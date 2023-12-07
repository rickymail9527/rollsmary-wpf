SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetTelReportAgentList]
(
/*
	EXEC [apiGet].[FinApp_GetTelReportAgentList] @pDialCode = '853', @pTel = '66121545'
*/
	@pDialCode VARCHAR(5),
	@pTel      VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Get all agents that binding param phone num for apps login
	--SELECT 
	--	DISTINCT
	--	CASE WHEN maU.RowID IS NOT NULL THEN maU.wAgentCodeIn ELSE ma.wAgentCodeIn END AS AgentCodeIn,
	--	CASE WHEN maU.RowID IS NOT NULL THEN maU.wCName ELSE ma.wCName END AS CName,
	--	CASE WHEN maU.RowID IS NOT NULL THEN maU.wAgentCode_Display ELSE ma.wAgentCode_Display END AS AgentCode_Display,
	--	CASE WHEN maU.RowID IS NOT NULL THEN maU.wType ELSE ma.wType END AS "Type", 
	--	CASE WHEN maU.RowID IS NOT NULL THEN maU.wAuthIdentity ELSE ma.wAuthIdentity END AS AuthIdentity,
	--	CASE WHEN (CASE WHEN maU.RowID IS NOT NULL THEN maU.wType ELSE ma.wType END) <> 'AGENT' THEN mlu.wTitle ELSE N'戶口' END AS AuthIdentityLookup
	--FROM RollsMary.dbo.mAgent ma
	--LEFT JOIN RollsMary.dbo.mAgent maU ON ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER' AND ma.wUpLvlAgentCodeIn = maU.wAgentCodeIn AND maU.wStatus = 'A'
	--INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	--INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	--OUTER APPLY (
	--	SELECT TOP(1)
	--		wTitle
	--	FROM RollsMary.dbo.mLookUp pmlu 
	--	WHERE pmlu.wType = 'AUTH_IDENT'
	--	AND ISNULL(pmlu.wCode, '') <> ''
	--	AND CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END = (CASE WHEN maU.RowID IS NOT NULL THEN maU.wType ELSE ma.wType END) 
	--	AND CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END = (CASE WHEN maU.RowID IS NOT NULL THEN maU.wAuthIdentity ELSE ma.wAuthIdentity END)
	--) mlu
	--WHERE eust.wDialCode = @pDialCode
	--AND eust.wTel = @pTel
	--AND ma.wStatus = 'A'
	--AND (ma.wType = 'AGENT' OR (ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'))

	SELECT
		DISTINCT
		CASE WHEN ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER' THEN ma.wUpLvlAgentCodeIn ELSE ma.wAgentCodeIn END AS AgentCodeIn,
		CASE WHEN ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER' THEN upMa.wCName ELSE ma.wCName END AS CName,
		ma.wAgentCode_Display AS AgentCode_Display,
		'AGENT' AS "Type", 
		NULL AS AuthIdentity,
		N'戶口' AS AuthIdentityLookup
	FROM RollsMary.dbo.mAgent ma	
	INNER JOIN Rollsmary.dbo.eUsrSMSTel eust 
		ON eust.wAgentCodeIn = ma.wAgentCodeIn 
		AND eust.wSMSGrp = 'TEL_GRP_APP' 
		AND eust.wStatus <> 'T'
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali 
		ON ali.DialCode = eust.wDialCode 
		AND ali.Tel = eust.wTel 
		AND ali.IsActive = 'Y'
	LEFT JOIN RollsMary.dbo.mAgent upMa 
		ON ma.wType = 'AUTH' 
		AND ma.wAuthIdentity = 'OWNER' 
		AND upMa.wStatus IN ('A', 'I')
		AND ma.wUpLvlAgentCodeIn = upMa.wAgentCodeIn		
	WHERE 
		eust.wDialCode = @pDialCode
		AND eust.wTel = @pTel
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wType = 'AGENT' OR (ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'))

END
GO
