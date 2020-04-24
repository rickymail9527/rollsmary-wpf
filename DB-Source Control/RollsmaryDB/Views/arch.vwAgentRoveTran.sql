SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentRoveTran]
AS
SELECT
    eart.RowID,
    eart.wCompNo,
    eart.wCustomerRID,
    eart.wCurDateTime,
    eart.wAgentCodeIn,
    eart.wSalesOfNNChips,
    eart.wFrontMoneyDeposit,
    eart.wRepayment,
    eart.wOtherInflow,
    eart.wOtherInflowDesc,
    eart.wRedemptionOfNNChips,
    eart.wFrontMoneyWithdrawal,
    eart.wGrantingOfGamingCredit,
    eart.wTableVerifiedWinnings,
    eart.wOtherOutflow,
    eart.wOtherOutflowDesc,
    eart.wRemark,
    eart.wVouNo,
    eart.wPayeeOnCheque,
    eart.wStatus,
    eart.wUpdBy,
    eart.wUpdDt,
    eart.wAuthBy
FROM [RollsMary].[dbo].eAgentRoveTran AS eart
WHERE 1 = 0;








GO
