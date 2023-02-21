SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetAgentBal]
/*
	版面: API
*/
(
    @pAgentCodeIn VARCHAR(14)
	/*
	EXEC [apiGet].[GetAgentBal] @pAgentCodeIn = '1000010180'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT wAgentCodeIn AS AgentCodeIn,
		wCurrCode AS CurrCode,
		SUM(wStoreCashChip) AS StoreCashChip,
		SUM(wMthInterestAmt) AS MthInterestAmt,
		SUM(wCapitalAmt) AS CapitalAmt,
		SUM(wForeignCapitalAmt) AS ForeignCapitalAmt,
		SUM(wFreezeAmt) AS FreezeAmt,
		SUM(wYellowAmt) AS YellowAmt,
		SUM(wOperateAmt) AS OperateAmt,
		SUM(wHoldChipAmt) AS HoldChipAmt,
		SUM(wStoreChip) AS StoreChip
	FROM RollsMary.dbo.mAgentBal
	WHERE wAgentCodeIn = @pAgentCodeIn
	GROUP BY wAgentCodeIn,
		wCurrCode


END
GO
