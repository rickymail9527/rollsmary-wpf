SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingAmtByComp] (
	/*
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, ''
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, 'mac01'
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 10, 'mac01'
		exec [spq].[GetAgentSummary_RollingAmtByComp] '1000010180', '201410', 0, '','mac01','','N'
		exec [spq].[GetAgentSummary_RollingAmtByComp] '1000010180', '202008', 0, '','mac01','','N'
		exec [spq].[GetAgentSummary_RollingAmtByComp] '1000010180', '202008', 0, '','mac01','','Y'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT, 
	@pCageCodeIn varchar(14),
	@pLocationGrp varchar(15),
	@pCurrCode CHAR(3),
	@pWithHiddenPlay CHAR = 'N'--OP#44927,保密玩
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	/*
	DECLARE @rtnDBML TABLE (
		RowID BIGINT,
		wType VARCHAR(10),
		wCompNo int,
		wCompCName NVARCHAR(40),
		wCageCodeIn varchar(14),
		wCageCName nvarchar(40),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
		)
		Select * from @rtnDBML
		RETURN;
	--*/
	DECLARE @sCutOffDate DATETIME
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRateDaily numeric(12,6),
	wFxRateMthly numeric(12,6),
	) 

	DECLARE @rtn TABLE (
		RowID BIGINT,
		wType VARCHAR(10),
		wCompNo int,
		wCompCName NVARCHAR(40),
		wCageCodeIn varchar(14),
		wCageCName nvarchar(40),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
		)

	CREATE TABLE #RtnList(
		RowID BIGINT,
		wType VARCHAR(10),
		wCompNo int,
		wCompCName NVARCHAR(40),
		wCageCodeIn varchar(14),
		wCageCName NVARCHAR(40),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
	)

	CREATE TABLE #CompTotalRtnList(
		RowID BIGINT,
		wType VARCHAR(10),
		wCompNo int,
		wCompCName NVARCHAR(40),
		wCageCodeIn Varchar(14),
		wCageCName nvarchar(40),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
	)

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = LEFT(@pYearMth,4)
	SET @sMonth = RIGHT(@pYearMth,2)

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode, 
		ISNULL(
			(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wDate <= @sCutOffDate 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'DATE'
			ORDER BY mcp.wDate DESC), 

			isnull( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
					WHERE mc.wCurrCode = mcp.wCurrCode 
					AND mcp.wType = 'DEFAULT'
					ORDER BY mcp.wYearMth DESC),1)
		) AS wFxRateDaily,

		isnull(
			(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wYearMth <= @pYearMth 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'MONTH'
			ORDER BY mcp.wYearMth DESC), 
		
			ISNULL( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
					WHERE mc.wCurrCode = mcp.wCurrCode 
					AND mcp.wType = 'DEFAULT'
					ORDER BY mcp.wYearMth DESC),1)
		)  AS wFxRateMthly
				 
	FROM dbo.mCurrency mc

	/* Group by chip code */
	--;WITH cteRollingAmtDtl
	--AS (
	--	SELECT 
	--		(CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN 'A' WHEN ISNULL(ert.wShowType, '') IN ('B') THEN 'B' ELSE '' END) AS wCounter,
	--		ISNULL(ert.wShowType, '') AS wShowType,
	--		ert.wCompNo,
	--		ert.wCurrCode,
	--		mcc.wCName AS wCurrCName,
	--		ert.wChipCode,
	--		mc.wCName AS wChipCName,
	--		SUM(isnull(ertd.wRolling, 0)) AS wRolling,
	--		SUM(isnull((ertd.wRolling), 0) * ertd.wFxRateChip) AS wRollingCurrAmt,
	--		SUM(isnull(ertd.wRolling, 0) * ISNULL(mcp.wFxRateMthly, 1)) AS wRollingHKD
	--	FROM dbo.eRollTran ert
	--	LEFT JOIN dbo.eRollTranDtl ertd
	--		ON ert.wTranNo = ertd.wTranNo
	--	LEFT JOIN dbo.mCompany mcom
	--		ON ertd.wCompNo = mcom.wCompNo
	--	LEFT JOIN dbo.mChip mc
	--		ON ertd.wCompNo = mc.wCompNo
	--			AND ert.wChipCode = mc.wChipCode
	--			AND mc.wStatus = 'A'
	--	LEFT JOIN dbo.mCurrency mcc
	--		ON mcc.wCurrCode = ertd.wCurrCode
	--	LEFT JOIN #sCurrRate mcp
	--		ON ertd.wCurrCode = mcp.wCurrCode
	--	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	--		AND ertd.wYear = @sYear
	--		AND ertd.wMonth = @sMonth
	--		AND	( 
	--			@pCurrCode = ''
 --               OR ert.wCurrCode = @pCurrCode
 --               )
	--		AND (
	--			mcom.wLocationGrp = @pLocationGrp
	--			OR @pLocationGrp = ''
	--			)
	--		AND (
	--			ertd.wCompNo = @pCompNo
	--			OR @pCompNo = 0
	--			)
	--	GROUP BY ISNULL(ert.wShowType, ''),
	--		ert.wCurrCode,
	--		ert.wChipCode,
	--		mc.wCName,
	--		mcc.wCName,
	--		ert.wCompNo
	--	)
	--INSERT INTO @rtn (
	--	wType,
	--	wCounterType,
	--	wCompNo,
	--	wCompCName,
	--	wCurrCode,
	--	wCurrCName,
	--	wChipCode,
	--	wChipCName,
	--	wRolling,
	--	wRollingCurrAmt,
	--	wRollingHKD
	--	)
	--SELECT 'Chip', 
	--	wCounter,
	--	ertd.wCompNo,
	--	m.wCName,
	--	ertd.wCurrCode,
	--	ertd.wCurrCName,
	--	ertd.wChipCode,
	--	ertd.wChipCName,
	--	SUM(isnull(ertd.wRolling, 0)) AS wRolling,
	--	SUM(isnull((ertd.wRollingCurrAmt), 0)) AS wRollingCurrAmt,
	--	SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
	--FROM cteRollingAmtDtl ertd
	--inner join mCompany m
	--	on m.wCompNo = ertd.wCompNo
	--GROUP BY wCounter,
	--	ertd.wCurrCode,
	--	ertd.wCurrCName,
	--	ertd.wChipCode,
	--	ertd.wChipCName,
	--	ertd.wCompNo,
	--	m.wCName

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);


	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType, wAgentCodeIn, ISNULL(wProgramCentreRID, 0) AS wProgramCentreRID, wIsHiddenPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wAgentCodeIn, ISNULL(wProgramCentreRID, 0) AS wProgramCentreRID, wIsHiddenPlay FROM dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo from dbo.eRollTranDtl WITH (nolock)
	), comp (
		wCompNo
		,wCageCodeIn
		,wLocation
		,wCName
		,wCageCName
		,wStatus
		,wSortSeq
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo
			,wCageCodeIn
			,wLocation
			,mc.wCName
			,cg.wCName
			,cg.wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM mCompany mc
		INNER JOIN mCage cg
		ON mc.wCompNo = cg.wCompNo
		WHERE (@pCompNo = 0 OR @pCompNo = mc.wCompNo)
		AND (@pCageCodeIn = '' OR @pCageCodeIn = cg.wCageCodeIn)
		AND (@pLocationGrp = '' OR @pLocationGrp = mc.wLocationGrp)
		UNION ALL

		SELECT wCompNo
			,wCageCodeIn
			,wLocation
			,wCName
			,wCageCName
			,wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM comp
		WHERE wCurrCodeAvailable > ''
		)
		INSERT INTO #RtnList
		SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,'CHIP'
		,comp.wCompNo
		,comp.wCName AS wCompCName
		,comp.wCageCodeIn
		,comp.wCageCName
		,''
		,rolling.wCurrCode
		,mcc.wCName AS wCurrCName
		,''
		,''
		,rolling.wAmount
		,rolling.wAmount
		,rolling.wAmount * mcp.wFxRateMthly
		FROM comp comp
	--	INNER JOIN mCage cage
		--	ON comp.wCompNo = cage.wCompNo
		LEFT JOIN dbo.mCurrency mcc
			ON mcc.wCurrCode = comp.wCurrCode
		LEFT JOIN (
			SELECT wCompNo,wCageCodeIn, tmp.wCurrCode
				,wAmount = SUM(wAmount)
			FROM (
				SELECT rd.wCompNo, rd.wCageCodeIn
					, rd.wCurrCode AS wCurrCode
					,sum(rd.wRolling * rd.wFxRateChip) AS wAmount
				FROM mSettlePeriod s
				INNER JOIN cteAllRollTranDtl rd
					ON rd.wPeriodCodeIn = s.wPeriodCodeIn
				INNER JOIN cteAllRollTran t
					ON t.wTranNo = rd.wTranNo
				LEFT JOIN sunerp.dbo.ProgramCentre pc
					ON pc.RowID = t.wProgramCentreRID
				WHERE 
					--t.wAgentCodeIn IN (
					--	SELECT wAgentCodeIn
					--	FROM #sTmpLevelList
					--	)
					t.wAgentCodeIn = @pAgentCodeIn
					AND s.wYear = @sYear
					AND s.wMonth = @sMonth
					--AND @sShowRoll = 'Y'
					AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
					AND ISNULL(pc.RecStatus, 'P') <> 'C'
					AND (ISNULL(t.wIsHiddenPlay,'N') = 'N' OR @pWithHiddenPlay = 'Y')--OP#44927,保密玩
				GROUP BY rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode
				) tmp
			GROUP BY wCompNo, wCageCodeIn, wCurrCode
			) AS rolling
		ON rolling.wCurrCode = comp.wCurrCode
		AND rolling.wCompNo = comp.wCompNo
		AND rolling.wCageCodeIn = comp.wCageCodeIn
		LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
		LEFT JOIN #sCurrRate mcp
			ON comp.wCurrCode = mcp.wCurrCode
		WHERE comp.wStatus <> 'T'
		AND (ISNULL(@pCurrCode,'') = '' OR @pCurrCode = comp.wCurrCode)
		AND rolling.wAmount IS NOT NULL

	DECLARE @sCurrCount int = 0;
		
		SELECT @sCurrCount = COUNT(DISTINCT wCurrCode) FROM #RtnList
		IF @sCurrCount > 1 BEGIN
			INSERT INTO #CompTotalRtnList(
				RowID,
				wType,
				wCounterType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wCurrCode,
				wCurrCName,
				wChipCode,
				wChipCName,
				wRolling,
				wRollingCurrAmt,
				wRollingHKD
				)
			SELECT (select count(*) FROM #RtnList) + ROW_NUMBER() OVER (
			ORDER BY wCompNo, wCompCName, wCageCodeIn)
			,'CHIP'
			,'' AS wCounterType
			,wCompNo AS wCompNo
			,wCompCName AS wCompCName
			,wCageCodeIn
			,wCageCName
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,'' AS wChipCode
			,'' AS wChipCName
			,0 AS wRolling
			,0 AS wRollingCurrAmt
			,SUM(rl.wRollingHKD) AS wRollingHKD
			FROM #RtnList rl
			GROUP BY wCompNo, wCompCName, wCageCodeIn, wCageCName
		--集團折港幣總和
			INSERT INTO #RtnList(
				RowID,
				wType,
				wCounterType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wCurrCode,
				wCurrCName,
				wChipCode,
				wChipCName,
				wRolling,
				wRollingCurrAmt,
				wRollingHKD
				)
			SELECT (select count(*) + 1 FROM #RtnList)
			,'CHIP'
			,'' AS wCounterType
			,0 AS wCompNo
			,N'集團' AS wCompCName
			,'' AS wCageCodeIn
			,N'集團' AS wCageCName
			,'' AS wCurrCode
			,N'總和' AS wCurrCName
			,'' AS wChipCode
			,'' AS wChipCName
			,0 AS wRolling
			,0 AS wRollingCurrAmt
			,SUM(rl.wRollingHKD) AS wRollingHKD
			FROM #CompTotalRtnList rl
			WHERE wCurrCName = N'總和'
		END
		ELSE BEGIN 
			 INSERT INTO #RtnList (
				RowID,
				wType,
				wCounterType,
				wCompNo,
				wCompCName,
				wCageCodeIn,
				wCageCName,
				wCurrCode,
				wCurrCName,
				wChipCode,
				wChipCName,
				wRolling,
				wRollingCurrAmt,
				wRollingHKD
				)
			SELECT 
				(select count(*) + 1 FROM #RtnList) AS RowID,
				'Chip', 
				'',
				0,
				N'集團',
				'',
				N'集團',
				'',
				'',
				'',
				'',
				SUM(isnull(wRolling,0)) AS wRolling,
				SUM(isnull(wRollingCurrAmt,0)) AS wRollingCurrAmt,
				SUM(isnull(wRollingHKD, 0)) AS wRollingHKD
			FROM #RtnList
		END
	
	
	/* Group by curr code */	

	SELECT * FROM #RtnList	order by wCompNo, wCageCodeIn

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

END



GO
