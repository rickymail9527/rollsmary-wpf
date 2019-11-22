SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetCallerInfo] (
	-- exec [apiGet].[SC_GetCallerInfo] '86','87654321'

	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
	)

-- Sample Call:
-- EXEC [apiGet].[SC_GetCallerInfo] '853','66663300';
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @vAgentCodeIn		VARCHAR(14) = '';

	IF LEN(CONCAT(@pDialCode, @pTel)) >= 6 BEGIN
	-- AS Only return 1 record
	SELECT
		TOP 1
		@vAgentCodeIn = eust.wAgentCodeIn
	FROM
		dbo.eUsrSMSTel eust (NOLOCK)
--	LEFT JOIN
--		mAppSip mas (NOLOCK) ON eust.wDialCode = mas.wDialCode AND eust.wTel = mas.wTel AND eust.wAgentCodeIn = mas.wAgentCodeIn 
	WHERE 
		eust.wType = 'AGENT'
	AND 
		((eust.wDialCode = @pDialCode AND eust.wTel = @pTel)) -- OR ISNULL(mas.wSipNumber,'') = CONCAT(@pDialCode, @pTel))
	AND 
		eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
	ORDER BY
		eust.wAgentCodeIn;
	END
	ELSE
		SET @vAgentCodeIn = ''

	SELECT 
		TOP 1 
		'agent' AS wType, ma.wTel, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode, ma.wCName, 
		ma.wNickName, CASE WHEN ma.wShareLevel = 2 AND cap.wAgentCodeIn IS NOT NULL THEN 'S2' WHEN cap.wAgentCodeIn IS NOT NULL THEN 'S' ELSE ISNULL(ma.wIsDirectCreditAcc,'N') END	AS wAgent_identity, 
		ma.wSex, lu.wTitle as wLang, '' AS wAgentIdentityRemark, ma.wAccountType, wAccountTypeName = luAcctType.wTitle,
		wIsHighlyValued = IIF(EXISTS(SELECT 1 FROM dbo.mAgentIdentity WHERE wType = 'HIGHLY_VALUED' AND wValue = 'Y' AND wAgentCodeIn = @vAgentCodeIn), 'Y', 'N')
	FROM 
		dbo.mAgent ma (NOLOCK)
	LEFT JOIN 
		dbo.mLookUp lu (NOLOCK) ON lu.wCode = ma.wLang1 AND lu.wType='ACCT_SPOKEN'
	LEFT JOIN 
		dbo.mLookUp luAcctType (NOLOCK) ON luAcctType.wCode = ma.wAccountType AND luAcctType.wType='AGENT_ACCT_TYPE'
	LEFT JOIN 
		dbo.mAgentBal cap (NOLOCK) ON ma.wAgentCodeIn = cap.wAgentCodeIn AND (cap.wCapitalAmt > 0 OR cap.wForeignCapitalAmt > 0)
	WHERE 
		ma.wAgentCodeIn = @vAgentCodeIn;
END
GO
