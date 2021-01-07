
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
			cast('' as nvarchar(30)) as wAgentCName,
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
		wAgentCName NVARCHAR(30),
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

	INSERT INTO #sSettleTranNoLst (wSettleTranNo)
	SELECT e.wSettleTranNo
	FROM eSettleTran_TryRun e WITH (NOLOCK)
	INNER JOIN mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = e.wAgentCodeIn
	LEFT JOIN @sLineGrpLst g
		ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
	WHERE e.wAgentCodeIn = @pAgentCodeIn
		AND wYearMth = @pYearMth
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
	GROUP BY wSettleTranNo

	SELECT TOP 1 @sSettleTranNo = wSettleTranNo
	FROM #sSettleTranNoLst

	-- 贈送積分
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
		sum((CASE WHEN m.wDrinkGrp = 0 THEN wPoints ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN m.wDrinkGrp = 1 THEN wPoints ELSE 0 END)) AS wNonShareGrp
	FROM eBonusPoints e WITH (NOLOCK)
	INNER JOIN mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN mCompany m WITH (NOLOCK)
		ON m.wCompNo = e.wCompNo
	LEFT JOIN @sLineGrpLst g
		ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
	WHERE wYearMth = @pYearMth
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

	WITH cteTranDtl
	AS (
		SELECT wLocationGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wBFDrink ELSE 0 END)) AS wBFDrink_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wBFDrink ELSE 0 END)) AS wBFDrink_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wBFExp ELSE 0 END)) AS wBFExp_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wBFExp ELSE 0 END)) AS wBFExp_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wCurTotDrink ELSE 0 END)) AS wCurTotDrink_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wCurTotDrink ELSE 0 END)) AS wCurTotDrink_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wCurTotExp ELSE 0 END)) AS wCurTotExp_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wCurTotExp ELSE 0 END)) AS wCurTotExp_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wCurTotExp_Card ELSE 0 END)) AS wCurTotExp_Card_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wCurTotExp_Card ELSE 0 END)) AS wCurTotExp_Card_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wDrinkRemain ELSE 0 END)) AS wDrinkRemain_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wDrinkRemain ELSE 0 END)) AS wDrinkRemain_NonShareGrp,
			sum((CASE WHEN wDrinkGrp = 0 THEN wExpRemain ELSE 0 END)) AS wExpRemain_ShareGrp,
			sum((CASE WHEN wDrinkGrp = 1 THEN wExpRemain ELSE 0 END)) AS wExpRemain_NonShareGrp
		FROM eSettleTranDtl_TryRun e WITH (NOLOCK)
		INNER JOIN mAgent a WITH (NOLOCK)
			ON a.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN @sLineGrpLst g
			ON g.wLineGrp IN (a.wLineGrp, a.wViewGrp)
		WHERE wTranType = 'H'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND wSettleTranNo IN (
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
		GROUP BY wLocationGrp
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
		wlocationGrp,
		sum((CASE WHEN wBFDrink_ShareGrp <> 0 THEN wBFDrink_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wBFDrink_NonShareGrp <> 0 THEN wBFDrink_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wBFDrink_ShareGrp <> 0
			OR wBFDrink_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'32' AS wSortID,
		'BFExp' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wBFExp_ShareGrp <> 0 THEN wBFExp_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wBFExp_NonShareGrp <> 0 THEN wBFExp_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wBFExp_ShareGrp <> 0
			OR wBFExp_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'33' AS wSortID,
		'CurTotDrink' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wCurTotDrink_ShareGrp <> 0 THEN wCurTotDrink_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wCurTotDrink_NonShareGrp <> 0 THEN wCurTotDrink_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wCurTotDrink_ShareGrp <> 0
			OR wCurTotDrink_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'34' AS wSortID,
		'CurTotExp' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wCurTotExp_ShareGrp <> 0 THEN wCurTotExp_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wCurTotExp_NonShareGrp <> 0 THEN wCurTotExp_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wCurTotExp_ShareGrp <> 0
			OR wCurTotExp_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'35' AS wSortID,
		'CurTotExp_Card' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wCurTotExp_Card_ShareGrp <> 0 THEN wCurTotExp_Card_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wCurTotExp_Card_NonShareGrp <> 0 THEN wCurTotExp_Card_NonShareGrp ELSE 0 END)) AS 
		wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wCurTotExp_Card_ShareGrp <> 0
			OR wCurTotExp_Card_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'36' AS wSortID,
		'DrinkRemain' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wDrinkRemain_ShareGrp <> 0 THEN wDrinkRemain_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wDrinkRemain_NonShareGrp <> 0 THEN wDrinkRemain_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wDrinkRemain_ShareGrp <> 0
			OR wDrinkRemain_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'37' AS wSortID,
		'ExpRemain' AS wType,
		@pAgentCodeIn,
		wlocationGrp,
		sum((CASE WHEN wExpRemain_ShareGrp <> 0 THEN wExpRemain_ShareGrp ELSE 0 END)) AS wShareGrp,
		sum((CASE WHEN wExpRemain_NonShareGrp <> 0 THEN wExpRemain_NonShareGrp ELSE 0 END)) AS wNonShareGrp
	FROM cteTranDtl
	WHERE (
			wExpRemain_ShareGrp <> 0
			OR wExpRemain_NonShareGrp <> 0
			)
	GROUP BY wLocationGrp

	--調配積分, 調配佣金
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
		sum(ds.wPoint * (CASE WHEN ds.wTrantype = 'H_ExpPoint' THEN - 1 ELSE 1 END)) AS wSharePoint
	FROM eSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN eSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTrantype IN ('H_ExpPoint', 'H_ImpPoint')
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'39' AS wSortID,
		'HComm' AS wType,
		@pAgentCodeIn,
		m.wLocationGrp,
		sum(ds.wComm * (CASE WHEN ds.wTrantype = 'H_ExpComm' THEN - 1 ELSE 1 END)),
		0 AS wSharePoint
	FROM eSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN eSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTrantype IN ('H_ExpComm', 'H_ImpComm')
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp

	-- 本月已扣M息
	-- 前欠M息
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
		wLocationGrp,
		wCurrCode,
		sum(e.wPenalty) AS wComm
	FROM eSettleTran_TryRun e WITH (NOLOCK)
	WHERE wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND wAgentCodeIn = @pAgentCodeIn
		AND e.wStatus <> 'X'
	GROUP BY wLocationGrp,
		wCurrCode
	
	UNION ALL
	
	SELECT @sSettleTranNo,
		'46' AS wSortID,
		'PenaltyDeduct' AS wType,
		@pAgentCodeIn,
		wLocationGrp,
		wCurrCode,
		sum(e.wPenaltyDeduct) AS wComm
	FROM eSettleTran_TryRun e WITH (NOLOCK)
	WHERE wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND wAgentCodeIn = @pAgentCodeIn
		AND e.wStatus <> 'X'
	GROUP BY wLocationGrp,
		wCurrCode

	-- 積分折現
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
	FROM dbo.eSettleTran_TryRun esttr
	WHERE esttr.wAgentCodeIn = @pAgentCodeIn
		AND esttr.wYearMth = @pYearMth
		AND esttr.wStatus <> 'X'

	-- 折現積分數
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
	FROM eSettleTranDtlSum_TryRun ds WITH (NOLOCK)
	INNER JOIN eSettleTran_TryRun s
		ON s.wSettleTranNo = ds.wSettleTranNo
			AND s.wAgentCodeIn = ds.wAgentCodeIn
	INNER JOIN mCompany m WITH (NOLOCK)
		ON m.wCompNo = s.wCompNo
	WHERE ds.wSettleTranNo IN (
			SELECT wSettleTranNo
			FROM #sSettleTranNoLst
			)
		AND ds.wAgentCodeIn = @pAgentCodeIn
		AND ds.wTrantype IN ('H_OrgPre')
		AND ds.wRemark = 'DrinkToCash'
		AND s.wStatus <> 'X'
	GROUP BY m.wLocationGrp

	-- move Ca Ca Yan to Manila
	UPDATE e
	SET wLocationGrp = 'philip02'
	FROM #TmpResultSet e
	WHERE wLocationGrp = 'philip01'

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
		wAgentCodeIn,
		max(wSettleTranNo),
		'42' AS wSortID,
		'Total' AS wType,
		'' AS wLocationGrp,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wHKD * -1) ELSE wHKD END) AS wHKD,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wHKD_NonShare * -1) ELSE wHKD_NonShare END) AS wHKD_NonShare,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wCNY * -1) ELSE wCNY END) AS wCNY,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wPHP * -1) ELSE wPHP END) AS wPHP,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wAUD * -1) ELSE wAUD END) AS wAUD,
		SUM(CASE WHEN (rtn.wType = 'ExpRemain') THEN (wKRW * -1) ELSE wKRW END) AS wKRW
	FROM #sRtnList rtn
	WHERE rtn.wType IN ('ExpRemain', 'DrinkRemain','HPoint','HComm')
	GROUP BY wAgentCodeIn

	UPDATE e
	SET wLocationGrpName = isnull(m.wTitle, ''),
		wShareGrp = a.wShareGrp,
		wAgentCode = a.wAgentCode,
		wAgentCName = a.wCName
	FROM #sRtnList e
	LEFT JOIN vwCountry m WITH (NOLOCK)
		ON m.wLocationGrp = e.wLocationGrp
	INNER JOIN mAgent a WITH (NOLOCK)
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