
CREATE PROCEDURE [spq].[GetCountUpdatedTeleBet_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT COUNT(*) AS wCount,
		m.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM mCustomerTelebetLog m
	LEFT JOIN mUsr u
		ON m.wUpdBy = u.RowID
	WHERE wRequestStatus = 'I'
		AND wOperateType = 'PLACE'
		AND m.wUpdDt > @pLatestUpdateTime
	GROUP BY m.wCompNo
END