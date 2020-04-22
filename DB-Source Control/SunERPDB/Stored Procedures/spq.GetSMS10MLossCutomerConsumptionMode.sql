SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossCutomerConsumptionMode]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;
	--DECLARE @sRtn TABLE(
	--	Section VARCHAR(10),
	--	SubSection NVARCHAR(100),
	--	Content NVARCHAR(4000)
	--)
	--SELECT * FROM @sRtn; RETURN

	SELECT
		'HOTEL' AS Section,
		NULL  AS SubSection,
		wName AS Content
	FROM
	(
		SELECT TOP 1 mh.wName, MAX(ebr.wEndtDate) AS LastCheckOutDate, COUNT(1) AS Cnt 
		FROM 
			crm.dbo.eBookingRoom AS ebr WITH(NOLOCK)
		INNER JOIN 
			crm.dbo.eBooking AS eb WITH(NOLOCK) ON eb.RowID = ebr.wBookingRid
		LEFT JOIN 
			crm.dbo.mHotel AS mh WITH(NOLOCK) ON mh.RowID = ebr.wHotelRid
		WHERE 
			eb.wReqAgentCodeIn = @pAgentCodeIn
		GROUP BY 
			eb.wReqAgentCodeIn,
			ebr.wHotelRid,
			mh.wName
		ORDER BY Cnt DESC, LastCheckOutDate DESC
	) rs

	UNION ALL

	SELECT
		'RESTAURANT' AS Section,
		NULL  AS SubSection,
		STRING_AGG(CASE wIsOthers WHEN 'Y' THEN wValue ELSE mpo.wCName END, ',') AS Content
	FROM 
		Rollsmary.dbo.mAgent AS ma WITH(NOLOCK)
	INNER JOIN
		Rollsmary.dbo.mAgentPreference AS map WITH(NOLOCK) ON ma.wAgentCodeIn = map.wRefRid
	INNER JOIN 
		Rollsmary.dbo.mPreferenceOptions AS mpo WITH(NOLOCK) ON mpo.wPreferenceCd = map.wPreferenceCd
	WHERE 
		ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'
	AND
		(map.wValue = 'Y' OR (mpo.wIsOthers = 'Y' AND map.wValue <> ''))
	AND
		map.wPreferenceCd LIKE '020101%'
	AND 
		map.wRefTable = 'mAgent'

	UNION ALL

	SELECT
		'SHOPPING' AS Section,
		mpo2.wCName AS SubSection,
		STRING_AGG(CASE mpo.wIsOthers WHEN 'Y' THEN wValue ELSE mpo.wCName END, ',')  AS Content
	FROM 
		Rollsmary.dbo.mAgent AS ma WITH(NOLOCK)
	INNER JOIN
		Rollsmary.dbo.mAgentPreference AS map WITH(NOLOCK) ON ma.wAgentCodeIn = map.wRefRid
	INNER JOIN 
		Rollsmary.dbo.mPreferenceOptions AS mpo WITH(NOLOCK) ON mpo.wPreferenceCd = map.wPreferenceCd
	INNER JOIN 
		Rollsmary.dbo.mPreferenceOptions AS mpo2 WITH(NOLOCK) ON mpo2.wPreferenceCd = mpo.wParentCd
	WHERE 
		ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'
	AND
		(map.wValue = 'Y' OR (mpo.wIsOthers = 'Y' AND map.wValue <> ''))
	AND
		map.wPreferenceCd LIKE '050%'
	AND 
		map.wRefTable = 'mAgent'
	AND 
		mpo2.wPreferenceCd IN
		(
		'050301',
		'050303',
		'050305',
		'050307'
		)
	GROUP BY
		mpo.wParentCd,
		mpo2.wCName
END;























GO
