SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetCurActiveRollTranV2] (
	@pType VARCHAR(14),
	@pCompNo INT = 0,
	@pRollTranNo VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pIPAddress VARCHAR(20),
	@pLatitude AS numeric(11, 6),
	@pLongitude AS numeric(11, 6)
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetCurActiveRollTranV2] 'COMP',10,'','', '',0, 0
*/
)


AS
--DECLARE 
--	@pType VARCHAR(14) = '',
--	@pCompNo INT = 10,
--	@pRollTranNo VARCHAR(20),
--	@pAgentCodeIn VARCHAR(14),
--	@pIPAddress VARCHAR(20),
--	@pLatitude AS numeric(11, 6),
--	@pLongitude AS numeric(11, 6)
BEGIN
	SET NOCOUNT ON

	----DBML
	--DECLARE @rtn TABLE (
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[wAgentCName] NVARCHAR(30),
	--	[wNickName] NVARCHAR(30),
	--	[wTranNo] VARCHAR(14),
	--	[wAgentLevel] VARCHAR(10),
	--	[wAgentType] VARCHAR(20),
	--	[wInDateTime] DATETIME2(7),
	--	[wOutDateTime] DATETIME2(7),
	--	[wCompNo] INT,
	--	[wCompCName] NVARCHAR(30),
	--	[wRollingKey] DECIMAL(22, 4),
	--	[wCurrCode] VARCHAR(3),
	--	[wTotalRolling] DECIMAL(38, 4),
	--	[wWinLoss] DECIMAL(38, 10),
	--	[wHasOnsiteRecord]  VARCHAR(1),
	--	[wHasFollowRecord]  VARCHAR(1),
	--    wAgentLevelBgColor VARCHAR(20), 
	--	wAgentLevelTxtColor VARCHAR(20)
	--)
	--SELECT * FROM @rtn r
	--RETURN
	

	
	DECLARE @SourceDistance geography;
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	-- 12-8...離場客..接觸時間由2hr 改為4
	--DECLARE @sCurDateTimeLess2Hr DATETIME = dateadd(HOUR, IIF(DATEPART(HOUR, dbo.fnUTC8Now()) BETWEEN 0 AND 7, -4, -2), dbo.fnUTC8Now());

	--SELECT @sCurDateTimeLess2Hr;

	CREATE TABLE #IPGPS_CompNo (  
		  wCompNo INT
	 );

	 CREATE TABLE #sMDAgent (
		wAgentCodeIN VARCHAR(14),
		wUpdateTime datetime2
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

	INSERT INTO #sMDAgent
	exec  [spq].[GetMDAgentLst] ''

	INSERT INTO #IPGPS_CompNo
	SELECT wCompNo 
	FROM mCompanyPublicIP WHERE wStatus = 'A' AND wSitePublicIP = @pIPAddress

	IF ISNULL(@pLatitude, 0) <> 0 AND ISNULL(@pLongitude,0) <> 0 AND (SELECT COUNT(1) FROM #IPGPS_CompNo) < 1
	BEGIN
		SET @SourceDistance = geography::Point(@pLatitude, @pLongitude, 4326);
		INSERT INTO #IPGPS_CompNo
		SELECT DISTINCT cc.wCompNo
		FROM dbo.mCompanyCoverage cc	
		WHERE cc.wStatus = 'A' AND cc.wRadius > geography::Point(wLatitude, wLongitude, 4326).STDistance(@SourceDistance)
	END
	
	

	IF EXISTS(SELECT * FROM #IPGPS_CompNo)
	BEGIN 
		
		INSERT INTO #sRollTran
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wCurrCode,
			rt.wStatus
		FROM eRollTran rt
		INNER JOIN #sMDAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		INNER JOIN #IPGPS_CompNo gps
		ON gps.wCompNo = rt.wCompNo
		WHERE 
			(
			rt.wStatus = 'O'
			--OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
			OR DATEADD(HOUR, IIF(DATEPART(HOUR, rt.wOutDateTime) BETWEEN 0 AND 7, 4, 2), rt.wOutDateTime) >= @sNow
			)
			AND rt.wPlayType!='TEL'
	END
	ELSE IF ISNULL(@pCompNo, 0) <> 0 OR ISNULL(@pRollTranNo , '') <> '' OR ISNULL(@pAgentCodeIn, '') <> '' BEGIN
	
		INSERT INTO #sRollTran
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wCurrCode,
			rt.wStatus
		FROM eRollTran rt
		INNER JOIN #sMDAgent md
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
			AND	(
				rt.wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				rt.wStatus = 'O'
				--OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
				OR DATEADD(HOUR, IIF(DATEPART(HOUR, rt.wOutDateTime) BETWEEN 0 AND 7, 4, 2), rt.wOutDateTime) >= @sNow
				)
			AND rt.wPlayType!='TEL'
	END	

	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT wAgentCodeIn FROM #sRollTran
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)
	INSERT INTO #sAgentIdentity
	EXEC [spq].[GetAgentTypeIdentityLst] @sXMLStr

	;WITH cteRollingSum
	AS (
		SELECT rt.wTranNo,
			SUM(ISNULL(rd.wRollingHKD,0)) AS wTotalRolling
		FROM #sRollTran rt
		LEFT JOIN dbo.eRollTranDtl rd
		ON rt.wTranNo = rd.wTranNo
		--WHERE (
		--		rd.wAgentCodeIn = @pAgentCodeIn
		--		OR @pAgentCodeIn = ''
		--		)
		GROUP BY rt.wTranNo
		),
	cteWinLossSum
	AS (
		SELECT cwlt.RollTranNo AS wRollTranNo,
			CAST((SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0) * cwlt.FxRate) - SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0) * cwlt.FxRate)) AS NUMERIC(18, 4)) AS wWinLoss
			--SUM(cwlt.wWinLoss * wFxRate) AS wWinLoss
		FROM #sRollTran rt
		INNER JOIN SUNERP.dbo.PitTran cwlt
		ON rt.wTranNo = cwlt.RollTranNo
		INNER JOIN SUNERP.dbo.PitTranCapital AS ptc
		ON ptc.PitTranRID = cwlt.RowID
		WHERE cwlt.RecStatus <> 'D' AND ptc.RecStatus = 'A'
		GROUP BY cwlt.RollTranNo
		)
	   
	SELECT rt.wAgentCodeIn,
	    ag.wAgentCode_Display,
		ag.wCName AS wAgentCName,
		ag.wNickName,
		ag.wAccountType AS wAgentLevel,
		al.wBackGroundColorA AS wAgentLevelBgColor,
		al.wForeGroundColor AS wAgentLevelTxtColor,
		ad.wAgentIdentity AS wAgentType,
		rt.wTranNo,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wCompNo,
		c.wCName AS wCompCName,
		rt.wRollingKey,
		rt.wCurrCode,
		rd.wTotalRolling,
		ISNULL(wls.wWinLoss * (-1), 0) AS wWinLoss,--2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
		CASE WHEN ISNULL(wOnSiteContactBy,0) = 0 THEN 'N' ELSE 'Y' END AS wHasOnsiteRecord,
		CASE WHEN ISNULL(wFollowBy,0) =0 THEN 'N' ELSE 'Y' END AS wHasFollowRecord
	FROM #sRollTran rt
	INNER JOIN cteRollingSum rd
		ON rt.wTranNo = rd.wTranNo
	LEFT JOIN cteWinLossSum wls
		ON wls.wRollTranNo = rt.wTranNo
	INNER JOIN dbo.mCompany c
		ON c.wCompNo = rt.wCompNo
	INNER JOIN dbo.mAgent ag
		ON ag.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN eMDContactNotes cn
		ON rt.wTranNo =cn.wRollTranNo
	LEFT JOIN #sAgentIdentity ad
		ON ad.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN mAgentLabel al
		ON al.wLabelCode = ('ACCTYPE'+  CAST(ag.wAgentLevel AS varchar(1)))
	

	

	IF OBJECT_ID('tempdb..#sMDAgent') IS NOT NULL
	DROP TABLE #sMDAgent
	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#IPGPS_CompNo') IS NOT NULL
	DROP TABLE #IPGPS_CompNo
	IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
	DROP TABLE #sAgentIdentity
	

	
END






GO
