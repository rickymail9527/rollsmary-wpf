SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwPlaceShift]
AS
SELECT
	  ps.RowID,
      ps.wCompNo,
      ps.wCageCodeIn,
      ps.wDate,
      ps.wEndDateTime,
      ps.wComplete,
      ps.wUpdBy,
      ps.wUpdDt
FROM [RollsMary].[dbo].[ePlaceShift] AS ps
WHERE 1 = 0;









GO
