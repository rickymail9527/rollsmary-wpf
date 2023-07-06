SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--USE [RollsMary]
--GO
--/****** Object:  StoredProcedure [apiGet].[SUNMD_GetCurActiveRollTranV2]    Script Date: 26/6/2018 12:15:28 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

CREATE PROCEDURE [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList] (
	--@pType VARCHAR(14),
		@pCompNo INT = 0,
		@pUsrId  BIGINT,
	    @pRollTranNo VARCHAR(20)
	--@pAgentCodeIn VARCHAR(14),
	--@pIPAddress VARCHAR(20),
	--@pLatitude AS numeric(18, 4),
	--@pLongitude AS numeric(18, 4)
/*
	Sun MD Api
	exec [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList] 10,0,''
*/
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
		[wAccountType] VARCHAR(10),
		[wAgentType] VARCHAR(20),
		[wTranNo] VARCHAR(14),
		[wInDateTime] DATETIME2(7),
		[wOutDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wRollingKey] DECIMAL(22, 4),
		[wCurrCode] VARCHAR(3),
		[wTotalRolling] DECIMAL(38, 4),
		[wWinLoss] DECIMAL(38, 10),
		wTouchRowId bigint,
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

	
	--DECLARE @SourceDistance geography;

	--DECLARE @sCurDateTimeLess2Hr DATETIME = dateadd(HOUR, -2, dbo.fnUTC8Now())



	 CREATE TABLE #sVIPAgent (
		wAgentCodeIn VARCHAR(14)
	 );


	 CREATE TABLE #sRollTran (  
		wAgentCodeIn VARCHAR(14),
		wTranNo VARCHAR(14),
		wInDateTime DATETIME2(7),
		wOutDateTime DATETIME2(7),
		wCompNo INT,
		wRollingKey DECIMAL(22, 4),
		wCurrCode VARCHAR(3),
		wStatus CHAR(1)
		
	 );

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

	INSERT INTO #sVIPAgent
	EXEC RollsMary.[spq].[GetAgentFollowByDeptCode] 'HOUSEKEEPER'

	

		INSERT INTO #sRollTran
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wCurrCode,
			rt.wStatus
		FROM RollsMary.dbo.eRollTran rt
		INNER JOIN #sVIPAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		WHERE 
				(
				rt.wCompNo = @pCompNo
				OR ISNULL(@pCompNo, 0) = 0
				)
			AND (
				rt.wTranNo = @pRollTranNo
				OR ISNULL(@pRollTranNo , '') = ''
				)
			AND (
				rt.wStatus = 'O'
				--OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
				)
	--END	

	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT wAgentCodeIn FROM #sRollTran
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)
	INSERT INTO #sAgentIdentity
	EXEC RollsMary.[spq].[GetAgentTypeIdentityLst] @sXMLStr


	;WITH cteRollingSum
	AS (
		SELECT rd.wTranNo,
			SUM(rd.wRollingHKD) AS wTotalRolling
		FROM #sRollTran rt
		INNER JOIN RollsMary.dbo.eRollTranDtl rd
		ON rt.wTranNo = rd.wTranNo
		--WHERE (
		--		rd.wAgentCodeIn = @pAgentCodeIn
		--		OR @pAgentCodeIn = ''
		--		)
		GROUP BY rd.wTranNo
		),
	 ctePitTranCapitalAmt
    AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus ='A'
		GROUP BY ptc.PitTranRID
        ),
	ctePitTranLevelAmt 
	AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	cteWinLossSum
	AS (
		SELECT pt.RollTranNo As wRollTranNo,
			SUM((ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) * pt.FxRate) AS wWinLoss
		FROM #sRollTran rt
		INNER JOIN PitTran pt
		ON rt.wTranNo = pt.RollTranNo
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.LeaveAmt = pt.RowID
		WHERE pt.RecStatus <> 'D'
		GROUP BY pt.RollTranNo
		),
	cteTouch 
	AS (
		SELECT ROW_NUMBER() OVER (PARTITION BY vt.wRollTranNo ORDER BY vt.wUpdDt DESC) AS RN,
		 vt.RowID, vt.wRollTranNo, mlp.wTitle AS wInTouchStatus, mlp.wDescr AS wInTouchStatusDesc,
		 vt.wRemark, vt.wCurDateTime, vt.wUpdBy, vt.wUpdDt, u.wUsrId, u.wCName, u.wName
		FROM RollsMary.dbo.eVIPRollTranInTouch vt
		INNER JOIN RollsMary.dbo.mLookUp mlp
		ON mlp.wType = 'TOUCH_STATUS' AND wCode = vt.wStatus
		INNER JOIN RollsMary.dbo.mUsr u
		ON u.RowID = vt.wUpdBy
	)
	   
	SELECT rt.wAgentCodeIn,
	    ag.wAgentCode_Display,
		ag.wCName AS wAgentCName,
		ag.wNickName,
		ag.wAccountType,
		ad.wAgentIdentity AS wAgentType,
		rt.wTranNo,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wCompNo,
		c.wCName AS wCompCName,
		rt.wRollingKey,
		rt.wCurrCode,
		rd.wTotalRolling,
		ISNULL(wls.wWinLoss * (-1), 0) AS wWinLoss,
		ct.RowID AS wTouchRowId,
		ct.wInTouchStatus ,
		ct.wInTouchStatusDesc,
		ct.wCurDateTime,
		ct.wUpdDt,
		ct.wUpdBy,
		ct.wUsrId,
		ct.wCName AS wUpdCName,
		ct.wName AS wUpdName
		

	FROM #sRollTran rt
	INNER JOIN cteRollingSum rd
		ON rt.wTranNo = rd.wTranNo
	LEFT JOIN cteWinLossSum wls
		ON wls.wRollTranNo = rt.wTranNo
	INNER JOIN RollsMary.dbo.mCompany c
		ON c.wCompNo = rt.wCompNo
	INNER JOIN RollsMary.dbo.mAgent ag
		ON ag.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN #sAgentIdentity ad
		ON ad.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN cteTouch ct
		ON ct.wRollTranNo = rt.wTranNo
		AND ct.RN = 1
	



	IF OBJECT_ID('tempdb..#sVIPAgent') IS NOT NULL
	DROP TABLE #sVIPAgent
	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
	DROP TABLE #sAgentIdentity

		
END


GO
