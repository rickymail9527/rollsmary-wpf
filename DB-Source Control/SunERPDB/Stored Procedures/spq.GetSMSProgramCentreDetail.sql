SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSProgramCentreDetail]
(
    @pRowID AS BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	--DECLARE @sResult TABLE (
	--	AvailableReward		NUMERIC(22,6),--可用禮遇數
	--	UsedReward          NUMERIC(22,6),--已用禮遇數
	--	Rolling				NUMERIC(22,4),
	--	RollingMultiple		NUMERIC(12,6),--轉不倍數
	--	CurrCode			VARCHAR(3),
	--	IsRollingBelowStandard BIT --轉碼達標狀態, 
	--)
	--SELECT * FROM @sResult sr
	/*
	--RecStatus
	--P(待處理)
	--R(準備完成)
	--A(進行中)
	--S(已結算)
	--T(取消)
	--*/


	    --filter fields
	DECLARE 
		@sProgramRID	BIGINT,
		@sCurrCode	VARCHAR(3),
		@sAvailableReward		NUMERIC(22,6),--可用禮遇數
		@sUsedReward          NUMERIC(22,6),--已用禮遇數	
		@sRolling				NUMERIC(22,4),
		@sRollingMultiple		NUMERIC(12,6), --轉碼倍數
		@sCapitalAmt			NUMERIC(18, 4),	
		@sIsRollingBelowStandard BIT

	DECLARE @sProgramRolling TABLE (
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		Rolling					NUMERIC(22,4)
	)	
	DECLARE @sCommSetList TABLE (
		ProgramRID			BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CommRate			NUMERIC(12,6),
		RewardsRate			NUMERIC(12,6),
		RangeStart			INT,
		RangeEnd			INT
	)

	SELECT
		@sProgramRID = pc.ProgramRID,
		@sCurrCode = p.CurrCode,
		@sCapitalAmt = p.CapitalAmt
	FROM
		dbo.ProgramCentre pc WITH(NOLOCK)
	INNER JOIN
		dbo.Program p WITH(NOLOCK)
	ON
		pc.ProgramRID = p.RowID
	WHERE
		pc.RowID = @pRowID
	INSERT INTO @sCommSetList
	(
	    ProgramRID,
	    CompNo,
	    CageCodeIn,
	    CommRate,
	    RewardsRate,
	    RangeStart,
	    RangeEnd
	)
	EXEC spq.GetProgramCompCommSetList @pProgramRID = @sProgramRID 	

	 --update RollTran
	;WITH cteRollingAmt AS ( --updated on 2/2/2020  ProgramCentreDtl Rolling改左放RollTran
		SELECT
		ertd.wCompNo AS CompNo,
		ertd.wCageCodeIn AS CageCodeIn,
		SUM(ertd.wRolling) AS Rolling	
		FROM ProgramCentreDtl pcd WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK)
		ON pcd.RefRID = ert.RowID
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd WITH(NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
		WHERE pcd.RecType = 'ROLLING' AND pcd.ProgramCentreRID = @pRowID
		GROUP BY
		ertd.wCompNo, ertd.wCageCodeIn
	)
	INSERT INTO @sProgramRolling
	(
	    CompNo,
	    CageCodeIn,
	    Rolling
	)
	SELECT 
        cra.CompNo,
        cra.CageCodeIn,
        cra.Rolling
	FROM cteRollingAmt cra

	;WITH cteRollSum AS (
		SELECT 
            SUM(spr.Rolling) AS Rolling
		FROM @sProgramRolling spr
	)
	SELECT
		@sRolling = cra.Rolling,
		@sRollingMultiple = CASE WHEN @sCapitalAmt = 0 THEN 0 ELSE cra.Rolling / @sCapitalAmt END
	FROM cteRollSum cra



	--禮遇相關
		SELECT        
			@sAvailableReward = SUM(ISNULL(ccsl.RewardsRate, 0) / 100 * spr.Rolling)
		FROM @sProgramRolling spr
		INNER JOIN @sCommSetList ccsl
		ON  
			ccsl.CompNo = spr.CompNo
		AND 
			ccsl.CageCodeIn = spr.CageCodeIn
		AND
			@sRollingMultiple >= ccsl.RangeStart 
		AND 
			@sRollingMultiple < ccsl.RangeEnd

	--已用禮遇數
		SELECT 
			@sUsedReward = SUM(pcd.Amount) 
		FROM ProgramCentreDtl pcd
		WHERE pcd.RecType IN ('BOOKING', 'LIMO') 
		GROUP BY pcd.ProgramCentreRID

	;WITH cteMultipleSet AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY p.RowID ORDER BY value) AS RowNum,
			[value] AS Multiple
		FROM dbo.Program p WITH(NOLOCK)	
		CROSS APPLY STRING_SPLIT(p.RollingMultipleSet, ',')
		WHERE
			p.RowID = @sProgramRID
	)
	SELECT 
		@sIsRollingBelowStandard = CASE WHEN @sRollingMultiple >= ISNULL(crbs.Multiple, 0) THEN 0 ELSE 1 END
	FROM cteMultipleSet crbs WITH(NOLOCK)
	WHERE crbs.RowNum = 2

	SELECT
		@sAvailableReward AS AvailableReward,	
		@sUsedReward AS UsedReward ,       
		@sRolling AS Rolling,	
		@sRollingMultiple AS RollingMultiple,
		@sCurrCode AS CurrCode,
		@sIsRollingBelowStandard AS IsRollingBelowStandard
END

GO
