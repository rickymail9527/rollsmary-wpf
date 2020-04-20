SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTripDtl]
AS
SELECT
	  td.RowID,
      td.wTripRid,
      td.wTableName,
      td.wTableRid,
      td.wStatus,
      td.wUpdBy,
      td.wUpdDt
FROM [RollsMary].[dbo].[eTripDtl] AS td
WHERE 1 = 0;









GO
