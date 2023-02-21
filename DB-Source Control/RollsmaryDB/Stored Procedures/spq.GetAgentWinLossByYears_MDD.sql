SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentWinLossByYears_MDD]
(
/*
	Remark:
	CRM Dashboard > 業績 > 博彩產品
	EXEC [spq].[GetAgentWinLossByYears_MDD] '1000010180',''
*/

	@pAgentCodeIn  VARCHAR(14),
	@pConditionXML XML
)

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
	--	wFRollingSum DECIMAL(18,4) Default 0,
	--	wAWinLossSum DECIMAL(18,4) Default 0,
	--	wBWinLossSum DECIMAL(18,4) Default 0,
	--	wYWinLossSum DECIMAL(18,4) Default 0,
	--	wFWinLossSum DECIMAL(18,4) Default 0,
	--	wAWinLossRatio DECIMAL(18,4) Default 0,
	--	wBWinLossRatio DECIMAL(18,4) Default 0,
	--	wYWinLossRatio DECIMAL(18,4) Default 0,
	--	wFWinLossRatio DECIMAL(18,4) Default 0
	--)
	--SELECT * FROM @Result


/***********************************Search Condition***********************************/
	DECLARE
	   @cLocation			VARCHAR(10),
	   @cRollingType		VARCHAR(3)

    DECLARE
	   @cLocationCon		VARCHAR(20),
	   @cRollingTypeCon		VARCHAR(20)

	SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

	SELECT @cLocation = CAST(sc.wValue AS NVARCHAR(30)), @cLocationCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLocation';
	SELECT @cRollingType = CAST(sc.wValue AS NVARCHAR(30)), @cRollingTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRollingType';

-----------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0,
			@sAgentLvl INT,
			@sGrpAgentLvl INT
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

	WITH cteDateRange AS (

	SELECT 0 AS RowID, @StartDate AS dt
	UNION ALL
	SELECT RowID + 1, DATEADD(MM, 1, dt) 
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, dt) <= @LastDate
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth, wYear)
	SELECT RowID, CAST(dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(dt)),2) AS wYearMTH, YEAR(dt) AS wYearMTH
	FROM cteDateRange 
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
		wYearMth VARCHAR(6),
		wARollingSum DECIMAL(18,4) Default 0,
		wBRollingSum DECIMAL(18,4) Default 0,
		wYRollingSum DECIMAL(18,4) Default 0,
		wFRollingSum DECIMAL(18,4) Default 0,
		wAWinLossSum DECIMAL(18,4) Default 0,
		wBWinLossSum DECIMAL(18,4) Default 0,
		wYWinLossSum DECIMAL(18,4) Default 0,
		wFWinLossSum DECIMAL(18,4) Default 0,
		wAWinLossRatio DECIMAL(18,4) Default 0,
		wBWinLossRatio DECIMAL(18,4) Default 0,
		wYWinLossRatio DECIMAL(18,4) Default 0,
		wFWinLossRatio DECIMAL(18,4) Default 0
	)

	INSERT 
		#FinalResult (wYearMth)
	SELECT DISTINCT 
		sy.wYearMth
	FROM 
		#tmpShowYear sy
-----------------------------------------------------------
--Get A,B and Tel Summary from mAgentBalRollingDay
	;WITH cteABRollingSum AS
	(
		SELECT 
			mabrm.wYearMth,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'A')) Then SUM(mabrm.wRollingAPlayHKD + ((mabrm.wRollingInstantSettledAPlayHKD + mabrm.wRollingInstantSettledBPlayHKD) *-1)) ELSE 0 END AS wARollingSum,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'B')) Then SUM(mabrm.wRollingBPlayHKD) ELSE 0 END AS wBRollingSum
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN mCompany mc 
		ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		Where (@cLocation IS NULL OR (mc.wLocation = @cLocation AND @cLocationCon = 'EQUAL'))
		GROUP BY mabrm.wYearMth
	),
	 cteYYearSum AS
	(
		SELECT
			(msp.wYear + msp.wMonth) AS wYearMth,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'Y')) Then SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate,(eotd.wCustFxRate / eotd.wCustFxRateDiv))) ELSE 0 END AS wYRollingSum,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'Y')) Then SUM(eotd.wWinLoss * ( eotd.wMutiplyPercentage / 100 ) *  ISNULL(curr.wFxRate,(eotd.wCustFxRate / eotd.wCustFxRateDiv))) ELSE 0 END AS wYWinLossSum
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
		AND (@cLocation IS NULL OR (mc.wLocation = @cLocation AND @cLocationCon = 'EQUAL'))
		GROUP BY (msp.wYear + msp.wMonth)			
	),
	 cteABWinLossYRollingSum AS
	(
		SELECT 
			mabrd.wYearMth,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'A')) Then SUM(mabrd.wWinLossAPlayHKD) ELSE 0 END AS wAWinLossSum,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'B')) Then SUM(mabrd.wWinLossBPlayHKD) ELSE 0 END AS wBWinLossSum,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'F')) Then SUM(mabrd.wForeignTranHKD) ELSE 0 END AS wFRollingSum,
			CASE WHEN (@cRollingType IS NULL OR (@cRollingType = 'F')) Then SUM(mabrd.wWinLossForeignHKD) ELSE 0 END AS wFWinLossSum 
		FROM dbo.mAgentBalRollingDay mabrd
		INNER JOIN mCompany mc 
		ON mc.wCompNo = mabrd.wCompNo
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrd.wAgentCodeIn = GLL.wAgentCodeIn AND mabrd.wYearMth = GLL.wYearMth
		Where (@cLocation IS NULL OR (mc.wLocation = @cLocation AND @cLocationCon = 'EQUAL'))
		GROUP BY mabrd.wYearMth 
	)
	Update #FinalResult
	SET 
		#FinalResult.wARollingSum = ISNULL(ys.wARollingSum,0),
		#FinalResult.wBRollingSum = ISNULL(ys.wBRollingSum,0),
		#FinalResult.wFRollingSum = ISNULL(abwyr.wFRollingSum,0),
		#FinalResult.wFWinLossSum = ISNULL(abwyr.wFWinLossSum,0),
		#FinalResult.wYRollingSum = ISNULL(yys.wYRollingSum,0),
		#FinalResult.wAWinLossSum = ISNULL(abwyr.wAWinLossSum,0),
		#FinalResult.wBWinLossSum = ISNULL(abwyr.wBWinLossSum,0),
		#FinalResult.wYWinLossSum = ISNULL(yys.wYWinLossSum,0),
		#FinalResult.wAWinLossRatio = CASE WHEN ISNULL(ys.wARollingSum, 0) <> 0 THEN (abwyr.wAWinLossSum / ys.wARollingSum) * 100 ELSE 0 END,
		#FinalResult.wBWinLossRatio = CASE WHEN ISNULL(ys.wBRollingSum, 0) <> 0 THEN (abwyr.wBWinLossSum / ys.wBRollingSum) * 100 ELSE 0 END,
		#FinalResult.wFWinLossRatio = CASE WHEN ISNULL(abwyr.wFRollingSum, 0) <> 0 THEN (abwyr.wFWinLossSum / abwyr.wFRollingSum) * 100 ELSE 0 END,
		#FinalResult.wYWinLossRatio = CASE WHEN ISNULL(yys.wYRollingSum, 0) <> 0 THEN (yys.wYWinLossSum / yys.wYRollingSum) * 100 ELSE 0 END
	From cteABRollingSum ys
	LEFT JOIN cteYYearSum yys ON yys.wYearMth = ys.wYearMth
	LEFT JOIN cteABWinLossYRollingSum abwyr ON abwyr.wYearMth = ys.wYearMth
	Where ys.wYearMth = #FinalResult.wYearMth

    SELECT  wYearMth ,
            wARollingSum ,
            wAWinLossSum ,
			wAWinLossRatio,
            wBRollingSum ,
			wBWinLossSum ,
			wBWinLossRatio,
			wYRollingSum,
			wYWinLossSum,
			WYWinLossRatio,
			wFRollingSum,
			wFWinLossSum,
			wFWinLossRatio

    FROM    #FinalResult
    ORDER BY wYearMth desc; 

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
