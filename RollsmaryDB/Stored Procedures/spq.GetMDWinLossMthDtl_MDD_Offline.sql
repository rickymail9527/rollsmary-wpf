SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMDWinLossMthDtl_MDD_Offline]
(
/*
	MD殺數
	exec [spq].[GetMDWinLossMthDtl_MDD] '','N'
*/

	@pAgentCodeIn  VARCHAR(14),
	@pShowSubLevel VARCHAR(1),
	@pConditionXML XML
)

-- Test
-- exec [spq].[GetMDWinLossMthDtl_MDD] @pAgentCodeIn = '4000029818', @pShowSubLevel = 'Y', @pConditionXML = ''
-- exec [spq].[GetMDWinLossMthDtl_MDD] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'Y', @pConditionXML = ''
-- exec [spq].[GetMDWinLossMthDtl_MDD] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'N', @pConditionXML = ''
-- select top 100 * from mAgentBalRollingMth where wAgentCodeIn = '1000010180' order by wYearMth desc
-- 
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	/*
	DECLARE @Result Table(
		wShowType nvarchar(1),
	  wYear	 nvarchar(4),
		wYearMth nvarchar(6),
		wValue	DECIMAL(18,4),
		wAmountType nvarchar(30),
		wLocation  VARCHAR(50)
	)
	SELECT * FROM @Result
	--*/
		/***********************************Search Condition***********************************/
	SELECT * INTO #sCon FROM RollsMary.[dbo].[fnGetSearchCondition](@pConditionXML) AS fgsc;
		--SELECT * FROM #sCon;

	   DECLARE
		  @cLocation					VARCHAR(50),
		  @cShowType					NVARCHAR(1)

	   DECLARE
		  @cLocationCon					VARCHAR(20),
		  @cShowTypeCon					VARCHAR(20)

	SELECT @cLocation = CAST(sc.wValue AS NVARCHAR(30)), @cLocationCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLocation';
	SELECT @cShowType = CAST(sc.wValue AS NVARCHAR(150)), @cShowTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wShowType';
	-----------------------------------------------------------------------------------------------------------------------------------

	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0,
			@sAgentLvl INT,
			@sGrpAgentLvl INT
	--Get ShowType, YearMth
	-- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);
	DECLARE @StartDate DATE
	SELECT @StartDate = wCreateDate FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6),
		wAgentCodeIn VARCHAR(14)
	);

	WITH cteDateRange AS (

	SELECT 0 AS RowID, @StartDate AS dt
	UNION ALL
	SELECT RowID + 1, DATEADD(MM, 1, dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, dt) <= @LastDate
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth, wAgentCodeIn)
	SELECT RowID, CAST(dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(dt)),2) AS wYearMTH, @pAgentCodeIn
	FROM cteDateRange 
	option (maxrecursion 0)
	;

--Get SettlePeriod-------------------------------------------------------
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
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
		From RollsMary.dbo.mCurrencyPeriod CP1, #tmpShowYear SY
		Where wToCurrCode ='HKD' and wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  RollsMary.dbo.mCurrencyPeriod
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

	Create TABLE #FinalResult(
		wShowType VARCHAR(1),
		wYearMth VARCHAR(6),
		wValue	DECIMAL(18,4),
		wAmountType VARCHAR(50),
		wLocation  VARCHAR(50)
	)

	IF @pShowSubLevel = 'N' BEGIN
			INSERT 
				#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
			SELECT wAgentCodeIn, wAgentCodeIn, wYearMth FROM #tmpShowYear
	END
	ELSE
	BEGIN 
		INSERT INTO #sTmpGrpLevelList
		SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn,sy.wYearMth FROM #tmpShowYear sy
		INNER JOIN RollsMary.dbo.mAgentLevel mal
		ON mal.wLvlAgentCodeIn = sy.wAgentCodeIn
		AND mal.wEffectYearMth <= sy.wYearMth
		AND (mal.wExpireYearMth = '' OR wExpireYearMth >= sy.wYearMth) 
		GROUP BY mal.wAgentCodeIn, mal.wLvlAgentCodeIn,sy.wYearMth

	END 
	
-----------------------------------------------------------
--get 轉碼
	IF EXISTS(SELECT COUNT(*) FROM #sTmpGrpLevelList)
	BEGIN
    
		DECLARE @sRollingType TABLE ( wShowType VARCHAR(1), wAmountType VARCHAR(10))

		INSERT INTO @sRollingType VALUES ('A','Rolling')
		INSERT INTO @sRollingType VALUES ('B','Rolling')
		INSERT INTO @sRollingType VALUES ('C','Rolling')
		INSERT INTO @sRollingType VALUES ('T','Rolling')
		INSERT INTO @sRollingType VALUES ('A','WinLoss')
		INSERT INTO @sRollingType VALUES ('B','WinLoss')
		INSERT INTO @sRollingType VALUES ('C','WinLoss')
		INSERT INTO @sRollingType VALUES ('T','WinLoss')
		
		SELECT gl.wYearMth, gl.wAgentCodeIn, gl.wLvlAgentCodeIn, rt.wShowType, rt.wAmountType
		INTO #sAgentListWithType
		FROM #sTmpGrpLevelList gl, @sRollingType rt
		
		;WITH cteRolling AS (
			SELECT rt.wShowType,
				mabrd.wYearMth,
				SUM(CASE 
				WHEN rt.wShowType = 'A' and rt.wAmountType = 'Rolling' THEN mabrd.wRollingAPlayHKD 
				WHEN rt.wShowType = 'B' and rt.wAmountType = 'Rolling' THEN mabrd.wRollingBPlayHKD
				WHEN rt.wShowType = 'C' and rt.wAmountType = 'Rolling' THEN CASE WHEN mabrd.wCurrCode = 'CNY' THEN (mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + (mabrd.wRollingInstantSettledAPlayHKD *-1)) ELSE 0 END
				WHEN rt.wShowType = 'T' and rt.wAmountType = 'Rolling' THEN mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD
				WHEN rt.wShowType = 'A' and rt.wAmountType = 'WinLoss' THEN mabrd.wWinLossAPlayHKD 
				WHEN rt.wShowType = 'B' and rt.wAmountType = 'WinLoss' THEN mabrd.wWinLossBPlayHKD
				WHEN rt.wShowType = 'C' and rt.wAmountType = 'WinLoss' THEN CASE WHEN mabrd.wCurrCode = 'CNY' THEN (CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD ELSE 0 END) ELSE 0 END
				WHEN rt.wShowType = 'T' and rt.wAmountType = 'WinLoss' THEN mabrd.wWinLossTelAPlayHKD + mabrd.wWinLossTelBPlayHKD
				ELSE 0 END) AS wValue,
				rt.wAmountType AS wAmountType,
				c.wLocation
			FROM RollsMary.dbo.mAgentBalRollingDay mabrd
			INNER JOIN #sAgentListWithType rt
			ON mabrd.wYearMth = rt.wYearMth AND mabrd.wAgentCodeIn = rt.wAgentCodeIn  
			INNER JOIN RollsMary.dbo.mCompany c ON c.wCompNo = mabrd.wCompNo
			WHERE 
				(@cLocation IS NULL OR (@cLocation = c.wLocation AND @cLocationCon = 'EQUAL'))
			GROUP BY 
				rt.wShowType,rt.wAmountType , mabrd.wYearMth, c.wLocation
		)

		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType, wLocation)
		SELECT wShowType, wYearMth, wValue, wAmountType, wLocation FROM cteRolling WHERE cteRolling.wValue <> 0

		
		--Insert Y Rolling		
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType, wLocation)
		SELECT 'Y', (msp.wYear + msp.wMonth) AS wYearMth, 
		SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
		'Rolling',mc.wLocation
		FROM RollsMary.opt.eOPTranDtlSection eotd		--20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
		INNER JOIN #sAllSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = eotd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eotd.wCompNo
		WHERE 		
		eotd.wStatusPlace = 2
		AND eotd.wStatusOperate = 11
		AND eotd.wAgentCodeIn <> ''
		AND eotd.wRolling <> 0
		AND ((@cLocation = mc.wLocation AND @cLocationCon = 'EQUAL') OR @cLocation IS NULL)
		GROUP BY (msp.wYear + msp.wMonth), mc.wLocation
		
		---------------------------------------------------------
			
		--Y WinLoss
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType, wLocation)
		SELECT 'Y', (msp.wYear + msp.wMonth) AS wYearMth, 
		SUM(eotd.wWinLoss * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * ( eotd.wMutiplyPercentage / 100 )) AS wRollingHKD,
		'WinLoss', mc.wLocation
		FROM RollsMary.opt.eOPTranDtlSection eotd  --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
		INNER JOIN #sAllSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = eotd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eotd.wCompNo
		WHERE 
		eotd.wStatusPlace = 2 AND eotd.wStatusOperate = 11
		AND eotd.wAgentCodeIn <> ''
		AND ((@cLocation = mc.wLocation AND @cLocationCon = 'EQUAL') OR @cLocation IS NULL)
		GROUP BY (msp.wYear + msp.wMonth), mc.wLocation
		HAVING SUM(eotd.wWinLoss * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * ( eotd.wMutiplyPercentage / 100 )) <> 0
		
		-------------------------------------------------------------
	
	END


    SELECT  wShowType ,
			LEFT(wYearMth,4) AS wYear,
            wYearMth ,
            wValue ,
            wAmountType,
			wLocation
    FROM    #FinalResult
	WHERE (@cShowType IS NULL OR (wShowType = @cShowType AND @cShowTypeCon = 'EQUAL'))
    ORDER BY wAmountType, wYearMth; 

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

	IF OBJECT_ID('tempdb..#sAgentListWithType') IS NOT NULL
		DROP TABLE #sAgentListWithType

	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod
		
END


GO
