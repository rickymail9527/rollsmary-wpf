SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFoodDrinkBalSummary] (
	/*	
		exec spq.GetFoodDrinkBalSummary '201404', '1000010276', ''
		exec spq.GetFoodDrinkBalSummary '201405', '1000010180', ''
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sSettleTranNo VARCHAR(14)

	/*
	-- edmx
	Select 
			cast(0 as bigint) as RowID,	
			cast('' as varchar(14)) as wAgentCodeIn,
			cast('' as nvarchar(18)) as wShareGrp,
			cast('' as nvarchar(20)) as wAgentCode,
			cast('' as nvarchar(50)) as wAgentCName,
			cast('' as varchar(14)) as wSettleTranNo,
			cast('' as varchar(10)) as wSortID,
			cast('' as varchar(20)) as wType,
			cast('' as varchar(15)) as wLocationGrp,
			cast('' as nvarchar(50)) as wLocationGrpName,
			cast(0 as numeric(22,4)) as wHKD,
			cast(0 as numeric(22,4)) as wHKD_NonShare,
			cast(0 as numeric(22,4)) as wCNY,
			cast(0 as numeric(22,4)) as wPHP,
			cast(0 as numeric(22,4)) as wAUD,
			cast(0 as numeric(22,4)) as wKRW,
			cast(0 as numeric(22,4)) as wDnHKD,			
			cast(0 as numeric(22,4)) as wDnCNY,
			cast(0 as numeric(22,4)) as wDnPHP,
			cast(0 as numeric(22,4)) as wDnAUD,
			cast(0 as numeric(22,4)) as wDnKRW

	return
	--*/
	
	CREATE TABLE #TmpResultSet (
		wSettleTranNo VARCHAR(14),
		wSortID VARCHAR(10),
		wType VARCHAR(20),
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wRolling NUMERIC(22, 4) DEFAULT(0),
		wRollingDn NUMERIC(22, 4) DEFAULT(0),
		wComm NUMERIC(18, 4) DEFAULT(0),
		wCommDn NUMERIC(18, 4) DEFAULT(0),
		wSharePoint NUMERIC(18, 4) DEFAULT(0),
		wNonSharePoint NUMERIC(18, 4) DEFAULT(0)
		)

	CREATE TABLE #sRtnList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(18),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(50),
		wSettleTranNo VARCHAR(14),
		wSortID VARCHAR(10),
		wType VARCHAR(20),
		wLocationGrp VARCHAR(15),
		wLocationGrpName NVARCHAR(50) DEFAULT(''),
		wHKD NUMERIC(22, 4) DEFAULT(0),
		wHKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wCNY NUMERIC(22, 4) DEFAULT(0),
		wPHP NUMERIC(22, 4) DEFAULT(0),
		wAUD NUMERIC(22, 4) DEFAULT(0),
		wKRW NUMERIC(22, 4) DEFAULT(0),
		wDnHKD NUMERIC(22, 4) DEFAULT(0),
		wDnCNY NUMERIC(22, 4) DEFAULT(0),
		wDnPHP NUMERIC(22, 4) DEFAULT(0),
		wDnAUD NUMERIC(22, 4) DEFAULT(0),
		wDnKRW NUMERIC(22, 4) DEFAULT(0)
		)

	CREATE TABLE #sSettleTranNoLst (wSettleTranNo VARCHAR(14))

	DECLARE @sLineGrpLst TABLE (wLineGrp NVARCHAR(10));
	DECLARE @sInclude SMALLINT

	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;

		INSERT INTO @sLineGrpLst
		SELECT wLineGrp
		FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, '')
		WHERE wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;

		INSERT INTO @sLineGrpLst
		SELECT @pLineGrp
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	;WITH cteAllSettleTran_TryRun AS (
	   SELECT wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus, wSettleTranNo FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus, wSettleTranNo FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	)
	INSERT INTO #sSettleTranNoLst (wSettleTranNo)
	SELECT e.wSettleTranNo
	FROM cteAllSettleTran_TryRun e
	INNER JOIN dbo.mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = e.wAgentCodeIn
	LEFT JOIN @sLineGrpLst g
		ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
	WHERE e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @pYearMth
		AND (
			(
				@sInclude = 0
				AND g.wLineGrp IS NULL
				)
			OR (
				@sInclude = 1
				AND g.wLineGrp IS NOT NULL
				)
			)
		AND e.wSettleLineGrp = @pLineGrp
		AND e.wStatus <> 'X'
	GROUP BY e.wSettleTranNo

	SELECT TOP 1 @sSettleTranNo = wSettleTranNo
	FROM #sSettleTranNoLst;

	-- 贈送積分
	WITH cteAllBonusPoints AS (
	   SELECT RowID, wAgentCodeIn, wPoints, wCompNo, wYearMth FROM dbo.eBonusPoints AS ebp WITH (NOLOCK)
	--    UNION ALL
	--    SELECT RowID, wAgentCodeIn, wPoints, wCompNo, wYearMth FROM arch.vwBonusPoints AS vbp WITH (NOLOCK)
	)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wSharePoint,
		wNonSharePoint
		)
	SELECT @sSettleTranNo,
		'30',
		'Bonus',
		e.wAgentCodeIn,
		m.wLocationGrp,
		sum((CASE WHEN m.wDrinkGrp = 0 THEN e.wPoints ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN m.wDrinkGrp = 1 THEN e.wPoints ELSE 0 END)) AS wNonShareGrp
	FROM cteAllBonusPoints e
	INNER JOIN dbo.mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN dbo.mCompany m WITH (NOLOCK)
		ON m.wCompNo = e.wCompNo
	LEFT JOIN @sLineGrpLst g
		ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
	WHERE e.wYearMth = @pYearMth
		AND e.wAgentCodeIn = @pAgentCodeIn
		AND (
			(
				@sInclude = 0
				AND g.wLineGrp IS NULL
				)
			OR (
				@sInclude = 1
				AND g.wLineGrp IS NOT NULL
				)
			)
	GROUP BY e.wAgentCodeIn,
		m.wLocationGrp
		--前累欠費,前累積分,本月積分,消費, 卡消費, 積分結餘, 超額消費
		;

	WITH cteAllSettleTranDtl_TryRun AS (
		SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain,
		wAgentCodeIn, wTranType, wSettleTranNo, wExpRemain, wSettleLineGrp
		FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
		UNION ALL
		SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain,
		wAgentCodeIn, wTranType, wSettleTranNo, wExpRemain, wSettleLineGrp
		FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
	), cteTranDtl
	AS (
		SELECT e.wLocationGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wBFDrink ELSE 0 END)) AS wBFDrink_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wBFDrink ELSE 0 END)) AS wBFDrink_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wBFExp ELSE 0 END)) AS wBFExp_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wBFExp ELSE 0 END)) AS wBFExp_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wCurTotDrink ELSE 0 END)) AS wCurTotDrink_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wCurTotDrink ELSE 0 END)) AS wCurTotDrink_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wCurTotExp ELSE 0 END)) AS wCurTotExp_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wCurTotExp ELSE 0 END)) AS wCurTotExp_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wCurTotExp_Card ELSE 0 END)) AS wCurTotExp_Card_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wCurTotExp_Card ELSE 0 END)) AS wCurTotExp_Card_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wDrinkRemain ELSE 0 END)) AS wDrinkRemain_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wDrinkRemain ELSE 0 END)) AS wDrinkRemain_NonShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 0 THEN e.wExpRemain ELSE 0 END)) AS wExpRemain_ShareGrp,
			sum((CASE WHEN e.wDrinkGrp = 1 THEN e.wExpRemain ELSE 0 END)) AS wExpRemain_NonShareGrp
		FROM cteAllSettleTranDtl_TryRun e WITH (NOLOCK)
		INNER JOIN dbo.mAgent a WITH (NOLOCK)
			ON a.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN @sLineGrpLst g
			ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
		WHERE e.wTranType = 'H'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND e.wSettleTranNo IN (
				SELECT wSettleTranNo
				FROM #sSettleTranNoLst
				)
			AND (
				(
					@sInclude = 0
					AND g.wLineGrp IS NULL
					)
				OR (
					@sInclude = 1
					AND g.wLineGrp IS NOT NULL
					)
				)
			AND e.wSettleLineGrp = @pLineGrp
		GROUP BY e.wLocationGrp
		)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wSharePoint,
		wNonSharePoint
		)
	SELECT @sSettleTranNo,
		'31' AS wSortID,
		'BFDrink' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wBFDrink_ShareGrp <> 0 THEN cteTranDtl.wBFDrink_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wBFDrink_NonShareGrp <> 0 THEN cteTranDtl.wBFDrink_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wBFDrink_ShareGrp <> 0
			OR cteTranDtl.wBFDrink_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'32' AS wSortID,
		'BFExp' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wBFExp_ShareGrp <> 0 THEN cteTranDtl.wBFExp_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wBFExp_NonShareGrp <> 0 THEN cteTranDtl.wBFExp_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wBFExp_ShareGrp <> 0
			OR cteTranDtl.wBFExp_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'33' AS wSortID,
		'CurTotDrink' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wCurTotDrink_ShareGrp <> 0 THEN cteTranDtl.wCurTotDrink_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wCurTotDrink_NonShareGrp <> 0 THEN cteTranDtl.wCurTotDrink_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wCurTotDrink_ShareGrp <> 0
			OR cteTranDtl.wCurTotDrink_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'34' AS wSortID,
		'CurTotExp' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wCurTotExp_ShareGrp <> 0 THEN cteTranDtl.wCurTotExp_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wCurTotExp_NonShareGrp <> 0 THEN cteTranDtl.wCurTotExp_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wCurTotExp_ShareGrp <> 0
			OR cteTranDtl.wCurTotExp_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'35' AS wSortID,
		'CurTotExp_Card' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wCurTotExp_Card_ShareGrp <> 0 THEN cteTranDtl.wCurTotExp_Card_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wCurTotExp_Card_NonShareGrp <> 0 THEN cteTranDtl.wCurTotExp_Card_NonShareGrp ELSE 0 END)) AS 
		wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wCurTotExp_Card_ShareGrp <> 0
			OR cteTranDtl.wCurTotExp_Card_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'36' AS wSortID,
		'DrinkRemain' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wDrinkRemain_ShareGrp <> 0 THEN cteTranDtl.wDrinkRemain_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wDrinkRemain_NonShareGrp <> 0 THEN cteTranDtl.wDrinkRemain_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wDrinkRemain_ShareGrp <> 0
			OR cteTranDtl.wDrinkRemain_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'37' AS wSortID,
		'ExpRemain' AS wType,
		@pAgentCodeIn,
		cteTranDtl.wLocationGrp,
		sum((CASE WHEN cteTranDtl.wExpRemain_ShareGrp <> 0 THEN cteTranDtl.wExpRemain_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN cteTranDtl.wExpRemain_NonShareGrp <> 0 THEN cteTranDtl.wExpRemain_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			cteTranDtl.wExpRemain_ShareGrp <> 0
			OR cteTranDtl.wExpRemain_NonShareGrp <> 0
			)
	GROUP BY cteTranDtl.wLocationGrp

	--調配積分, 調配佣金
	;WITH cteAllSettleTranDtlSum_TryRun AS (
		SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
	),
	cteAllSettleTran_TryRun AS (
	   SELECT wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus, wSettleTranNo, wCompNo FROM dbo.eSettleTran_TryRun AS esttr
	   UNION ALL
	   SELECT wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus, wSettleTranNo, wCompNo FROM arch.vwSettleTran_TryRun AS vsttr
	)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wComm,
		wSharePoint
		)
	SELECT @sSettleTranNo,
		'38' AS wSortID,
		'HPoint' AS wType,
		@pAgentCodeIn,
		m.wLocationGrp,
		0 AS wComm,
		sum(ds.wPoint * (CASE WHEN ds.wTranType = 'H_ExpPoint' THEN - 1 ELSE 1 END)) AS wSharePoint
	FROM cteAllSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN cteAllSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN dbo.mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTranType IN ('H_ExpPoint', 'H_ImpPoint')
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'39' AS wSortID,
		'HComm' AS wType,
		@pAgentCodeIn,
		m.wLocationGrp,
		sum(ds.wComm * (CASE WHEN ds.wTranType = 'H_ExpComm' THEN - 1 ELSE 1 END)),
		0 AS wSharePoint
	FROM cteAllSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN cteAllSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN dbo.mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTranType IN ('H_ExpComm', 'H_ImpComm')
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp

	-- 本月已扣M息
	-- 前欠M息
	;WITH cteAllSettleTran_TryRun AS (
	   SELECT wLocationGrp, wCurrCode, wPenalty, wSettleTranNo, wAgentCodeIn, wStatus, wPenaltyDeduct FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
	   UNION ALL
	   SELECT wLocationGrp, wCurrCode, wPenalty, wSettleTranNo, wAgentCodeIn, wStatus, wPenaltyDeduct FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
	)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wCurrCode,
		wComm
		)
	SELECT @sSettleTranNo,
		'45' AS wSortID,
		'Penalty' AS wType,
		@pAgentCodeIn,
		e.wLocationGrp,
		e.wCurrCode,
		sum(e.wPenalty) AS wComm
	FROM cteAllSettleTran_TryRun e
	WHERE e.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND e.wAgentCodeIn = @pAgentCodeIn
		AND e.wStatus <> 'X'
	GROUP BY e.wLocationGrp,
		e.wCurrCode
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'46' AS wSortID,
		'PenaltyDeduct' AS wType,
		@pAgentCodeIn,
		e.wLocationGrp,
		e.wCurrCode,
		sum(e.wPenaltyDeduct) AS wComm
	FROM cteAllSettleTran_TryRun e
	WHERE e.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND e.wAgentCodeIn = @pAgentCodeIn
		AND e.wStatus <> 'X'
	GROUP BY e.wLocationGrp,
		e.wCurrCode

	-- 積分折現
	;WITH cteAllSettleTran_TryRun AS (
	   SELECT wLocationGrp, wCurrCode, wYearMth, wAgentCodeIn, wStatus, wDrinkToCash FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
	   UNION ALL
	   SELECT wLocationGrp, wCurrCode, wYearMth, wAgentCodeIn, wStatus, wDrinkToCash FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wCurrCode,
		wComm
		)
	SELECT @sSettleTranNo,
		'41' AS wSortID,
		'DrinkToCash' AS wType,
		@pAgentCodeIn,
		esttr.wLocationGrp,
		esttr.wCurrCode,
		esttr.wDrinkToCash
	FROM cteAllSettleTran_TryRun esttr
	WHERE esttr.wAgentCodeIn = @pAgentCodeIn
		AND esttr.wYearMth = @pYearMth
		AND esttr.wStatus <> 'X'

	-- 折現積分數
	;WITH cteAllSettleTranDtlSum_TryRun AS (
		SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
	),
	cteAllSettleTran_TryRun AS (
	   SELECT wCompNo, wAgentCodeIn, wStatus, wSettleTranNo FROM dbo.eSettleTran_TryRun AS esttr
	   UNION ALL
	   SELECT wCompNo, wAgentCodeIn, wStatus, wSettleTranNo FROM arch.vwSettleTran_TryRun AS vsttr
	)
	INSERT INTO #TmpResultSet (
		wSettleTranNo,
		wSortID,
		wType,
		wAgentCodeIn,
		wLocationGrp,
		wComm,
		wSharePoint
		)
	SELECT @sSettleTranNo,
		'42' AS wSortID,
		'DrinkToCash_Point' AS wType,
		@pAgentCodeIn,
		m.wLocationGrp,
		0 AS wComm,
		sum(ds.wPoint) AS wSharePoint
	FROM cteAllSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN cteAllSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN dbo.mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTranType IN ('H_OrgPre')
		AND ds.wRemark = 'DrinkToCash'
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp

	-- move Ca Ca Yan to Manila
	UPDATE e
	SET e.wLocationGrp = 'philip02'
	FROM #TmpResultSet e
	WHERE e.wLocationGrp = 'philip01'

	-- Result  
	--Select * from #TmpResultSet order by wSortID 
	INSERT INTO #sRtnList (
		wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW,
		wDnHKD,
		wDnCNY,
		wDnPHP,
		wDnAUD,
		wDnKRW
		)
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		wSortID,
		wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wCurrCode = 'HKD' THEN wComm ELSE 0 END)) AS wHKD,
		0 AS wHKD_NonShare,
		sum((CASE WHEN wCurrCode = 'CNY' THEN wComm ELSE 0 END)) AS wCNY,
		sum((CASE WHEN wCurrCode = 'PHP' THEN wComm ELSE 0 END)) AS wPHP,
		sum((CASE WHEN wCurrCode = 'AUD' THEN wComm ELSE 0 END)) AS wAUD,
		sum((CASE WHEN wCurrCode = 'KRW' THEN wComm ELSE 0 END)) AS wKRW,
		sum((CASE WHEN wCurrCode = 'HKD' THEN wCommDn ELSE 0 END)) AS wDnHKD,
		sum((CASE WHEN wCurrCode = 'CNY' THEN wCommDn ELSE 0 END)) AS wDnCNY,
		sum((CASE WHEN wCurrCode = 'PHP' THEN wCommDn ELSE 0 END)) AS wDnPHP,
		sum((CASE WHEN wCurrCode = 'AUD' THEN wCommDn ELSE 0 END)) AS wDnAUD,
		sum((CASE WHEN wCurrCode = 'KRW' THEN wCommDn ELSE 0 END)) AS wDnKRW
	FROM #TmpResultSet
	WHERE wType IN ('DrinkToCash')
	GROUP BY wAgentCodeIn,
		wSortID,
		wType
	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='CommTotal'
	--group by wAgentCodeIn, wSortID, wType
	
	UNION ALL
	
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		wSortID,
		wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wSharePoint ELSE 0 END)) AS wHKD,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wNonSharePoint ELSE 0 END)) AS wHKD_NonShare,
		0 AS wCNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') THEN wSharePoint ELSE 0 END
				)) AS wPHP,
		sum((CASE WHEN wLocationGrp IN ('aust01') THEN wSharePoint ELSE 0 END)) AS wAUD
		,
		sum((CASE WHEN wLocationGrp IN ('kor01') THEN wSharePoint ELSE 0 END)) AS wKRW,
		0 AS wDnHKD,
		0 AS wDnCNY,
		0 AS wDnPHP,
		0 AS wDnAUD,
		0 AS wDnKRW
	FROM #TmpResultSet
	--where wType in ('Bonus', 'BFDrink', 'BFExp', 'CurTotDrink', 'CurTotExp', 'CurTotExp_Card', 'ExpRemain', 'HPoint')
	WHERE wType IN ('Bonus', 'BFDrink', 'BFExp', 'CurTotDrink', 'CurTotExp', 'CurTotExp_Card', 'HPoint')
	GROUP BY wAgentCodeIn,
		wSortID,
		wType
	
	UNION ALL
	
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		wSortID,
		wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wComm ELSE 0 END)) AS wHKD,
		0 AS wHKD_NonShare,
		0 AS wCNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') THEN wComm ELSE 0 END)
		) AS wPHP,
		sum((CASE WHEN wLocationGrp IN ('aust01') THEN wComm ELSE 0 END)) AS wAUD,
		sum((CASE WHEN wLocationGrp IN ('kor01') THEN wComm ELSE 0 END)) AS wKRW,
		0 AS wDnHKD,
		0 AS wDnCNY,
		0 AS wDnPHP,
		0 AS wDnAUD,
		0 AS wDnKRW
	FROM #TmpResultSet
	WHERE wType IN ('HComm')
	GROUP BY wAgentCodeIn,
		wSortID,
		wType

	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='FxDiff'
	--group by wAgentCodeIn, wSortID, wType
	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='CommPaid'
	--group by wAgentCodeIn, wSortID, wType
	INSERT INTO #sRtnList (
		wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW
		)
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		'38' AS wSortID,
		'ExpRemain' AS wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wSharePoint ELSE 0 END)) AS wHKD,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wNonSharePoint ELSE 0 END)) AS wHKD_NonShare,
		0 AS wCNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') THEN wSharePoint ELSE 0 END
				)) AS wPHP,
		sum((CASE WHEN wLocationGrp IN ('aust01') THEN wSharePoint ELSE 0 END)) AS wAUD
		,
		sum((CASE WHEN wLocationGrp IN ('kor01') THEN wSharePoint ELSE 0 END)) AS wKRW
	FROM #TmpResultSet
	WHERE wType = 'ExpRemain'
		OR (
			wType = 'HPoint'
			AND wSharePoint > 0
			)
	GROUP BY wAgentCodeIn

	INSERT INTO #sRtnList (
		wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW
		)
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		'39' AS wSortID,
		'DrinkRemain' AS wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN abs(wSharePoint) ELSE 0 END)) AS wHKD,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN abs(wNonSharePoint) ELSE 0 END)) AS wHKD_NonShare,
		0 AS wCNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') THEN abs(wSharePoint) ELSE 0 END
				)) AS wPHP,
		sum((CASE WHEN wLocationGrp IN ('aust01') THEN abs(wSharePoint) ELSE 0 END)) 
		AS wAUD,
		sum((CASE WHEN wLocationGrp IN ('kor01') THEN abs(wSharePoint) ELSE 0 END)) AS 
		wKRW
	FROM #TmpResultSet
	WHERE wType = 'DrinkRemain'
		OR (
			wType = 'HPoint'
			AND wSharePoint < 0
			)
		OR (
			wType = 'DrinkToCash_Point'
			AND wSharePoint > 0
			)
	--where wType = 'DrinkRemain' Or (wType ='DrinkToCash_Point' And wSharePoint>0)	
	GROUP BY wAgentCodeIn

	INSERT INTO #sRtnList (
		wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW
		)
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		'40' AS wSortID,
		'DrinkToCash_Point' AS wType,
		'' AS wLocationGrp,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wSharePoint ELSE 0 END)) AS wHKD,
		sum((CASE WHEN wLocationGrp = 'mac01' THEN wNonSharePoint ELSE 0 END)) AS wHKD_NonShare,
		0 AS wCNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') THEN wSharePoint ELSE 0 END
				)) AS wPHP,
		sum((CASE WHEN wLocationGrp IN ('aust01') THEN wSharePoint ELSE 0 END)) AS wAUD
		,
		sum((CASE WHEN wLocationGrp IN ('kor01') THEN wSharePoint ELSE 0 END)) AS wKRW
	FROM #TmpResultSet
	WHERE wType = 'DrinkToCash_Point'
		AND wSharePoint > 0
	GROUP BY wAgentCodeIn

	INSERT INTO #sRtnList (
		wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW
		)
	SELECT wAgentCodeIn,
		max(wSettleTranNo),
		'41' AS wSortID,
		'DrinkBal' AS wType,
		'' AS wLocationGrp,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wHKD < 0
							) THEN wHKD * (CASE WHEN wType = 'DrinkToCash_Point' THEN - 1 ELSE 1 END) 
					ELSE 0 END
				)) AS wHKD,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wHKD_NonShare < 0
							) THEN wHKD_NonShare ELSE 0 END
				)) AS wHKD_NonShare,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wCNY < 0
							) THEN wCNY * (CASE WHEN wType = 'DrinkToCash_Point' THEN - 1 ELSE 1 END) 
					ELSE 0 END
				)) AS wCNY,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wPHP < 0
							) THEN wPHP * (CASE WHEN wType = 'DrinkToCash_Point' THEN - 1 ELSE 1 END) 
					ELSE 0 END
				)) AS wPHP,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wAUD < 0
							) THEN wAUD * (CASE WHEN wType = 'DrinkToCash_Point' THEN - 1 ELSE 1 END) 
					ELSE 0 END
				)) AS wAUD,
		sum((
				CASE WHEN wType != 'HPoint'
						OR (
							wType = 'HPoint'
							AND wKRW < 0
							) THEN wKRW * (CASE WHEN wType = 'DrinkToCash_Point' THEN - 1 ELSE 1 END) 
					ELSE 0 END
				)) AS wKRW
	FROM #sRtnList
	WHERE wType IN ('DrinkRemain', 'HPoint', 'DrinkToCash_Point')
	GROUP BY wAgentCodeIn
	
	-- Total Amount
	INSERT INTO #sRtnList
	(
	    wAgentCodeIn,
		wSettleTranNo,
		wSortID,
		wType,
		wLocationGrp,
		wHKD,
		wHKD_NonShare,
		wCNY,
		wPHP,
		wAUD,
		wKRW
	)
	SELECT  
		rtn.wAgentCodeIn,
		max(rtn.wSettleTranNo),
		'42' AS wSortID,
		'Total' AS wType,
		'' AS wLocationGrp,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wHKD * -1) ELSE rtn.wHKD END) AS wHKD,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wHKD_NonShare * -1) ELSE rtn.wHKD_NonShare END) AS wHKD_NonShare,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wCNY * -1) ELSE rtn.wCNY END) AS wCNY,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wPHP * -1) ELSE rtn.wPHP END) AS wPHP,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wAUD * -1) ELSE rtn.wAUD END) AS wAUD,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (rtn.wKRW * -1) ELSE rtn.wKRW END) AS wKRW
	FROM #sRtnList rtn
	WHERE rtn.wType IN ('ExpRemain', 'DrinkRemain','HPoint','HComm')
	GROUP BY wAgentCodeIn

	UPDATE e
	SET e.wLocationGrpName = isnull(m.wTitle, ''),
		e.wShareGrp = a.wShareGrp,
		e.wAgentCode = a.wAgentCode,
		e.wAgentCName = a.wCName
	FROM #sRtnList e
	LEFT JOIN dbo.vwCountry m WITH (NOLOCK)
		ON m.wLocationGrp = e.wLocationGrp
	INNER JOIN dbo.mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = e.wAgentCodeIn


	SELECT *
	FROM #sRtnList
	ORDER BY wSortID,
		wLocationGrp

	IF OBJECT_ID('tempdb..#TmpResultSet') IS NOT NULL
		DROP TABLE #TmpResultSet

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList

	IF OBJECT_ID('tempdb..#sSettleTranNoLst') IS NOT NULL
		DROP TABLE #sSettleTranNoLst
END
GO
