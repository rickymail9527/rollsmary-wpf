SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetAgentCapital] (

	/*
		exec spqGetAgentCapital '1000010180'
		exec spqGetAgentCapital '1000048777'
	*/

	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)
	)
AS

BEGIN
	SET NOCOUNT ON

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		ISNULL(ect.wCapitalAmt, 0) AS wCapitalAmt,
		ISNULL(ect.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
		@pCurrCode AS wToCurrCode,
		cast ((ISNULL(wCapitalAmt, 0) * (1 / ISNULL(mcp.wFxRate, 1)) + ISNULL(ect.wForeignCapitalAmt, 0) * (1 / ISNULL(mcp.wFxRate, 1))) as decimal(18,4)) AS wCapitalAmtRatedTo
	FROM cteAllCreditTran ect
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate(@pCurrCode, '', dbo.fnUTC8Now())
		) mcp
		ON ect.wCurrCode = mcp.wToCurr
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END






GO
