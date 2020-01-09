SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingAmtByComp_Instant_Offline] (
	/*
		exec spq.GetAgentSummary_RollingAmtByComp_Instant '1000010180', '201510', 0, '','',''
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pLocationGrp varchar(15),
	@pCurrCode CHAR(3)
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--dbml
	/*
	DECLARE @rtn TABLE (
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
	
		Select * from @rtn
		return 
	*/

	DECLARE @sCutOffDate DATETIME
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	CREATE TABLE #sCurrRate(
		wCurrCode varchar(3),
		wFxRateDaily numeric(12,6),
		wFxRateMthly numeric(12,6)
	)

	CREATE TABLE #RtnList(
		RowID BIGINT,
		wType VARCHAR(10),
		wCompNo int,
		wCompCName NVARCHAR(40),
		wCageCodeIn VARCHAR(14),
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
		wCageCodeIn VARCHAR(14),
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

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = LEFT(@pYearMth,4)
	SET @sMonth = RIGHT(@pYearMth,2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheSettleTranInstant VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	SET @sTable = 'eSettleTranInstant';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTranInstant OUTPUT;

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode, 
		ISNULL(
			(SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wDate <= @sCutOffDate 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'DATE'
			ORDER BY mcp.wDate DESC), 

			isnull( (SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
					WHERE mc.wCurrCode = mcp.wCurrCode 
					AND mcp.wType = 'DEFAULT'
					ORDER BY mcp.wYearMth DESC),1)
		) AS wFxRateDaily,

		isnull(
			(SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wYearMth <= @pYearMth 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'MONTH'
			ORDER BY mcp.wYearMth DESC), 
		
			ISNULL( (SELECT TOP 1 wFxRate FROM RollsMary.dbo.mCurrencyPeriod mcp
					WHERE mc.wCurrCode = mcp.wCurrCode 
					AND mcp.wType = 'DEFAULT'
					ORDER BY mcp.wYearMth DESC),1)
		)  AS wFxRateMthly
				 
	FROM RollsMary.dbo.mCurrency mc;

	--Get SettlePeriod
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp with (nolock)
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp with (nolock)
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT * INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

	;WITH cteAllWriteRollTran AS
	(
		Select RowID, wTranNo, wShowType, wAgentCodeIn from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wAgentCodeIn from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wTranNo, vrt.wShowType, vrt.wAgentCodeIn from RollsMary.arch.vwRollTran vrt WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo    
    WHERE wrt.wTranNo IS NULL
    AND @sUseArcheRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wTranNo, ert.wShowType, ert.wAgentCodeIn from RollsMary.dbo.eRollTran ert WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo    
    WHERE wrt.wTranNo IS NULL    
	), cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType, wAgentCodeIn from cteAllWriteRollTran
		UNION ALL
		Select RowID, wTranNo, wShowType, wAgentCodeIn from cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo, wSettleInstantTranNo from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo, wSettleInstantTranNo from RollsMary.dbo.eRollTranDtl WITH (nolock)
    UNION ALL
    Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo, wSettleInstantTranNo from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wFxRateChip, wPeriodCodeIn, wTranNo, wSettleInstantTranNo from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	), cteAllSettleTranInstant AS (
		SELECT DISTINCT wSettleTranNo, wType, wYearMth, wAgentCodeIn FROM RollsMary.dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT DISTINCT wSettleTranNo, wType, wYearMth, wAgentCodeIn FROM RollsMary.arch.vwSettleTranInstant AS vsti WITH (nolock) WHERE @sUseArcheSettleTranInstant = 'Y'
	),comp (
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
		FROM RollsMary.dbo.mCompany mc
		INNER JOIN RollsMary.dbo.mCage cg
		ON cg.wCompNo = mc.wCompNo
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
		--INNER JOIN mCage cage
		--	ON comp.wCompNo = cage.wCompNo
		LEFT JOIN RollsMary.dbo.mCurrency mcc
			ON mcc.wCurrCode = comp.wCurrCode
		LEFT JOIN (
			SELECT wCompNo, wCageCodeIn, tmp.wCurrCode
				,wAmount = SUM(wAmount)
			FROM (
				SELECT rd.wCompNo, rd.wCageCodeIn
					, rd.wCurrCode AS wCurrCode
					,sum(rd.wRolling * -1) AS wAmount
				FROM #sAllSettlePeriod s
				INNER JOIN cteAllRollTranDtl rd with (nolock)
					ON rd.wPeriodCodeIn = s.wPeriodCodeIn
				INNER JOIN cteAllRollTran t with (nolock)
					ON t.wTranNo = rd.wTranNo
				INNER JOIN cteAllSettleTranInstant inst with (nolock)
					on inst.wSettleTranNo=rd.wSettleInstantTranNo
				WHERE 
					t.wAgentCodeIn = @pAgentCodeIn
					AND s.wYear = @sYear
					AND s.wMonth = @sMonth
					AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
					AND inst.wType='NORMAL'
					AND inst.wYearMth=@sYear +@sMonth
					AND inst.wAgentCodeIn=@pAgentCodeIn

				GROUP BY rd.wCompNo, rd.wCageCodeIn,rd.wCurrCode
				) tmp
			GROUP BY wCompNo, wCageCodeIn,  wCurrCode
			) AS rolling
		ON rolling.wCurrCode = comp.wCurrCode
		AND rolling.wCompNo = comp.wCompNo
		AND rolling.wCageCodeIn = comp.wCageCodeIn
		LEFT JOIN RollsMary.dbo.mLookUp ml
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
			,'' As wCageCodeIn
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

	SELECT * FROM #RtnList	order by wCompNo,wCageCodeIn

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#CompTotalRtnList') IS NOT NULL
		DROP TABLE #CompTotalRtnList
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod
END
GO
