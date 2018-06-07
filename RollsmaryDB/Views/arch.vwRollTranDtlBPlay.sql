SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranDtlBPlay]
AS
SELECT
	  rtdb.RowID,
      rtdb.wTranNo,
      rtdb.wReferRID,
      rtdb.wBPlayTranRefNo,
      rtdb.wBPlayTranDtlRID,
      rtdb.wUpdBy,
      rtdb.wUpdDt
FROM [RollsMary].[dbo].[eRollTranDtlBPlay] AS rtdb
WHERE 1 = 0;









GO
