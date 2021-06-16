SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_PitTran]
	/*
		單場單次 - 客人場次
		exec [spq].[GetProgramCentreList_PitTran] @pProgramCentreRID = 10000000010023
	*/
	@pProgramCentreRID		BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID,
		@sProgramRID				BIGINT,
		@sRollingMultipleSet		VARCHAR(50),
		@sMinRollingMultipleSet		INT

	/*
		DECLARE @sResult TABLE (
			SeqNo						INT,
			CompNo						INT,
			CageName					NVARCHAR(30),
			PitTranRID					BIGINT,
			CrtTimestamp				DATETIME2(7),
			AgentCodeIn					VARCHAR(14),
			RollTranNo					VARCHAR(14),
			CapitalAmt					NUMERIC(18,4),
			WinLoss						NUMERIC(18,4),
			RollingKey					NUMERIC(18,4),
			Rolling						NUMERIC(18,4),
			TotalRollingKey				NUMERIC(22,4),
			TotalRolling				NUMERIC(22,4),
			CommRate					NUMERIC(12,6),
			Comm						NUMERIC(22,4),
			RangeStart					INT,
			RangeEnd					INT,
			RollingMultiple				NUMERIC(12,6),
			MinRollingMultipleSet		INT,
			IsRollingBelowStandard		CHAR(1),
			RecStatus					CHAR(1)
		)
	--*/

	CREATE TABLE #sTmpPitTranList (

		PitTranRID			BIGINT,
		CrtTimestamp		DATETIME2(7),
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		CapitalAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		RollingKey			NUMERIC(18,4),
		Rolling				NUMERIC(18,4),
		TotalRollingKey		NUMERIC(18,4),
		TotalRolling		NUMERIC(18,4),
		RollingMultiple		NUMERIC(12,6),
		RecStatus			VARCHAR(1), 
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

	-- Get相關場面data
	INSERT INTO #sTmpPitTranList
	(	
	    PitTranRID,
		CrtTimestamp,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
	    RollTranNo,
	    CapitalAmt,
	    WinLoss,
	    RollingKey,
	    Rolling,
	    TotalRollingKey,
	    TotalRolling,
	    RollingMultiple,
	    RecStatus,
		ProgramCapitalAmt
	)
	SELECT 
		
		pt.RowID,
		pt.CrtTimestamp,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
		pt.RollTranNo,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		pt.RecStatus,
		p.CapitalAmt
	FROM dbo.PitTran pt
	INNER JOIN dbo.ProgramCentreDtl pcd
			ON pcd.RefRID = pt.RowID AND pcd.RecType = 'PIT'
	INNER JOIN dbo.ProgramCentre pc
			ON pc.RowID = pcd.ProgramCentreRID
	INNER JOIN dbo.Program p
		ON p.RowID = pc.ProgramRID
	WHERE 
		pcd.ProgramCentreRID = @sProgramCentreRID
		AND pt.RecStatus IN ('A', 'T')

	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			SUM(CASE WHEN ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) AS CapitalAmt,
			SUM(CASE WHEN ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) AS LeaveAmt
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sTmpPitTranList stptl
			ON stptl.PitTranRID = ptc.PitTranRID
		WHERE 
			ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	)
	UPDATE stptl
	SET 
		stptl.CapitalAmt = cca.CapitalAmt,
		stptl.WinLoss = CASE WHEN stptl.RecStatus = 'T' THEN cca.LeaveAmt - cca.CapitalAmt ELSE 0 END
	FROM cteCapitalAmt cca
	INNER JOIN #sTmpPitTranList stptl
		ON stptl.PitTranRID = cca.PitTranRID

	;WITH cteRollingAmt AS (
		SELECT 
			stptl.RollTranNo,
			SUM(ertd.wRolling) AS Rolling,
			SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS RollingKey
		FROM RollsMary.dbo.eRollTranDtl ertd
		INNER JOIN #sTmpPitTranList stptl
			ON ertd.wTranNo = stptl.RollTranNo
		GROUP BY stptl.RollTranNo
	)
	UPDATE stptl
	SET 
		stptl.Rolling = cra.Rolling,
		stptl.RollingKey = cra.RollingKey
	FROM cteRollingAmt cra
	INNER JOIN #sTmpPitTranList stptl
		ON stptl.RollTranNo = cra.RollTranNo

	;WITH cteTotalRolling AS (
		SELECT
			stptl.AgentCodeIn,
			SUM(stptl.RollingKey) AS TotalRollingKey,
			SUM(stptl.Rolling) AS TotalRolling,
			(CASE WHEN stptl.ProgramCapitalAmt = 0 THEN 0 ELSE SUM(stptl.Rolling) / stptl.ProgramCapitalAmt END) AS RollingMultiple
		FROM #sTmpPitTranList stptl
		GROUP BY stptl.AgentCodeIn, stptl.ProgramCapitalAmt
	)
	UPDATE stptl
	SET 
		stptl.TotalRollingKey = ctr.TotalRollingKey,
		stptl.TotalRolling = ctr.TotalRolling,
		stptl.RollingMultiple = ctr.RollingMultiple
	FROM #sTmpPitTranList stptl
	INNER JOIN cteTotalRolling ctr
		ON ctr.AgentCodeIn = stptl.AgentCodeIn

	
	-- Get相關Comm Setting
	SELECT @sProgramRID = pc.ProgramRID 
	FROM dbo.ProgramCentre pc
	WHERE pc.RowID = @sProgramCentreRID

	SELECT @sRollingMultipleSet = p.RollingMultipleSet 
	FROM dbo.Program p
	WHERE p.RowID = @sProgramRID

	SELECT @sMinRollingMultipleSet = CAST(fs.item AS INT)
	FROM dbo.fnSplit(@sRollingMultipleSet, ',') fs 
	WHERE fs.RowId = 2

	INSERT INTO #sCommSetList ( ProgramRID, CompNo, CageCodeIn, CommRate, RewardsRate, RangeStart, RangeEnd	)
	EXEC spq.GetProgramCompCommSetList @pProgramRID = @sProgramRID -- bigint

	
	-- result
	SELECT 
		ROW_NUMBER() OVER (ORDER BY stptl.CrtTimestamp) AS SeqNo,
		stptl.CompNo,
		mc.wCName AS CageName,
		stptl.PitTranRID,
        stptl.CrtTimestamp,
        stptl.AgentCodeIn,
        stptl.RollTranNo,
        stptl.CapitalAmt,
        stptl.WinLoss,
        stptl.RollingKey,
        stptl.Rolling,
        stptl.TotalRollingKey,
        stptl.TotalRolling,
        ISNULL(scsl.CommRate, 0) AS CommRate,
		CAST(stptl.Rolling * ISNULL(scsl.CommRate, 0) / 100 AS NUMERIC(22,4)) AS Comm,
        ISNULL(scsl.RangeStart, 0) AS RangeStart,
        ISNULL(scsl.RangeEnd, 0) AS RangeEnd,
		stptl.RollingMultiple,
		@sMinRollingMultipleSet AS MinRollingMultipleSet,
		CASE WHEN stptl.RollingMultiple >= @sMinRollingMultipleSet THEN 'N' ELSE 'Y' END AS IsRollingBelowStandard,
        stptl.RecStatus
	FROM #sTmpPitTranList stptl
	LEFT JOIN #sCommSetList scsl
		ON scsl.CompNo = stptl.CompNo
		AND scsl.CageCodeIn = stptl.CageCodeIn
		AND (stptl.RollingMultiple >= scsl.RangeStart AND stptl.RollingMultiple < scsl.RangeEnd)
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = stptl.CompNo
		AND mc.wCageCodeIn = stptl.CageCodeIn
	ORDER BY 
		stptl.CrtTimestamp
		
		

	IF OBJECT_ID('tempdb..#sTmpPitTranList') IS NOT NULL
		DROP TABLE #sTmpPitTranList
	IF OBJECT_ID('tempdb..#sCommSetList') IS NOT NULL
		DROP TABLE #sCommSetList

END
GO
