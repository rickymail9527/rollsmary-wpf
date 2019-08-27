SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTripListByRollInTime] (
/*
	exec [spq].[GetAgentTripListByRollInTime]  10,1000010180,'2017-05-01 14:38:46.2770000'

	版面:	場面管理->客戶接待確認界面->MD駐場接觸-->客戶旅程列表

*/
	@pAgentCodeIn	VARCHAR(14),
	@pCompNo        INT,
	@pRollInTime	DATETIME2(7),
	@pCustWinLossTranRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sLocationGrp VARCHAR(15)

	SELECT @sLocationGrp = wLocationGrp
	FROM dbo.mCompany
	WHERE wCompNo = @pCompNo AND wStatus = 'A'

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pRollInTime)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTrip VARCHAR(1);

	SET @sTable = 'eTrip';
	SET @sDateTime = @pRollInTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTrip OUTPUT; 

	;WITH cteTrip AS
	(
	    SELECT et.RowID,et.wAgentCodeIn,et.wTripTitle,et.wLocationGrp,et.wStartDateTime,et.wEndDateTime,et.wType,et.wTripType,et.wRemark,et.wStatus 
		FROM dbo.eTrip AS et WITH (NOLOCK)
		WHERE et.wAgentCodeIn = @pAgentCodeIn
	    UNION ALL
	    SELECT vt.RowID,vt.wAgentCodeIn,vt.wTripTitle,vt.wLocationGrp,vt.wStartDateTime,vt.wEndDateTime,vt.wType,vt.wTripType,vt.wRemark,vt.wStatus 
		FROM arch.vwTrip AS vt WITH (NOLOCK)
		WHERE @sUseArcheTrip = 'Y' AND vt.wAgentCodeIn = @pAgentCodeIn
	),cteCustWinLoss AS 
	(
		SELECT RowID, (CASE WHEN ISNULL(cwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		WHERE cwlt.RowID = @pCustWinLossTranRowID
		UNION ALL
		SELECT RowID,(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID FROM arch.vwCustWinLossTran vcwlt WITH (NOLOCK)
		WHERE vcwlt.RowID = @pCustWinLossTranRowID
	),
	cteTripDtl AS 
	(
		SELECT etd.wTripRid
		FROM dbo.eTripDtl etd
		INNER JOIN cteCustWinLoss ccwl ON ccwl.wRelateCustWLTranRID = etd.wTableRid
		WHERE etd.wTableName = 'eCustWinLossTran' --AND etd.wTableRid = @pCustWinLossTranRowID
		GROUP BY etd.wTripRid
		UNION ALL
		SELECT arch.wTripRid
		FROM arch.vwTripDtl arch
		INNER JOIN cteCustWinLoss ccwl ON @sUseArcheTrip = 'Y' AND ccwl.wRelateCustWLTranRID = arch.wTableRid
		WHERE @sUseArcheTrip = 'Y' AND arch.wTableName = 'eCustWinLossTran'-- AND arch.wTableRid = @pCustWinLossTranRowID
		GROUP BY arch.wTripRid
	) 
	SELECT t.RowID,t.wTripTitle, DATEDIFF(DAY,t.wStartDateTime,t.wEndDateTime) + 1 AS wDay, 
		   CONCAT(CAST(t.wStartDateTime AS DATE),N' 至 ',CAST(t.wEndDateTime AS DATE)) AS wTripDateStr,t.wTripType, t.wStartDateTime, t.wEndDateTime,
		   (CASE WHEN ISNULL(ctd.wTripRid,0) <> 0 THEN 'Y' ELSE 'N' END) AS wIsSelected
	FROM cteTrip t
	LEFT JOIN cteTripDtl ctd ON t.RowID = ctd.wTripRid
	WHERE t.wAgentCodeIn = @pAgentCodeIn AND
		  t.wLocationGrp = @sLocationGrp AND
		  t.wStatus IN ('O','A','C') AND
		  @pRollInTime BETWEEN t.wStartDateTime AND t.wEndDateTime
END









GO
