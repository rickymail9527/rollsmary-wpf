SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetCurActiveRollTranV2_RollingKeyDtl] (
	@pType VARCHAR(14),
	@pCompNo INT = 0,
	@pRollTranNo VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pIPAddress VARCHAR(20),
	@pLatitude AS numeric(11, 6),
	@pLongitude AS numeric(11, 6)
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetCurActiveRollTranV2] '1000010180', 22.3760, 114.1390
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
		wRollTypeCode VARCHAR(20), 
		wRollRatio DECIMAL(38, 10)

		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/

	
	DECLARE @SourceDistance geography;

	DECLARE @sCurDateTimeLess2Hr DATETIME = dateadd(HOUR, -2, dbo.fnUTC8Now())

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
	exec  [spq].[GetMDAgentLst] ''

	INSERT INTO #IPGPS_CompNo
	SELECT wCompNo 
	FROM dbo.mCompanyPublicIP WHERE wStatus = 'A' AND wSitePublicIP = @pIPAddress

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
			rt.wStatus
		FROM dbo.eRollTran rt
		INNER JOIN #sMDAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		INNER JOIN #IPGPS_CompNo gps
		ON gps.wCompNo = rt.wCompNo
		WHERE 
			(
			rt.wStatus = 'O'
			OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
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
		FROM dbo.eRollTran rt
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
				OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
				)
	END	

	
	SELECT rt.wAgentCodeIn, rt.wTranNo, ISNULL(rdd.wRollTypeCode,'') AS wRollTypeCode, SUM(ISNULL(rdd.wRollRatio,0)) AS wRollRatio
	FROM #sRollTran rt
	LEFT JOIN dbo.eRollTranDtl rd
	ON rt.wTranNo = rd.wTranNo AND rd.wSetType='KEY'
	LEFT JOIN dbo.eRollTranDtlRatio rdd
	ON rd.RowID = rdd.wReferRID
	WHERE rdd.wRollRatio > 0 
	GROUP BY rt.wAgentCodeIn, rt.wTranNo, rdd.wRollTypeCode


	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#IPGPS_CompNo') IS NOT NULL
	DROP TABLE #IPGPS_CompNo
	
END



GO
