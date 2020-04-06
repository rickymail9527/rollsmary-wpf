SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentWinLossByYears]
(
/*
	Remark:
	EXEC [test].[GetAgentWinLossByYears] '1000010180','',''
	EXEC spq.GetAgentWinLossByYears '1000010180','',''
*/

	@pAgentCodeIn  VARCHAR(14),
	@pLocation	VARCHAR(10),
	@pShowRollingType VARCHAR(3)
)

-- Test
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '4000029818', @pShowSubLevel = 'Y'
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'Y'
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'N'
-- select top 100 * from mAgentBalRollingMth where wAgentCodeIn = '1000010180' order by wYearMth desc
-- 
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	-- For dbml
	--DECLARE @Result Table(
	--	wYear VARCHAR(6),
	--	wARollingSum DECIMAL(18,4) Default 0,
	--	wBRollingSum DECIMAL(18,4) Default 0,
	--	wYRollingSum DECIMAL(18,4) Default 0,
	--	wTRollingSum DECIMAL(18,4) Default 0,
	--	wAWinLossSum DECIMAL(18,4) Default 0,
	--	wBWinLossSum DECIMAL(18,4) Default 0,
	--	wYWinLossSum DECIMAL(18,4) Default 0,
	--	wTWinLossSum DECIMAL(18,4) Default 0,
	--	wAWinLossRatio DECIMAL(18,4) Default 0,
	--	wBWinLossRatio DECIMAL(18,4) Default 0,
	--	wYWinLossRatio DECIMAL(18,4) Default 0,
	--	wTWinLossRatio DECIMAL(18,4) Default 0
	--)
	--SELECT * FROM @Result


-----------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0,
			@sAgentLvl INT,
			@sGrpAgentLvl INT,
			@mCount INT
	--Get ShowType, YearMth
	-- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);
	DECLARE @StartDate DATE
	SELECT @StartDate = wCreateDate FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6),
		wYear VARCHAR(4)
	);

	--SET @mCount= DATEDIFF(mm, @StartDate, @LastDate)
	--IF @mCount>100 SET @LastDate=DATEADD(MM, 100, @StartDate)

	;WITH cteDateRange AS (

	SELECT 0 AS RowID, @StartDate AS dt
	UNION ALL
	SELECT RowID + 1, DATEADD(MM, 1, dt) 
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, dt) <= @LastDate
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth, wYear)
	SELECT RowID, CAST(dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(dt)),2) AS wYearMTH, YEAR(dt) AS wYearMTH
	FROM cteDateRange 
	option (maxrecursion 0)
	;

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	INSERT INTO #tmpCurrRate
	Select DF.wCurrCode, DF.wYearMth, wFxRate, DefaultFxRate From
	(
		Select distinct SY.wYearMth, wCurrCode, wToCurrCode, ISNULL(wFxRate, 1) AS DefaultFxRate  
		From mCurrencyPeriod CP1, #tmpShowYear SY
		Where wToCurrCode ='HKD' and wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode


--Add the period range in temp table
	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
        wYearMth VARCHAR(6),
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	)

	DECLARE @CountMth INT 
	SELECT @CountMth = COUNT(*) FROM #tmpShowYear
	WHILE (@sCount <= @CountMth - 1) BEGIN 
		SELECT @sCurYearMth =  wYearMth FROM #tmpShowYear WHERE wRowID = @sCount
			---------------------------------------------------
			--get 本戶連下線		
			INSERT 
				#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
			SELECT 
				mal.wAgentCodeIn, mal.wLvlAgentCodeIn, @sCurYearMth
			FROM 
				mAgentLevel mal
			WHERE 
				wEffectYearMth <= @sCurYearMth
			AND (
				wExpireYearMth = ''
				OR wExpireYearMth >= @sCurYearMth
				)
			AND 
				mal.wLvlAgentCodeIn = @pAgentCodeIn
			GROUP BY
				mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
		SET @sCount += 1;
	END;

	Create TABLE #FinalResult(
		wYear VARCHAR(6),
		wARollingSum DECIMAL(18,4) Default 0,
		wBRollingSum DECIMAL(18,4) Default 0,
		wYRollingSum DECIMAL(18,4) Default 0,
		wTRollingSum DECIMAL(18,4) Default 0,
		wAWinLossSum DECIMAL(18,4) Default 0,
		wBWinLossSum DECIMAL(18,4) Default 0,
		wYWinLossSum DECIMAL(18,4) Default 0,
		wTWinLossSum DECIMAL(18,4) Default 0,
		wAWinLossRatio DECIMAL(18,4) Default 0,
		wBWinLossRatio DECIMAL(18,4) Default 0,
		wYWinLossRatio DECIMAL(18,4) Default 0,
		wTWinLossRatio DECIMAL(18,4) Default 0
	)

	INSERT 
		#FinalResult (wYear)
	SELECT DISTINCT 
		sy.wYear
	FROM 
		#tmpShowYear sy
-----------------------------------------------------------
--Get A,B and Tel Summary from mAgentBalRollingDay
	;WITH cteYearSum AS
	(
		SELECT 
			LEFT(mabrm.wYearMth,4) AS wYear,
			CASE WHEN @pShowRollingType in ('','A') Then SUM(mabrm.wRollingAPlayHKD) ELSE CASE WHEN @pShowRollingType = 'F' THEN SUM(mabrm.wForeignTranHKD) ELSE 0 END END AS wARollingSum,
			CASE WHEN @pShowRollingType in ('','B') Then SUM(mabrm.wRollingBPlayHKD) ELSE 0 END AS wBRollingSum,
			CASE WHEN @pShowRollingType in ('','T') Then SUM(mabrm.wTelAPlayHKD + mabrm.wTelBPlayHKD) ELSE 0 END AS wTRollingSum,
			CASE WHEN @pShowRollingType in ('','T') Then SUM(mabrm.wWinLossTelAPlayHKD + mabrm.wWinLossTelBPlayHKD) ELSE 0 END AS wTWinLossSum,
			CASE WHEN @pShowRollingType in ('','A') Then SUM(mabrm.wWinLossAPlayHKD) ELSE CASE WHEN @pShowRollingType = 'F' THEN SUM(mabrm.wWinLossForeignHKD) ELSE 0 END END AS wAWinLossSum,
			CASE WHEN @pShowRollingType in ('','B') Then SUM(mabrm.wWinLossBPlayHKD) ELSE 0 END AS wBWinLossSum
		FROM dbo.mAgentBalRollingDay mabrm
		INNER JOIN mCompany mc 
		ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		Where (mc.wLocation = @pLocation OR @pLocation = '' OR @pShowRollingType = 'F')
		GROUP BY LEFT(mabrm.wYearMth,4)
	),
	 cteYYearSum AS
	(
		SELECT
			msp.wYear,
			CASE WHEN @pShowRollingType in ('','Y') Then SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate,(eotd.wCustFxRate / eotd.wCustFxRateDiv))) ELSE 0 END AS wYRollingSum,
			CASE WHEN @pShowRollingType in ('','Y') Then SUM(eotd.wWinLoss * ( eotd.wMutiplyPercentage / 100 ) *  ISNULL(curr.wFxRate,(eotd.wCustFxRate / eotd.wCustFxRateDiv))) ELSE 0 END AS wYWinLossSum
		FROM  opt.eOPTranDtlSection eotd
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = eotd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		INNER JOIN mCompany mc
		ON mc.wCompNo = eotd.wCompNo
		WHERE --eotd.wStatusOperate NOT IN ('4', '9')
		eotd.wStatusPlace = 2 AND eotd.wStatusOperate = 11
		AND eotd.wAgentCodeIn = @pAgentCodeIn
		AND (mc.wLocation = @pLocation OR @pLocation = '')
		GROUP BY (msp.wYear)			
	)
	Update #FinalResult
	SET 
		#FinalResult.wARollingSum = ISNULL(ys.wARollingSum,0),
		#FinalResult.wBRollingSum = ISNULL(ys.wBRollingSum,0),
		#FinalResult.wTRollingSum = ISNULL(ys.wTRollingSum,0),
		#FinalResult.wTWinLossSum = ISNULL(ys.wTWinLossSum,0),
		#FinalResult.wYRollingSum = ISNULL(yys.wYRollingSum,0),
		#FinalResult.wAWinLossSum = ISNULL(ys.wAWinLossSum,0),
		#FinalResult.wBWinLossSum = ISNULL(ys.wBWinLossSum,0),
		#FinalResult.wYWinLossSum = ISNULL(yys.wYWinLossSum,0),
		#FinalResult.wAWinLossRatio = CASE WHEN ISNULL(ys.wARollingSum, 0) <> 0 THEN (ys.wAWinLossSum / ys.wARollingSum) * 100 ELSE 0 END,
		#FinalResult.wBWinLossRatio = CASE WHEN ISNULL(ys.wBRollingSum, 0) <> 0 THEN (ys.wBWinLossSum / ys.wBRollingSum) * 100 ELSE 0 END,
		#FinalResult.wTWinLossRatio = CASE WHEN ISNULL(ys.wTRollingSum, 0) <> 0 THEN (ys.wTWinLossSum / ys.wTRollingSum) * 100 ELSE 0 END,
		#FinalResult.wYWinLossRatio = CASE WHEN ISNULL(yys.wYRollingSum, 0) <> 0 THEN (yys.wYWinLossSum / yys.wYRollingSum) * 100 ELSE 0 END
	From cteYearSum ys
	LEFT JOIN cteYYearSum yys ON yys.wYear = ys.wYear
	Where ys.wYear = #FinalResult.wYear

    SELECT  wYear ,
            wARollingSum ,
            wAWinLossSum ,
			wAWinLossRatio,
            wBRollingSum ,
			wBWinLossSum ,
			wBWinLossRatio,
			wYRollingSum,
			wYWinLossSum,
			WYWinLossRatio,
			wTRollingSum,
			wTWinLossSum,
			wTWinLossRatio

    FROM    #FinalResult
    ORDER BY wYear desc; 

    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
        DROP TABLE #tmpShowYear;

    IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;

    IF OBJECT_ID('tempdb..#sTmpUpLevelList') IS NOT NULL
        DROP TABLE #sTmpUpLevelList;

    IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
        DROP TABLE #FinalResult;

END

GO
