SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[SUNMD_GetCurActiveRollTranV2_Label] (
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
		wCode VARCHAR(14),
		wType VARCHAR(14), 
		wLabelTitle NVARCHAR(20), 
		wBackGroundColorA VARCHAR(20), 
		wBackGroundColorB VARCHAR(20),
		wForeGroundColor VARCHAR(20)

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
			rt.wStatus
		FROM eRollTran rt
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
				OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
				)
	END	


	;WITH cteLabel AS (
			SELECT mal.wLabelCode,
			mal.wSeqNo,
			mal.wBackGroundColorA,
			mal.wBackGroundColorB,
			mal.wLabelTitle,
			mal.wForeGroundColor
		FROM dbo.mAgentLabel mal
		WHERE mal.wDepartmentCD IN ('SYSTEM', 'DEVELOP')
	)
	SELECT DISTINCT rt.wAgentCodeIn, dp.wCode, mai.wType, wLabelTitle, ll.wBackGroundColorA, ll.wBackGroundColorB,
		ll.wForeGroundColor
	FROM #sRollTran rt
	INNER JOIN dbo.mAgentIdentity mai
	ON rt.wAgentCodeIn = mai.wAgentCodeIn
	INNER JOIN cteLabel ll ON
	mai.wType = ll.wLabelCode
	INNER JOIN mDepartment dp
	ON dp.RowID = mai.wDeptRid
	AND mai.wValue = 'Y'
	AND mai.wType IN ('STAR', 'CELEBRITY', 'RELATED_USE', 'SPECIAL_ACCT', 'CHG_LINE_SUSPEND')


	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#IPGPS_CompNo') IS NOT NULL
	DROP TABLE #IPGPS_CompNo
END



GO
