CREATE  PROCEDURE [spq].[GetMDContactNotesLst] (
/*
	版面:	場面管理->客戶接待確認界面->MD駐場接觸
	Remark:
	exec [spq].[GetMDContactNotesLst]  27000000010002,10,'1000000001','201706'

*/
	@pRowID			BIGINT ,
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pYearMth		VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sStartDateTime		DATETIME2,
			@sEndDateTime		DATETIME2,
			@sAgentCodeIn		VARCHAR(14)

	SET @pRowID = ISNULL(@pRowID,0)


	SELECT @sStartDateTime = wStartDateTime ,@sEndDateTime = wEndDateTime FROM mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wYear + wMonth) = @pYearMth
	SELECT @sAgentCodeIn =wAgentCodeIn FROM dbo.ePlaceNotifyTran WHERE RowID = @pRowID

	;WITH cteInDateTimeCount AS (		--本月入場次數
		SELECT rd.wAgentCodeIn,COUNT(0) AS InDateTimeCount
		FROM dbo.eRollTranDtl AS rd
		WHERE (rd.wYear + rd.wMonth) = @pYearMth AND
				rd.wAgentCodeIn = @sAgentCodeIn AND 
				rd.wSeqNo = 1
        GROUP BY rd.wAgentCodeIn 
	)	
	,cteMDContactCount AS (		--本月駐場接觸次數
		SELECT wAgentCodeIn,
		SUM(CASE WHEN ISNULL(md.wOnSiteContactBy,0) > 0 THEN 1 ELSE 0 END) AS wMDContactCnt, 
		SUM(CASE WHEN ISNULL(md.wFollowBy,0) > 0 THEN 1 ELSE 0 END ) AS wMDFollowCnt
		FROM ePlaceNotifyTran AS pnt
		INNER JOIN dbo.eMDContactNotes AS md ON pnt.RowID = md.wPlaceNotifyTranRid
		WHERE wAgentCodeIn = @sAgentCodeIn 
			  AND (pnt.wCurDateTime >= @sStartDateTime AND pnt.wCurDateTime <= @sEndDateTime)
		GROUP BY wAgentCodeIn
	)
	SELECT epnt.RowID, wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime,ert.wOutDateTime, wDescrption, wAmount, wCurDateTime, wCreateBy, 
		mu.wCName AS wCreateCName, epnt.wUpdDt, wConfirmBy, wConfirmDt ,
		md.RowID AS wMDContactRID,md.wTravelPeriodFromDt,md.wTravelPeriodToDt,md.wContactRemark,md.wUpdDt AS wMDUpdDt,md.wFieldIdentity,md.wAgentType,
		md.wOnSiteContactBy,	--MD駐場接觸人
		contact.wCName AS wOnSiteContactByCName,
		md.wFollowBy AS wMDFollowBy,	--MD跟進人
		follow.wCName  AS wMDFollowByCName,
		follow.wPrivateTel AS wMDFollowTel,	--跟進人電話
		md.wUpdBy AS wMDUpdBy,
		upd.wCName AS wMDUpdByCName,
		ISNULL(InCnt.InDateTimeCount,0) AS wInDateTimeCount,	--本月入場次數
		ISNULL(InCnt.InDateTimeCount,0) AS wInDateTimeMonCount,	--月累計入場次數	
		ISNULL(mdCnt.wMDContactCnt,0) AS wMDContactCount,		--本月駐場接觸
		ISNULL(mdcnt.wMDFollowCnt,0) AS wMDFollowCount,			--本月原跟進接觸
		(CASE WHEN ISNULL(InCnt.InDateTimeCount,0) = 0 THEN 0 ELSE CAST((CAST(ISNULL(mdCnt.wMDContactCnt,0) AS DECIMAL(18,4)) / CAST(ISNULL(InCnt.InDateTimeCount,0) AS DECIMAL(18,4)))  AS DECIMAL(18,4))END) AS wMDContactRate,		--本月駐場接觸率
		(CASE WHEN ISNULL(InCnt.InDateTimeCount,0) =0 THEN 0 ELSE CAST((CAST(ISNULL(mdcnt.wMDFollowCnt,0) AS DECIMAL(18,4))/CAST(ISNULL(InCnt.InDateTimeCount,0) AS DECIMAL(18,4))) AS DECIMAL(18,4)) END) AS wMDFollowRate
		FROM dbo.ePlaceNotifyTran epnt
		INNER JOIN dbo.eRollTran ert ON epnt.wRollTranRID = ert.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
		LEFT JOIN dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
		LEFT JOIN eMDContactNotes md ON epnt.RowID = md.wPlaceNotifyTranRid
		LEFT JOIN dbo.mUsr contact ON md.wOnSiteContactBy = contact.RowID
		LEFT JOIN dbo.mUsr follow ON md.wFollowBy = follow.RowID
		LEFT JOIN dbo.mUsr upd ON md.wUpdBy = upd.RowID
		LEFT JOIN cteInDateTimeCount AS InCnt ON InCnt.wAgentCodeIn = epnt.wAgentCodeIn 
		LEFT JOIN cteMDContactCount AS mdCnt ON mdcnt.wAgentCodeIn = epnt.wAgentCodeIn
	WHERE (@pRowID = 0 OR epnt.RowID = @pRowID)
	ORDER BY ert.wInDateTime DESC
END








GO


