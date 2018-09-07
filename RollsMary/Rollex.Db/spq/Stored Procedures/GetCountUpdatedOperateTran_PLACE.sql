
CREATE PROCEDURE [spq].[GetCountUpdatedOperateTran_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT count(*) AS wCount,
		wGameSite AS wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM eOperateTran ot
	INNER JOIN eOperateTranDtl otd
		ON ot.RowID = otd.wOperateTranRID
	LEFT JOIN mCompany comp
		ON otd.wGameSite = comp.wCompNo
			AND comp.wStatus = 'A'
			AND comp.wHaveStaff = 1
	LEFT JOIN mUsr u
	ON ot.wUpdBy = u.RowID
	WHERE otd.wStatusOperate NOT IN ('1', '6', '9')
		AND otd.wStatusPlace = 1
		AND comp.wHaveStaff > 0
		AND ot.wUpdDt > @pLatestUpdateTime
	GROUP BY otd.wGameSite
END