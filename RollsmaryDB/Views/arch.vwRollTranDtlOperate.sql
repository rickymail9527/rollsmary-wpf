SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranDtlOperate]
AS
SELECT
	  rtdo.RowID,
      rtdo.wTranNo,
      rtdo.wReferRID,
      rtdo.wOperateTranRefNo,
      rtdo.wOperateTranDtlRID,
      rtdo.wUpdBy,
      rtdo.wUpdDt
FROM [RollsMary].[dbo].[eRollTranDtlOperate] AS rtdo
WHERE 1 = 0;









GO
