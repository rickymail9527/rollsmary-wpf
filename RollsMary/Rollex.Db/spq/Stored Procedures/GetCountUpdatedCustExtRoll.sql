
CREATE PROCEDURE [spq].[GetCountUpdatedCustExtRoll] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT COUNT(*) AS wCount,
		max(ecerd.wUpdDt) AS wUpdDt,
		ecer.wCompNo,
		MAX(mu.wCName) AS wUpdByName
	FROM dbo.eCustExternalRollDtl ecerd
	INNER JOIN dbo.eCustExternalRoll ecer
		ON ecer.RowID = ecerd.wCustExternalRollRid
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = ecerd.wUpdBy
	WHERE ecerd.wSysStatus <> 'F'
		AND ecerd.wType IN ('BUYCHIP')
		AND ecerd.wUpdDt >= @pLatestUpdateTime
	GROUP BY ecer.wCompNo
	ORDER BY max(ecerd.wUpdDt) DESC

END