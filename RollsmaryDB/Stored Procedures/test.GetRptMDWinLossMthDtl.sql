SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetRptMDWinLossMthDtl]
(
/*
	版面: 報表->MD殺數報表
	Remark:
	exec [spq].[GetRptMDWinLossMthDtl] '','N'
*/

	@pAgentCodeIn  VARCHAR(14),
	@pShowSubLevel VARCHAR(1)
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

	--DECLARE @Result Table(
	--	wShowType nvarchar(1),
	--	wYearMth nvarchar(6),
	--	wValue	DECIMAL(18,4),
	--	wAmountType nvarchar(30)
	--)
	--SELECT * FROM @Result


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
		wYearMth  VARCHAR(6)
	);

	WITH cteDateRange AS (

	SELECT 0 AS RowID, @StartDate AS dt
	UNION ALL
	SELECT RowID + 1, DATEADD(MM, 1, dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, dt) <= @LastDate
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth)
	SELECT RowID, CAST(dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(dt)),2) AS wYearMTH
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

	Create TABLE #FinalResult(
		wShowType VARCHAR(1),
		wYearMth VARCHAR(6),
		wValue	DECIMAL(18,4),
		wAmountType VARCHAR(50)
	)

	DECLARE @CountMth INT 
	SELECT @CountMth = COUNT(*) FROM #tmpShowYear

	WHILE (@sCount <= @CountMth - 1) BEGIN 
		SELECT @sCurYearMth =  wYearMth FROM #tmpShowYear WHERE wRowID = @sCount

		IF @pShowSubLevel = 'N' BEGIN
			INSERT 
				#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
			VALUES
				(@pAgentCodeIn, @pAgentCodeIn, @sCurYearMth)
		END
		ELSE BEGIN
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
			AND 
				(@pShowSubLevel = 'Y' OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn)
			GROUP BY
				mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
		END
		SET @sCount += 1;
	END;
-----------------------------------------------------------
--get 轉碼
	IF EXISTS(SELECT COUNT(*) FROM #sTmpGrpLevelList)
	Begin
		--Insert A Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'A',
			mabrm.wYearMth,
			SUM(mabrm.wRollingHKD - mabrm.wRollingBPlayHKD + (mabrm.wRollingInstantSettledHKD *-1)),
			'Rolling'
		FROM dbo.mAgentBalRollingMth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		WHERE (mabrm.wRolling - mabrm.wRollingBPlay + (mabrm.wRollingInstantSettled *-1)) <> 0
		GROUP BY mabrm.wYearMth

		--Insert B Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B', mabrm.wYearMth, SUM(mabrm.wRollingBPlayHKD), 'Rolling'
		FROM dbo.mAgentBalRollingMth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		WHERE mabrm.wRollingBPlay <> 0
		GROUP BY mabrm.wYearMth

		--Insert Y Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'Y', (msp.wYear + msp.wMonth) AS wYearMth, 
		SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
		'Rolling'
		--FROM eOperateTranDtl eotd
		FROM opt.eOPTranDtlSection eotd		--20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = eotd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		WHERE 
		--eotd.wStatusOperate NOT IN ('4', '9')
		eotd.wStatusPlace = 2
		AND eotd.wStatusOperate = 11
		AND eotd.wAgentCodeIn <> ''
		AND eotd.wRolling <> 0
		GROUP BY (msp.wYear + msp.wMonth)

		--Insert F Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'F', (msp.wYear + msp.wMonth) AS wYearMth,
		SUM(eotd.wRolling * mfgs.wCustFxRate / mfgs.wCustFxRateDiv) AS wRollingHKD, 'Rolling'
		FROM dbo.eForeignTranDtl eotd
		INNER JOIN dbo.mForeignGameSite mfgs
		ON eotd.wGameSite = mfgs.wGameSiteCode
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON eotd.wAgentCodeIn = ULL.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE 
		eotd.wStatusForeign NOT IN ('4', '9')
		--eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
		AND eotd.wAgentCodeIn <> ''
		AND eotd.wRolling <> 0
		GROUP BY (msp.wYear + msp.wMonth)
		----------------------------------------------------------
		--Get 輸贏
		--A WinLoss
		--INSERT INTO #FinalResult
		--SELECT 'A', SP.wYear + SP.wMonth AS YearMth, SUM(wCustWinLoss * isnull(CR.wFxRate, CR.wFxRate_Default)) as wCustWinLoss,
		--'WinLoss'
		--FROM eRollTran RT
		--INNER JOIN mSettlePeriod SP
		--ON RT.wPeriodCodeIn = SP.wPeriodCodeIn
		--INNER JOIN #sTmpGrpLevelList ULL
		--ON ULL.wAgentCodeIn = RT.wAgentCodeIn
		--LEFT JOIN #tmpCurrRate CR
		--ON CR.wCurrCode = RT.wCurrCode AND (SP.wYear + SP.wMonth) = CR.wYearMth
		--WHERE wCustWinLoss is not null AND wCustWinLoss <> 0
		--AND ISNULL(wShowType, '') ='' 
		--AND (SP.wYear + SP.wMonth) = @sCurYearMth
		--GROUP BY (SP.wYear + SP.wMonth)

		--SELECT ecwlt.wWinLoss
		INSERT INTO #FinalResult (
			wShowType,
			wYearMth,
			wValue,
			wAmountType
			)
		SELECT 'A',
			msp.wYear + msp.wMonth AS YearMth,
			SUM(ecwlt.wWinLoss * isnull(CR.wFxRate, CR.wFxRate_Default)) AS wCustWinLoss,
			'WinLoss'
		FROM dbo.eCustWinLossTran ecwlt
		INNER JOIN dbo.eRollTran ert
			ON ecwlt.wRollTranNo = ert.wTranNo
		INNER JOIN dbo.ePlaceShift eps
			ON ecwlt.wCompNo = eps.wCompNo
				AND ecwlt.wCageCodeIn = eps.wCageCodeIn
				AND eps.wDate = ecwlt.wDate
		INNER JOIN dbo.mSettlePeriod msp
			ON eps.wCompNo = msp.wCompNo
				AND eps.wCageCodeIn = msp.wCageCodeIn
				AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = ert.wAgentCodeIn
				AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate CR
			ON CR.wCurrCode = ecwlt.wCurrCode
				AND CR.wYearMth = (msp.wYear + msp.wMonth)
		WHERE ISNULL(ert.wShowType, '') IN ('', 'BX')
		GROUP BY (msp.wYear + msp.wMonth)


		--B WinLoss
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B', (msp.wYear + msp.wMonth), 
		SUM(wWinLoss * isnull(CR.wFxRate, Isnull(CR.wFxRate_Default, 1))),
		 'WinLoss'
		FROM eBPlayTran BPT
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = bpt.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = BPT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate CR
		ON CR.wCurrCode = BPT.wCurrCode 
		AND (msp.wYear + msp.wMonth) = CR.wYearMth
		WHERE wStatus = '4'
		GROUP BY (msp.wYear + msp.wMonth)

		--Y WinLoss
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'Y', (msp.wYear + msp.wMonth) AS wYearMth, 
		SUM(eotd.wWinLoss * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * ( eotd.wMutiplyPercentage / 100 )) AS wRollingHKD,
		'WinLoss'
		--FROM eOperateTranDtl eotd
		FROM opt.eOPTranDtlSection eotd  --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = eotd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		WHERE --eotd.wStatusOperate NOT IN ('4', '9')
		eotd.wStatusPlace = 2 AND eotd.wStatusOperate = 11
		AND eotd.wAgentCodeIn <> ''
		--AND eotd.wRolling <> 0
		GROUP BY (msp.wYear + msp.wMonth)

		--F WinLoss
		INSERT INTO #FinalResult (
			wShowType,
			wYearMth,
			wValue,
			wAmountType
			)
		SELECT 'F',
			(msp.wYear + msp.wMonth) AS wYearMth,
			SUM(eotd.wWinLoss * mfgs.wCustFxRate / mfgs.wCustFxRateDiv) AS wRollingHKD,
			'WinLoss'
		FROM dbo.eForeignTranDtl eotd
		INNER JOIN dbo.mForeignGameSite mfgs
			ON eotd.wGameSite = mfgs.wGameSiteCode
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
			ON eotd.wAgentCodeIn = ULL.wAgentCodeIn
				AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE eotd.wStatusForeign NOT IN ('4', '9')
			--eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
			AND eotd.wAgentCodeIn <> ''
			--AND eotd.wRolling <> 0
			AND (msp.wYear + msp.wMonth) = @sCurYearMth
		GROUP BY (msp.wYear + msp.wMonth)

		-------------------------------------------------------------
		-- Info(I) - Get Return M
        INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 
        	'I', wYearMth, 
            SUM(CASE WHEN wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN wAmountHKD ELSE 0 END), 
            'ReturnM'
        FROM
        (
		SELECT 
        	wType = 'IOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(IOUT.wAmountHKD), 0)
		FROM eIOUTran IOUT
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = IOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
		IOUT.wReturnType ='C'
		AND IOUT.wTranType in ('SR', 'IR', 'CIR')
		GROUP BY (msp.wYear + msp.wMonth)
		UNION
		SELECT
        	wType = 'SIOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(SOUT.wAmountHKD), 0)
		FROM eSpecialIOUTran SOUT
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = SOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE SOUT.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
			AND SOUT.wReturnType = 'C'
		GROUP BY (msp.wYear + msp.wMonth)
		) AS u
        GROUP BY
        	wYearMth
        HAVING 
        	SUM(CASE WHEN wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN wAmountHKD ELSE 0 END) != 0

		------------------------------------------------------------------
		-- Info(I) - Get accumulate winloss tran count
		INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'I',
			(msp.wYear + msp.wMonth) AS wYearMth,
			COUNT(1),
			'PlaceCnt'
		FROM dbo.eCustWinLossTran ecwlt
		INNER JOIN dbo.eRollTran ert
			ON ecwlt.wRollTranNo = ert.wTranNo
		INNER JOIN dbo.ePlaceShift eps
			ON ecwlt.wCompNo = eps.wCompNo
				AND ecwlt.wCageCodeIn = eps.wCageCodeIn
				AND eps.wDate = ecwlt.wDate
		INNER JOIN dbo.mSettlePeriod msp
			ON eps.wCompNo = msp.wCompNo
				AND eps.wCageCodeIn = msp.wCageCodeIn
				AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = ert.wAgentCodeIn
				AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE (
				ecwlt.wBatchNo = ecwlt.RowID
				OR ecwlt.wBatchNo IS NULL
				)
		GROUP BY msp.wYear + msp.wMonth

		------------------------------------------------------------------
		-- Info(I) - Get each custwinloss max capital
		;WITH cteWinLossCapList AS
		(
			SELECT (msp.wYear + msp.wMonth) AS wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN dbo.eCustWinLossRemark ecwlr
				ON ecwlr.wCustWinLossTranRID = ecwLt.RowID
			INNER JOIN dbo.eRollTran ert
				ON ecwlt.wRollTranNo = ert.wTranNo
			INNER JOIN dbo.ePlaceShift eps
				ON ecwlt.wCompNo = eps.wCompNo
					AND ecwlt.wCageCodeIn = eps.wCageCodeIn
					AND eps.wDate = ecwlt.wDate
			INNER JOIN dbo.mSettlePeriod msp
				ON eps.wCompNo = msp.wCompNo
					AND eps.wCageCodeIn = msp.wCageCodeIn
					AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			INNER JOIN #sTmpGrpLevelList ULL
				ON ULL.wAgentCodeIn = ert.wAgentCodeIn
					AND (msp.wYear + msp.wMonth) = ULL.wYearMth
			LEFT JOIN #tmpCurrRate curr
				ON ert.wCurrCode = curr.wCurrCode
					AND curr.wYearMth = (msp.wYear + msp.wMonth)
			WHERE (
					(
						ecwlr.wIsAddCapital = 'Y'
						AND ecwlr.wAmtType IN ('M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD')
						)
					OR (
						(msp.wYear + msp.wMonth) <= '201511'
						AND ecwlr.wAmtType NOT IN ('CH', 'WKC', 'WKM')
						)
					)
			GROUP BY (msp.wYear + msp.wMonth), ecwlt.RowID
		)
		INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT  'I',
			(cwlcl.wYearMth) AS wYearMth,
			MAX(wCapitalAmt),
			'MaxCustCapital'
		FROM cteWinLossCapList cwlcl
		GROUP BY cwlcl.wYearMth
	------------------------------------------------------------------
	End

------------------------------------------------------------------
-- Info(I) - Expire due
	;WITH cteIOUTran
	AS (
		SELECT DISTINCT wRefNo
		FROM eIOUTran
		WHERE ISNULL(wBPlayRefNo, '') = ''
		)
	INSERT INTO #FinalResult (
		wShowType,
		wYearMth,
		wValue,
		wAmountType
		)
	SELECT 'I',
		SY.wYearMth,
		wOverdueCount = COUNT(CASE WHEN miou.wOverdue = 'Y' THEN 1 ELSE 0 END),
		'ExpireDue'
	FROM mAgentIOU miou
	INNER JOIN cteIOUTran ciou
		ON ciou.wRefNo = miou.wRefNo
	INNER JOIN mAgentLevel AL
		ON miou.wAgentCodeIn = AL.wAgentCodeIn
			AND AL.wLvlAgentCodeIn = @pAgentCodeIn
			AND al.wExpireYearMth = ''
	INNER JOIN #tmpShowYear SY
		ON SY.wYearMth = CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
	WHERE miou.wCheckOutDateTime IS NOT NULL
	GROUP BY SY.wYearMth
---------------------------------------------------------------------

    SELECT  wShowType ,
            wYearMth ,
            wValue ,
            wAmountType
    FROM    #FinalResult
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

END

GO
