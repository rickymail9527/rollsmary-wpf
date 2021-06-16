
CREATE PROCEDURE [spq].[GetCountUpdatedRollTran_Counter] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT count(*),
		ert.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM dbo.eRollTran ert
	LEFT JOIN mUsr u
		ON ert.wUpdBy = u.RowID
	WHERE ert.wUpdDt > @pLatestUpdateTime
		--AND ert.wStatus = 'O'
	GROUP BY ert.wCompNo
END