SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwMthEndFxRate]
AS
SELECT
	  mefr.RowID,
      mefr.wType,
      mefr.wYearMth,
      mefr.wCurrCode,
      mefr.wToCurrCode,
      mefr.wFxRate,
      mefr.wFxRateDivide,
      mefr.wFxRateDaily,
      mefr.wFxRateDivideDaily,
      mefr.wUpdBy,
      mefr.wUpdDt,
      mefr.wLocationGrp,
      mefr.wLineGrp
FROM [RollsMary].[dbo].[eMthEndFxRate] AS mefr
WHERE 1 = 0;









GO
