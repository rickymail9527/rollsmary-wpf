SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetProgramCentreLabelList] (
	/*
	版面：頁面:PROGRAM 大LIST Label

	EXEC [spq].[GetProgramCentreLabelList] N'{"RefNo":"","AgentCodeIn":"","CustName":"","RecStatus":"","IsRollingBelowStandard":"","ProgramName":"","CurrCode":"","CapitalAmt":0,"RollingMulitple":0,"StartDate":null,"EndDate":null}'


	*/
	@pFilterJson	NVARCHAR(MAX)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	
	DECLARE
	@sFilterJson	NVARCHAR(MAX) = ISNULL(@pFilterJson, ''),
	@sAgentJson		NVARCHAR(MAX) ;

	--filter fields
	DECLARE @sRefNo varchar(30) = '',
	@sAgentCodeIn VARCHAR(14) = '',
	@sCustName NVARCHAR(50) = '',
	@sRecStatus CHAR(1) = '',
	@sIsRollingBelowStandard CHAR(1) = '',
	@sProgramName NVARCHAR(20) = '',
	@sCurrCode VARCHAR(3) = '',
	@sCapitalAmt NUMERIC(18,4) = 0,
	@sRollingMulitple NUMERIC(12,6) = 0,
	@sStartDate DATETIME2(7) = NULL,
	@sEndDate DATETIME2(7) = NULL


	/*
	DECLARE @sResult TABLE (
	AgentCodeIn  VARCHAR(14),
	LabelCode	 varchar(30),
	LabelTitle   nvarchar(100),
	BackgroundColor	VARCHAR(10),
	FontColor		VARCHAR(10),
	DeptCode	 varchar(30),
	LineGrp		 nvarchar(10),
	LabelType	 varchar(50),
	Lang		 varchar(5)
	)	
	--*/

	CREATE TABLE #sResult (	
	AgentCodeIn  VARCHAR(14),
	LabelCode	 varchar(30),
	LabelTitle   nvarchar(100),
	BackgroundColor	VARCHAR(10),
	FontColor		VARCHAR(10),
	DeptCode	 varchar(30),
	LineGrp		 nvarchar(10),
	LabelType	 varchar(50),
	Lang		 varchar(5)
	)
		
	CREATE TABLE #sProgramAgentList (	
	AgentCodeIn  VARCHAR(14),
	RowID		 BIGINT,
	RollingMultipleSet	VARCHAR(50),
	ProgramRID	 BIGINT,
	RollingMultiple NUMERIC(12,6),
	ProgramCentreCapitalAmt NUMERIC(18,4)
	)

	CREATE TABLE #sRollingMultiple (	
	ProgramCentreRID		 BIGINT,
	AgentCodeIn				 VARCHAR(14),
	RollingMultiple NUMERIC(12,6)
	)

	CREATE TABLE #sIsRollingBelow (	
	AgentCodeIn				 VARCHAR(14),
	IsRollingBelowStandard CHAR(1)
	)


	CREATE TABLE #sAgentList (
	AgentCodeIn  VARCHAR(14)
	)

	IF (@sFilterJson <> '') BEGIN
	SELECT
	@sRefNo = ISNULL(RefNo, ''),
	@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
	@sCustName = ISNULL(CustName, ''),
	@sRecStatus = ISNULL(RecStatus, ''),
	@sIsRollingBelowStandard = ISNULL(IsRollingBelowStandard, ''),
	@sProgramName = ISNULL(ProgramName, ''),
	@sCurrCode = ISNULL(CurrCode, ''),
	@sCapitalAmt = CapitalAmt,
	@sRollingMulitple = RollingMulitple,
	@sStartDate = StartDate,
	@sEndDate = EndDate
	FROM OPENJSON(@sFilterJson) 
	WITH (	
	RefNo	varchar(30)	'$.RefNo',
	AgentCodeIn	varchar(14)	'$.AgentCodeIn',
	CustName	NVARCHAR(50)	'$.CustName',
	RecStatus	char(1)	'$.RecStatus',
	IsRollingBelowStandard	char(1)	'$.IsRollingBelowStandard',
	ProgramName	nvarchar(20)	'$.ProgramName',
	CurrCode	varchar(3)	'$.CurrCode',
	CapitalAmt	numeric(18,4)	'$.CapitalAmt',
	RollingMulitple	NUMERIC(12,6)	'$.RollingMulitple',
	StartDate	DATETIME2(7)	'$.StartDate',
	EndDate	DATETIME2(7)	'$.EndDate'
	)
	END		
	 	  
	INSERT INTO #sProgramAgentList ( AgentCodeIn ,
	                                 RowID ,
	                                 RollingMultipleSet ,
	                                 ProgramRID,
									 RollingMultiple,
									 ProgramCentreCapitalAmt)
	SELECT 
	AgentCodeIn ,
    pc.RowID ,
    p.RollingMultipleSet ,
    ProgramRID ,
    0 ,
    pc.CapitalAmt
	FROM dbo.ProgramCentre pc
	INNER JOIN dbo.program p
	ON pc.ProgramRID = p.RowID
	WHERE (pc.RefNo = @sRefNo OR @sRefNo = '')
	AND (pc.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND (pc.CustName LIKE '%' + @sCustName + '%' OR @sCustName = '')
	AND (pc.RecStatus = @sRecStatus OR @sRecStatus = '')
	AND (p.ProgramName = @sProgramName OR @sProgramName = '')
	AND (p.CurrCode = @sCurrCode OR @sCurrCode = '')
	AND (p.CapitalAmt <= @sCapitalAmt OR @sCapitalAmt = 0)
	AND (pc.StartDate >= @sStartDate OR @sStartDate IS NULL)
	AND (pc.EndDate <= @sEndDate OR @sEndDate IS NULL);


	INSERT INTO #sAgentList ( AgentCodeIn )
	SELECT DISTINCT AgentCodeIn FROM #sProgramAgentList


	IF @sRollingMulitple <> 0 OR @sIsRollingBelowStandard <> '' BEGIN
	--;WITH cteRollingCentreList AS (
	--	SELECT 
	--		DISTINCT
	--		pcd.ProgramCentreRID,
	--		ercd.wRefNo,
	--		sapl.AgentCodeIn
	--	FROM #sProgramAgentList sapl
	--	INNER JOIN dbo.ProgramCentreDtl pcd
	--		ON pcd.ProgramCentreRID = sapl.RowID
	--		AND pcd.RecType = 'ROLLING'
	--	INNER JOIN  RollsMary.dbo.eRollingCentre erc
	--	ON pcd.RefRID = erc.RowID
	--	INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd
	--		ON ercd.wBatchGuid = erc.wBatchGuid
	--		AND ercd.wType = 'ROLLING'
	--), cteRollingAmt AS (
	--	SELECT 
	--		crc.ProgramCentreRID,
	--		crc.AgentCodeIn,
	--		SUM(ertd.wRolling) AS Rolling,
	--		SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS RollingKey
	--	FROM cteRollingCentreList crc
	--	INNER JOIN RollsMary.dbo.eRollTranDtl ertd
	--		ON crc.wRefNo = ertd.wTranNo
	--	GROUP BY
	--		crc.ProgramCentreRID, crc.AgentCodeIn
	--)
	;WITH cteRollingAmt AS ( --updated on 2/2/2020  ProgramCentreDtl Rolling改左放RollTran
		SELECT
		pcd.ProgramCentreRID,
		sapl.AgentCodeIn,
		SUM(ertd.wRolling) AS Rolling
		--SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS RollingKey 	
		FROM #sProgramAgentList sapl
		INNER JOIN dbo.ProgramCentreDtl pcd
		ON pcd.ProgramCentreRID = sapl.RowID
		AND pcd.RecType = 'ROLLING'
		INNER JOIN RollsMary.dbo.eRollTran ert
		ON pcd.RefRID = ert.RowID
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
		GROUP BY
		pcd.ProgramCentreRID, sapl.AgentCodeIn
	)
	INSERT INTO #sRollingMultiple ( ProgramCentreRID ,
	                                RollingMultiple , 
									AgentCodeIn)
	SELECT 
		spal.RowID,
		CASE WHEN ISNULL(spal.ProgramCentreCapitalAmt, 0) = 0 THEN 0 ELSE cra.Rolling / spal.ProgramCentreCapitalAmt END AS RollingMultiple ,
		spal.AgentCodeIn
	FROM #sProgramAgentList spal
	LEFT JOIN cteRollingAmt cra
	ON cra.ProgramCentreRID = spal.RowID
	

	IF @sRollingMulitple <> 0 BEGIN
		DELETE sal
		FROM #sAgentList sal
		LEFT JOIN #sRollingMultiple srm
			ON srm.AgentCodeIn = sal.AgentCodeIn
			AND srm.RollingMultiple <= @sRollingMulitple
		WHERE
			srm.AgentCodeIn IS NULL
	END
	END

	
	IF @sIsRollingBelowStandard <> '' BEGIN
	;WITH cteProgramList AS (
		SELECT DISTINCT spal.ProgramRID, spal.RollingMultipleSet FROM #sProgramAgentList spal
	),
	cteMultipleSet AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY cpl.ProgramRID ORDER BY value) AS RowNum,
			cpl.ProgramRID,
			[value] AS Multiple
		FROM cteProgramList cpl			
		CROSS APPLY STRING_SPLIT(cpl.RollingMultipleSet, ',')
	),
	cteMinRollingMultipleSet AS (
	SELECT 		
        cms.ProgramRID,
        cms.Multiple 
	FROM cteMultipleSet cms
	WHERE 
		cms.RowNum = 2
	)
	INSERT INTO #sIsRollingBelow ( AgentCodeIn ,
	                               IsRollingBelowStandard )
	SELECT 
	spal.AgentCodeIn,
	CASE WHEN ISNULL(srm.RollingMultiple, 0) >= ISNULL(cmrmps.Multiple, 0) THEN 'N' ELSE 'Y' END AS IsRollingBelowStandard 
	FROM #sProgramAgentList spal
	INNER JOIN cteMinRollingMultipleSet cmrmps
	on spal.ProgramRID = cmrmps.ProgramRID
	LEFT JOIN #sRollingMultiple srm
	ON srm.ProgramCentreRID = spal.RowID
	
	DELETE sal
	FROM #sAgentList sal
	LEFT JOIN #sIsRollingBelow sirb
		ON sirb.AgentCodeIn = sal.AgentCodeIn
		AND sirb.IsRollingBelowStandard = @sIsRollingBelowStandard
	WHERE
		sirb.AgentCodeIn IS NULL

	END

	SELECT @sAgentJson =  (
	SELECT AgentCodeIn
	FROM #sAgentList  
	FOR JSON AUTO
	)
	INSERT INTO #sResult ( AgentCodeIn ,
	                       LabelCode ,
	                       LabelTitle ,
	                       BackgroundColor ,
	                       FontColor ,
	                       DeptCode ,
	                       LineGrp ,
	                       LabelType ,
	                       Lang )
	EXEC spq.GetAgentLabelSnapshotList @pJson = @sAgentJson ,     -- nvarchar(max)
	                                   @pLabelType = 'PROGRAM' , -- varchar(50)
	                                   @pDeptCode = '' ,  -- varchar(30)
	                                   @pLineGrp = N'' ,  -- nvarchar(10)
	                                   @pLang = '',        -- varchar(5)
									   @pCompNo = 0			-- int

	SELECT AgentCodeIn ,
           LabelCode ,
           LabelTitle ,
           BackgroundColor ,
           FontColor ,
           DeptCode ,
           LineGrp ,
           LabelType ,
           Lang FROM #sResult

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL 
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sProgramAgentList') IS NOT NULL 
		DROP TABLE #sProgramAgentList
	IF OBJECT_ID('tempdb..#sRollingMultiple') IS NOT NULL 
		DROP TABLE #sRollingMultiple
	IF OBJECT_ID('tempdb..#sIsRollingBelow') IS NOT NULL 
		DROP TABLE #sIsRollingBelow		
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL 
		DROP TABLE #sAgentList			
END





GO
