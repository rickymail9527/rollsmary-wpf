SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetVIPServiceList] 0,null,null,'',0,''
--exec [spq].[GetVIPServiceList] 0,'2018-09-01 13:01:49','2018-09-14 13:01:49','',0,''
--exec [spq].[GetVIPServiceList] 0,'2018-09-01 13:01:49','2018-09-11 23:59:59','',0,null

CREATE PROCEDURE [spq].[GetVIPServiceList] (
	    @pRowID BIGINT,
		@pFromDate DATETIME2,
	    @pToDate DATETIME2,
		@pAgentCodeIn VARCHAR(14),
		@pUsrId BIGINT,
		@pStatus CHAR(1)
)


AS
BEGIN
	SET NOCOUNT ON

	----DBML
	DECLARE @rtn TABLE (
	[RowID] bigint, 
	[wCompNo] int, 
	[wAgentCodeIn] varchar(14), 
	[wInTouchType] varchar(20), 
	[wServiceCategory] varchar(20), 
	[wServiceSubCategory] varchar(20), 
	[wRollTranNo] varchar(14),
	[wCurDateTime] datetime2(7), 
	[wRemark] nvarchar(200), 
	[wStatus] char(1), 
	[wAuditLog] nvarchar(50), 
	[wUpdBy] bigint, 
	[wUpdByUsrId] varchar(15), 
	[wUpdDt] datetime2(7), 
	[wIsCrossBorder] char(1), 
	[wUsrName] nvarchar(max), 
	[wRecordDatetime] datetime2(7), 
	[wIsAPI] char(1), 
	[wUsrRid] bigint, 
	[wUsrId] varchar(15), 
	[wPublicIP] varchar(20), 
	[wLatitude] decimal(11,6), 
	[wLongitude] decimal(11,6), 
	[wDtlRowID] bigint, 
	[wCompCName] nvarchar(30), 
	[wAgentCName] nvarchar(50), 
	[wAgentCode_Display] nvarchar(30), 
	[wAgentType] nvarchar(50), 
	[wAgentLabel] nvarchar(50), 
	[wTouchTypeTitle] nvarchar(50), 
	[wSerCatTitle] nvarchar(50), 
	[wSerSubCatTitle] nvarchar(50), 
	[wServStatusTitle] nvarchar(500)
	)
	--RETURN SELECT * FROM @rtn r;

	
	 
	CREATE TABLE #sAgentIdentity(
		wAgentCodeIn VARCHAR(14),
		wShareLevel int,
		wAgentLevel int,
		wIsCapital VARCHAR(1),
		wDirectCreditCapital VARCHAR(1),
		wIsCredit VARCHAR(1),
		wAgentType VARCHAR(20),
		wIsDownLevel VARCHAR(1),
		wAgentIdentity VARCHAR(20)
	 )


   ; With cteVIPService AS(
		SELECT vs.RowID, vs.wCompNo, vs.wAgentCodeIn, vs.wInTouchType, vs.wServiceCategory, vs.wServiceSubCategory, vs.wRollTranNo,
		vs.wCurDateTime, vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, vss.wUsrRID, vs.wRecordDatetime, vs.wIsAPI, vs.wUsrRid AS serviceUsrRid,
		vs.wPublicIP, vs.wLongitude, vs.wLatitude
		--INTO #sVIPService
		FROM dbo.eVIPService vs
		INNER JOIN eVIPServiceStaff vss ON vss.wTableRid = vs.RowID AND wTableName = 'eVIPService'
		WHERE 
		(CONVERT(DATE,vs.wCurDateTime) >= CONVERT(DATE, @pFromDate) OR @pFromDate IS NULL)
		AND (CONVERT(DATE,vs.wCurDateTime) < CONVERT(DATE,DATEADD(DAY, 1, @pToDate)) OR @pToDate IS NULL)
		AND (vs.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn ,'') = '')
		AND (vs.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
		AND (vss.wUsrRID = @pUsrId OR ISNULL(@pUsrId,0) = 0)
	), cteDtlRid AS (
		SELECT MAX(vd.RowID) AS RowID, vd.wVIPServiceRid
		FROM eVIPService vs
		INNER JOIN eVIPServiceDtl vd
		ON vs.RowID = wVIPServiceRid
		GROUP BY vd.wVIPServiceRid
	),
	cteUser AS(
		SELECT
		  Results.RowID,
		  STUFF((
			SELECT DISTINCT ', ' + u.wCName  
			FROM cteVIPService v
			INNER JOIN mUsr u
			ON v.wUsrRID = u.RowID
			WHERE (v.RowID = Results.RowID) 
			FOR XML PATH(''),TYPE).value('(./text())[1]','NVARCHAR(MAX)')
		  ,1,2,'') AS wUsrName
		FROM cteVIPService Results
		GROUP BY RowID
	)
	SELECT DISTINCT vs.RowID, vs.wCompNo, vs.wAgentCodeIn, vs.wInTouchType, vs.wServiceCategory, vs.wServiceSubCategory, vs.wRollTranNo,
		vs.wCurDateTime, vd.wRemark, vd.wStatus, vd.wAuditLog, vs.wUpdBy, service_updateBy.wUsrId AS wUpdByUsrId, vs.wUpdDt, vs.wIsCrossBorder, cu.wUsrName, vs.wRecordDatetime, 
		vs.wIsAPI, vs.serviceUsrRid AS wUsrRid, service_UsrRid.wUsrId AS wUsrId , vs.wPublicIP, vs.wLatitude, vs.wLongitude, dr.RowID AS wDtlRowID
	INTO #sVIPService
	FROM cteVIPService vs
	INNER JOIN cteDtlRid dr ON vs.RowID = dr.wVIPServiceRid 
	INNER JOIN eVIPServiceDtl vd
	ON vd.RowID = dr.RowID AND vd.wStatus <> 'T'
	INNER JOIN cteUser cu ON vs.RowID = cu.RowID
	INNER JOIN dbo.mUsr service_updateBy ON vs.wUpdBy = service_updateBy.RowID
	LEFT JOIN dbo.mUsr service_UsrRid ON vs.serviceUsrRid = service_UsrRid.RowID
	WHERE (vd.wStatus = @pStatus OR ISNULL(@pStatus, ' ') = ' ') 


	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT DISTINCT wAgentCodeIn FROM #sVIPService
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)
	INSERT INTO #sAgentIdentity
	EXEC [spq].[GetAgentTypeIdentityLst] @sXMLStr

	--SELECT * FROM #sVIPService;

	--SELECT * FROM #sAgentIdentity

	SELECT vs.*, c.wCName AS wCompCName, ag.wCName AS wAgentCName, ag.wAgentCode_Display, ml6.wTitle AS wAgentType, ml5.wTitle AS wAgentLabel,
	ml.wTitle AS wTouchTypeTitle, ml2.wTitle AS wSerCatTitle, ml3.wTitle AS wSerSubCatTitle, ml4.wDescr AS wServStatusTitle
	FROM #sVIPService vs
	INNER JOIN dbo.mAgent ag
	ON vs.wAgentCodeIn = ag.wAgentCodeIn AND wType ='AGENT'
	LEFT JOIN #sAgentIdentity ai
	ON ai.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mLookUp ml
	ON ml.wCode = vs.wInTouchType AND ml.wType ='TOUCH_TYPE' AND ml.wActive = 'Y'
	LEFT JOIN dbo.mLookUp ml2
	ON ml2.wCode = vs.wServiceCategory AND ml2.wType ='Serv_Catgy' AND ml2.wActive = 'Y'
	LEFT JOIN dbo.mLookUp ml3
	ON ml3.wCode = vs.wServiceSubCategory AND ml3.wType ='Serv_SubCatgy' AND ml3.wActive = 'Y'
	LEFT JOIN dbo.mLookUp ml4
	ON ml4.wCode = vs.wStatus AND ml4.wType='Serv_Status' AND ml4.wActive = 'Y'
	--LEFT JOIN dbo.mLookUp ml5
	--ON ml5.wCode =('ACCTYPE' + CAST(ai.wAgentLevel AS varchar(1))) AND ml5.wType = 'AGENTLABEL'
	LEFT JOIN dbo.mLookUp ml5
	ON ag.wAccountType = ml5.wCode AND ml5.wType = 'AGENT_ACCT_TYPE' AND ml5.wActive = 'Y'
	LEFT JOIN dbo.mLookUp ml6
	ON ml6.wCode = ai.wAgentType AND ml6.wType = 'AGENTTYPE'
	INNER JOIN dbo.mCompany c ON c.wCompNo = vs.wCompNo
	ORDER BY vs.wRecordDatetime DESC

	IF OBJECT_ID('tempdb..#sVIPService') IS NOT NULL
	DROP TABLE #sVIPService

	IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
	DROP TABLE #sAgentIdentity

	

	
END



GO
