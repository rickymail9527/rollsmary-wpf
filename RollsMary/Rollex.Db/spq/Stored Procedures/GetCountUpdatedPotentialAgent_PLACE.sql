
CREATE PROCEDURE [spq].[GetCountUpdatedPotentialAgent_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	--SELECT Count(*) AS wCount,
	--	rt.wCompNo,
	--	MAX(u.wCName) AS wUpdByName
	--FROM eRollTran rt
	--LEFT JOIN mCompany c
	--	ON c.wCompNo = rt.wCompNo
	--LEFT JOIN mUsr u
	--	ON rt.wUpdBy = u.RowID
	--WHERE rt.wStatus = 'O'
	--	AND rt.wIsPotentialAgent = 'Y'
	--	AND ISNULL(rt.wShowType, '') IN ('', 'BX')
	--	AND isnull(wPotentialFollowUpBy, 0) = 0
	--	AND rt.wUpdDt > @pLatestUpdateTime
	--GROUP BY rt.wCompNo
	
	SELECT Count(*) AS wCount,
		max(epnt.wUpdDt) AS wUpdDt,
		epnt.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM dbo.ePlaceNotifyTran epnt WITH (NOLOCK)
	LEFT JOIN dbo.eRollTran rt WITH (NOLOCK) ON epnt.wRollTranRID = rt.RowID
	LEFT JOIN mCompany c WITH (NOLOCK)
		ON c.wCompNo = epnt.wCompNo
	LEFT JOIN mUsr u WITH (NOLOCK)
		ON epnt.wCreateBy = u.RowID
	WHERE
		--epnt.wCreateDt > @pLatestUpdateTime
		----AND rt.wStatus = 'O'
		----AND ISNULL(rt.wShowType, '') IN ('', 'BX')
		--AND 
		ISNULL(epnt.wConfirmBy,'') = ''
	GROUP BY epnt.wCompNo
	ORDER BY max(epnt.wUpdDt) DESC
END