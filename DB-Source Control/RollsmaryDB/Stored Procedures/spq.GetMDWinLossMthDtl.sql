SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDWinLossMthDtl]
(
/*
	版面: MDWinLossWin
	2019-09-05 fix 月份超過100報錯問題
	Remark:
	exec [spq].[GetMDWinLossMthDtl] '1000010180','N'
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
	/*
	DECLARE @Result Table(
		wShowType nvarchar(1),
		wYearMth nvarchar(6),
		wValue	DECIMAL(18,4),
		wAmountType nvarchar(30)
	)
	SELECT * FROM @Result return
	--*/

-----------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0,
			@sAgentLvl INT,
			@sGrpAgentLvl INT,
			@sIndex INT = 0;
	--Get ShowType, YearMth
	-- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);
	DECLARE @StartDate DATE
	SELECT @StartDate = wCreateDate FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6)
	);

	--WITH cteDateRange AS (

	--SELECT 0 AS RowID, @StartDate AS dt
	--UNION ALL
	--SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	--FROM cteDateRange s
	--WHERE DATEADD(MM, 1, s.dt) <= @LastDate
	--)
	--INSERT INTO #tmpShowYear (wRowID, wYearMth)
	--SELECT cteDateRange.RowID, CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(cteDateRange.dt)),2) AS wYearMTH
	--FROM cteDateRange 
	--;

	--fix 月份超過100會報錯問題
	WHILE(DATEADD(MM, @sIndex, @StartDate) <= @LastDate)
	BEGIN
	    INSERT INTO #tmpShowYear (wRowID, wYearMth)
		SELECT @sIndex AS wRowID,  CONVERT(VARCHAR(6),DATEADD(MM, @sIndex, @StartDate),112) AS wYearMTH;
		SET @sIndex = @sIndex + 1;
	END

--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	INSERT INTO #tmpCurrRate
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct SY.wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1, #tmpShowYear SY
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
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
				dbo.mAgentLevel mal
			WHERE 
				mal.wEffectYearMth <= @sCurYearMth
			AND (
				mal.wExpireYearMth = ''
				OR mal.wExpireYearMth >= @sCurYearMth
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
-- All RollTranDtl	
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode
		from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM #sTmpGrpLevelList gll
	INNER JOIN cteAllRollTran rt WITH (nolock) ON gll.wAgentCodeIn = rt.wAgentCodeIn
-- --------------------------------------------------------------------------------
--get 轉碼
	IF EXISTS(SELECT COUNT(*) FROM #sTmpGrpLevelList)
	Begin
		--Insert A Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'A',
			mabrm.wYearMth,
			SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)),
			'Rolling'
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		WHERE (mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)) <> 0
		GROUP BY mabrm.wYearMth

		--Insert B Rolling
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B', mabrm.wYearMth, SUM(mabrm.wRollingBPlayHKD), 'Rolling'
		FROM dbo.mAgentBalRollingMonth mabrm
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
		SELECT 'F', mabrd.wYearMth AS wYearMth,
		SUM(mabrd.wForeignTranHKD) AS wRollingHKD, 'Rolling'
		FROM dbo.mAgentBalRollingDay AS mabrd
		INNER JOIN #sTmpGrpLevelList ULL
		ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn AND mabrd.wYearMth = ULL.wYearMth
		--WHERE 
		--eotd.wStatusForeign NOT IN ('4', '9')
		----eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
		--AND eotd.wAgentCodeIn <> ''
		--AND eotd.wRolling <> 0
		GROUP BY mabrd.wYearMth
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
			mabrd.wYearMth AS YearMth,
			SUM(mabrd.wWinLossAPlayHKD) AS wCustWinLoss,
			'WinLoss'
		FROM dbo.mAgentBalRollingDay AS mabrd
		INNER JOIN #sTmpGrpLevelList ULL
		ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn AND mabrd.wYearMth = ULL.wYearMth
		--WHERE ISNULL(ert.wShowType, '') IN ('', 'BX')
		GROUP BY mabrd.wYearMth


		--B WinLoss
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B', mabrd.wYearMth, 
		SUM(mabrd.wWinLossBPlayHKD),
		 'WinLoss'
		FROM dbo.mAgentBalRollingDay AS mabrd
		INNER JOIN #sTmpGrpLevelList ULL
		ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn AND mabrd.wYearMth = ULL.wYearMth
		--WHERE wStatus = '4'
		GROUP BY mabrd.wYearMth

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
			mabrd.wYearMth AS wYearMth,
			SUM(mabrd.wWinLossForeignHKD) AS wRollingHKD,
			'WinLoss'
		FROM dbo.mAgentBalRollingDay AS mabrd
		INNER JOIN #sTmpGrpLevelList ULL
		ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn AND mabrd.wYearMth = ULL.wYearMth
		--WHERE eotd.wStatusForeign NOT IN ('4', '9')
		--	--eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
		--	AND eotd.wAgentCodeIn <> ''
		--	--AND eotd.wRolling <> 0
		--	AND (msp.wYear + msp.wMonth) = @sCurYearMth
		GROUP BY mabrd.wYearMth

		-------------------------------------------------------------
		-- Info(I) - Get Return M
	   ;WITH cteAllIOUTran AS (
		     SELECT wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wReturnType, wTranType FROM dbo.eIOUTran AS eit
		     UNION ALL
		     SELECT wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wReturnType, wTranType FROM arch.vwIOUTran AS vit
	   ), cteAllSpecialIOUTran AS (
			SELECT RowID, wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wTranType, wReturnType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wTranType, wReturnType FROM arch.vwSpecialIOUTran AS vsit
		)
        INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 
        	'I', u.wYearMth, 
            SUM(CASE WHEN u.wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD ELSE 0 END), 
            'ReturnM'
        FROM
        (
		SELECT 
        	wType = 'IOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(IOUT.wAmountHKD), 0)
		FROM cteAllIOUTran IOUT
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = IOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
		IOUT.wReturnType ='C'
		AND IOUT.wTranType in ('SR', 'IR', 'CIR','PR')
		GROUP BY (msp.wYear + msp.wMonth)
		UNION
		SELECT
        	wType = 'SIOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(SOUT.wAmountHKD), 0)
		FROM cteAllSpecialIOUTran SOUT
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = SOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE SOUT.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
			AND SOUT.wReturnType = 'C'
		GROUP BY (msp.wYear + msp.wMonth)
		) AS u
        GROUP BY
        	u.wYearMth
        HAVING 
        	SUM(CASE WHEN u.wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD ELSE 0 END) != 0

		------------------------------------------------------------------
		-- Info(I) - Get accumulate winloss tran count
		;WITH cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		),
		cteAllPlaceShift AS (
			SELECT wCompNo, wDate, wCageCodeIn FROM dbo.ePlaceShift AS eps
			UNION ALL
			SELECT wCompNo, wDate, wCageCodeIn FROM arch.vwPlaceShift AS vps
		)
		INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'I',
			(msp.wYear + msp.wMonth) AS wYearMth,
			COUNT(1),
			'PlaceCnt'
		FROM cteAllCustWinLossTran ecwlt
		INNER JOIN #sAllRollTran ert
			ON ecwlt.wRollTranNo = ert.wTranNo
		INNER JOIN cteAllPlaceShift eps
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
		;WITH cteAllCustWinLossRemark AS (
			SELECT RowID, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType, wAmt FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType, wAmt FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		), cteAllPlaceShift AS (
			SELECT wCompNo, wDate, wCageCodeIn FROM dbo.ePlaceShift AS eps
			UNION ALL
			SELECT wCompNo, wDate, wCageCodeIn FROM arch.vwPlaceShift AS vps
		), cteWinLossCapList AS
		(
			SELECT (msp.wYear + msp.wMonth) AS wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt
			FROM cteAllCustWinLossTran ecwlt
			INNER JOIN cteAllCustWinLossRemark ecwlr
				ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
				AND ecwlr.wInputType = ''
			INNER JOIN #sAllRollTran ert
				ON ecwlt.wRollTranNo = ert.wTranNo
			INNER JOIN cteAllPlaceShift eps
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
			MAX(cwlcl.wCapitalAmt),
			'MaxCustCapital'
		FROM cteWinLossCapList cwlcl
		GROUP BY cwlcl.wYearMth
	------------------------------------------------------------------
	End

------------------------------------------------------------------
-- Info(I) - Expire due
	;WITH cteAllIOUTran AS (
		  SELECT wRefNo, wBPlayRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wBPlayRefNo FROM arch.vwIOUTran AS vit
	),
	cteIOUTran
	AS (
		SELECT DISTINCT cait.wRefNo
		FROM cteAllIOUTran cait
		WHERE ISNULL(cait.wBPlayRefNo, '') = ''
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
	FROM dbo.mAgentIOU miou
	INNER JOIN cteIOUTran ciou
		ON ciou.wRefNo = miou.wRefNo
	INNER JOIN dbo.mAgentLevel AL
		ON miou.wAgentCodeIn = AL.wAgentCodeIn
			AND AL.wLvlAgentCodeIn = @pAgentCodeIn
			AND AL.wExpireYearMth = ''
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

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
END


GO
