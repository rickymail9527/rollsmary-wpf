SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDContactNotesLst] (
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
			@sAgentCodeIn		VARCHAR(14),
			@sTripRid           BIGINT,
			@sTripStartDateTime DATETIME2(7),
			@sTripEndDateTime   DATETIME2(7),
			@sTripTitle			NVARCHAR(30),
			@sTripRemark		NVARCHAR(200),
			@sLocationGrp       VARCHAR(15)

	SET @pRowID = ISNULL(@pRowID,0)


	SELECT @sStartDateTime = wStartDateTime ,@sEndDateTime = wEndDateTime FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wYear + wMonth) = @pYearMth;
	
	WITH cteAllPlaceNotifyTran AS (
	   SELECT epnt.wAgentCodeIn, epnt.RowID FROM dbo.ePlaceNotifyTran AS epnt
	   UNION ALL
	   SELECT vpnt.wAgentCodeIn, vpnt.RowID FROM arch.vwPlaceNotifyTran AS vpnt
	)
	SELECT @sAgentCodeIn =cteAllPlaceNotifyTran.wAgentCodeIn FROM cteAllPlaceNotifyTran WHERE cteAllPlaceNotifyTran.RowID = @pRowID;

	;WITH cteAllTripDtl AS (
		SELECT etd.RowID, etd.wTableName, etd.wTripRid, etd.wTableRid, etd.wStatus FROM dbo.eTripDtl AS etd WITH (nolock)
		UNION ALL
		SELECT vtd.RowID, vtd.wTableName, vtd.wTripRid, vtd.wTableRid, vtd.wStatus FROM arch.vwTripDtl AS vtd WITH (nolock)
	),
	cteAllPlaceNotifyTran AS (
	   SELECT epnt.wRollTranRID FROM dbo.ePlaceNotifyTran AS epnt
	   UNION ALL
	   SELECT vpnt.wRollTranRID FROM arch.vwPlaceNotifyTran AS vpnt
	)
	SELECT @sTripRid = rd.wTripRid
	FROM cteAllPlaceNotifyTran epnt
	INNER JOIN dbo.eRollTran rt ON rt.RowID = epnt.wRollTranRID
	LEFT JOIN cteAllTripDtl rd ON rd.wTableName = 'eRollTran' AND rd.wTableRid = rt.RowID AND rd.wStatus = 'A'

	IF(ISNULL(@sTripRid,0) = 0)--如果是先入場再加trip的話,這個時候默認要顯示trip的時間和標題等
	BEGIN
		SELECT @sLocationGrp = wLocationGrp
		FROM dbo.mCompany
		WHERE wCompNo = @pCompNo AND wStatus = 'A'

		;WITH cteAllTrip AS (
			SELECT etd.RowID, etd.wStartDateTime, etd.wEndDateTime, etd.wTripTitle, etd.wRemark, etd.wAgentCodeIn, etd.wLocationGrp, etd.wStatus 
			FROM dbo.eTrip AS etd WITH (NOLOCK)
			UNION ALL
			SELECT vtd.RowID, vtd.wStartDateTime, vtd.wEndDateTime, vtd.wTripTitle, vtd.wRemark, vtd.wAgentCodeIn, vtd.wLocationGrp, vtd.wStatus  
			FROM arch.vwTrip AS vtd WITH (NOLOCK)
		)
		SELECT @sTripRid = t.RowID, @sTripStartDateTime = t.wStartDateTime,@sTripEndDateTime = t.wEndDateTime,
			   @sTripTitle = t.wTripTitle, @sTripRemark = t.wRemark
		FROM cteAllTrip t
		WHERE t.wAgentCodeIn = @sAgentCodeIn AND
			  t.wLocationGrp = @sLocationGrp AND
			  t.wStatus = 'O'
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartDateTime)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sStartDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;WITH cteAllRollTran AS
	(
		SELECT RowID,wTranNo, wCardCode, wInDateTime, wOutDateTime FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT RowID,wTranNo, wCardCode, wInDateTime, wOutDateTime FROM dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT RowID, wAgentCodeIn, wSeqNo, wYear, wMonth FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSeqNo, wYear, wMonth FROM dbo.eRollTranDtl WITH (NOLOCK)
	),
	cteAllMDContactNotes AS (
		  SELECT emcn.RowID, emcn.wRollTranNo,emcn.wOnSiteRemark,
		  --emcn.wTravelPeriodFromDt, emcn.wTravelPeriodToDt,  emcn.wPlaceNotifyTranRid, --#38855 場面V2 - 客戶接觸版面 删除,不需要了 20171031
		   emcn.wContactRemark, emcn.wUpdDt, emcn.wFieldIdentity, emcn.wAgentType, emcn.wOnSiteContactBy, emcn.wFollowBy, 
		 emcn.wUpdBy, emcn.wAuthIdentity,emcn.wIsValid, emcn.wMDAgentType,emcn.wRefRID,emcn.wRefTable  FROM dbo.eMDContactNotes AS emcn
		  UNION ALL
		  SELECT vmcn.RowID, vmcn.wRollTranNo,vmcn.wOnSiteRemark,
		   --vmcn.wTravelPeriodFromDt, vmcn.wTravelPeriodToDt, vmcn.wPlaceNotifyTranRid,--#38855 場面V2 - 客戶接觸版面 删除,不需要了 20171031
		   vmcn.wContactRemark, vmcn.wUpdDt, vmcn.wFieldIdentity, vmcn.wAgentType, vmcn.wOnSiteContactBy, vmcn.wFollowBy, 
		   vmcn.wUpdBy, vmcn.wAuthIdentity,vmcn.wIsValid, vmcn.wMDAgentType,vmcn.wRefRID,vmcn.wRefTable FROM arch.vwMDContactNotes AS vmcn WHERE @sUseArcheRollTran = 'Y'
	),
	cteAllPlaceNotifyTran AS (
		  SELECT epnt.wAgentCodeIn, epnt.RowID, epnt.wCurDateTime, epnt.wRollTranRID, epnt.wCompNo, epnt.wType, epnt.wUpdDt, 
		  epnt.wConfirmBy, epnt.wConfirmDt, epnt.wCreateBy, epnt.wDescrption, epnt.wAmount FROM dbo.ePlaceNotifyTran AS epnt
		  UNION ALL
		  SELECT vpnt.wAgentCodeIn, vpnt.RowID, vpnt.wCurDateTime, vpnt.wRollTranRID, vpnt.wCompNo, vpnt.wType, vpnt.wUpdDt, 
		  vpnt.wConfirmBy, vpnt.wConfirmDt, vpnt.wCreateBy, vpnt.wDescrption, vpnt.wAmount FROM arch.vwPlaceNotifyTran AS vpnt WHERE @sUseArcheRollTran = 'Y'
     ),
	cteInDateTimeCount AS (		--本月入場次數
		SELECT rd.wAgentCodeIn,COUNT(0) AS InDateTimeCount
		FROM cteAllRollTranDtl AS rd
		WHERE (rd.wYear + rd.wMonth) = @pYearMth AND
				rd.wAgentCodeIn = @sAgentCodeIn AND 
				rd.wSeqNo = 1
        GROUP BY rd.wAgentCodeIn 
	)	
	,cteMDContactCount AS (		--本月駐場接觸次數
		SELECT pnt.wAgentCodeIn,
		SUM(CASE WHEN ISNULL(md.wOnSiteContactBy,0) > 0 THEN 1 ELSE 0 END) AS wMDContactCnt, 
		SUM(CASE WHEN ISNULL(md.wFollowBy,0) > 0 THEN 1 ELSE 0 END ) AS wMDFollowCnt
		FROM cteAllPlaceNotifyTran AS pnt
		INNER JOIN cteAllRollTran AS rt ON pnt.wRollTranRID = rt.RowID
		INNER JOIN cteAllMDContactNotes AS md ON rt.wTranNo = md.wRollTranNo
		WHERE pnt.wAgentCodeIn = @sAgentCodeIn 
			  AND (pnt.wCurDateTime >= @sStartDateTime AND pnt.wCurDateTime <= @sEndDateTime)
		GROUP BY pnt.wAgentCodeIn
	)
	SELECT epnt.RowID, epnt.wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, ma.wNickName, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime,ert.wOutDateTime,ert.wTranNo, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy, 
		mu.wCName AS wCreateCName, epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt ,
		md.RowID AS wMDContactRID,
		--md.wTravelPeriodFromDt,md.wTravelPeriodToDt,  #38855 場面V2 - 客戶接觸版面  20171031 
		md.wContactRemark,md.wUpdDt AS wMDUpdDt,md.wFieldIdentity,md.wAgentType,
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
		ISNULL(mdCnt.wMDFollowCnt,0) AS wMDFollowCount,			--本月原跟進接觸
		(CASE WHEN ISNULL(InCnt.InDateTimeCount,0) = 0 THEN 0 ELSE CAST((CAST(ISNULL(mdCnt.wMDContactCnt,0) AS DECIMAL(18,4)) / CAST(ISNULL(InCnt.InDateTimeCount,0) AS DECIMAL(18,4)))  AS DECIMAL(18,4))END) AS wMDContactRate,		--本月駐場接觸率
		(CASE WHEN ISNULL(InCnt.InDateTimeCount,0) =0 THEN 0 ELSE CAST((CAST(ISNULL(mdCnt.wMDFollowCnt,0) AS DECIMAL(18,4))/CAST(ISNULL(InCnt.InDateTimeCount,0) AS DECIMAL(18,4))) AS DECIMAL(18,4)) END) AS wMDFollowRate,
		md.wOnSiteRemark,
		@sTripRid AS wTripRid,
		@sTripStartDateTime AS wTripStartDateTime,
		@sTripEndDateTime AS wTripEndDateTime,
		@sTripTitle AS wTripTitle,
		@sTripRemark AS wTripRemark,
		ISNULL(md.wAuthIdentity, '') AS wAuthIdentity,
		md.wIsValid,
		md.wMDAgentType,
		md.wRefRID,
		md.wRefTable
		FROM cteAllPlaceNotifyTran epnt
		INNER JOIN cteAllRollTran ert ON epnt.wRollTranRID = ert.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
		LEFT JOIN dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
		LEFT JOIN cteAllMDContactNotes md ON ert.wTranNo = md.wRollTranNo
		LEFT JOIN dbo.mUsr contact ON md.wOnSiteContactBy = contact.RowID
		LEFT JOIN dbo.mUsr follow ON md.wFollowBy = follow.RowID
		LEFT JOIN dbo.mUsr upd ON md.wUpdBy = upd.RowID
		LEFT JOIN cteInDateTimeCount AS InCnt ON InCnt.wAgentCodeIn = epnt.wAgentCodeIn 
		LEFT JOIN cteMDContactCount AS mdCnt ON mdCnt.wAgentCodeIn = epnt.wAgentCodeIn
	WHERE (@pRowID = 0 OR epnt.RowID = @pRowID)
	ORDER BY ert.wInDateTime DESC
END










GO
