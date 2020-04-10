SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranCustHis]
AS
SELECT
	  otch.RowID,
      otch.wOperateTranRID,
      otch.wOperateTranDate,
      otch.wCapitalHKD,
      otch.wRollingHKD,
      otch.wWinLossHKD,
      otch.wUpdBy,
      otch.wUpdDt,
      otch.wAddCapital
FROM [RollsMary].[dbo].[eOperateTranCustHis] AS otch
WHERE 1 = 0;









GO
