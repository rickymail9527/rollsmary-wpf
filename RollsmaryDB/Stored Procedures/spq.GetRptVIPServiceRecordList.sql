SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetRptVIPServiceRecordList] '1/9/2018 13:01:49','11/9/2018 23:59:59','',0,null
--exec [spq].[GetRptVIPServiceRecordList] '2018-09-01 13:01:49','2018-09-14 13:01:49','',0,null

CREATE PROCEDURE [spq].[GetRptVIPServiceRecordList] (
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
		[wUpdBy] bigint, 
		[wUpdDt] datetime2(7), 
		[wIsCrossBorder] char(1), 
		[wUsrName] nvarchar(max), 
		[wRecordDatetime] datetime2(7), 
		[wIsAPI] char(1), 
		[wPublicIP] varchar(20), 
		[wLatitude] decimal(11,6), 
		[wLongitude] decimal(11,6), 
		[wDtlRowID] bigint, 
		[wAgentCName] nvarchar(50), 
		[wAgentCode_Display] nvarchar(30), 
		[wAgentIdentity] varchar(20), 
		[wAgentLabel] nvarchar(50), 
		[wTouchTypeTitle] nvarchar(50), 
		[wSerCatTitle] nvarchar(50), 
		[wSerSubCatTitle] nvarchar(50), 
		[wServStatusTitle] nvarchar(500), 
		[wCompName] nvarchar(30), 
		[dtl_RowID] bigint, 
		[dtl_wVIPServiceRid] bigint, 
		[dtl_wStatus] char(1), 
		[dtl_wRemark] nvarchar(200), 
		[dtl_wAuditLog] nvarchar(50), 
		[dtl_wUpdDt] datetime2(7), 
		[dtl_wUpdBy] bigint 
		)
	--RETURN SELECT * FROM @rtn r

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
		vs.wCurDateTime, vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, vss.wUsrRID, vs.wRecordDatetime, vs.wIsAPI,
		vs.wPublicIP, vs.wLongitude, vs.wLatitude
		--INTO #sVIPService
		FROM dbo.eVIPService vs
		INNER JOIN eVIPServiceStaff vss
		ON vss.wTableRid = vs.RowID AND wTableName = 'eVIPService'
		WHERE (CONVERT(DATE,vs.wCurDateTime) >= CONVERT(DATE,@pFromDate) OR @pFromDate IS NULL)
		AND (CONVERT(DATE,vs.wCurDateTime) < CONVERT(DATE, DATEADD(DAY, 1, @pToDate)) OR @pToDate IS NULL)
		AND (vs.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn ,'') = '')
		AND (vss.wUsrRID = @pUsrId OR ISNULL(@pUsrId,0) = 0)
	), cteDtlRid AS (
		SELECT MAX(vd.RowID) AS RowID, vd.wVIPServiceRid
		FROM eVIPService vs
		INNER JOIN eVIPServiceDtl vd ON vs.RowID = wVIPServiceRid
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
		vs.wCurDateTime, vd.wRemark, vd.wStatus, vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, cu.wUsrName, vs.wRecordDatetime, 
		vs.wIsAPI, vs.wPublicIP, vs.wLatitude, vs.wLongitude, dr.RowID AS wDtlRowID
	INTO #sVIPService
	FROM cteVIPService vs
	INNER JOIN cteDtlRid dr
	ON vs.RowID = dr.wVIPServiceRid 
	INNER JOIN eVIPServiceDtl vd
	ON vd.RowID = dr.RowID AND vd.wStatus <> 'T'
	INNER JOIN cteUser cu
	ON vs.RowID = cu.RowID
	INNER JOIN dbo.mUsr service_updateBy ON vs.wUpdBy = service_updateBy.RowID
	WHERE (vd.wstatus = @pStatus OR ISNULL(@pStatus,'')  = '')

	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT DISTINCT wAgentCodeIn FROM #sVIPService
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)
	INSERT INTO #sAgentIdentity
	EXEC [spq].[GetAgentTypeIdentityLst] @sXMLStr

	SELECT vs.*, ag.wCName AS wAgentCName, ag.wAgentCode_Display, ai.wAgentIdentity, ml5.wTitle AS wAgentLabel,
	ml.wTitle AS wTouchTypeTitle, ml2.wTitle AS wSerCatTitle, ml3.wTitle AS wSerSubCatTitle, ml4.wDescr AS wServStatusTitle, c.wCName AS wCompName,
	vsdtl.RowID AS dtl_RowID,
    vsdtl.wVIPServiceRid AS dtl_wVIPServiceRid,
    vsdtl.wStatus AS dtl_wStatus,
    vsdtl.wRemark AS dtl_wRemark,
    vsdtl.wAuditLog AS dtl_wAuditLog,
    vsdtl.wUpdDt AS dtl_wUpdDt,
    vsdtl.wUpdBy AS dtl_wUpdBy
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
	INNER JOIN dbo.mCompany c
	ON c.wCompNo = vs.wCompNo
	LEFT JOIN dbo.eVIPServiceDtl vsdtl ON vs.RowID = vsdtl.wVIPServiceRid
	ORDER BY vs.wRecordDatetime DESC, dtl_wUpdDt desc


	IF OBJECT_ID('tempdb..#sVIPService') IS NOT NULL
	DROP TABLE #sVIPService

	IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
	DROP TABLE #sAgentIdentity

END



GO
