SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountryList] 
AS
BEGIN
	SET NOCOUNT ON

	SELECT mc.wCurrCode
		,wTitle = ISNULL(ml.wTitle, mc.wLocation)
		,mc.wLocation
		,wLocationGrp = ISNULL(mc.wLocationGrp, '')
		,(CASE WHEN mc.wLocationGrp = 'mac01' THEN 'N' ELSE 'Y' END) AS wIsOverseaLocation
	FROM mCompany mc
	LEFT JOIN mLookUp ml
		ON mc.wLocation = ml.wCode
	WHERE ml.wType = 'COUNTRY'
		AND ml.wActive = 'Y'
		AND mc.wStatus = 'A'
	GROUP BY mc.wCurrCode
		,ml.wSeqNo
		,ml.wTitle
		,mc.wLocation
		,mc.wLocationGrp
	ORDER BY 
		ml.wSeqNo
END


GO
