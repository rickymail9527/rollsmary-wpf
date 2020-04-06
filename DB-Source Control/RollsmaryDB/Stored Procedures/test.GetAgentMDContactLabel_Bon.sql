SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentMDContactLabel_Bon] 
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @ResultData TABLE (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(50),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
	);

	--SELECT * FROM @ResultData
	--RETURN

	CREATE TABLE #sAgentLabel (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(50),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
	)

	CREATE TABLE #sYearMthLst 
	(
		wMthCount INT,
		wYearMth VARCHAR(6),
		wStartDayOfMth DATE,
		wEndDayOfMth DATE
	)

	CREATE TABLE #sAgentRoll
	(
		wAgentCodeIn VARCHAR(14),
		wUplvlAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wRolling NUMERIC(22,4),
		wWinLoss NUMERIC(22,4)
	)

	CREATE TABLE #sRollingCount
	(		
		wUplvlAgentCodeIn VARCHAR(14),
		wRollingCount INT,
		wMeet INT,
		wOver500Credit INT
	)

	CREATE TABLE #sTmpCreditTran (
		wRowOrder				INT,
		RowID					BIGINT,
		wCageCodeIn				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wCreditAmt				NUMERIC(18,4),
		wCashLoanAmt			NUMERIC(18,4),
		wCapitalAmt				NUMERIC(18,4),
		wCreditCapitalAmt		NUMERIC(18,4),
		wMthInterestAmt			NUMERIC(18,4),
		wMasterCasinoCreditAmt	NUMERIC(18,4),
		wRemark					NVARCHAR(500),
		wURemark				VARCHAR(20),
		wCreditAmtForeign		NUMERIC(18,4),
		wForeignCapitalAmt		NUMERIC(18,4),
		wIOUContractNo			NVARCHAR(50),
		wUpdBy					BIGINT,
		wUpdDt					DATETIME2(7),
		wCurDateTime			DATETIME2(7),
		wCreateDate				DATETIME2(7),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1)
	)

	CREATE TABLE #sAgentCredit
	(
		wAgentCodeIn VARCHAR(14),
		wUplvlAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wCreditCapitalAmt NUMERIC(22,4),
		wCreditDay INT,
		wCreditYearMth VARCHAR(6),
		wFirstCreditYearMth VARCHAR(6)
	)

	CREATE TABLE #sTmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	CREATE TABLE #sCurrRateLst
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
		,wYearMth VARCHAR(6)
	)

	CREATE TABLE #sContactTran 
	(
		wAgentCodeIn VARCHAR(14),
		wDateFrom DATETIME2(7),
		wCategoryCd VARCHAR(30),
		wCategoryCd01 INT,		--  R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 20180510
		wCategoryCd03 INT		--  R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 20180510
	)

	CREATE TABLE #sContactCount
	(
		wYearMth VARCHAR(6),
		wAgentCodeIn VARCHAR(14),
		wMeetCount INT,
		wOthMeetCount INT		
	)

	CREATE TABLE #sAgentRollWinLoss_3Month
	(		
		wAgentCodeIn VARCHAR(14),
		wRolling_Curr NUMERIC(22,4),		
		wRolling_Last NUMERIC(22,4),		
		wRolling_Last2 NUMERIC(22,4),
		wWinLoss_Curr NUMERIC(22,4),
		wWinLoss_Last NUMERIC(22,4),
		wWinLoss_Last2 NUMERIC(22,4)	
	)

	CREATE TABLE #sTop10AgentTempLst
	(		
		wAgentCodeIn VARCHAR(14),
		wAgentType VARCHAR(20)
	)

	DECLARE @sCurYearMth VARCHAR(6),
			@sCurDate DATE,
			@sLoopMth INT = 11,
			@sLoopEndDate DATE,
			@sLoopYearMth VARCHAR(6),
			@sLoopDate DATE


	SET @sCurDate = CONVERT(date, dbo.fnUTC8Now())
	SET @sCurYearMth = CONVERT(VARCHAR(6), CAST(@sCurDate AS DATETIME2), 112)
	SET @sLoopEndDate = DATEADD(MONTH, @sLoopMth*-1, @sCurDate)


	-- SELECT @sCurDate, @sCurYearMth, @sLoopEndDate

	INSERT INTO #sTmpCreditTran
			( wRowOrder, RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
				wMthInterestAmt, wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wForeignCapitalAmt,
				wIOUContractNo, wUpdBy, wUpdDt, wCurDateTime, wCreateDate, wCurrCode, wStatus )
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCurDateTime DESC) AS wRowOrder, 
		ect.RowID, 
		ect.wCageCodeIn, 
		ect.wAgentCodeIn, 
		ect.wCreditAmt, 
		ect.wCashLoanAmt, 
		ect.wCapitalAmt, 
		ect.wCreditCapitalAmt, 
		ect.wMthInterestAmt, 
		ect.wMasterCasinoCreditAmt, 
		ect.wRemark, 
		ect.wURemark, 
		ect.wCreditAmtForeign, 
		ect.wForeignCapitalAmt, 
		ect.wIOUContractNo, 
		ect.wUpdBy,
		ect.wUpdDt, 
		ect.wCurDateTime, 
		ect.wCreateDate, 
		ect.wCurrCode, 
		ect.wStatus
	FROM dbo.eCreditTran ect WITH (NOLOCK)

	WHILE @sLoopMth >= 0 BEGIN
	
		SET @sLoopDate = DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, @sLoopMth*-1, @sCurDate)) + 1, 0))
		SET @sLoopYearMth = CONVERT(VARCHAR(6), CAST(@sLoopDate AS DATETIME2), 112)

		INSERT INTO #sYearMthLst ( wMthCount, wYearMth, wStartDayOfMth, wEndDayOfMth )
		SELECT 
			@sLoopMth+1, 
			@sLoopYearMth, 
			DATEADD(mm, DATEDIFF(mm, 0, @sLoopDate), 0),
			CASE WHEN @sCurYearMth = @sLoopYearMth THEN @sCurDate ELSE @sLoopDate END

		INSERT INTO #sTmpCurrRate
				( wCurrCode, wCName, wEName, wFxRate, wFxRateDivide, wFxRate_Mth, wFxRateDivide_Mth, wToCurrCode,
					wCurrCodeAvailable )
		SELECT fgcla.wCurrCode, fgcla.wCName, fgcla.wEName, fgcla.wFxRate, fgcla.wFxRateDivide, fgcla.wFxRate_Mth,
				fgcla.wFxRateDivide_Mth, fgcla.wToCurrCode, fgcla.wCurrCodeAvailable
		FROM dbo.fnGetCurrList_All('', 'HKD', @sLoopYearMth, '') fgcla

		INSERT INTO #sCurrRateLst
				( wCurrCode, wCName, wEName, wFxRate, wFxRateDivide, wFxRate_Mth, wFxRateDivide_Mth, wToCurrCode,
					wCurrCodeAvailable, wYearMth )
		SELECT tcr.wCurrCode, tcr.wCName, tcr.wEName, tcr.wFxRate, tcr.wFxRateDivide, tcr.wFxRate_Mth, tcr.wFxRateDivide_Mth,
				tcr.wToCurrCode, tcr.wCurrCodeAvailable, @sLoopYearMth
		FROM #sTmpCurrRate tcr

		
		;WITH cteLastCredit AS (
			SELECT 
				stct.wAgentCodeIn,
				stct.wCurrCode,
				MIN(stct.wRowOrder) AS wRowOrder
			FROM #sTmpCreditTran stct
			WHERE stct.wCurDateTime < @sLoopDate
			GROUP BY 
				stct.wAgentCodeIn,
				stct.wCurrCode
		),
		cteCredit AS (
			SELECT 
				ca.wAgentCodeIn,
				SUM(ca.wCreditCapitalAmt * ISNULL(tcr.wFxRate_Mth, 1)) AS wCreditCapitalAmt,
				MAX(ca.wCreateDate) AS wCreateDate
			FROM #sTmpCreditTran ca
			INNER JOIN cteLastCredit cc
				ON cc.wAgentCodeIn = ca.wAgentCodeIn
				AND cc.wCurrCode = ca.wCurrCode
				AND cc.wRowOrder = ca.wRowOrder
			LEFT JOIN #sTmpCurrRate tcr 
				ON tcr.wCurrCode = ca.wCurrCode
			GROUP BY
				ca.wAgentCodeIn
		)
		INSERT INTO #sAgentCredit ( wAgentCodeIn, wUplvlAgentCodeIn, wYearMth, wCreditCapitalAmt, wCreditDay, wCreditYearMth )
		SELECT 
			v.wAgentCodeIn, 
			v.wLvlAgentCodeIn, 
			@sLoopYearMth, 
			ISNULL(cc.wCreditCapitalAmt, 0),
			DATEDIFF(DAY , cc.wCreateDate , @sCurDate ),
			CONVERT(VARCHAR(6), CAST(cc.wCreateDate AS DATETIME2), 112)
		FROM cteCredit cc			
		INNER JOIN mAgentLevel v
			ON v.wAgentCodeIn = cc.wAgentCodeIn
		WHERE 
			(v.wEffectYearMth <= @sLoopYearMth AND 
			(v.wExpireYearMth='' OR v.wExpireYearMth>= @sLoopYearMth))			

		SET @sLoopMth = @sLoopMth -1
		TRUNCATE TABLE #sTmpCurrRate
	END

	;WITH cteFirstCredit AS (
		SELECT 
			stct.wAgentCodeIn,
			MAX(wCreateDate) AS wCreateDate
		FROM #sTmpCreditTran stct
		WHERE stct.wRowOrder = 1
		GROUP BY
			stct.wAgentCodeIn
	)
	UPDATE ac
	SET ac.wFirstCreditYearMth = CONVERT(VARCHAR(6), CAST(cf.wCreateDate AS DATETIME2), 112)
	FROM #sAgentCredit ac
	INNER JOIN cteFirstCredit cf
		ON cf.wAgentCodeIn = ac.wAgentCodeIn
		SELECT * FROM #sYearMthLst;
	;WITH cteAgentRoll AS (
		SELECT 
			v.wAgentCodeIn, 
			v.wLvlAgentCodeIn, 
			syml.wYearMth, 
			(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) AS wRolling,
			(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD +mabrd.wWinLossTelAPlayHKD + mabrd.wWinLossTelBPlayHKD) AS wWinLoss
		FROM #sYearMthLst syml
		LEFT JOIN dbo.mAgentBalRollingDay mabrd
			ON mabrd.wYearMth = syml.wYearMth
		LEFT JOIN mAgentLevel v
			ON v.wAgentCodeIn = mabrd.wAgentCodeIn	
		WHERE 
			(v.wEffectYearMth <= syml.wYearMth AND 
			(v.wExpireYearMth='' OR v.wExpireYearMth>= syml.wYearMth))			

		UNION ALL

		SELECT 
			v.wAgentCodeIn, 
			v.wLvlAgentCodeIn, 
			syml.wYearMth, 
			(otds.wMutiplyPercentage/100 * otds.wRolling * ISNULL(tcr.wFxRate, 1)) AS wRolling,
			otds.wWinLoss * ISNULL(tcr.wFxRate, 1) AS wWinLoss
		FROM #sYearMthLst syml
		LEFT JOIN opt.eOPTranDtlSection otds WITH(NOLOCK)
			ON SUBSTRING(otds.wPeriodCodeIn,4,6) = syml.wYearMth
		LEFT JOIN mAgentLevel v
			ON v.wAgentCodeIn = otds.wAgentCodeIn	
		LEFT JOIN #sCurrRateLst tcr 
			ON tcr.wCurrCode = otds.wSettleCurrCode
			AND tcr.wYearMth = syml.wYearMth
		WHERE 
			(v.wEffectYearMth <= syml.wYearMth AND 
			(v.wExpireYearMth='' OR v.wExpireYearMth>= syml.wYearMth))
			AND otds.wStatusOperate NOT IN ('4', '9')
			
	)
	INSERT INTO #sAgentRoll	( wAgentCodeIn, wUplvlAgentCodeIn, wYearMth, wRolling, wWinLoss )		
	SELECT 
		cr.wAgentCodeIn, 
		cr.wLvlAgentCodeIn, 
		cr.wYearMth, 
		SUM(cr.wRolling), 
		SUM(cr.wWinLoss) 
	FROM cteAgentRoll cr
	GROUP BY 
		cr.wAgentCodeIn,
		cr.wLvlAgentCodeIn,
		cr.wYearMth
	
	SELECT * FROM #sAgentRoll
	INSERT INTO #sContactTran ( wAgentCodeIn, wDateFrom, wCategoryCd,wCategoryCd01,wCategoryCd03 )
	SELECT 		
		ectp.wAgentCodeIn,
		ect.wDateFrom,
		ect.wCategoryCd,
		--  R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 20180510
		LEN(ect.wCategoryCd)- LEN(replace(ect.wCategoryCd,'01',' ')) AS wCategoryCd01,
		LEN(ect.wCategoryCd)- LEN(replace(ect.wCategoryCd,'03',' ')) AS wCategoryCd03		
	FROM CRM.dbo.eContactTran ect	
	INNER JOIN crm.dbo.eContactTranParticipant ectp
		ON ectp.wContactTranRid = ect.RowID
	WHERE 
		ectp.wParticipated = 'Y'
		
				
	INSERT INTO #sContactCount ( wYearMth, wAgentCodeIn, wMeetCount, wOthMeetCount )		
	SELECT 
		syml.wYearMth,
		ect.wAgentCodeIn,			
		--  R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 20180510	
		--SUM(CASE WHEN ect.wCategoryCd IN ('01', '03') THEN 1 ELSE 0 END) AS wMeetCount,	
		SUM((CASE WHEN (ect.wCategoryCd01 = 1 OR ect.wCategoryCd01 = 2) THEN 1 ELSE 0 END) + (CASE WHEN (ect.wCategoryCd03 = 1 OR ect.wCategoryCd03 = 2) THEN 1 ELSE 0 END)) AS wMeetCount,
		SUM(CASE WHEN ect.wCategoryCd LIKE '%04%' THEN 1 ELSE 0 END) AS wOthMeetCount  
	FROM #sContactTran ect		
	LEFT JOIN #sYearMthLst syml
		ON ect.wDateFrom BETWEEN syml.wStartDayOfMth AND syml.wEndDayOfMth	
	GROUP BY
		syml.wYearMth,
		ect.wAgentCodeIn

			SELECT 
			sar.wUplvlAgentCodeIn,
			sar.wYearMth,
			SUM(sar.wRolling) AS wRolling
		FROM #sAgentRoll sar
		GROUP BY
			sar.wUplvlAgentCodeIn,
			sar.wYearMth
	;WITH cteAgentRoll AS (
		SELECT 
			sar.wUplvlAgentCodeIn,
			sar.wYearMth,
			SUM(sar.wRolling) AS wRolling
		FROM #sAgentRoll sar
		GROUP BY
			sar.wUplvlAgentCodeIn,
			sar.wYearMth
	)
	INSERT INTO #sRollingCount ( wUplvlAgentCodeIn, wRollingCount, wMeet, wOver500Credit )		
	SELECT 
		sar.wUplvlAgentCodeIn,
		SUM(CASE WHEN ISNULL(sar.wRolling, 0) > 0 THEN 1 ELSE 0 END) AS wRollingCount,
		SUM(ISNULL(scc.wMeetCount, 0) + ISNULL(scc.wOthMeetCount, 0)) AS wMeet,
		SUM(CASE WHEN ISNULL(sac.wCreditCapitalAmt, 0) >= 5000000 THEN 1 ELSE 0 END) AS wOver500Credit	
	FROM #sYearMthLst syml
	LEFT JOIN cteAgentRoll sar
		ON sar.wYearMth = syml.wYearMth
	LEFT JOIN #sContactCount scc
		ON scc.wYearMth = syml.wYearMth
		AND scc.wAgentCodeIn = sar.wUplvlAgentCodeIn
	LEFT JOIN #sAgentCredit sac
		ON sac.wAgentCodeIn = sar.wUplvlAgentCodeIn
		AND sac.wAgentCodeIn = sac.wUplvlAgentCodeIn
		AND sac.wYearMth = syml.wYearMth
	GROUP BY
		sar.wUplvlAgentCodeIn
	
	SELECT * FROM #sRollingCount
	-- 拎3個月內既全線Rolling
	INSERT INTO #sAgentRollWinLoss_3Month ( wAgentCodeIn, wRolling_Curr, wRolling_Last, wRolling_Last2, wWinLoss_Curr, wWinLoss_Last, wWinLoss_Last2 )		
	SELECT 
		sar.wAgentCodeIn,
		SUM(CASE WHEN syml.wMthCount IN (1, 2) THEN sar.wRolling ELSE 0 END) AS wRolling_Curr,			
		SUM(CASE WHEN syml.wMthCount IN (3) THEN sar.wRolling ELSE 0 END) AS wRolling_Last,			
		SUM(CASE WHEN syml.wMthCount IN (4) THEN sar.wRolling ELSE 0 END) AS wRolling_Last2,
		SUM(CASE WHEN syml.wMthCount IN (1, 2) THEN sar.wWinLoss ELSE 0 END) AS wWinLoss_Curr,
		SUM(CASE WHEN syml.wMthCount IN (3) THEN sar.wWinLoss ELSE 0 END) AS wWinLoss_Last,
		SUM(CASE WHEN syml.wMthCount IN (4) THEN sar.wWinLoss ELSE 0 END) AS wWinLoss_Last2
	FROM #sYearMthLst syml
	LEFT JOIN #sAgentRoll sar
		ON sar.wYearMth = syml.wYearMth
	GROUP BY
		sar.wAgentCodeIn
	HAVING
		SUM(CASE WHEN syml.wMthCount IN (1, 2) THEN sar.wRolling ELSE 0 END) > 0
		OR SUM(CASE WHEN syml.wMthCount IN (3) THEN sar.wRolling ELSE 0 END) > 0
		OR SUM(CASE WHEN syml.wMthCount IN (4) THEN sar.wRolling ELSE 0 END) > 0
		OR SUM(CASE WHEN syml.wMthCount IN (1, 2) THEN sar.wWinLoss ELSE 0 END) > 0
		OR SUM(CASE WHEN syml.wMthCount IN (3) THEN sar.wWinLoss ELSE 0 END) > 0
		OR SUM(CASE WHEN syml.wMthCount IN (4) THEN sar.wWinLoss ELSE 0 END) > 0


	-- 轉碼超過12個月從沒約見
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		crt.wUplvlAgentCodeIn, 'RollingOver12NoMeet', 81, '', '', N'轉碼超過12個月從沒約見'
	FROM #sRollingCount crt
	WHERE 
		crt.wRollingCount = 12
		AND crt.wMeet = 0

	-- 批額500以上12個月內或從沒約見
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		crt.wUplvlAgentCodeIn, 'CreditOver500NoMeet', 82, '', '', N'批額500以上12個月內或從沒約見'
	FROM #sRollingCount crt
	WHERE 
		crt.wRollingCount = 12
		AND crt.wMeet = 0
		AND crt.wOver500Credit = 12


	-- 連續三個月轉碼下跌約見
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		sarwlm.wAgentCodeIn, 'DropRollingIn3Month', 83, '', '', N'連續三個月轉碼下跌約見'
	FROM #sAgentRollWinLoss_3Month sarwlm
	WHERE sarwlm.wRolling_Last2 > sarwlm.wRolling_Last 
		AND sarwlm.wRolling_Last > sarwlm.wRolling_Curr
	
	-- 拎首次批額月份在3個月前
	;WITH cteFirstCredit AS (
		SELECT sac.wUplvlAgentCodeIn, syml2.wMthCount, sac.wCreditCapitalAmt
		FROM #sAgentCredit sac
		INNER JOIN #sYearMthLst syml
			ON syml.wYearMth = sac.wFirstCreditYearMth
		INNER JOIN #sYearMthLst syml2
			ON syml2.wYearMth = sac.wYearMth
		WHERE 
			syml.wMthCount >= 4
			AND syml2.wMthCount IN (1, 2, 3)
	),
	cteAgentCredit AS (
		SELECT 
			cfc.wUplvlAgentCodeIn AS wAgentCodeIn,
			SUM(CASE WHEN cfc.wMthCount IN (1) THEN cfc.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Curr,
			SUM(CASE WHEN cfc.wMthCount IN (2) THEN cfc.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Last,
			SUM(CASE WHEN cfc.wMthCount IN (3) THEN cfc.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Last2
		FROM cteFirstCredit cfc
		GROUP BY 
			cfc.wUplvlAgentCodeIn
		HAVING
			SUM(CASE WHEN cfc.wMthCount IN (1) THEN cfc.wCreditCapitalAmt ELSE 0 END) > 0
			AND SUM(CASE WHEN cfc.wMthCount IN (2) THEN cfc.wCreditCapitalAmt ELSE 0 END) > 0
			AND SUM(CASE WHEN cfc.wMthCount IN (3) THEN cfc.wCreditCapitalAmt ELSE 0 END) > 0
	)
	-- 新批額後三個月從未達5倍約見
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		cac.wAgentCodeIn, 'NewRollCreditRatioSmallerThen5', 84, '', '', N'新批額後三個月從未達5倍約見'
	FROM cteAgentCredit cac
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = cac.wAgentCodeIn
	WHERE 
		sarwlm.wRolling_Curr / cac.wCreditCapitalAmt_Curr <= 5
		AND sarwlm.wRolling_Last / cac.wCreditCapitalAmt_Last <= 5
		AND sarwlm.wRolling_Last2 / cac.wCreditCapitalAmt_Last2 <= 5


	-- 批額戶口連續三個月不達5倍約見
	;WITH cteCreditAgentLst AS (
		SELECT sac.* 
		FROM #sAgentCredit sac
		INNER JOIN #sYearMthLst syml
			ON syml.wYearMth = sac.wYearMth
		INNER JOIN #sYearMthLst syml2
			ON syml2.wYearMth = sac.wFirstCreditYearMth
		WHERE 
			syml.wMthCount = 1
			AND syml2.wMthCount > 3
	),
	cteAgentCredit AS (
		SELECT 
			sac.wUplvlAgentCodeIn AS wAgentCodeIn,
			SUM(CASE WHEN syml.wMthCount = 1 THEN sac.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Curr,
			SUM(CASE WHEN syml.wMthCount = 2 THEN sac.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Last,
			SUM(CASE WHEN syml.wMthCount = 3 THEN sac.wCreditCapitalAmt ELSE 0 END) AS wCreditCapitalAmt_Last2
		FROM #sAgentCredit sac
		INNER JOIN cteCreditAgentLst cca
			ON cca.wAgentCodeIn = sac.wAgentCodeIn
		INNER JOIN #sYearMthLst syml
			ON syml.wYearMth = sac.wYearMth	
		WHERE 
			syml.wMthCount IN (1, 2, 3)
		GROUP BY
			sac.wUplvlAgentCodeIn
		HAVING
			SUM(CASE WHEN syml.wMthCount = 1 THEN sac.wCreditCapitalAmt ELSE 0 END) > 0
			AND SUM(CASE WHEN syml.wMthCount = 2 THEN sac.wCreditCapitalAmt ELSE 0 END) > 0
			AND SUM(CASE WHEN syml.wMthCount = 3 THEN sac.wCreditCapitalAmt ELSE 0 END) > 0
	)
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		cac.wAgentCodeIn, 'RollCreditRatioSmallerThen5', 85, '', '', N'批額戶口連續三個月不達5倍約見'
	FROM cteAgentCredit cac
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = cac.wAgentCodeIn
	WHERE 
		sarwlm.wRolling_Curr / cac.wCreditCapitalAmt_Curr <= 5
		AND sarwlm.wRolling_Last / cac.wCreditCapitalAmt_Last <= 5
		AND sarwlm.wRolling_Last2 / cac.wCreditCapitalAmt_Last2 <= 5



	-- 批額戶口60天無轉碼約見
	;WITH cteAgentList AS (
		SELECT sac.wAgentCodeIn
		FROM #sAgentCredit sac
		WHERE 
			sac.wYearMth = @sCurYearMth
			AND sac.wCreditDay >= 60
			AND sac.wCreditCapitalAmt > 0
	),
	cteRolling AS (
		SELECT 
			DISTINCT mal.wLvlAgentCodeIn
		FROM cteAgentList cal
		INNER JOIN dbo.mAgentLevel mal
			ON mal.wLvlAgentCodeIn = cal.wAgentCodeIn
		INNER JOIN dbo.mAgentBalRollingDay mabrd
			ON mabrd.wAgentCodeIn = mal.wAgentCodeIn		
		WHERE 
			DATEADD(DAY, -60, @sCurDate) >= mabrd.wDate
			AND mal.wExpireYearMth = ''
	)
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		DISTINCT cal.wAgentCodeIn, 'CreditAgent60DaysNoRoll', 86, '', '', N'批額戶口60天無轉碼約見' 
	FROM cteAgentList cal
	LEFT JOIN cteRolling cr
		ON cr.wLvlAgentCodeIn = cal.wAgentCodeIn
	WHERE 
		cr.wLvlAgentCodeIn IS NULL


	-- 當月新增批額及佣金條件反映業績下跌或不轉碼約見
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		sar.wUplvlAgentCodeIn, 'FirstCreditNoRoll', 87, '', '', N'當月新增批額及佣金條件反映業績下跌或不轉碼約見'
	FROM #sAgentCredit sac
	INNER JOIN #sYearMthLst syml
		ON syml.wYearMth = sac.wFirstCreditYearMth
	INNER JOIN #sAgentRoll sar
		ON sar.wAgentCodeIn = sac.wAgentCodeIn
		AND sar.wYearMth = syml.wYearMth
	WHERE 
		syml.wMthCount = 1
	GROUP BY
		sar.wUplvlAgentCodeIn
	HAVING
		SUM(sar.wRolling) = 0


	-- 超過6個月轉碼過億從沒飯局
	;WITH cteAgentLst AS (
		SELECT 
			DISTINCT sac.wAgentCodeIn
		FROM #sAgentCredit sac
		INNER JOIN #sYearMthLst syml
			ON syml.wYearMth = sac.wCreditYearMth
		WHERE 
			syml.wMthCount > 6
	),
	cteAgentRollLst AS (
		SELECT 
			sar.wUplvlAgentCodeIn, sar.wYearMth, SUM(sar.wRolling) AS wRolling
		FROM #sAgentRoll sar
		INNER JOIN cteAgentLst cal
			ON cal.wAgentCodeIn = sar.wUplvlAgentCodeIn
		INNER JOIN #sYearMthLst syml
			ON syml.wYearMth = sar.wYearMth
		WHERE 
			syml.wMthCount <= 6
		GROUP BY
			sar.wUplvlAgentCodeIn, sar.wYearMth
		HAVING
			SUM(sar.wRolling) >= 1000000000
	)
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		DISTINCT scc.wAgentCodeIn, 'CreditAgentRollOverNoMeet', 88, '', '', N'超過6個月轉碼過億從沒飯局'
	FROM cteAgentRollLst car
	INNER JOIN #sContactCount scc
		ON scc.wYearMth = car.wYearMth
		AND scc.wAgentCodeIn = car.wUplvlAgentCodeIn
	WHERE 
		scc.wYearMth <= 6
		AND scc.wOthMeetCount = 0


	-- 超過2000萬批額從沒飯局
	;WITH cteOtherMeet AS (
	SELECT 		
		ectp.wAgentCodeIn,		
		--R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 20180510
		--SUM(CASE WHEN ect.wCategoryCd = '04' THEN 1 ELSE 0 END) AS wOthMeetCount
		SUM(CASE WHEN ect.wCategoryCd LIKE '%04%' THEN 1 ELSE 0 END) AS wOthMeetCount
	FROM CRM.dbo.eContactTran ect	
	INNER JOIN crm.dbo.eContactTranParticipant ectp
		ON ectp.wContactTranRid = ect.RowID
	WHERE 
		ectp.wParticipated = 'Y'
	GROUP BY 
		ectp.wAgentCodeIn
	)
	INSERT INTO #sAgentLabel	( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		DISTINCT sac.wAgentCodeIn, 'Over2000RollNoMeet', 89, '', '', N'超過2000萬批額從沒飯局'
	FROM #sAgentCredit sac
	LEFT JOIN cteOtherMeet com
		ON com.wAgentCodeIn = sac.wAgentCodeIn
	WHERE 
		 sac.wCreditCapitalAmt >= 20000000
		 AND ISNULL(com.wOthMeetCount, 0) = 0
		
	 
	 -- 過2億轉碼連升三個月飯局
	 INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	 SELECT 
		sarwlm.wAgentCodeIn, 'Over20000RollKeepIncrease', 90, '', '', N'過2億轉碼連升三個月飯局' 
	 FROM #sAgentRollWinLoss_3Month sarwlm
	 WHERE 
		sarwlm.wRolling_Last2 >= 2000000000
		AND sarwlm.wRolling_Curr > sarwlm.wRolling_Last
		AND sarwlm.wRolling_Last > sarwlm.wRolling_Last2


	-- 過千萬殺數連升三個月飯局
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		sarwlm.wAgentCodeIn, 'Over1000LossKeepIncrease', 91, '', '', N'過千萬殺數連升三個月飯局'
	FROM #sAgentRollWinLoss_3Month sarwlm
	WHERE 
		sarwlm.wWinLoss_Last2 < -10000000		
		AND sarwlm.wWinLoss_Curr < sarwlm.wWinLoss_Last
		AND sarwlm.wWinLoss_Last < sarwlm.wWinLoss_Last2
	

	;WITH cteAgentBal AS (
		SELECT 
			mab.wAgentCodeIn, 
			SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt) AS wCapitalAmt
		FROM dbo.mAgentBal mab
		GROUP BY 
			mab.wAgentCodeIn
	)
	-- 股東 (ShareGrp)/代理 (Agent)/玩家 (GAMBLERS)
	INSERT INTO #sTop10AgentTempLst	( wAgentCodeIn, wAgentType )		
	SELECT 
		sarwlm.wAgentCodeIn, 
		CASE WHEN mab.wCapitalAmt > 0 THEN 'ShareGrp' ELSE ISNULL(ma.wAgentType, 'GAMBLERS') END AS wAgentType
	FROM #sAgentRollWinLoss_3Month sarwlm
	INNER JOIN cteAgentBal mab
		ON mab.wAgentCodeIn = sarwlm.wAgentCodeIn
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sarwlm.wAgentCodeIn
	
	-- 當月殺數及轉碼排名股東/代理/玩家飯局
	-- 股東
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'ShareGrp'
	ORDER BY
		sarwlm.wRolling_Curr DESC		

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'ShareGrp'
		AND sarwlm.wWinLoss_Curr > 0
	ORDER BY
		sarwlm.wWinLoss_Curr DESC
		
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'ShareGrp'
		AND sarwlm.wWinLoss_Curr < 0
	ORDER BY
		sarwlm.wWinLoss_Curr


	-- 代理
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'AGENT'
	ORDER BY
		sarwlm.wRolling_Curr DESC		

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'AGENT'
		AND sarwlm.wWinLoss_Curr > 0
	ORDER BY
		sarwlm.wWinLoss_Curr DESC
		
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'AGENT'
		AND sarwlm.wWinLoss_Curr < 0
	ORDER BY
		sarwlm.wWinLoss_Curr


	-- 玩家
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'GAMBLERS'
	ORDER BY
		sarwlm.wRolling_Curr DESC		

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'GAMBLERS'
		AND sarwlm.wWinLoss_Curr > 0
	ORDER BY
		sarwlm.wWinLoss_Curr DESC
		
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT
		TOP 10 sarwlm.wAgentCodeIn, 'Top10List', 92, '', '', N'當月殺數及轉碼排名股東/代理/玩家飯局'
	FROM #sTop10AgentTempLst statl
	INNER JOIN #sAgentRollWinLoss_3Month sarwlm
		ON sarwlm.wAgentCodeIn = statl.wAgentCodeIn
	WHERE
		statl.wAgentType = 'GAMBLERS'
		AND sarwlm.wWinLoss_Curr < 0
	ORDER BY
		sarwlm.wWinLoss_Curr

	SELECT DISTINCT rd.wAgentCodeIn, rd.wLabel, rd.wSeq, rd.wTextColor, rd.wBGColor, rd.wTitle FROM #sAgentLabel rd
	ORDER BY rd.wSeq

	IF OBJECT_ID('tempdb..#sYearMthLst') IS NOT NULL
		DROP TABLE #sYearMthLst

	IF OBJECT_ID('tempdb..#sAgentRoll') IS NOT NULL
		DROP TABLE #sAgentRoll

	IF OBJECT_ID('tempdb..#sTmpCreditTran') IS NOT NULL
		DROP TABLE #sTmpCreditTran

	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate

	IF OBJECT_ID('tempdb..#sCurrRateLst') IS NOT NULL
		DROP TABLE #sCurrRateLst

	IF OBJECT_ID('tempdb..#sAgentCredit') IS NOT NULL
		DROP TABLE #sAgentCredit

	IF OBJECT_ID('tempdb..#sContactTran') IS NOT NULL
		DROP TABLE #sContactTran

	IF OBJECT_ID('tempdb..#sContactCount') IS NOT NULL
		DROP TABLE #sContactCount

	IF OBJECT_ID('tempdb..#sRollingCount') IS NOT NULL
		DROP TABLE #sRollingCount

	IF OBJECT_ID('tempdb..#sAgentRollWinLoss_3Month') IS NOT NULL
		DROP TABLE #sAgentRollWinLoss_3Month

	IF OBJECT_ID('tempdb..#sTop10AgentTempLst') IS NOT NULL
		DROP TABLE #sTop10AgentTempLst

	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL
		DROP TABLE #sAgentLabel
	
END;

GO
