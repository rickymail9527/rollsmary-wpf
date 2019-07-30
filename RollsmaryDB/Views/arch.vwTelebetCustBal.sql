SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetCustBal]
AS
SELECT
	  tcb.RowID,
      tcb.wType,
      tcb.wAgentCodeIn,
      tcb.wCustomerRid,
      tcb.wCurrCode,
      tcb.wAmount,
      tcb.wUpdDt
FROM [RollsMary].[dbo].[eTelebetCustBal] AS tcb
WHERE 1 = 0;









GO
