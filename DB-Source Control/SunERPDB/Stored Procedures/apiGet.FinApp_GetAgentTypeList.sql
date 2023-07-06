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
	DECLARE @sAuthIdentList TABLE(
		wType VARCHAR(15),
		wAuthIdentity VARCHAR(30),
		wTitle NVARCHAR(50),
		wSeqNo INT
	)

	INSERT INTO @sAuthIdentList
		SELECT
			CASE WHEN pmlu.wCode = 'AGENT' THEN pmlu.wCode ELSE 'AUTH' END AS wType,
			CASE WHEN pmlu.wCode = 'AGENT' THEN '' ELSE pmlu.wCode END AS wAuthIdentity,
			pmlu.wTitle,
			pmlu.wSeqNo
		FROM RollsMary.dbo.mLookUp pmlu 
		WHERE pmlu.wType = 'AUTH_IDENT'
		AND ISNULL(pmlu.wCode, '') <> ''
		UNION
		SELECT
			'' AS wType,
			'' AS wAuthIdentity,
			N'全部' AS wTitle,
			1 AS wSeqNo

	SELECT wType, wAuthIdentity, wTitle
	FROM @sAuthIdentList
	ORDER BY wSeqNo

END
GO
