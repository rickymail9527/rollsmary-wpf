SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTargetRolling]
AS
SELECT
	  tr.RowID,
      tr.wYearMth,
      tr.wCompNo,
      tr.wCageCodeIn,
      tr.wTargetAmt,
      tr.wStatus,
      tr.wUpdBy,
      tr.wUpdDt
FROM [RollsMary].[dbo].[eTargetRolling] AS tr
WHERE 1 = 0;









GO
