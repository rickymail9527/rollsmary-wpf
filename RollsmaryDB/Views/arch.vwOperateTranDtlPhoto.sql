SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranDtlPhoto]
AS
SELECT
	  otdp.RowID,
      otdp.wOperateTranDtlRID,
      otdp.wSeqNo,
      otdp.wPhoto,
      otdp.wStatus,
      otdp.wUpdBy,
      otdp.wUpdDt,
      otdp.wImportRID,
      otdp.wGameSet,
      otdp.wTableName
FROM [RollsMary].[dbo].[eOperateTranDtlPhoto] AS otdp
WHERE 1 = 0;









GO
