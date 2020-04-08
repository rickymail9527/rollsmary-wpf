SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [util].[vwRollingPerMonthWithRatio]
AS
SELECT
	a.[wYearMth]
      ,a.[wRollingHKD]
      ,a.[wRollingKeyHKD]
	  ,wRatioLastMonth = ROUND(CAST(REPLACE(a.[wRollingHKD], ',', '') AS numeric(22,4)) / CAST(REPLACE(b.wRollingHKD, ',', '') AS numeric(22, 4)), 4)
	  ,wRatioLastYear = ROUND(CAST(REPLACE(a.[wRollingHKD], ',', '') AS numeric(22,4)) / CAST(REPLACE(c.wRollingHKD, ',', '') AS numeric(22, 4)), 4)
  FROM 
  [util].[vwRollingPerMonth] a
  left join 
  [util].[vwRollingPerMonth] b ON dbo.fnAddYearMth(a.wYearMth, -1) = b.wYearMth
  left join 
  [util].[vwRollingPerMonth] c ON dbo.fnAddYearMth(a.wYearMth, -12) = c.wYearMth

GO
