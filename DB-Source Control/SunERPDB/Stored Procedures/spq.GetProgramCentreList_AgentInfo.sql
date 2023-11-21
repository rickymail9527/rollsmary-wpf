SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_AgentInfo]
	/*
		單場單次 - 戶口資料
		exec [spq].[GetProgramCentreList_AgentInfo] @pProgramCentreRID = 10000000010018
	*/
	@pProgramCentreRID		BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--DECLARE
	--@pProgramCentreRID BIGINT = 10000000010056
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID,
		@sProgramRID				BIGINT,
		@sRollingMultipleSet		VARCHAR(50),
		@sMinRollingMultipleSet		INT

	/*
	DECLARE @sResult TABLE (
		ProgramCentreRID	BIGINT,
		RefNo				varchar(30), --單號
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay  nvarchar(30),
		CName				nvarchar(50), --戶口名稱
		ShowType			varchar(5), --數類
		CapitalType			varchar(10),--種類
		RecStatus			char(1),
		RollingMultiple		NUMERIC(12,6),--轉碼倍數
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsRollingBelowStandard CHAR(1) --轉碼達標狀態, 
		Comm				NUMERIC(18,4),--佣金
		AvailableReward		numeric(12,6),--可用禮遇數
		UsedReward          numeric(12,6),--已用禮遇數
	)	

	RecStatus
	P(待處理)
	R(準備完成)
	A(進行中)
	S(已結算)
	T(取消)
	--*/


	CREATE TABLE #sTmpResult (
		ProgramCentreRID	BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		RefNo				varchar(30), --單號
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay   NVARCHAR(30),
		CName				nvarchar(50), --戶口名稱
		ShowType			varchar(5), --數類
		CapitalType			varchar(10),--種類
		RecStatus			char(1),
		RollingMultiple		NUMERIC(12,6),--轉碼倍數
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsRollingBelowStandard CHAR(1), --轉碼達標狀態
		Comm				NUMERIC(18,4),--佣金
		AvailableReward		numeric(12,6),--可用禮遇數
		UsedReward          numeric(12,6),--已用禮遇數
		ProgramRID			BIGINT,
		RangeStart			INT,
		RangeEnd			INT,
		ProgramCapitalAmt NUMERIC(18,4)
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

	CREATE TABLE #sProgramCentreDtl(
		ProgramCentreRID BIGINT,
		RefRID			 BIGINT,
		RecType			 VARCHAR(20),
		Amount			 NUMERIC(18,4)
	)

	
	CREATE TABLE #sProgramRolling (
		ProgramCentreRID		BIGINT,
		--ProgramRID				BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		Rolling					NUMERIC(22,4),
		RollingKey				NUMERIC(22,4)
	)

	INSERT INTO #sProgramCentreDtl 
	( 
		ProgramCentreRID ,
		RefRID ,
		RecType ,
		Amount
	)
	SELECT ProgramCentreRID, RefRID, RecType, Amount
	from dbo.ProgramCentreDtl
	WHERE ProgramCentreRID = @sProgramCentreRID 
	AND RecStatus = 'A'

	INSERT INTO #sTmpResult ( ProgramCentreRID ,
							  CompNo,
							  CageCodeIn,
	                          RefNo ,
	                          AgentCodeIn ,
	                          AgentCodeDisplay ,
	                          CName ,
							  ShowType, 
							  CapitalType,
	                          RecStatus ,
	                          RollingMultiple ,
	                          Rolling ,
	                          WinLoss ,
	                          IsRollingBelowStandard ,
	                          Comm ,
	                          AvailableReward ,
	                          UsedReward,
							  ProgramRID,
							  RangeStart,
							  RangeEnd ,
							  ProgramCapitalAmt)
	SELECT 
		pc.RowID, 
		pc.CompNo,
		pc.CageCodeIn,
		pc.RefNo, 
		pc.AgentCodeIn , 
		ma.wAgentCode_Display,
		ma.wCName,
		p.ShowType,
		p.CapitalType,
		pc.RecStatus,
		0,
		0,
		0,
		'N',
		0,
		0,
		0,
		pc.ProgramRID,
		0,
		0,
		p.CapitalAmt
	FROM dbo.ProgramCentre pc 
	INNER JOIN RollsMary.dbo.mAgent ma
		ON pc.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN dbo.Program p
		ON pc.ProgramRID = p.RowID
	WHERE
	pc.RowID = @sProgramCentreRID		
	AND ma.wStatus IN ('A', 'I')

	 --update RollTran
	;WITH cteRollingAmt AS ( --updated on 2/2/2020  ProgramCentreDtl Rolling改左放RollTran
		SELECT
		spcd.ProgramCentreRID,
		ert.wCompNo AS CompNo,
		ert.wCageCodeIn AS CageCodeIn,
		SUM(ertd.wRolling) AS Rolling
		--SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS RollingKey 	
		FROM #sProgramCentreDtl spcd
		INNER JOIN RollsMary.dbo.eRollTran ert
		ON spcd.RefRID = ert.RowID
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
		WHERE spcd.RecType = 'ROLLING'
		GROUP BY
		spcd.ProgramCentreRID, ert.wCompNo, ert.wCageCodeIn
	)


	UPDATE sr
	SET 
	sr.CompNo = cra.CompNo,
	sr.CageCodeIn = cra.CageCodeIn,
	sr.Rolling = cra.Rolling,
	sr.RollingMultiple = (CASE WHEN sr.ProgramCapitalAmt = 0 THEN 0 ELSE cra.Rolling / sr.ProgramCapitalAmt END)
	FROM #sTmpResult sr
	LEFT JOIN cteRollingAmt cra
	ON cra.ProgramCentreRID = sr.ProgramCentreRID


	-- Get相關Comm Setting
	SELECT @sProgramRID = ProgramRID 
	FROM #sTmpResult

	SELECT @sRollingMultipleSet = p.RollingMultipleSet 
	FROM dbo.Program p
	WHERE p.RowID = @sProgramRID

	SELECT @sMinRollingMultipleSet = CAST(fs.item AS INT)
	FROM dbo.fnSplit(@sRollingMultipleSet, ',') fs 
	WHERE fs.RowId = 2

	IF (SELECT COUNT(1) FROM #sTmpResult AS sr WHERE sr.RecStatus NOT IN ('S','C') ) > 0
	BEGIN
		INSERT INTO #sCommSetList ( ProgramRID, CompNo, CageCodeIn, CommRate, RewardsRate, RangeStart, RangeEnd	)
		EXEC spq.GetProgramCompCommSetList @pProgramRID = @sProgramRID -- bigint
	END

	--已用禮遇數
	;WITH cteBooking AS (
		SELECT 
			spcd.ProgramCentreRID, 
			SUM(spcd.Amount) AS Amount
		FROM #sProgramCentreDtl spcd
		WHERE spcd.RecType IN ('BOOKING', 'LIMO') 
		GROUP BY spcd.ProgramCentreRID
	),
	cteCapitalAmt AS (
		SELECT 
			spcd.ProgramCentreRID,
			pt.RecStatus,
			SUM(CASE WHEN ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) AS CapitalAmt,
			SUM(CASE WHEN ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) AS LeaveAmt
		FROM dbo.PitTranCapital ptc
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = ptc.PitTranRID
		INNER JOIN #sProgramCentreDtl spcd
			ON spcd.RefRID = pt.RowID AND spcd.RecType = 'PIT'
		WHERE 
		spcd.ProgramCentreRID = @sProgramCentreRID
		AND pt.RecStatus IN ('A', 'T')
		AND	ptc.RecStatus = 'A'
		GROUP BY spcd.ProgramCentreRID, pt.RecStatus
	),
	cteWinLoss AS (
		SELECT 
		cca.ProgramCentreRID,
		SUM(CASE WHEN cca.RecStatus = 'T' THEN cca.LeaveAmt - cca.CapitalAmt ELSE 0 END) AS WinLoss 
		FROM cteCapitalAmt cca
		GROUP BY cca.ProgramCentreRID
	)

	UPDATE sr
	SET
		sr.WinLoss = ISNULL(cca.WinLoss,0),
		sr.UsedReward = ISNULL(cb.Amount, 0)
	FROM #sTmpResult sr
	LEFT JOIN cteWinLoss cca
		ON sr.ProgramCentreRID = cca.ProgramCentreRID
	LEFT JOIN cteBooking cb
		ON sr.ProgramCentreRID = cb.ProgramCentreRID
	
	SELECT sr.ProgramCentreRID ,     
           sr.RefNo ,
           sr.AgentCodeIn ,
           sr.AgentCodeDisplay ,
           sr.CName ,
		   sr.ShowType,
		   sr.CapitalType,
           sr.RecStatus ,
           ISNULL(sr.RollingMultiple, 0) AS RollingMultiple,
           ISNULL( sr.Rolling, 0) AS Rolling,
           sr.WinLoss ,
           CASE WHEN sr.RollingMultiple >= @sMinRollingMultipleSet THEN 'N' ELSE 'Y' END AS IsRollingBelowStandard, 
           CASE WHEN sr.RecStatus IN ('S','C') THEN ISNULL(pcs.CommAmt,0) ELSE ISNULL(CAST(sr.Rolling * ISNULL(scsl.CommRate, 0) / 100 AS NUMERIC(22,4)), 0) END AS Comm ,
		   CASE WHEN sr.RecStatus IN ('S','C') THEN ISNULL(pcs.RewardsAmt,0) ELSE ISNULL(sr.Rolling * ISNULL(scsl.RewardsRate, 0) / 100, 0) END AS AvailableReward ,
           sr.UsedReward
		FROM #sTmpResult sr
		LEFT JOIN #sCommSetList scsl
			ON scsl.CompNo = sr.CompNo
			AND scsl.CageCodeIn = sr.CageCodeIn
			AND sr.RollingMultiple >= scsl.RangeStart 
			AND sr.RollingMultiple < scsl.RangeEnd
		LEFT JOIN dbo.ProgramCentreSettle pcs
			ON sr.ProgramCentreRID = pcs.ProgramCentreRID AND pcs.RecStatus = 'A'

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult

	IF OBJECT_ID('tempdb..#sCommSetList') IS NOT NULL
		DROP TABLE #sCommSetList

	IF OBJECT_ID('tempdb..#sProgramCentreDtl') IS NOT NULL
		DROP TABLE #sProgramCentreDtl

	IF OBJECT_ID('tempdb..#sProgramRolling') IS NOT NULL
		DROP TABLE #sProgramRolling		
END
GO
