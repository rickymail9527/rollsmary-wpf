SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTeamMembers]
AS
SELECT
	  tm.RowID,
      tm.wTeamRID,
      tm.wUsrRID,
      tm.wCreateDt,
      tm.wStatus,
      tm.wYearMth,
      tm.wOrgRID,
      tm.wRole
FROM [RollsMary].[dbo].[eTeamMembers] AS tm
WHERE 1 = 0;









GO
