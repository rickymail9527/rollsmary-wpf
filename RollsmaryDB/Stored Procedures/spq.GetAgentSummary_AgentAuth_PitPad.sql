SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentSummary_AgentAuth] '1000010180',''
CREATE PROCEDURE [spq].[GetAgentSummary_AgentAuth_PitPad] (
	@pAgentCodeIn VARCHAR(14),
	@pType VARCHAR(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	SET @pType = ISNULL(@pType, '');

	IF (@pType NOT IN ('CHIP', 'IOU'))
		SET @pType = '';

	;WITH cteAP AS (
		SELECT DISTINCT ma.wAgentCodeIn FROM dbo.mAgent ma
		INNER JOIN [dbo].[mAgentPreference] ap
		ON ma.RowID = ap.wRefRid AND ap.wStatus = 'A'
		WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ap.wRefTable = 'mAgent'
	)
	SELECT a.RowID, a.wAgentCodeIn, a.wCName, a.wAuthIdentity, a.wNickName, a.wSex, a.wBirthDate, a.wIDNo, a.wExpireDatetime,
	 a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark,
		al.wCName AS wLangName
	FROM [dbo].[mAgent] a
	LEFT JOIN [dbo].[mAgentLang] al
	ON a.wLang1 = al.wLangCode
	LEFT JOIN cteAP ap
	ON a.wAgentCodeIn = ap.wAgentCodeIn
	WHERE wType = 'AUTH'
		AND a.wStatus = 'A'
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
			);
END


GO
