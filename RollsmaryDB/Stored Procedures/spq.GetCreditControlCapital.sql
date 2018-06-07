SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetCreditControlCapital] (

	/*
		exec spqGetAgentCapital '1000010180'
		exec spqGetAgentCapital '1000048777'
	*/

	@pAgentCodeIn varchar(14)
	)
AS

BEGIN
	SET NOCOUNT ON

	;WITH cteAllCreditTran AS (
		SELECT RowID, wCurrCode, wAgentCodeIn, wStatus, wCapitalAmt, wForeignCapitalAmt FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCurrCode, wAgentCodeIn, wStatus, wCapitalAmt, wForeignCapitalAmt FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		ISNULL(ect.wCapitalAmt, 0) AS wCapitalAmt,
		ISNULL(ect.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
		cast ((ISNULL(wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1) + ISNULL(ect.wForeignCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) as decimal(18,4)) AS wCapitalAmtHKD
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
