SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentCredit] (

	/*
		exec spqGetAgentCredit '1000010180'
		exec spqGetAgentCredit '1000031235'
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
		ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1) AS wCreditAmtHKD,
		ISNULL(ect.wCreditCapitalAmt, 0) AS wCreditUAmt,
		ISNULL(wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1) AS wCreditUAmtHKD
	FROM eCreditTran ect
	LEFT JOIN (
		SELECT *
		--FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
		FROM dbo.fnGetCurrListByDate('', 'HKD', null) -- use Date Rate
		) mcp
		ON ect.wCurrCode = mcp.wCurr
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END





GO
