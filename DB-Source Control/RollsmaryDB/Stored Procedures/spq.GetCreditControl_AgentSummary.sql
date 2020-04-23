SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetCreditControl_AgentSummary] (

	/*
		exec spqGetAgentCredit '1000010180'
		exec spqGetAgentCredit '1000048777'
	*/

	@pAgentCodeIn varchar(14)
	)
AS

BEGIN
	SET NOCOUNT ON

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditAmt FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditAmt FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		ISNULL(ect.wCreditAmt, 0) AS wCreditAmt,
		ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1) AS wCreditAmtHKD
	FROM cteAllCreditTran ect
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
		) mcp
		ON ect.wCurrCode = mcp.wCurr
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END






GO
