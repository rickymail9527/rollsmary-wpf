SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetProgramCentreList] (
	/*
	版面：單場單次/Program客人LIST

	EXEC [spq].[GetProgramCentreList] N'{"RefNo":"","AgentCodeIn":"","CustName":"","RecStatus":"","IsRollingBelowStandard":"","ProgramName":"","CurrCode":"","CapitalAmt":0,"RollingMulitple":0,"StartDate":null,"EndDate":null}'
	*/
	@pFilterJson		NVARCHAR(MAX)
)
AS
BEGIN
	SET NOCOUNT ON;
		DECLARE
		@sFilterJson	NVARCHAR(MAX) = ISNULL(@pFilterJson, '')

	DECLARE @sResult TABLE (
		ProgramCentreRID	BIGINT,
		RefNo				varchar(30), --單號
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(50),
		CName				nvarchar(50), --戶口名稱
		CustName			nvarchar(50),
		RecStatus			char(1),
		ProgramName			nvarchar(200),
		StartDate			DATETIME2(7),
		EndDate				DATETIME2(7),
		FreezeAmt			NUMERIC(18,4), --凍結
		AvailableReward		numeric(12,6),--可用禮遇數
		UsedReward          numeric(12,6),--已用禮遇數
		PitCurrCode			varchar(3),
		PitCapitalAmt       NUMERIC(12,6),
		RollTranCurrCode    varchar(3),
		RollTranCapitalAmt  NUMERIC(12,6),
		RollingMultiple		NUMERIC(12,6),--轉碼倍數
		WinLoss				NUMERIC(18,4),
		PitCount			INT, --埸次
		IsRollingBelowStandard CHAR(1) --轉碼達標狀態, 
	)
	-- SELECT * FROM @sResult sr

	/*
		DECLARE @sResult TABLE (
			ProgramCentreRID			BIGINT,
			RefNo						varchar(30), --單號
			AgentCodeIn					VARCHAR(14),
			AgentCodeDisplay			NVARCHAR(30),
			AgentCName 					NVARCHAR(50), --戶口名稱
			CustName					NVARCHAR(50),
			RecStatus					CHAR(1),
			ProgramName					NVARCHAR(200),
			StartDate					DATE,
			EndDate						DATE,
			FreezeAmt					NUMERIC(18,4), --凍結
			AvailableReward				NUMERIC(18,4), --可用禮遇數
			UsedReward					NUMERIC(18,4), --已用禮遇數
			CurrCode					VARCHAR(3),
			CapitalAmt					NUMERIC(18,4),
			Rolling						NUMERIC(22,4),
			RollingKey					NUMERIC(22,4),
			RollingMultiple				NUMERIC(12,6), --轉碼倍數 (總轉碼/預約本金)
			RollingMultipleSet			VARCHAR(50),
			WinLoss						NUMERIC(18,4),
			PitCount					INT,			--埸次
			IsRollingBelowStandard		CHAR(1) --轉碼達標狀態, 
		)	

	--RecStatus
	--P(待處理)
	--R(準備完成)
	--A(進行中)
	--S(已結算)
	--T(取消)
	--*/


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

	CREATE TABLE #sTmpResultDtl (
		ProgramCentreRID	BIGINT,
		RefNo				varchar(30), --單號
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName 			NVARCHAR(50), --戶口名稱
		CustName			NVARCHAR(50),
		RecStatus			CHAR(1),
		ProgramName			NVARCHAR(200),
		ProgramRID			BIGINT,
		StartDate			DATE,
		EndDate				DATE,
		FreezeAmt			NUMERIC(18,4), --凍結
		AvailableReward		NUMERIC(18,4), --可用禮遇數
		UsedReward          NUMERIC(18,4), --已用禮遇數
		CurrCode			VARCHAR(3),
		CapitalAmt			NUMERIC(18,4), --Program本金setting
		ProgramCentreCapitalAmt	NUMERIC(18,4), --ProgramCentre的預約本金
		Rolling				NUMERIC(22,4),
		RollingKey			NUMERIC(22,4),
		RollingMultiple		NUMERIC(12,6), --轉碼倍數
		RollingMultipleSet	VARCHAR(50),
		WinLoss				NUMERIC(18,4),
		PitCount			INT	,			--埸次
		IsRollingBelowStandard CHAR(1)
	)
	
	CREATE TABLE #sCommSetList (
		ProgramRID			BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CommRate			NUMERIC(12,6),
		RewardsRate			NUMERIC(12,6),
		RangeStart			INT,
		RangeEnd			INT
	)

	CREATE table #sProgramCentreDtl (
		ProgramCentreRID	BIGINT,
		ProgramRID			BIGINT,
		RefRID				BIGINT,
		Amount				NUMERIC(18,4),
		RecType				VARCHAR(20)
	)

	CREATE TABLE #sMinRollingMultipleSet (
		ProgramRID  BIGINT,
		Mutliple	VARCHAR(10)
	)

	CREATE TABLE #sProgramRolling (
		ProgramCentreRID		BIGINT,
		ProgramRID				BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		Rolling					NUMERIC(22,4)
		--RollingKey				NUMERIC(22,4)
	)

	INSERT INTO #sTmpResultDtl
	(
	    ProgramCentreRID,
	    RefNo,
	    AgentCodeIn,
	    AgentCodeDisplay,
	    AgentCName,
	    CustName,
	    RecStatus,
	    ProgramName,
	    ProgramRID,
	    StartDate,
	    EndDate,
	    FreezeAmt,
	    AvailableReward,
	    UsedReward,
	    CurrCode,
	    CapitalAmt,
		ProgramCentreCapitalAmt,
	    Rolling,
	    RollingKey,
	    RollingMultiple,
		RollingMultipleSet,
	    WinLoss,
		PitCount,
		IsRollingBelowStandard
	)
	SELECT 
		pc.RowID, 
		pc.RefNo, 
		ma.wAgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay, 
		ma.wCName, 
		pc.CustName, 
		pc.RecStatus,
		p.ProgramName, 
		pc.ProgramRID,
		pc.StartDate, 
		pc.EndDate ,		
		0,
		0,
		0,
		p.CurrCode,
		p.CapitalAmt,
		p.CapitalAmt,
		0,
		0,
		0,
		p.RollingMultipleSet,
		0,
		0,
		'' 
	FROM dbo.ProgramCentre pc
	INNER JOIN RollsMary.dbo.mAgent ma
		ON pc.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN dbo.Program p
		ON pc.ProgramRID = p.RowID
	WHERE 
	ma.wStatus IN ('A', 'I')
	AND	(pc.RefNo = @sRefNo OR @sRefNo = '')
	AND (pc.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND (pc.CustName LIKE '%' + @sCustName + '%' OR @sCustName = '')
	AND (pc.RecStatus = @sRecStatus OR @sRecStatus = '')
	AND (p.ProgramName = @sProgramName OR @sProgramName = '')
	AND (p.CurrCode = @sCurrCode OR @sCurrCode = '')
	AND (p.CapitalAmt <= @sCapitalAmt OR @sCapitalAmt = 0)
	AND (pc.StartDate >= @sStartDate OR @sStartDate IS NULL)
	AND (pc.EndDate <= @sEndDate OR @sEndDate IS NULL)

	INSERT INTO #sProgramCentreDtl 
	( 
		ProgramCentreRID,
		ProgramRID,
		RefRID,
		Amount,
		RecType 
	)
	SELECT 
		pcd.ProgramCentreRID,
		strd.ProgramRID,
		pcd.RefRID, 
		pcd.Amount,
		pcd.RecType 
	FROM #sTmpResultDtl strd
	inner JOIN ProgramCentreDtl pcd 
		ON pcd.ProgramCentreRID = strd.ProgramCentreRID
	WHERE 
		pcd.RecStatus = 'A'

	-- update PitCapital
	;WITH cteCapitalAmt AS (
		SELECT 
			spcd.ProgramCentreRID,
			COUNT(pt.RowID) OVER (PARTITION BY pt.RowID) AS PitCount,
			SUM(CASE WHEN ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) AS CapitalAmt,
			SUM(CASE WHEN ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) AS LeaveAmt,
			pt.RecStatus
		FROM dbo.PitTran pt		
		INNER JOIN #sProgramCentreDtl spcd
			ON spcd.RefRID = pt.RowID 
			AND spcd.RecType = 'PIT'
		INNER JOIN dbo.PitTranCapital ptc
			ON pt.RowID = ptc.PitTranRID
			AND ptc.RecStatus = 'A'
		WHERE 
			pt.RecStatus IN ('A', 'T')
		GROUP BY spcd.ProgramCentreRID, pt.RecStatus, pt.RowID
	) ,
	cteWinLoss AS (
		SELECT 
			cca.ProgramCentreRID,
			SUM(cca.PitCount) AS PitCount,
			SUM(CASE WHEN cca.RecStatus = 'T' THEN cca.LeaveAmt - cca.CapitalAmt ELSE 0 END) AS WinLoss 
		FROM cteCapitalAmt cca
		GROUP BY cca.ProgramCentreRID
	)
	UPDATE strd
	SET 
		strd.WinLoss = cwl.WinLoss, --上下數離埸先出
		strd.PitCount = cwl.PitCount
	FROM #sTmpResultDtl strd		
	INNER JOIN cteWinLoss cwl
		ON cwl.ProgramCentreRID = strd.ProgramCentreRID
	

	 --update RollTran
	;WITH cteRollingAmt AS ( --updated on 2/2/2020  ProgramCentreDtl Rolling改左放RollTran
		SELECT
		spcd.ProgramCentreRID,
		spcd.ProgramRID,
		ertd.wCompNo AS CompNo,
		ertd.wCageCodeIn AS CageCodeIn,
		SUM(ertd.wRolling) AS Rolling
		--SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS RollingKey 	
		FROM #sProgramCentreDtl spcd
		INNER JOIN RollsMary.dbo.eRollTran ert
		ON spcd.RefRID = ert.RowID
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
		WHERE spcd.RecType = 'ROLLING'
		GROUP BY
		spcd.ProgramCentreRID, spcd.ProgramRID, ertd.wCompNo, ertd.wCageCodeIn
	)

	INSERT INTO #sProgramRolling
	(
	    ProgramCentreRID,
		ProgramRID,
	    CompNo,
	    CageCodeIn,
	    Rolling
	    --RollingKey
	)
	SELECT 
		cra.ProgramCentreRID,
		cra.ProgramRID,
        cra.CompNo,
        cra.CageCodeIn,
        cra.Rolling
       -- cra.RollingKey 
	FROM cteRollingAmt cra

	;WITH cteRollSum AS (
		SELECT 
			spr.ProgramCentreRID,
            SUM(spr.Rolling) AS Rolling
		FROM #sProgramRolling spr
		GROUP BY 
			spr.ProgramCentreRID
	)
	UPDATE strd
	SET 	
		strd.Rolling = cra.Rolling,
		strd.RollingMultiple = CASE WHEN strd.ProgramCentreCapitalAmt = 0 THEN 0 ELSE cra.Rolling / strd.ProgramCentreCapitalAmt END
	FROM cteRollSum cra
	INNER JOIN #sTmpResultDtl strd
		ON strd.ProgramCentreRID = cra.ProgramCentreRID
	
	--update freezeAmt 凍存卡
	;WITH cteFreeze AS (
		SELECT spcd.ProgramCentreRID, SUM(ect.wAmountHKD) AS FreezeHKD
		FROM RollsMary.dbo.eCapitalTran ect
		INNER JOIN #sProgramCentreDtl spcd
			ON ect.RowID = spcd.RefRID 
			AND spcd.RecType = 'HOLD'
		WHERE 
			ect.wType = 'H' 
			AND ect.wTranType = 'CS'
		GROUP BY spcd.ProgramCentreRID
	)
	UPDATE strd
	SET 
		strd.FreezeAmt = cf.FreezeHKD
	from cteFreeze cf
	INNER JOIN #sTmpResultDtl strd
		ON strd.ProgramCentreRID = cf.ProgramCentreRID

	INSERT INTO #sCommSetList
	(
	    ProgramRID,
	    CompNo,
	    CageCodeIn,
	    CommRate,
	    RewardsRate,
	    RangeStart,
	    RangeEnd
	)
	EXEC spq.GetProgramCompCommSetList @pProgramRID = 0 


	--禮遇相關
	;WITH cteRewardsRate AS (
		SELECT 
			spr.ProgramCentreRID ,          
			SUM(ISNULL(ccsl.RewardsRate, 0) / 100 * spr.Rolling) AS AvailableRewards
		FROM #sProgramRolling spr
		INNER JOIN #sTmpResultDtl strd
			ON strd.ProgramCentreRID = spr.ProgramCentreRID
		INNER JOIN #sCommSetList ccsl
			ON spr.ProgramRID = ccsl.ProgramRID
			AND ccsl.CompNo = spr.CompNo
			AND ccsl.CageCodeIn = spr.CageCodeIn
		WHERE
			strd.RollingMultiple >= ccsl.RangeStart 
			AND strd.RollingMultiple < ccsl.RangeEnd
		GROUP BY spr.ProgramCentreRID
	)
	--已用禮遇數
	,cteBooking AS (
		SELECT 
			spcd.ProgramCentreRID, 
			SUM(spcd.Amount) AS Amount
		FROM #sProgramCentreDtl spcd
		WHERE spcd.RecType IN ('BOOKING', 'LIMO') 
		GROUP BY spcd.ProgramCentreRID
	)

	
	UPDATE strd
	SET 
		strd.AvailableReward = ISNULL(crr.AvailableRewards, 0),
		strd.UsedReward = ISNULL(cb.Amount, 0)
	FROM #sTmpResultDtl strd
	LEFT JOIN cteRewardsRate crr
		ON strd.ProgramCentreRID = crr.ProgramCentreRID
	LEFT JOIN cteBooking cb
		ON strd.ProgramCentreRID = cb.ProgramCentreRID

	;WITH cteProgramList AS (
		SELECT DISTINCT trd.ProgramRID, trd.RollingMultipleSet FROM #sTmpResultDtl trd
	),
	cteMultipleSet AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY cpl.ProgramRID ORDER BY value) AS RowNum,
			cpl.ProgramRID,
			[value] AS Multiple
		FROM cteProgramList cpl			
		CROSS APPLY STRING_SPLIT(cpl.RollingMultipleSet, ',')
	)
	INSERT INTO #sMinRollingMultipleSet
	(
	    ProgramRID,
	    Mutliple
	)
	SELECT 		
        cms.ProgramRID,
        cms.Multiple 
	FROM cteMultipleSet cms
	WHERE 
		cms.RowNum = 2
	

	
	UPDATE strd
	SET strd.IsRollingBelowStandard = CASE WHEN strd.RollingMultiple >= ISNULL(crbs.Mutliple, 0) THEN 'N' ELSE 'Y' END 
	FROM #sTmpResultDtl strd
	LEFT JOIN #sMinRollingMultipleSet crbs 
		ON crbs.ProgramRID = strd.ProgramRID

	SELECT ProgramCentreRID ,
           RefNo ,
           AgentCodeIn ,
           AgentCodeDisplay ,
           AgentCName ,
           CustName ,
           RecStatus ,
           ProgramName ,
           StartDate ,
           EndDate ,
           FreezeAmt ,
           AvailableReward ,
           UsedReward ,
           CurrCode ,
           CapitalAmt ,
           Rolling ,
           RollingKey ,
           RollingMultiple ,
           RollingMultipleSet ,
           WinLoss ,
           PitCount ,
		   IsRollingBelowStandard
		   FROM #sTmpResultDtl
		   WHERE (@sIsRollingBelowStandard = '' OR IsRollingBelowStandard = @sIsRollingBelowStandard)
		   AND (@sRollingMulitple = 0 OR RollingMultiple <= @sRollingMulitple)

	
	IF OBJECT_ID('tempdb..#sTmpResultDtl') IS NOT NULL 
		DROP TABLE #sTmpResultDtl		

	IF OBJECT_ID('tempdb..#sCommSetList') IS NOT NULL 
		DROP TABLE #sCommSetList	
	
	IF OBJECT_ID('tempdb..#sProgramCentreDtl') IS NOT NULL 
		DROP TABLE #sProgramCentreDtl		
		
	IF OBJECT_ID('tempdb..#sMinRollingMultipleSet') IS NOT NULL 
		DROP TABLE #sMinRollingMultipleSet

	IF OBJECT_ID('tempdb..#sProgramRolling') IS NOT NULL 
		DROP TABLE #sProgramRolling
END

GO
