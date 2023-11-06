




CREATE View [dbo].[vwServiceLog]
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