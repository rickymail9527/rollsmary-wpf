
CREATE PROCEDURE [spq].[GetCountUpdatedCompShift] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	SELECT Count(*) AS wCount,
		cs.wCompNo,
		cs.wDate AS wShiftDate,
		cs.wShift,
		MAX(cs.wUpdDt) AS wUpdDt,
		MAX(u.wCName) AS wUpdByName
	FROM eCompShift cs
	LEFT JOIN mUsr u
	ON cs.wUpdBy = u.RowID
	WHERE cs.wUpdDt > @pLatestUpdateTime
	GROUP BY cs.wCompNo,
		cs.wDate,
		cs.wShift
END