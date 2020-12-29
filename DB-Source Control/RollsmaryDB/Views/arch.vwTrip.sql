SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO











CREATE VIEW [arch].[vwTrip]
AS
SELECT
	  t.RowID,
      t.wAgentCodeIn,
      t.wTripTitle,
      t.wLocationGrp,
      t.wStartDateTime,
      t.wEndDateTime,
      t.wType,
	  t.wTripType,
      t.wRemark,
      t.wStatus,
      t.wCreateDateTime,
      t.wCreateBy,
      t.wUpdBy,
      t.wUpdDt	  
FROM [RollsMary].[dbo].[eTrip] AS t
WHERE 1 = 0;











GO
