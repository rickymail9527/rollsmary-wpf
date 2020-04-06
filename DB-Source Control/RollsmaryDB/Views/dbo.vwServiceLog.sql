SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [dbo].[vwServiceLog]
AS
SELECT sl.RowID,
      wProcessName,
      wLocationGrp,
      wTryRun,
      sl.wLineGrp,
      wYearMth,
      wStartDateTime,
      wEndDateTime,
      sl.wUpdBy,
	  u.wCName AS wUpdByName
  FROM eServiceLog sl
  LEFT JOIN
	mUsr u on u.RowID = sl.wUpdBy









GO
