
CREATE View [dbo].[vwLevelSet]
AS
SELECT 
  	a.RowID, a.wAgentLevel, a.wCName, a.wEName, a.wRollUse, a.wMarkerUse, a.wStoreUse, a.wExpenseUse, a.wSettleItemSetUse,
  	a.wHidden
FROM
	mLevelSet a