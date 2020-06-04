SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranIOU]
AS
SELECT
	  oti.RowID,
      oti.wOperateTranDtlRID,
      oti.wSPIOURID,
      oti.wSPIOURefNo,
      oti.wIOURID,
      oti.wIOUType,
      oti.wIOURefNo,
      oti.wUpdBy,
      oti.wUpdDt
FROM [RollsMary].[dbo].[eOperateTranIOU] AS oti
WHERE 1 = 0;









GO
