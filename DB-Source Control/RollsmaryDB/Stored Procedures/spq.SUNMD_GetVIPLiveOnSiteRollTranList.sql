SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[SUNMD_GetVIPLiveOnSiteRollTranList] (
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
	/*
	DECLARE @rtn TABLE (
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(30),
		[wNickName] NVARCHAR(30),
		[wTranNo] VARCHAR(14),
		[wAgentLevel] INT,
		[wAgentType] VARCHAR(20),
		[wInDateTime] DATETIME2(7),
		[wOutDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wRollingKey] DECIMAL(22, 4),
		[wCurrCode] VARCHAR(3),
		[wTotalRolling] DECIMAL(38, 4),
		[wWinLoss] DECIMAL(38, 10),
		[wInTouchStatus] VARCHAR(20),
		[wInTouchStatusDesc] NVARCHAR(20),
		[wCurDateTime] DATETIME2,
		wUpdDt DATETIME2,
		wUpdBy BIGINT,
		wUsrId VARCHAR(20),
		wUpdCName NVARCHAR(20),
		wUpdName NVARCHAR(20)
		
		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/
	 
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
		vs.wCurDateTime,  vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, vss.wUsrRID
		--INTO #sVIPService
		FROM dbo.eVIPService vs
		INNER JOIN eVIPServiceStaff vss
		ON vss.wTableRid = vs.RowID AND wTableName = 'eVIPService'
		WHERE (vs.wCurDateTime >= @pFromDate OR @pFromDate IS NULL)
		AND (vs.wCurDateTime < DATEADD(DAY, 1, @pToDate) OR @pToDate IS NULL)
		AND (vs.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn ,'') = '')
		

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
			FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)')
		  ,1,2,'') AS wUsrName
		FROM cteVIPService Results
		GROUP BY RowID
	)
	SELECT DISTINCT vs.RowID, vs.wCompNo, vs.wAgentCodeIn, vs.wInTouchType, vs.wServiceCategory, vs.wServiceSubCategory, vs.wRollTranNo,
		vs.wCurDateTime, vd.wRemark, vd.wStatus, vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, cu.wUsrName
	INTO #sVIPService
	FROM cteVIPService vs
	INNER JOIN cteUser cu
	ON vs.RowID = cu.RowID
	INNER JOIN eVIPServiceDtl vd
	ON vd.RowID = vs.RowID AND vd.wStatus <> 'D'
	WHERE (vd.wStatus = @pStatus OR ISNULL(@pStatus, '') = '')


	

	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT DISTINCT wAgentCodeIn FROM #sVIPService
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)
	INSERT INTO #sAgentIdentity
	EXEC [spq].[GetAgentTypeIdentityLst] @sXMLStr


	SELECT vs.*, ag.wCName AS wAgentCName, ag.wAgentCode_Display, ml6.wTitle AS wAgentType, ml5.wTitle AS wAgentLabel,
	ml.wTitle AS wTouchTypeTitle, ml2.wTitle AS wSerCatTitle, ml3.wTitle AS SerSubCatTitle, ml4.wDescr AS wServStatusTitle
	FROM #sVIPService vs
	INNER JOIN dbo.mAgent ag
	ON vs.wAgentCodeIn = ag.wAgentCodeIn AND wType ='AGENT'
	LEFT JOIN #sAgentIdentity ai
	ON ai.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mLookUp ml
	ON ml.wCode = vs.wInTouchType AND ml.wType ='TOUCH_TYPE'
	INNER JOIN dbo.mLookUp ml2
	ON ml2.wCode = vs.wServiceCategory AND ml2.wType ='Serv_Catgy'
	INNER JOIN dbo.mLookUp ml3
	ON ml3.wCode = vs.wServiceSubCategory AND ml3.wType ='Serv_SubCatgy'
	INNER JOIN dbo.mLookUp ml4
	ON ml4.wCode = vs.wStatus AND ml4.wType='Serv_Status'
	INNER JOIN dbo.mLookUp ml5
	ON ml5.wCode =('ACCTYPE' + CAST(ai.wAgentLevel AS varchar(1))) AND ml5.wType = 'AGENTLABEL'
	INNER JOIN dbo.mLookUp ml6
	ON ml6.wCode = ai.wAgentType AND ml6.wType = 'AGENTTYPE'
	

	IF OBJECT_ID('tempdb..#sVIPService') IS NOT NULL
	DROP TABLE #sVIPService

	IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
	DROP TABLE #sAgentIdentity

	

	
END



GO
