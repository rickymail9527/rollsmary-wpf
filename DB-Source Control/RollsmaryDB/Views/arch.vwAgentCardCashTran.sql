SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentCardCashTran]
AS
SELECT
    eacct.RowID,
    eacct.wCompNo,
    eacct.wCageCodeIn,
    eacct.wCardCodeIn,
    eacct.wCurDateTime,
    eacct.wCashInAmt,
    eacct.wBal,
    eacct.wRemark,
    eacct.wTxNo,
    eacct.wUpdBy,
    eacct.wUpdDt
FROM [RollsMary].[dbo].eAgentCardCashTran AS eacct
WHERE 1 = 0;








GO
