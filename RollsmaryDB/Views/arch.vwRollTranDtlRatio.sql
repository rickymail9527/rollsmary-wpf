SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranDtlRatio]
AS
SELECT
	  rtdr.RowID,
      rtdr.wReferRID,
      rtdr.wRollTypeCode,
      rtdr.wRollInput,
      rtdr.wRollRatio,
      rtdr.wRatio,
      rtdr.wUpdBy,
      rtdr.wUpdDt
FROM [RollsMary].[dbo].[eRollTranDtlRatio] AS rtdr
WHERE 1 = 0;









GO
