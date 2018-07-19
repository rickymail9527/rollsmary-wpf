SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwAgentCardCashTran] 
AS

SELECT
	acct.RowID, acct.wCageCodeIn, acct.wCompNo, acct.wCardCodeIn, acct.wCashInAmt, acct.wBal, acct.wCurDateTime, acct.wRemark, acct.wTxNo, 
    acct.wUpdBy, acct.wUpdDt,
    u.wCName AS wUpdByCName
FROM
	eAgentCardCashTran acct
LEFT JOIN
	mUsr u WITH (NOLOCK) ON acct.wUpdBy = u.RowID




GO
