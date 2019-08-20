SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE  [spq].[GetAgentCredit_AgentSummary_bk] (

	/*
		exec spqGetAgentCredit '1000010180'
		exec spqGetAgentCredit '1000048777'
	*/

	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)
	)
AS

BEGIN
	SET NOCOUNT ON

	;WITH cteAllCreditTran AS (
		SELECT RowID, wCreditAmt, wCurrCode, wAgentCodeIn, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wCreditAmt, wCurrCode, wAgentCodeIn, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY ect.wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		ISNULL(ect.wCreditAmt, 0) AS wCreditAmt,
		@pCurrCode AS wToCurrCode,
		ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1) AS wCreditAmtRatedTo
	FROM cteAllCreditTran ect
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrList_All('', @pCurrCode, '', '')
		) mcp
		ON ect.wCurrCode = mcp.wCurrCode
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END






GO
