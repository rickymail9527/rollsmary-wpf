SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwServiceLog]
AS
SELECT
	  sl.RowID,
      sl.wProcessName,
      sl.wLocationGrp,
      sl.wTryRun,
      sl.wLineGrp,
      sl.wYearMth,
      sl.wStartDateTime,
      sl.wEndDateTime,
      sl.wUpdBy,
      sl.wAgentCodeIn
FROM [RollsMary].[dbo].[eServiceLog] AS sl
WHERE 1 = 0;









GO
