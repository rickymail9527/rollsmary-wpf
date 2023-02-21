SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentTypeList]
AS
BEGIN
	/*
	EXEC [apiGet].[FinApp_GetAgentTypeList]
	*/
	SELECT 
	   CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END AS wType,
	   CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END AS wAuthIdentity,
        wTitle
	FROM RollsMary.dbo.mLookUp pmlu 
	WHERE pmlu.wType = 'AUTH_IDENT'
	AND ISNULL(pmlu.wCode, '') <> ''
	UNION
	SELECT
		'' AS wType,
		'' AS wAuthIdentity,
		N'全部' AS wTitle
END
GO
