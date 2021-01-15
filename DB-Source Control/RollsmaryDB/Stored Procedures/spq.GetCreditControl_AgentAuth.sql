SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControl_AgentAuth] (
	--Exec [spq].[GetCreditControl_AgentAuth] '1000010180','AUTH'

	@pAgentCodeIn VARCHAR(14),
	@pType VARCHAR(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	SET @pType = ISNULL(@pType, '');

	IF (@pType NOT IN ('CHIP', 'IOU'))
		SET @pType = '';

	;WITH cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM dbo.mLookUp mlu
		LEFT JOIN dbo.mAgentAuthAccess maaa
			ON maaa.wAuTypeCode = mlu.wCode
		WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
			AND (
				wAgentCodeIn = ISNULL(@pAgentCodeIn, wAgentCodeIn)
				OR @pAgentCodeIn = ''
				)
		GROUP BY maaa.wAgentCodeIn
	)
	SELECT a.RowID,
		
		a.wCName,
		a.wEName,
		a.wTel,
		a.wLang1,
		ISNULL(caa.wAuComm, 'N') AS wAuComm,
		ISNULL(caa.wAuStore, 'N') AS wAuStore,
		ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
		ISNULL(caa.wAuRoom, 'N') AS wAuRoom,
		CASE WHEN ISNULL(wIVRPwd,'')!= '' THEN 'Y' ELSE 'N' END AS wIsIVRPw,
		ml.wTitle AS wAuthIdentity,
		al.wCName AS wLangName,
		CASE WHEN ISNULL(caa.wAuComm,'') = 'Y' THEN 1 ELSE 0 END  + CASE WHEN ISNULL(caa.wAuStore,'N') = 'Y' THEN 1 ELSE 0 END + CASE WHEN ISNULL(caa.wAuIOU,'N') = 'Y' THEN 1 ELSE 0 END AS wRecord,
		a.wAgentCodeIn
	FROM [dbo].[mAgent] a
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN [dbo].[mAgentLang] al
	ON a.wLang1 = al.wLangCode
	LEFT JOIN dbo.mLookUp ml ON a.wAuthIdentity = ml.wCode AND ml.wType = 'ACCT_AUTHTYPE'
	WHERE a.wType = 'AUTH'
		AND wStatus = 'A'
		AND wUpLvlAgentCodeIn = @pAgentCodeIn
		AND (
			(
				@pType = 'CHIP'
				AND (
					ISNULL(caa.wAuStore, 'N') = 'Y'
					OR wAuStoreBook = 'Y'
					)
				)
			OR (
				@pType = 'IOU'
				AND ISNULL(caa.wAuIOU, 'N') = 'Y'
				)
			OR @pType = ''
			)
			AND (wAuthIdentity != 'ASSISTANT' and wAuthIdentity != 'MARKETNG' AND wAuthIdentity != 'DIRECTOR')
			ORDER BY wRecord DESC 
END
GO
