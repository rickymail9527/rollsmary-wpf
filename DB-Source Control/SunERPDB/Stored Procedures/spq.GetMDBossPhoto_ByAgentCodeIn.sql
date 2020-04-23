SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetMDBossPhoto_ByAgentCodeIn] (
	/*
		版面:場面-->場面管理右邊戶口列表,ipad場面左邊列表未入場客人新增時候的查詢

		EXEC [spq].[GetRollTranPlaceAgentPhoto] 10,'1000000001',N'',N'',N'','2017-12-31 00:00:00',NULL
		EXEC [spq].[GetRollTranPlaceAgentPhoto] 30,'3000000001',N'',N'','N','2012-06-20 00:00:00',NULL
	*/
	@pAgentCodeIn VARCHAR(14),
	@pSizeType CHAR(1) = 'O'
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAgentPhoto AS (
		SELECT ed.wRefRID, MAX(ed.wUpdDt) AS wUpdDt, ed.wCategory, ed.wType, ed.wSizeType
		FROM RollsMary_Doc.dbo.eDocument ed
		WHERE ed.wStatus = 'A' AND ed.wCategory = 'AGENT' AND ed.wType = 'PHOTO' AND (ISNULL(@pSizeType, 'O') = ed.wSizeType OR ISNULL(ed.wGuid,'') = '')
		GROUP BY ed.wRefRID, ed.wCategory, ed.wType, ed.wSizeType
	), cteAgentPhotoFile AS (
		SELECT cap.wRefRID, cap.wCategory, cap.wType, ed.wFileData, ed.wGuid, ed.wSizeType
		FROM cteAgentPhoto cap
		INNER JOIN RollsMary_Doc.dbo.eDocument ed ON cap.wRefRID = ed.wRefRID 
		AND cap.wCategory = ed.wCategory 
		AND cap.wType = ed.wType 
		AND cap.wUpdDt = ed.wUpdDt 
		AND ed.wSizeType = cap.wSizeType
	), cteMDAgent AS (
		SELECT a.wAgentCodeIn, mab.wAgentCodeIn AS wMDBossAgentCodeIn, a.RowID AS wAgentRowID, mab.RowID AS wMDBossAgentRowID
		FROM RollsMary.dbo.mAgent AS a WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.mAgent mab ON mab.wUpLvlAgentCodeIn = a.wAgentCodeIn AND mab.wAuthIdentity = 'MDBOSS' AND mab.wType = 'AUTH' AND mab.wStatus = 'A'
		GROUP BY a.wAgentCodeIn, mab.wAgentCodeIn, a.RowID, mab.RowID
	)
	SELECT cab.wAgentCodeIn,cab.wMDBossAgentCodeIn, capf.wFileData, capf.wGuid, capf.wSizeType
	FROM cteMDAgent cab
	INNER JOIN cteAgentPhotoFile capf ON cab.wMDBossAgentCodeIn = capf.wRefRID

END


GO
