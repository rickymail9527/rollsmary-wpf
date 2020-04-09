SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTableTranDtl]
AS
SELECT
	  ttd.RowID,
      ttd.wTableTranRID,
      ttd.wProcessDateTime,
      ttd.wTranType,
      ttd.wMoneyType,
      ttd.wAmount,
      ttd.wChgTableTotal,
      ttd.wChgTableTo,
      ttd.wRemark,
      ttd.wUpdBy,
      ttd.wUpdDt
FROM [RollsMary].[dbo].[eTableTranDtl] AS ttd
WHERE 1 = 0;









GO
