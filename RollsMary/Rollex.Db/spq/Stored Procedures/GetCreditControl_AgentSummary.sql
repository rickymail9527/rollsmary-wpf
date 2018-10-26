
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

	SELECT ROW_NUMBER() OVER (
			ORDER BY wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		ISNULL(ect.wCreditAmt, 0) AS wCreditAmt,
		ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1) AS wCreditAmtHKD
	FROM eCreditTran ect
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
		) mcp
		ON ect.wCurrCode = mcp.wCurr
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END