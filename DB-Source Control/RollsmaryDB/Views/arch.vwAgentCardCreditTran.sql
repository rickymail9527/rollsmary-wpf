SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentCardCreditTran]
AS
SELECT
    eacct.RowID,
    eacct.wCardCodeIn,
    eacct.wYear,
    eacct.wMonth,
    eacct.wCreditAmt,
    eacct.wUpdBy,
    eacct.wUpdDt
FROM [RollsMary].[dbo].eAgentCardCreditTran AS eacct
WHERE 1 = 0;








GO
