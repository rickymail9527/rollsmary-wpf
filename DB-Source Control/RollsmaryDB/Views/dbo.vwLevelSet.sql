SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwLevelSet]
AS
SELECT 
  	a.RowID, a.wAgentLevel, a.wCName, a.wEName, a.wRollUse, a.wMarkerUse, a.wStoreUse, a.wExpenseUse, a.wSettleItemSetUse,
  	a.wHidden
FROM
	mLevelSet a 






GO
