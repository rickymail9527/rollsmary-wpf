SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleItemSetOther]
AS
SELECT
	  siso.RowID,
      siso.wCompNo,
      siso.wCageCodeIn,
      siso.wAgentCodeIn,
      siso.wYearMth,
      siso.wSetCode,
      siso.wValue,
      siso.wRemark,
      siso.wUpdBy,
      siso.wUpdDt,
      siso.wCurrCode,
      siso.wFxRate
FROM [RollsMary].[dbo].[eSettleItemSetOther] AS siso
WHERE 1 = 0;









GO
