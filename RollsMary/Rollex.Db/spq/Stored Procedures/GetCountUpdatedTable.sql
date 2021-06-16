
CREATE PROCEDURE [spq].[GetCountUpdatedTable] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	SELECT COUNT(*) AS wCount,
		m.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM eTableTran m
	LEFT JOIN mUsr u
		ON m.wUpdBy = u.RowID
	WHERE m.wStatus = 'O'
	GROUP BY m.wCompNo
END