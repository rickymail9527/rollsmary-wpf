SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetCurActiveRollTranV2_Location] (
	@pType VARCHAR(14),
	@pCompNo INT = 0,
	@pRollTranNo VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pIPAddress VARCHAR(20),
	@pLatitude AS numeric(11, 6),
	@pLongitude AS numeric(11, 6)
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetCurActiveRollTranV2_Location] 'COMPNO', '10', '','','',0,0
*/
)


AS
BEGIN
	SET NOCOUNT ON

	----DBML
	/*
	DECLARE @rtn TABLE (

		wAgentCodeIn VARCHAR(14), 
		wTranNo VARCHAR(20), 
		wTableCName nVARCHAR(30), 
		wSeatID int,
		wCustName nVARCHAR(30),  
		wAgentType nVARCHAR(30),
		wStatus VARCHAR(20)
		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/

	
	DECLARE @SourceDistance geography;

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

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
		wStatus CHAR(1)
		
	 );

	INSERT INTO #sMDAgent
	exec  Rollsmary.[spq].[GetMDAgentLst] ''

	INSERT INTO #IPGPS_CompNo
	SELECT wCompNo 
	FROM Rollsmary.dbo.mCompanyPublicIP WHERE wStatus = 'A' AND wSitePublicIP = @pIPAddress

	IF ISNULL(@pLatitude, 0) <> 0 AND ISNULL(@pLongitude,0) <> 0 AND (SELECT COUNT(1) FROM #IPGPS_CompNo) < 1
	BEGIN
		SET @SourceDistance = geography::Point(@pLatitude, @pLongitude, 4326);
		
		INSERT INTO #IPGPS_CompNo
		SELECT DISTINCT cc.wCompNo
		FROM Rollsmary.dbo.mCompanyCoverage cc	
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
			rt.wStatus
		FROM Rollsmary.dbo.eRollTran rt
		INNER JOIN #sMDAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		INNER JOIN #IPGPS_CompNo gps
		ON gps.wCompNo = rt.wCompNo
		WHERE 
			(
			rt.wStatus = 'O'
			OR DATEADD(HOUR, IIF(DATEPART(HOUR, rt.wOutDateTime) BETWEEN 0 AND 7, 4, 2), rt.wOutDateTime) >= @sNow
			)
	END
	ELSE IF ISNULL(@pCompNo, 0) <> 0 OR ISNULL(@pRollTranNo , '') <> '' OR ISNULL(@pAgentCodeIn, '') <> '' BEGIN
	
		INSERT INTO #sRollTran
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wStatus
		FROM Rollsmary.dbo.eRollTran rt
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
				OR DATEADD(HOUR, IIF(DATEPART(HOUR, rt.wOutDateTime) BETWEEN 0 AND 7, 4, 2), rt.wOutDateTime) >= @sNow
				)
	END	


	;With cteWinLossTran AS (
		SELECT MAX(pt.pitDate) AS wDate, 
		 pt.RowID AS wRelateCustWLTranRID
		FROM #sRollTran rt
		INNER JOIN dbo.PitTran pt
		ON pt.RollTranNo = rt.wTranNo 		
		GROUP  BY pt.RowID
	),
	cteWinLossTranRow AS (
		SELECT pt.RowID, pt.RollTranNo AS wRollTranNo,ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS wCustName, pt.AgentType AS wAgentType,pt.RecStatus AS wStatus
		FROM cteWinLossTran wt
		INNER JOIN dbo.PitTran pt
	    LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		ON wt.wDate = pt.PitDate 
		WHERE  pt.RowID = wt.wRelateCustWLTranRID	
	)
	SELECT DISTINCT 
		rt.wAgentCodeIn, rt.wTranNo, tb.wTableCName, pts.SeatID AS wSeatID, cw.wCustName, 
		IIF(cw.wAgentType = 'AGENT', N'代理', N'玩家') AS wAgentType, IIF(cw.wStatus = 'A', 'O', 'C') as wStatus
	FROM #sRollTran rt
	INNER JOIN cteWinLossTranRow cw	ON cw.wRollTranNo = rt.wTranNo		
	LEFT JOIN dbo.PitTranSeat pts ON cw.RowID = pts.PitTranRID AND pts.RecStatus='A'
	LEFT JOIN Rollsmary.dbo.mTable tb ON tb.wTableCodeIn = pts.TableRID 
    where cw.wStatus <> 'D'


	

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#IPGPS_CompNo') IS NOT NULL
	DROP TABLE #IPGPS_CompNo
	
END





GO
