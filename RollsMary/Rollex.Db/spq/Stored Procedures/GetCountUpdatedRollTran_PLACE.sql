
CREATE PROCEDURE [spq].[GetCountUpdatedRollTran_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteRollTran
	AS (
		SELECT *
		FROM eRollTran rt
		WHERE rt.wUpdDt > @pLatestUpdateTime
		)
	SELECT count(*) AS wCount,
		MAX(m.RowID) AS wLastRID,
		a.wLineGrp,
		rtd.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM cteRollTran m WITH (NOLOCK)
	LEFT JOIN eRollTranDtl rtd WITH (NOLOCK)
		ON m.wTranNo = rtd.wTranNo
			AND rtd.wSetType = 'KEY'
	LEFT JOIN magent a WITH (NOLOCK)
		ON m.wAgentCodeIn = a.wAgentCodeIn
			AND m.wIsOperateTran = 'Y'
	LEFT JOIN mUsr u WITH (NOLOCK)
		ON m.wUpdBy = u.RowID
	GROUP BY a.wLineGrp,
		rtd.wCompNo
END