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

	SELECT a.RowID,
		
		a.wCName,
		a.wEName,
		a.wTel,
		a.wLang1,
		a.wAuComm,
		a.wAuStore,
		a.wAuIOU,
		a.wAuRoom,
		CASE WHEN ISNULL(wIVRPwd,'')!= '' THEN 'Y' ELSE 'N' END AS wIsIVRPw,
		ml.wTitle AS wAuthIdentity,
		al.wCName AS wLangName,
		CASE WHEN ISNULL(wAuComm,'') = 'Y' THEN 1 ELSE 0 END  + CASE WHEN ISNULL(wAuStore,'N') = 'Y' THEN 1 ELSE 0 END + CASE WHEN ISNULL(wAuIOU,'N') = 'Y' THEN 1 ELSE 0 END AS wRecord,
		a.wAgentCodeIn
	FROM [dbo].[mAgent] a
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
					wAuStore = 'Y'
					OR wAuStoreBook = 'Y'
					)
				)
			OR (
				@pType = 'IOU'
				AND wAuIOU = 'Y'
				)
			OR @pType = ''
			)
			AND (wAuthIdentity != 'ASSISTANT' and wAuthIdentity != 'MARKETNG' AND wAuthIdentity != 'DIRECTOR')
			ORDER BY wRecord DESC 
END
GO
