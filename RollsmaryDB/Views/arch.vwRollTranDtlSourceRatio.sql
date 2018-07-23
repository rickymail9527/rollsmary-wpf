SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranDtlSourceRatio]
AS
SELECT
	  rtdsr.RowID,
      rtdsr.wReferRID,
      rtdsr.wSourceTypeCode,
      rtdsr.wRollInput,
      rtdsr.wRollRatio,
      rtdsr.wRatio,
      rtdsr.wUpdBy,
      rtdsr.wUpdDt
FROM [RollsMary].[dbo].[eRollTranDtlSourceRatio] AS rtdsr
WHERE 1 = 0;









GO
