SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranDtlForeign]
AS
SELECT
	  rtdf.RowID,
      rtdf.wTranNo,
      rtdf.wReferRID,
      rtdf.wForeignTourNo,
      rtdf.wForeignTranRefNo,
      rtdf.wForeignTranDtlRID,
      rtdf.wUpdBy,
      rtdf.wUpdDt
FROM [RollsMary].[dbo].[eRollTranDtlForeign] AS rtdf
WHERE 1 = 0;









GO
