SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetCallerInfo] (
	-- exec [apiGet].[SC_GetCallerInfo] '86','87654321'

	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
	)
AS
BEGIN
	SET NOCOUNT ON

	SELECT TOP 1 'agent' AS wType, ma.wTel, eust.wAgentCodeIn,ma.wAgentCode_Display,ma.wAgentCode, ma.wCName, 
	ma.wNickName, CASE WHEN ma.wShareLevel = 2 AND cap.wAgentCodeIn IS NOT NULL THEN 'S2' WHEN cap.wAgentCodeIn IS NOT NULL THEN 'S' ELSE ISNULL(ma.wIsDirectCreditAcc,'N') END	AS wAgent_identity, ma.wSex, lu.wTitle as wLang,
	'' AS wAgentIdentityRemark
	FROM dbo.eUsrSMSTel eust
	INNER JOIN dbo.mAgent ma 
	ON eust.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mLookUp lu
	ON lu.wCode = ma.wLang1 AND lu.wType='ACCT_SPOKEN'
	LEFT JOIN dbo.mAgentBal cap
	ON ma.wAgentCodeIn = cap.wAgentCodeIn AND (cap.wCapitalAmt > 0 OR cap.wForeignCapitalAmt > 0)
	WHERE eust.wType = 'AGENT'
	AND eust.wDialCode = @pDialCode
	AND eust.wTel = @pTel
	AND eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
END

GO
