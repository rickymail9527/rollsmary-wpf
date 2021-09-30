SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwTeamTarget]
AS
SELECT
	  tt.RowID,
      tt.wCurDateTime,
      tt.wDeptRid,
      tt.wTeamRid,
      tt.wYearMth,
      tt.wType,
      tt.wTarget,
	 tt.wPoint,
      tt.wStatus,
      tt.wUpdBy,
      tt.wUpdDt
FROM [RollsMary].[dbo].[eTeamTarget] AS tt
WHERE 1 = 0;










GO
