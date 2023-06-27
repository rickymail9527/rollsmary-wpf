SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDWinLossMthDtl]
(
/*
	版面: 報表->MD殺數報表
	Remark:
	exec [spq].[GetRptMDWinLossMthDtl] '1000010180','N'

	--2019-05-28  有從 eTelebetTranInfo_EasyBet讀取EASTBET 的WINLOSS 跟ROLLING 的SP/View都要加上E城數據(TelebetTranDailySnapshot)
*/
	@pAgentCodeIn  VARCHAR(14),
	@pShowSubLevel VARCHAR(1),
	@pLocation varchar(50) = ''
)

-- Test
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '4000029818', @pShowSubLevel = 'Y', @pLocation = ''
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'Y'
-- exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'N'
-- select top 100 * from mAgentBalRollingMth where wAgentCodeIn = '1000010180' order by wYearMth desc
-- 
AS
BEGIN
	SET NOCOUNT ON;

	--IF @@TRANCOUNT = 0
	--	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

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
			@sGrpAgentLvl INT,
			@sNow DATETIME2 = dbo.fnUTC8Now();

	--Get ShowType, YearMth
	-- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);
	DECLARE @StartDate DATE
	SELECT @StartDate = wCreateDate FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6)
	);

	WITH cteDateRange AS (

	SELECT 0 AS RowID, @StartDate AS dt
	UNION ALL
	SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, s.dt) <= @LastDate
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth)
	SELECT cteDateRange.RowID, CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(cteDateRange.dt)),2) AS wYearMTH
	FROM cteDateRange 
	OPTION (maxrecursion 0)
	;

--Get Company------------------------------------------------------
	CREATE TABLE #tmpCompNo(
		wCompNo INT
	);

	INSERT INTO #tmpCompNo
	SELECT mc.wCompNo
	FROM dbo.mCompany mc
	WHERE ISNULL(@pLocation,'') = '' OR mc.wLocation = @pLocation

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

	Create TABLE #tmpRollTranMthHKD(
		wAgentCodeIn VARCHAR(14),
		wRollingHKD NUMERIC(22,4),
		wYearMth VARCHAR(6),
		wType varchar(3)
	)

	Create TABLE #tmpAllRollingMthHKD(  --原名 #tmpEasyBetMthHKD
		wAgentCodeIn VARCHAR(14),
		wRollingHKD NUMERIC(22,4),
		wYearMth VARCHAR(6),
		wType varchar(3)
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
--get 轉碼
	IF EXISTS(SELECT COUNT(*) FROM #sTmpGrpLevelList)
	BEGIN

		SELECT DISTINCT wAgentCodeIn 
		INTO #sAgentlst
		FROM #sTmpGrpLevelList

		;WITH cteRollTran AS (
			SELECT
				ertd.wAgentCodeIn,
				ertd.wCompNo,
				ertd.wDate,
				ertd.wCurrCode,
				ertd.wTranNo,
				SUM(ertd.wRolling) AS wRolling,
				SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD,
				--SUM(ertdr.wRollRatio) AS wRolling,
				--SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD,
				MAX(ertd.wYear) + MAX(ertd.wMonth) AS wYearMth,
				(CASE WHEN ISNULL(ert.wShowType, '') IN ('','BX') THEN 'A' ELSE 'B' END) AS wType
			--FROM dbo.eRollTranDtl ertd
			FROM dbo.eRollTranDtl ertd
			INNER JOIN #sAgentlst al
			ON ertd.wAgentCodeIn = al.wAgentCodeIn
			--INNER JOIN dbo.eRollTranDtlRatio ertdr
			--	ON ertdr.wReferRID = ertd.RowID
			INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo
			WHERE 
				ISNULL(ertd.wSettleInstantTranNo, '') = '' AND 
				ISNULL(ert.wShowType, '') NOT IN ('E','BE')
			GROUP BY
				ertd.wTranNo,ertd.wAgentCodeIn,ertd.wCompNo,ertd.wDate,ertd.wCurrCode,ert.wShowType	
		)
		INSERT INTO #tmpRollTranMthHKD
		(
			wAgentCodeIn,
			wRollingHKD,
			wYearMth,
			wType
		)
		SELECT crt.wAgentCodeIn, SUM(crt.wRollingHKD) AS wRollingHKD, crt.wYearMth, crt.wType
		FROM #sTmpGrpLevelList GLL 
		INNER JOIN cteRollTran crt ON GLL.wAgentCodeIn = crt.wAgentCodeIn AND GLL.wYearMth = crt.wYearMth
		GROUP BY crt.wAgentCodeIn, crt.wYearMth, crt.wType

		;WITH cteMonthRate AS(
			--SELECT wYearMth
			--	,wCurrCode
			--	,wToCurrCode
			--	,wFxRate
			--FROM dbo.mCurrencyPeriod
			--WHERE wToCurrCode = 'HKD'
			--	AND wType = 'MONTH'
			Select CU.wYearMth,DF.wCurrCode,DF.wToCurrCode, CU.wFxRate, DF.DefaultFxRate From
			(
				Select distinct CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
				From dbo.mCurrencyPeriod CP1
				Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
			) AS DF Left Join
			(
				Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
				From  dbo.mCurrencyPeriod
				Where wToCurrCode ='HKD' and wType = 'MONTH'
			) AS CU
				ON DF.wCurrCode = CU.wCurrCode
		),
		--EasyBet
		cteEasyBetData AS (
			SELECT ett.wAgentCodeIn, ettieb.wCompNo, ettieb.wDate, ett.wCurrCode, SUM(ettieb.wCapital) AS wCapital, SUM(ettieb.wRolling) AS wRolling,
				SUM(ettieb.wRolling * ISNULL(cmr.wFxRate,1)) AS wRollingHKD,
				ettieb.wYearMth, ett.wRatio,
				(CASE WHEN ett.wRatio > 0 THEN 'B' ELSE 'A' END) AS wType
			FROM dbo.eTelebetTranInfo_EasyBet ettieb
			INNER JOIN dbo.eTelebetTran ett ON ettieb.wSessionID = ett.wSessionID
			LEFT JOIN cteMonthRate cmr ON ettieb.wYearMth = cmr.wYearMth AND cmr.wCurrCode = ett.wCurrCode
			WHERE ettieb.wType = 'DAY_END_SETTLE'
			GROUP BY ett.wAgentCodeIn, ettieb.wCompNo, ettieb.wDate, ett.wCurrCode, ettieb.wYearMth, ett.wRatio
		),
		--2019-05-28 E城數據
		cteSCMv3SnapshotData AS (
			SELECT tt.AgentCodeIn AS wAgentCodeIn,
				 ttds.PitYear+ttds.PitMonth AS wYearMth,
				SUM(ISNULL(ttds.Rolling,0)) AS wRolling,
				SUM(ISNULL(ttds.Rolling,0) * curr.wFxRate) AS wRollingHKD,
				(CASE WHEN tt.Ratio > 0 THEN 'B' ELSE 'A' END) AS wType
			FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
			INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
			LEFT JOIN cteMonthRate curr ON tt.CurrCode = curr.wCurrCode AND curr.wYearMth = tt.PitYear+tt.PitMonth
			GROUP BY tt.AgentCodeIn,ttds.PitYear+ttds.PitMonth,tt.Ratio
		),
		--合併EasyBet&e城數據
		cteAllData AS (
		   SELECT wAgentCodeIn,wYearMth,wRollingHKD,wType FROM cteEasyBetData 
		   UNION ALL 
		   SELECT wAgentCodeIn,wYearMth,wRollingHKD,wType FROM cteSCMv3SnapshotData 
		)
		INSERT INTO #tmpAllRollingMthHKD
		(
			wAgentCodeIn,
			wRollingHKD,
			wYearMth,
			wType
		)
		SELECT cebd.wAgentCodeIn, SUM(cebd.wRollingHKD) AS wRollingHKD, cebd.wYearMth, cebd.wType
		FROM #sTmpGrpLevelList GLL 
		INNER JOIN  cteAllData cebd ON GLL.wAgentCodeIn = cebd.wAgentCodeIn AND GLL.wYearMth = cebd.wYearMth
		GROUP BY cebd.wAgentCodeIn, cebd.wYearMth, cebd.wType

		INSERT INTO  #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'A',
			GLL.wYearMth,
			SUM(ISNULL(rt.wRollingHKD,0)) + SUM(ISNULL(ebd.wRollingHKD,0)),
			'Rolling'
		FROM #sTmpGrpLevelList GLL 
		LEFT JOIN #tmpRollTranMthHKD rt ON GLL.wAgentCodeIn = rt.wAgentCodeIn AND GLL.wYearMth = rt.wYearMth AND rt.wType = 'A'
		LEFT JOIN #tmpAllRollingMthHKD ebd ON GLL.wAgentCodeIn = ebd.wAgentCodeIn AND GLL.wYearMth = ebd.wYearMth AND ebd.wType = 'A'
		GROUP BY GLL.wYearMth
		--Insert A Rolling
		--INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		--SELECT 'A',
		--	mabrm.wYearMth,
		--	SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)),
		--	SUM(mabrm.wRollingAPlayHKD),SUM(mabrm.wRollingInstantSettledAPlayHKD *-1),SUM(mabrm.wRollingInstantSettledBPlayHKD *-1),
		--	'Rolling'
		--FROM dbo.mAgentBalRollingMonth mabrm
		--INNER JOIN #sTmpGrpLevelList GLL 
		--ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		--INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
		----WHERE (mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1)) <> 0
		--GROUP BY mabrm.wYearMth

		--Insert A Cash
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'A',
			mabrm.wYearMth,
			SUM(mabrm.wRollingAPlayTypeCHKD + mabrm.wRollingAPlayTypeMIHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)),
			'Cash'
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
		GROUP BY mabrm.wYearMth

		--Insert A Marker
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'A',
			mabrm.wYearMth,
			SUM(mabrm.wRollingAPlayTypeSHKD + mabrm.wRollingAPlayTypeIHKD + mabrm.wRollingAPlayTypeCIHKD),
			'Marker'
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
		GROUP BY mabrm.wYearMth

		--Insert B Rolling
		INSERT INTO  #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B',
			GLL.wYearMth,
			SUM(ISNULL(rt.wRollingHKD,0)) + SUM(ISNULL(ebd.wRollingHKD,0)),
			'Rolling'
		FROM #sTmpGrpLevelList GLL 
		LEFT JOIN #tmpRollTranMthHKD rt ON GLL.wAgentCodeIn = rt.wAgentCodeIn AND GLL.wYearMth = rt.wYearMth AND rt.wType = 'B'
		LEFT JOIN #tmpAllRollingMthHKD ebd ON GLL.wAgentCodeIn = ebd.wAgentCodeIn AND GLL.wYearMth = ebd.wYearMth AND ebd.wType = 'B'
		GROUP BY GLL.wYearMth

		--INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		--SELECT 'B', mabrm.wYearMth, SUM(mabrm.wRollingBPlayHKD), 'Rolling'
		--FROM dbo.mAgentBalRollingMonth mabrm
		--INNER JOIN #sTmpGrpLevelList GLL 
		--ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		--INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
		--WHERE mabrm.wRollingBPlay <> 0
		--GROUP BY mabrm.wYearMth

		--Insert B Cash
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B',
			mabrm.wYearMth,
			SUM(mabrm.wRollingBPlayTypeCHKD + mabrm.wRollingBPlayTypeMIHKD),
			'Cash'
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
		GROUP BY mabrm.wYearMth

		--Insert B Marker
		INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
		SELECT 'B',
			mabrm.wYearMth,
			SUM(mabrm.wRollingBPlayTypeSHKD + mabrm.wRollingBPlayTypeIHKD + mabrm.wRollingBPlayTypeCIHKD),
			'Marker'
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sTmpGrpLevelList GLL 
		ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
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
		ON ULL.wAgentCodeIn = eotd.wIntroducer AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = eotd.wCompNo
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
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrd.wCompNo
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
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrd.wCompNo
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
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrd.wCompNo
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
		ON ULL.wAgentCodeIn = eotd.wIntroducer AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		LEFT JOIN #tmpCurrRate curr
		ON eotd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = eotd.wCompNo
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
		INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrd.wCompNo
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
            (CASE WHEN u.wReturnType = 'C' THEN 'ReturnM' ELSE 'ReturnW' END)
        FROM
        (
		SELECT 
        	wType = 'IOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(IOUT.wAmountHKD), 0),
			IOUT.wReturnType
		FROM cteAllIOUTran IOUT
		INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
		ON ULL.wAgentCodeIn = IOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
		(ISNULL(IOUT.wReturnType,'') = 'C' OR ISNULL(IOUT.wReturnType,'') = 'W')
		AND IOUT.wTranType in ('SR', 'IR', 'CIR','PR')
		GROUP BY (msp.wYear + msp.wMonth), IOUT.wReturnType
		UNION
		SELECT
        	wType = 'SIOU',
        	wYearMth = (msp.wYear + msp.wMonth), 
            wAmountHKD = ISNULL(SUM(SOUT.wAmountHKD), 0),
			SOUT.wReturnType
		FROM cteAllSpecialIOUTran SOUT
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = SOUT.wAgentCodeIn AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		WHERE SOUT.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
			AND (ISNULL(SOUT.wReturnType,'') = 'C' OR ISNULL(SOUT.wReturnType,'') = 'W')
		GROUP BY (msp.wYear + msp.wMonth), SOUT.wReturnType
		) AS u
        GROUP BY
        	u.wYearMth,u.wReturnType
        HAVING 
        	SUM(CASE WHEN u.wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD ELSE 0 END) != 0

		------------------------------------------------------------------
		-- Info(I) - Get accumulate winloss tran count
		--;WITH cteAllCustWinLossTran AS (
		--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		--),
		--cteAllPlaceShift AS (
		--	SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps
		--	UNION ALL
		--	SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps
		--)
		--INSERT INTO 
  --      	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		--SELECT 'I',
		--	(msp.wYear + msp.wMonth) AS wYearMth,
		--	COUNT(1),
		--	'PlaceCnt'
		--FROM cteAllCustWinLossTran ecwlt
		--INNER JOIN dbo.eRollTran ert
		--	ON ecwlt.wRollTranNo = ert.wTranNo
		--INNER JOIN cteAllPlaceShift eps
		--	ON ecwlt.wCompNo = eps.wCompNo
		--		AND ecwlt.wCageCodeIn = eps.wCageCodeIn
		--		AND eps.wDate = ecwlt.wDate
		--INNER JOIN dbo.mSettlePeriod msp
		--	ON eps.wCompNo = msp.wCompNo
		--		AND eps.wCageCodeIn = msp.wCageCodeIn
		--		AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		--INNER JOIN #sTmpGrpLevelList ULL
		--	ON ULL.wAgentCodeIn = ert.wAgentCodeIn
		--		AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		--WHERE (
		--		ecwlt.wBatchNo = ecwlt.RowID
		--		OR ecwlt.wBatchNo IS NULL
		--		)
		--GROUP BY msp.wYear + msp.wMonth

		--OP#15667 wPlaceCnt 需要以賬房出碼來count入場次數 2018-01-08
		;WITH cteRolllTranSource AS (
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wPeriodCodeIn, wAgentCodeIn FROM dbo.eRollTran WITH(NOLOCK)
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wPeriodCodeIn, wAgentCodeIn FROM arch.vwRollTran WITH(NOLOCK)
		),cteRolllTran AS (
			SELECT ert.RowID, ert.wAgentCodeIn, (msp.wYear + msp.wMonth) AS wYearMth, ert.wCompNo FROM cteRolllTranSource ert
			INNER JOIN dbo.mSettlePeriod msp
			ON ert.wPeriodCodeIn = msp.wPeriodCodeIn
		)

		INSERT INTO 
        	#FinalResult (wShowType, wYearMth, wValue, wAmountType)		
		SELECT 'I',
			ert.wYearMth,
			COUNT(1),
			'PlaceCnt'
		FROM cteRolllTran ert
		INNER JOIN #sTmpGrpLevelList ULL
			ON ULL.wAgentCodeIn = ert.wAgentCodeIn
				AND ert.wYearMth = ULL.wYearMth
		INNER JOIN #tmpCompNo mc ON mc.wCompNo = ert.wCompNo
		GROUP BY ert.wYearMth

		------------------------------------------------------------------
		-- Info(I) - Get each custwinloss max capital
		--;WITH cteAllCustWinLossRemark AS (
		--	SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
		--), cteAllCustWinLossTran AS (
		--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		--), cteAllPlaceShift AS (
		--	SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps
		--	UNION ALL
		--	SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps
		--), cteWinLossCapList AS
		--(
		--	SELECT (msp.wYear + msp.wMonth) AS wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt
		--	FROM cteAllCustWinLossTran ecwlt
		--	INNER JOIN cteAllCustWinLossRemark ecwlr
		--		ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
		--		AND ecwlr.wInputType = ''
		--	INNER JOIN dbo.eRollTran ert
		--		ON ecwlt.wRollTranNo = ert.wTranNo
		--	INNER JOIN cteAllPlaceShift eps
		--		ON ecwlt.wCompNo = eps.wCompNo
		--			AND ecwlt.wCageCodeIn = eps.wCageCodeIn
		--			AND eps.wDate = ecwlt.wDate
		--	INNER JOIN dbo.mSettlePeriod msp
		--		ON eps.wCompNo = msp.wCompNo
		--			AND eps.wCageCodeIn = msp.wCageCodeIn
		--			AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		--	INNER JOIN #sTmpGrpLevelList ULL
		--		ON ULL.wAgentCodeIn = ert.wAgentCodeIn
		--			AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		--	LEFT JOIN #tmpCurrRate curr
		--		ON ert.wCurrCode = curr.wCurrCode
		--			AND curr.wYearMth = (msp.wYear + msp.wMonth)
		--	INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = ert.wCompNo
		--	WHERE (
		--			(
		--				ecwlr.wIsAddCapital = 'Y'
		--				AND ecwlr.wAmtType IN ('M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD')
		--				)
		--			OR (
		--				(msp.wYear + msp.wMonth) <= '201511'
		--				AND ecwlr.wAmtType NOT IN ('CH', 'WKC', 'WKM')
		--				)
		--			)
		--	GROUP BY (msp.wYear + msp.wMonth), ecwlt.RowID
		--)
		--INSERT INTO 
  --      	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
		--SELECT  'I',
		--	(cwlcl.wYearMth) AS wYearMth,
		--	MAX(cwlcl.wCapitalAmt),
		--	'MaxCustCapital'
		--FROM cteWinLossCapList cwlcl
		--GROUP BY cwlcl.wYearMth
		;WITH cteAllCustWinLossTran AS (
			SELECT ecwlt.RowID, ULL.wAgentCodeIn, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wDate, msp.wYear+msp.wMonth AS wYearMth, ert.wCurrCode 
			FROM (SELECT DISTINCT wAgentCodeIn FROM #sTmpGrpLevelList) ULL
			INNER JOIN dbo.eRollTran ert WITH (nolock) 
				ON ull.wAgentCodeIn=ert.wAgentCodeIn 
			INNER JOIN dbo.eCustWinLossTran ecwlt WITH (nolock)
				ON ert.wTranNo = ecwlt.wRollTranNo
			INNER JOIN #tmpCompNo tcn 
				ON tcn.wCompNo = ert.wCompNo
			INNER JOIN dbo.mSettlePeriod msp WITH (nolock)
				ON ecwlt.wCompNo=msp.wCompNo 
				AND msp.wCageCodeIn = ecwlt.wCageCodeIn 
				AND ecwlt.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			UNION ALL
			SELECT vcwlt.RowID, ULL.wAgentCodeIn, vcwlt.wCompNo, vcwlt.wCageCodeIn, vcwlt.wDate, msp.wYear+msp.wMonth AS wYearMth, ert.wCurrCode 
			FROM (SELECT DISTINCT wAgentCodeIn FROM #sTmpGrpLevelList) ULL
			INNER JOIN dbo.eRollTran ert WITH (nolock) 
				ON ull.wAgentCodeIn=ert.wAgentCodeIn 
			INNER JOIN arch.vwCustWinLossTran vcwlt WITH (nolock)
				ON ert.wTranNo = vcwlt.wRollTranNo
			INNER JOIN #tmpCompNo tcn 
				ON tcn.wCompNo = ert.wCompNo
			INNER JOIN dbo.mSettlePeriod msp WITH (nolock)
				ON vcwlt.wCompNo=msp.wCompNo 
				AND msp.wCageCodeIn = vcwlt.wCageCodeIn 
				AND vcwlt.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		)
		, cteAllCustWinLossRemark AS (
			SELECT ect.RowID, ect.wAmt, ect.wCustWinLossTranRID, ect.wInputType, ect.wIsAddCapital, ect.wAmtType FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
			INNER JOIN cteAllCustWinLossTran ecwlt
				ON ect.wCustWinLossTranRID = ecwlt.RowID	
			WHERE ect.wInputType = ''
				AND (
						(
							ect.wIsAddCapital = 'Y'
							AND ect.wAmtType IN ('M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD')
							)
						OR (
							(ecwlt.wYearMth) <= '201511'
							AND ect.wAmtType NOT IN ('CH', 'WKC', 'WKM')
							)
						)
			UNION ALL
			SELECT vct.RowID, vct.wAmt, vct.wCustWinLossTranRID, vct.wInputType, vct.wIsAddCapital, vct.wAmtType FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
			INNER JOIN cteAllCustWinLossTran ecwlt
				ON vct.wCustWinLossTranRID = ecwlt.RowID	
			WHERE vct.wInputType = ''
				AND (
						(
							vct.wIsAddCapital = 'Y'
							AND vct.wAmtType IN ('M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD')
							)
						OR (
							(ecwlt.wYearMth) <= '201511'
							AND vct.wAmtType NOT IN ('CH', 'WKC', 'WKM')
							)
						)
		), cteWinLossCapList AS
		(
			SELECT ecwlt.wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt
			FROM cteAllCustWinLossTran ecwlt
			INNER JOIN cteAllCustWinLossRemark ecwlr
				ON ecwlr.wCustWinLossTranRID = ecwlt.RowID	
			INNER JOIN #sTmpGrpLevelList ULL
				ON ULL.wYearMth = ecwlt.wYearMth
				AND ULL.wAgentCodeIn = ecwlt.wAgentCodeIn
			LEFT JOIN #tmpCurrRate curr
				ON ecwlt.wCurrCode = curr.wCurrCode
					AND curr.wYearMth = ecwlt.wYearMth
			GROUP BY ecwlt.wYearMth, ecwlt.RowID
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
		  SELECT wAgentCodeIn, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wStatus, wLastSettleDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wStatus, wLastSettleDate FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT wAgentCodeIn, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wStatus, wLastSettleDate FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT wAgentCodeIn, wCreditDay, wCheckOutDateTime, wCurDateTime, wTranType, wStatus, wLastSettleDate FROM arch.vwSpecialIOUTran AS vsit
	),
	cteTmpResult AS (
		SELECT msp.wYear + msp.wMonth AS wExpYearMth,
			   COUNT(1) AS wCnt
		FROM cteAllIOUTran AS iou		
		INNER JOIN dbo.mSettlePeriod AS msp
			ON DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
			   BETWEEN msp.wStartDateTime AND msp.wEndDateTime
			   AND msp.wCompNo = 95
		INNER JOIN #sTmpGrpLevelList AS AL
			ON iou.wAgentCodeIn = AL.wAgentCodeIn
			AND AL.wYearMth = msp.wYear + msp.wMonth
			   --AND AL.wLvlAgentCodeIn = @pAgentCodeIn
		WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO','PO' )
			  AND IIF(iou.wStatus = 'C',
					  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), ISNULL(iou.wLastSettleDate, @sNow)) - ISNULL(iou.wCreditDay, 0) + 1),
					  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)) > 0
		GROUP BY msp.wYear + msp.wMonth
		UNION ALL
		SELECT msp.wYear + msp.wMonth AS wExpYearMth,
			   COUNT(1) AS wCnt
		FROM cteAllSpecialIOUTran AS iou		
		INNER JOIN dbo.mSettlePeriod AS msp
			ON DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
			   BETWEEN msp.wStartDateTime AND msp.wEndDateTime
			   AND msp.wCompNo = 95
		INNER JOIN #sTmpGrpLevelList AS AL
			ON iou.wAgentCodeIn = AL.wAgentCodeIn
			AND AL.wYearMth = msp.wYear + msp.wMonth
			   --AND AL.wLvlAgentCodeIn = @pAgentCodeIn
		WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO' )
			  AND IIF(iou.wStatus = 'C',
					  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), ISNULL(iou.wLastSettleDate, @sNow)) - ISNULL(iou.wCreditDay, 0) + 1),
					  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)) > 0
		GROUP BY msp.wYear + msp.wMonth
	)
	INSERT INTO #FinalResult (
		wShowType,
		wYearMth,
		wValue,
		wAmountType
		)
	SELECT 'I',
		SY.wYearMth,
		wOverdueCount = SUM(ctr.wCnt),
		'ExpireDue'
	FROM cteTmpResult AS ctr
	INNER JOIN #tmpShowYear SY
		ON SY.wYearMth = ctr.wExpYearMth
	GROUP BY SY.wYearMth
---------------------------------------------------------------------

	--UPDATE #FinalResult SET wValue = wValue * -1 WHERE wAmountType = 'WinLoss';

    SELECT wShowType
		,wYearMth
		,wValue
		,wAmountType
	FROM #FinalResult
	ORDER BY wAmountType
		,wYearMth;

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

	IF OBJECT_ID('tempdb..#tmpRollTranMthHKD') IS NOT NULL
        DROP TABLE #tmpRollTranMthHKD;

	IF OBJECT_ID('tempdb..#tmpAllRollingMthHKD') IS NOT NULL
        DROP TABLE #tmpAllRollingMthHKD;

	IF OBJECT_ID('tempdb..#sAgentlst') IS NOT NULL
        DROP TABLE #sAgentlst

	IF OBJECT_ID('tempdb..#tmpCompNo') IS NOT NULL
        DROP TABLE #tmpCompNo
END













GO
