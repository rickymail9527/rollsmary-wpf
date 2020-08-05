SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetShareApplicationPreloadData]
(   
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)
)
AS
BEGIN
SET NOCOUNT ON
	SELECT
		ISNULL(CAST((SUM(wCapitalAmt) / 5000000) AS INT), 0) AS TotalCurrentShares
	FROM 
		[RollsMary].[dbo].[mAgentBal]
	WHERE
		wAgentCodeIn = @pAgentCodeIn
	AND
		wCurrCode = @pCurrCode
END
GO
