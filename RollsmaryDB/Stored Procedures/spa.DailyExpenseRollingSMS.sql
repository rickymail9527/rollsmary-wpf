SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[DailyExpenseRollingSMS]
	/*
		exec spa.DailyExpenseRollingSMS 
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sDate AS DATE = dbo.fnUTC8Now()
--	DECLARE @sDate	AS DATETIME = '2015-06-10'
	DECLARE @sYear AS VARCHAR(4)
	DECLARE @sMonth AS VARCHAR(2)
	DECLARE @sCutYear VARCHAR(4)
	DECLARE @sCutMonth VARCHAR(2)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sBase INT = 10000
	DECLARE @sLocationGrp VARCHAR(15) = 'mac01'
	DECLARE @sISMthEnd VARCHAR(1) = 'Y'
	DECLARE @sCutYearMth VARCHAR(6)	
	DECLARE @sCountSettle INT
	---------------------------SMS Setting -----------------------------------------
	DECLARE @sUsrID NVARCHAR(300)

	SELECT @sUsrID = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_ID'

	DECLARE @sUsrPw NVARCHAR(300)

	SELECT @sUsrPw = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_PW'

	DECLARE @sSMSURL NVARCHAR(300)

	SELECT @sSMSURL = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_PROVIDER_URL'

	-------------------------------------------------------------------------------
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	------------------------------------------------------------------------------------------------------------------------
	--- Get Current Date Shift
	SET @sDate = (
			SELECT max(wDate)
			FROM eCompShift cs
			INNER JOIN mCompany c
				ON c.wCompNo = cs.wCompNo
					AND c.wStatus = 'A'
			INNER JOIN (
				SELECT wCompNo
				FROM mCompany
				WHERE (wLocationGrp = @sLocationGrp)
				) lc
				ON lc.wCompNo = c.wCompNo
			WHERE wComplete = 0
			)
	SET @sDate  = DATEADD(DAY,-1,@sDate)
	--SET @sDate  = '2015-01-01'
	--- 
	SELECT @sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wStartDate <= CONVERT(DATE,@sDate)
		AND wEndDate >= CONVERT(DATE,@sDate)

	IF (@sMonth = 1)
	BEGIN
		SET @sCutYear = @sYear - 1
		SET @sCutMonth = '12'
	END
	ELSE
	BEGIN
		SET @sCutMonth = @sMonth - 1
		SET @sCutYear = @sYear
	END

	IF LEN(@sCutMonth) = 1
	BEGIN
		SET @sCutMonth = '0' + @sCutMonth
	END

	SET @sCutYearMth = @sCutYear + @sCutMonth

	SELECT @sCountSettle = COUNT(*)
	FROM eSettleTran
	WHERE wSettleTranNo LIKE '%' + @sCutYearMth + '%'
		AND wLocationGrp = @sLocationGrp

	IF (@sCountSettle = 0)
	BEGIN
		SET @sISMthEnd = 'N'
	END

	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sSMS (
		wAgentCodeIn varchar(14),
		wAgentCode NVARCHAR(20),
		wLocationGrp VARCHAR(15),
		wWrittenLang NVARCHAR(20),
		wDailyRollAmt DECIMAL(22, 4),
		wMonthlyRollAmt DECIMAL(22, 4),
		wCMonthlyRollAmt DECIMAL(22, 4),
		wShrTtlDailyExpenseAmt DECIMAL(18, 4),
		wShrTtlMonthlyExpenseAmt DECIMAL(18, 4),
		wDailyCardExpenseAmt DECIMAL(18, 4),
		wMonthlyCardExpenseAmt DECIMAL(18, 4),
		wShrBalAmt DECIMAL(18, 4),
		wDrinkToCash DECIMAL(18, 4),
		wNonShrTtlDailyExpenseAmt DECIMAL(18, 4),
		wNonShrTtlMonthlyExpenseAmt DECIMAL(18, 4),
		wNonShrBalAmt DECIMAL(18, 4),
		wBFExpenseAmt DECIMAL(18, 4),
		wBFExpenseAmtAgent DECIMAL(18, 4),
		wTelSMS NVARCHAR(200),
		wSMS NVARCHAR(4000),
		wSMSType NVARCHAR(20),
		wOrgShrBalAmt DECIMAL(18, 4),
		wOrgNonShrBalAmt DECIMAL(18, 4),
		wDebetShareExpense DECIMAL(18, 4),
		wDebetNonShareExpense DECIMAL(18, 4)
		)

	CREATE TABLE #DrinkFood (
		RowID INT,
		wExpAmount NUMERIC(18, 4) DEFAULT 0,
		-- 消費
		wCardExpAmountInt NUMERIC(18, 4) DEFAULT 0,
		-- 卡消費內
		wCardExpAmountExt NUMERIC(18, 4) DEFAULT 0,
		-- 卡消費外
		wBFExpAmount NUMERIC(18, 4) DEFAULT 0,
		-- 欠前
		wBFDrinkAmount NUMERIC(18, 4) DEFAULT 0,
		-- 食津累數
		wDrinkShareAmount NUMERIC(18, 4) DEFAULT 0,
		-- 津貼 共用
		wDrinkNonShareAmount NUMERIC(18, 4) DEFAULT 0,
		-- 津貼 不共用
		wCommAmount NUMERIC(18, 4) DEFAULT 0 -- 佣金
		);

	CREATE TABLE #sCompPeriodDateDiff (
		wCompNo INT PRIMARY KEY,
		wDateDiff INT
		)

	CREATE TABLE #Agent (wAgentCodeIn varchar(14))

	------------------------------------------------------------------------------------------------------------------------
	-- find Company datediff between period (use current period to find out)
	INSERT INTO #sCompPeriodDateDiff
	SELECT s.wCompNo,
		DateDiff(d, DateAdd(d, - 1, DateAdd(m, 1, Convert(DATETIME, s.wYear + s.wMonth + '01'))), s.wEndDate) AS wDateDiff
	FROM mSettlePeriod s
	WHERE wYear + wMonth = @sYear + @sMonth

	------------------------------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6) = @sYear + @sMonth
	DECLARE @sSPRtnCode INT,
		@pSPErrMessage NVARCHAR(MAX)

	--exec dbo.spqGetMthEndInfo @sDefaultMainCompNo, @sYearMth, '', '', '', 'N', 'Y', 1, @pLocationGrp, 1,1, null, 1000000000, @sSPRtnCode output, @pSPErrMessage output	
	IF (@sSPRtnCode != 0)
	BEGIN
		SET @pSPErrMessage = 'Cannot create MonthEnd TryRun Data: ' + @pSPErrMessage;

		RAISERROR (
				@pSPErrMessage,
				11,
				1
				)

		RETURN;
	END

	------------------------------------------------------------------------------------------------------------------------
	INSERT INTO #Agent
	SELECT wAgentCodeIn
	FROM eRollTranDtl rtd
	INNER JOIN mCompany mc
		ON rtd.wCompNo = mc.wCompNo
	WHERE CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
	
	UNION
	
	SELECT wAgentCodeIn
	FROM eExpTran e
	INNER JOIN mCompany mc
		ON e.wCompNo = mc.wCompNo
	WHERE CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
	
	UNION
	
	SELECT wAgentCodeIn
	FROM eCreditTran ec
	INNER JOIN mCompany mc
		ON ec.wCompNo = mc.wCompNo
			AND mc.wLocationGrp = @sLocationGrp
	WHERE ec.wStatus = 'O'
	GROUP BY wAgentCodeIn
	HAVING SUM(wCapitalAmt) != 0
		-----For Testing 
		--DELETE
		--FROM #Agent
		--WHERE #Agent.wAgentCodeIn != '1000010245'
		------------
	--Delete 外線Agent
	DELETE  FROM #Agent 
	WHERE wAgentCodeIn IN
	(SELECT a.wAgentCodeIn FROM #Agent a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND wExpireYearMth = '' AND ma.wLineGrp!=''
	WHERE mlg.wCompNo IS NOT NULL
	)	
	-------------------	
		
		;

	WITH cteCompany
	AS (
		SELECT wCompNo,
			wCName,
			wShareValue = (CASE WHEN wDrinkGrp = 0 THEN 1 ELSE 0 END),
			wNonShareValue = (CASE WHEN wDrinkGrp = 1 THEN 1 ELSE 0 END),
			wDrinkGrp,
			wLocationGrp
		FROM mCompany
		),
	cteRoll
	AS (
		--Gen 當月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			cc.wLocationGrp,
			wDailyRollAmt = SUM(CASE WHEN CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @sDate) THEN rtd.wRolling ELSE 0 END),
			wMonthlyRollAmt = SUM(rtd.wRolling),
			wCMonthlyRollAmt = SUM(CASE WHEN ert.wStatus = 'C' THEN rtd.wRolling * rtd.wFxRate ELSE 0 END)
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN cteCompany cc
			ON rtd.wCompNo = cc.wCompNo
		INNER JOIN mAgentLevel ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
				AND ml.wExpireYearMth = ''
		INNER JOIN #Agent a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sYear
			AND rtd.wMonth = @sMonth
			AND ISNULL(ert.wShowType,'') in ('','BX','E')
			AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			cc.wLocationGrp
		),
	cteExpense
	AS (
		--Gen 當月有積分消費或咭的Agent
		SELECT e.wAgentCodeIn,
			cc.wLocationGrp,
			--wMthAmtShare = SUM(CASE WHEN wExpGroup != 'UO' THEN isnull(wAmount, 0) ELSE 0 END * cc.wShareValue),
			--wDailyAmtShare = SUM(CASE WHEN CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
			--			AND wExpGroup != 'UO' THEN wAmount * cc.wShareValue ELSE 0 END),
			--wMthAmtNonShare = SUM(CASE WHEN wExpGroup != 'UO' THEN isnull(wAmount, 0) ELSE 0 END * cc.wNonShareValue),
			--wDailyAmtNonShare = SUM(CASE WHEN CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
			--			AND wExpGroup != 'UO' THEN wAmount * cc.wNonShareValue ELSE 0 END),
			--wDailyCardAmt = SUM(CASE WHEN CONVERT(DATE, wDate) = @sDate
			--			AND wExpGroup = 'UO' THEN wAmount ELSE 0 END),
			--wMthCardAmt = SUM(CASE WHEN wExpGroup = 'UO' THEN wAmount ELSE 0 END)
			wMthAmtShare = SUM(CASE WHEN e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN isnull(wAmount, 0) ELSE 0 END * cc.wShareValue),
			wDailyAmtShare = SUM(CASE WHEN CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
						AND e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN wAmount * cc.wShareValue ELSE 0 END),
			wMthAmtNonShare = SUM(CASE WHEN e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN isnull(wAmount, 0) ELSE 0 END * cc.wNonShareValue),
			wDailyAmtNonShare = SUM(CASE WHEN CONVERT(DATE, wDate) = CONVERT(DATE, @sDate)
						AND e.wExpGroup != 'UO' And e.wExpType NOT In ('E') THEN wAmount * cc.wNonShareValue ELSE 0 END),
			wDailyCardAmt = SUM(CASE WHEN CONVERT(DATE, wDate) = @sDate
						AND  e.wExpGroup = 'UO' And e.wExpType In ('E') THEN wAmount ELSE 0 END),
			wMthCardAmt = SUM(CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E')THEN wAmount ELSE 0 END)
		FROM eExpTran e
		INNER JOIN mSettlePeriod s
			ON e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN cteCompany cc
			ON cc.wCompNo = e.wCompNo
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		WHERE (s.wYear + s.wMonth = @sYearMth)
		GROUP BY e.wAgentCodeIn,
			cc.wLocationGrp
		),
	cteDrinkToCashSettle
	AS (
		SELECT e.wAgentCodeIn,
			wExpireDrink = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
		FROM eBFTran e
		LEFT JOIN (
			SELECT bs.wBFRID,
				wTotSetAmt = SUM(bs.wAmount),
				wDailyTotSetAmt = SUM(CASE WHEN CONVERT(DATE, bs.wUpdDt) = CONVERT(DATE, @sDate) THEN bs.wAmount ELSE 0 END)
			FROM eBFTranSettle bs
			INNER JOIN eBFTran m
				ON bs.wSettleRID = m.RowID
			GROUP BY bs.wBFRID
			) AS s
			ON s.wBFRID = e.RowID
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		WHERE e.wActionType = ''
			AND wItemGrp = 'DRINK'
			--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
			AND (e.wStatus = 'O')
			AND (
				e.wExpirePeriod = ''
				OR e.wExpirePeriod = @sYear + @sMonth
				)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		GROUP BY e.wAgentCodeIn
		),
	cteDrinktoCashDtl
	AS (
		--Gen 到期折現金額
		SELECT e.wAgentCodeIn,
			cc.wLocationGrp,
			wDrinkToCash = wDrinkToCashRate * ed.wExpireDrink
		FROM eSettleTran_TryRun e
		INNER JOIN cteDrinkToCashSettle AS ed
			ON e.wAgentCodeIn = ed.wAgentCodeIn
		INNER JOIN cteCompany cc
			ON cc.wCompNo = e.wCompNo
		WHERE (
				wYearMth = @sYear + @sMonth
				OR (
					@sISMthEnd = 'N'
					AND e.wYearMth = @sCutYear + @sCutMonth
					)
				)
			AND ISNULL(wDrinkToCashRate, 0) != 0
		),
	cteDrinktoCash
	AS (
		SELECT wAgentCodeIn,
			wLocationGrp,
			wDrinkToCash = SUM(wDrinkToCash)
		FROM cteDrinktoCashDtl
		GROUP BY wAgentCodeIn,
			wLocationGrp
		),
	cteBFExpSettle
	AS (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM eBFTranSettle bs
		INNER JOIN eBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		INNER JOIN cteCompany cc
			ON bs.wCompNo = cc.wCompNo
		--INNER JOIN mAgentLevel mal
		--	ON mal.wAgentCodeIn = m.wAgentCodeIn
		--INNER JOIN #Agent a
		--	ON a.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE (
				wYear < @sYear
				OR (
					wYear = @sYear
					AND wMonth <= @sMonth
					)
				)
		--AND m.wExpirePeriod = ''
		GROUP BY bs.wBFRID
		),
	cteBFExpense
	AS (
		--Gen 下前總欠前消費
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			cc.wLocationGrp,
			wBFExpense = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
		FROM eBFTran e
		INNER JOIN mSettlePeriod p1
			ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN mSettlePeriod pg
			ON pg.wCompNo = e.wCompNo
				AND pg.wYear = @sYear
				AND pg.wMonth = @sMonth
		LEFT JOIN mAgentLevel AS ml
			ON e.wAgentCodeIn = ml.wAgentCodeIn
				AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn
				AND ml.wExpireYearMth = ''
		LEFT JOIN cteBFExpSettle AS s
			ON s.wBFRID = e.RowID
		INNER JOIN cteCompany cc
			ON e.wCompNo = cc.wCompNo
		INNER JOIN #Agent a
			ON ml.wLvlAgentCodeIn = a.wAgentCodeIn
		WHERE e.wActionType = ''
			AND wItemGrp = 'BFEXP'
			AND (
				p1.wYear < @sYear
				OR (
					p1.wYear = @sYear
					AND p1.wMonth <= @sMonth
					)
				)
			AND (
				e.wStatus = 'O'
				OR e.wLastSettleDate IS NULL
				OR e.wLastSettleDate > pg.wEndDate
				)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		--And
		--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
		GROUP BY ml.wLvlAgentCodeIn,
			cc.wLocationGrp
		),
	cteBFExpenseAgent
	AS (
		--Gen 欠前消費
		SELECT wAgentCodeIn = e.wAgentCodeIn,
			cc.wLocationGrp,
			wBFExpenseAgent = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
		FROM eBFTran e
		INNER JOIN mSettlePeriod p1
			ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN mSettlePeriod pg
			ON pg.wCompNo = e.wCompNo
				AND pg.wYear = @sYear
				AND pg.wMonth = @sMonth
		LEFT JOIN cteBFExpSettle AS s
			ON s.wBFRID = e.RowID
		INNER JOIN cteCompany cc
			ON e.wCompNo = cc.wCompNo
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		WHERE e.wActionType = ''
			AND wItemGrp = 'BFEXP'
			AND (
				p1.wYear < @sYear
				OR (
					p1.wYear = @sYear
					AND p1.wMonth <= @sMonth
					)
				)
			AND (
				e.wStatus = 'O'
				OR e.wLastSettleDate IS NULL
				OR e.wLastSettleDate > pg.wEndDate
				)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		GROUP BY e.wAgentCodeIn,
			cc.wLocationGrp
		),
	cteBFPoint
	AS (
		--Gen 前月結積分結餘
		SELECT e.wAgentCodeIn,
			cc.wLocationGrp,
			wBalShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * wShareValue),
			wBalNonShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) * wNonShareValue)
		FROM eBFTran e
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN cteCompany cc
			ON cc.wCompNo = e.wCompNo
		LEFT JOIN (
			SELECT bs.wBFRID,
				wTotSetAmt = SUM(bs.wAmount)
			FROM eBFTranSettle bs
			INNER JOIN eBFTran m
				ON bs.wSettleRID = m.RowID
			GROUP BY bs.wBFRID
			) AS s
			ON s.wBFRID = e.RowID
		WHERE e.wActionType = ''
			AND wItemGrp = 'DRINK'
			--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
			AND (e.wStatus = 'O')
			AND (e.wExpirePeriod >= @sYear + @sMonth)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		GROUP BY e.wAgentCodeIn,
			cc.wLocationGrp
		),
	cteCurPont
	AS (
		SELECT e.wAgentCodeIn,
			cc.wLocationGrp,
			wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink + wCI_Drink) * wShareValue),
			wBalNonShare = sum((e.wC_Drink + wS_Drink + wI_Drink + wCI_Drink) * wNonShareValue),
			wDrinkToCash = sum(e.wDrinkToCash)
		FROM eSettleTranDtl_TryRun e
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN cteCompany cc
			ON cc.wCompNo = e.wSettleCompNo
		WHERE 
				e.wTranType='D'
			AND
				e.wStatus = 'O'
			AND (
				wYearMth = @sYear + @sMonth
				OR (
					@sISMthEnd = 'N'
					AND e.wYearMth = @sCutYear + @sCutMonth
					)
				)
		GROUP BY e.wAgentCodeIn,
			cc.wLocationGrp
		)
	--Insert 當日有積分或有轉碼數 的Agent 
	INSERT INTO #sSMS (
		wAgentCodeIn,
		wAgentCode,
		wLocationGrp,
		wWrittenLang,
		wDailyRollAmt,
		wMonthlyRollAmt,
		wCMonthlyRollAmt,
		wShrTtlDailyExpenseAmt,
		wShrTtlMonthlyExpenseAmt,
		wDailyCardExpenseAmt,
		wMonthlyCardExpenseAmt,
		wShrBalAmt,
		wDrinkToCash,
		wNonShrTtlDailyExpenseAmt,
		wNonShrTtlMonthlyExpenseAmt,
		wNonShrBalAmt,
		wBFExpenseAmt,
		wBFExpenseAmtAgent,
		wTelSMS,
		wSMS,
		wSMSType
		)
	SELECT wAgentCodeIn = ISNULL(cr.wAgentCodeIn, ce.wAgentCodeIn),
		wAgentCode = ma.wAgentCode,
		wLocationGrp = ISNULL(cr.wLocationGrp, ce.wLocationGrp),
		wWrittenLang = LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE wWRittenLang END, 3),
		wDailyRollAmt = ISNULL(cr.wDailyRollAmt, 0),
		wMonthlyRollAmt = ISNULL(cr.wMonthlyRollAmt, 0),
		wCMonthlyRollAmt = ISNULL(cr.wCMonthlyRollAmt, 0),
		wShrTtlDailyExpenseAmt = ISNULL(ce.wDailyAmtShare, 0),
		wShrTtlMonthlyExpenseAmt = ISNULL(ce.wMthAmtShare, 0),
		wDailyCardExpenseAmt = ISNULL(ce.wDailyCardAmt, 0),
		wMonthlyCardExpenseAmt = ISNULL(ce.wMthCardAmt, 0),
		wShrBalAmt = ISNULL(cb.wBalShare, 0) + ISNULL(ccp.wBalShare, 0),
		wDrinkToCash = ISNULL(cdc.wDrinkToCash, 0),
		wNonShrTtlDailyExpenseAmt = ISNULL(ce.wDailyAmtNonShare, 0),
		wNonShrTtlMonthlyExpenseAmt = ISNULL(ce.wMthAmtNonShare, 0),
		wNonShrBalAmt = ISNULL(cb.wBalNonShare, 0) + ISNULL(ccp.wBalNonShare, 0),
		wBFExpenseAmt = ISNULL(cbe.wBFExpense, 0),
		wBFExpenseAmtAgent = ISNULL(cbea.wBFExpenseAgent, 0),
		wTelSMS = ma.wTelSMS_Exp,
		wSMS = '',
		wSMSType = ''
	FROM cteRoll cr
	FULL OUTER JOIN cteExpense ce
		ON cr.wAgentCodeIn = ce.wAgentCodeIn
			AND cr.wLocationGrp = ce.wLocationGrp
	LEFT JOIN #Agent a
		ON cr.wAgentCodeIn = a.wAgentCodeIn
			OR ce.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteDrinktoCash cdc
		ON cdc.wAgentCodeIn = a.wAgentCodeIn
			AND (
				cdc.wLocationGrp = cr.wLocationGrp
				OR cdc.wLocationGrp = ce.wLocationGrp
				)
	INNER JOIN mAgent ma
		ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteBFExpense cbe
		ON cbe.wAgentCodeIn = a.wAgentCodeIn
			AND (
				cbe.wLocationGrp = cr.wLocationGrp
				OR cbe.wLocationGrp = ce.wLocationGrp
				)
	LEFT JOIN cteBFPoint cb
		ON cb.wAgentCodeIn = a.wAgentCodeIn
			AND (
				cb.wLocationGrp = cr.wLocationGrp
				OR cb.wLocationGrp = ce.wLocationGrp
				)
	LEFT JOIN cteCurPont ccp
		ON ccp.wAgentCodeIn = a.wAgentCodeIn
			AND (
				ccp.wLocationGrp = cr.wLocationGrp
				OR ccp.wLocationGrp = ce.wLocationGrp
				)
	LEFT JOIN cteBFExpenseAgent cbea
		ON cbea.wAgentCodeIn = a.wAgentCodeIn
			AND (
				cbea.wLocationGrp = cr.wLocationGrp
				OR cbea.wLocationGrp = ce.wLocationGrp
				)

	------------------------------------------------------------------------------------------------------------------------
	--Gen 積分Detail(前月)	
	SELECT e.wAgentCodeIn,
		mc.wLocationGrp,
		mc.wLocation,
		mc.wCurrCode,
		wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
		mc.wDrinkGrp,
		wBalShare = sum((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
	INTO #ShrBalDtl_L
	FROM eBFTran e
	LEFT JOIN mSettlePeriod ms
		ON ms.wCompNo = e.wCompNo
			AND ms.wYear + ms.wMonth = e.wExpirePeriod
	LEFT JOIN #sCompPeriodDateDiff cpd
		ON cpd.wCompNo = e.wCompNo
	LEFT JOIN (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM eBFTranSettle bs
		INNER JOIN eBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		GROUP BY bs.wBFRID
		) AS s
		ON s.wBFRID = e.RowID
	INNER JOIN #Agent es
		ON es.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN mCompany mc
		ON e.wCompNo = mc.wCompNo
	WHERE e.wActionType = ''
		AND wItemGrp = 'DRINK'
		AND (e.wStatus = 'O')
		AND (e.wExpirePeriod >= @sYear + @sMonth)
		AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
	GROUP BY e.wAgentCodeIn,
		mc.wLocationGrp,
		mc.wLocation,
		mc.wCurrCode,
		e.wExpirePeriod,
		mc.wDrinkGrp,
		(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wExpirePeriod + '01'))) END)

	--select * from #ShrBalDtl;return;
	------------------------------------------------------------------------------------------------------------------------
	--Gen 共用積分Detail(本月)
	INSERT INTO #ShrBalDtl_L
	SELECT e.wAgentCodeIn,
		mc.wLocationGrp,
		mc.wLocation,
		mc.wCurrCode,
		wEndDate = (CASE WHEN mc.wDrinkGrp = 0 THEN (CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END) ELSE '2099/01/01' END),
		mc.wDrinkGrp,
		wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink + wCI_Drink))
	FROM (
		SELECT wAgentCodeIn,
			wSettleCompNo,
			wC_Drink,
			wS_Drink,
			wI_Drink,
			wCI_Drink,
			(CASE WHEN wDrinkShareExpirePeriod <> '' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) AS wDrinkExpirePeriod
		FROM eSettleTranDtl_TryRun
		WHERE (
				wDrinkShareExpirePeriod <> ''
				OR wDrinkNonShareExpirePeriod <> ''
				)
			AND wTranType = 'H'
			AND wYearMth = @sYearMth
		) AS e
	LEFT JOIN mSettlePeriod ms
		ON ms.wCompNo = e.wSettleCompNo
			AND ms.wYear + ms.wMonth = e.wDrinkExpirePeriod
	LEFT JOIN #sCompPeriodDateDiff cpd
		ON cpd.wCompNo = e.wSettleCompNo
	INNER JOIN #Agent a
		ON a.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN mCompany mc
		ON mc.wCompNo = e.wSettleCompNo
	GROUP BY e.wAgentCodeIn,
		mc.wLocationGrp,
		mc.wLocation,
		mc.wCurrCode,
		e.wDrinkExpirePeriod,
		mc.wDrinkGrp,
		(CASE WHEN ms.RowID IS NOT NULL THEN ms.wEndDate ELSE DateAdd(d, isnull(cpd.wDateDiff, 0) - 1, DateAdd(m, 1, Convert(DATETIME, e.wDrinkExpirePeriod + '01'))) END)
	HAVING (sum((e.wC_Drink + wS_Drink + wI_Drink + e.wCI_Drink)) <> 0)

	------------------------------------------------------------------------------------------------------------------------
	SELECT wAgentCodeIn = sbdl.wAgentCodeIn,
		wLocationGrp,
		wLocation,
		wCountryName = ml.wTitle,
		wCurrCode = mc2.wCName,
		wWrittenLang = LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE wWRittenLang END, 3),
		wEndDate = wEndDate,
		wDrinkGrp = wDrinkGrp,
		wBalShare = SUM(wBalShare)
	INTO #ShrBalDtl
	FROM #ShrBalDtl_L sbdl
	INNER JOIN mCurrency mc2
		ON mc2.wCurrCode = sbdl.wCurrCode
	INNER JOIN mLookup ml
		ON sbdl.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	INNER JOIN mAgent ma
		ON ma.wAgentCodeIn = sbdl.wAgentCodeIn
	GROUP BY sbdl.wAgentCodeIn,
		wLocationGrp,
		wLocation,
		ml.wTitle,
		mc2.wCName,
		LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE wWRittenLang END, 3),
		wEndDate,
		wDrinkGrp

	-- INSERT 只有在外館有做Rolling and Expense to mac01-----------------------------------------------------------------------
	INSERT INTO #sSMS (
		wAgentCodeIn,
		wAgentCode,
		wLocationGrp,
		wWrittenLang,
		wDailyRollAmt,
		wMonthlyRollAmt,
		wCMonthlyRollAmt,
		wShrTtlDailyExpenseAmt,
		wShrTtlMonthlyExpenseAmt,
		wDailyCardExpenseAmt,
		wMonthlyCardExpenseAmt,
		wShrBalAmt,
		wDrinkToCash,
		wNonShrTtlDailyExpenseAmt,
		wNonShrTtlMonthlyExpenseAmt,
		wNonShrBalAmt,
		wBFExpenseAmt,
		wBFExpenseAmtAgent,
		wTelSMS,
		wSMS,
		wSMSType
		)
	SELECT ss.wAgentCodeIN,
		ss.wAgentCode,
		'mac01',
		ss.wWrittenLang,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		ss.wTelSMS,
		'',
		''
	FROM #sSMS ss
	WHERE ss.wLocationGrp != 'mac01'
		AND ss.wAgentCodeIN NOT IN (
			SELECT ss2.wAgentCodeIN
			FROM #sSMS ss2
			WHERE ss2.wLocationGrp = 'mac01'
			)
	GROUP BY ss.wAgentCodeIN,ss.wAgentCode,ss.wWrittenLang,ss.wTelSMS
		--SELECT *
		------------------------INSERT 不是mac01的欠前消費----------------------------
		;

	WITH cteBFExpSettle
	AS (
		SELECT bs.wBFRID,
			wTotSetAmt = SUM(bs.wAmount)
		FROM eBFTranSettle bs
		INNER JOIN eBFTran m
			ON bs.wSettleRID = m.RowID
		INNER JOIN mSettlePeriod p
			ON p.wPeriodCodeIn = m.wPeriodCodeIn
		INNER JOIN dbo.mCompany cc
			ON bs.wCompNo = cc.wCompNo
		--INNER JOIN mAgentLevel mal
		--	ON mal.wAgentCodeIn = m.wAgentCodeIn
		--INNER JOIN #Agent a
		--	ON a.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE (
				wYear < @sYear
				OR (
					wYear = @sYear
					AND wMonth <= @sMonth
					)
				)
		--AND m.wExpirePeriod = ''
		GROUP BY bs.wBFRID
		),
	cteBFExpense
	AS (
		--Gen 下前總欠前消費
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			cc.wLocationGrp,
			wBFExpense = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
		FROM eBFTran e
		INNER JOIN mSettlePeriod p1
			ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN mSettlePeriod pg
			ON pg.wCompNo = e.wCompNo
				AND pg.wYear = @sYear
				AND pg.wMonth = @sMonth
		LEFT JOIN mAgentLevel AS ml
			ON e.wAgentCodeIn = ml.wAgentCodeIn
				AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn
				AND ml.wExpireYearMth = ''
		LEFT JOIN cteBFExpSettle AS s
			ON s.wBFRID = e.RowID
		INNER JOIN mCompany cc
			ON e.wCompNo = cc.wCompNo
		INNER JOIN #Agent a
			ON ml.wLvlAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN #sSMS ss
			ON ml.wLvlAgentCodeIn = ss.wAgentCodeIn
				AND cc.wLocationGrp = ss.wLocationGrp
		WHERE e.wActionType = ''
			AND wItemGrp = 'BFEXP'
			AND (
				p1.wYear < @sYear
				OR (
					p1.wYear = @sYear
					AND p1.wMonth <= @sMonth
					)
				)
			AND (
				e.wStatus = 'O'
				OR e.wLastSettleDate IS NULL
				OR e.wLastSettleDate > pg.wEndDate
				)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
			--And
			--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
			AND cc.wLocationGrp != @sLocationGrp
			AND ss.wAgentCode IS NULL
		GROUP BY ml.wLvlAgentCodeIn,
			cc.wLocationGrp
		),
	cteBFExpenseAgent
	AS (
		--Gen 欠前消費
		SELECT wAgentCodeIn = e.wAgentCodeIn,
			cc.wLocationGrp,
			wBFExpenseAgent = SUM((isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)))
		FROM eBFTran e
		INNER JOIN mSettlePeriod p1
			ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN mSettlePeriod pg
			ON pg.wCompNo = e.wCompNo
				AND pg.wYear = @sYear
				AND pg.wMonth = @sMonth
		LEFT JOIN cteBFExpSettle AS s
			ON s.wBFRID = e.RowID
		INNER JOIN mCompany cc
			ON e.wCompNo = cc.wCompNo
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN #sSMS ss
			ON a.wAgentCodeIn = ss.wAgentCodeIn
				AND cc.wLocationGrp = ss.wLocationGrp
		WHERE e.wActionType = ''
			AND wItemGrp = 'BFEXP'
			AND (
				p1.wYear < @sYear
				OR (
					p1.wYear = @sYear
					AND p1.wMonth <= @sMonth
					)
				)
			AND (
				e.wStatus = 'O'
				OR e.wLastSettleDate IS NULL
				OR e.wLastSettleDate > pg.wEndDate
				)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
			AND cc.wLocationGrp != @sLocationGrp
			AND ss.wAgentCode IS NULL
		GROUP BY e.wAgentCodeIn,
			cc.wLocationGrp
		)
	INSERT INTO #sSMS (
		wAgentCodeIn,
		wAgentCode,
		wLocationGrp,
		wWrittenLang,
		wDailyRollAmt,
		wMonthlyRollAmt,
		wCMonthlyRollAmt,
		wShrTtlDailyExpenseAmt,
		wShrTtlMonthlyExpenseAmt,
		wDailyCardExpenseAmt,
		wMonthlyCardExpenseAmt,
		wShrBalAmt,
		wDrinkToCash,
		wNonShrTtlDailyExpenseAmt,
		wNonShrTtlMonthlyExpenseAmt,
		wNonShrBalAmt,
		wBFExpenseAmt,
		wBFExpenseAmtAgent,
		wTelSMS,
		wSMS,
		wSMSType
		)
	SELECT ISNULL(cr.wAgentCodeIn, ce.wAgentCodeIn),
		'',
		ISNULL(cr.wLocationGrp, ce.wLocationGrp),
		LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE wWRittenLang END, 3),
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		cr.wBFExpense,
		ce.wBFExpenseAgent,
		'',
		'',
		''
	FROM cteBFExpense cr
	FULL OUTER JOIN cteBFExpenseAgent ce
		ON cr.wAgentCodeIn = ce.wAgentCodeIn
			AND cr.wLocationGrp = ce.wLocationGrp
	INNER JOIN mAgent ma
		ON ma.wAgentCodeIn = cr.wAgentCodeIn
			OR ma.wAgentCodeIn = ce.wAgentCodeIn


	UPDATE #sSMS SET wOrgShrBalAmt = wShrBalAmt ,wOrgNonShrBalAmt = wNonShrBalAmt
	UPDATE #sSMS SET wShrBalAmt = wShrBalAmt - wShrTtlMonthlyExpenseAmt -  (wMonthlyCardExpenseAmt * 1.25) WHERE (wShrTtlMonthlyExpenseAmt +  (wMonthlyCardExpenseAmt * 1.25) > 0)
	UPDATE #sSMS SET wNonShrBalAmt = wNonShrBalAmt - wNonShrTtlMonthlyExpenseAmt WHERE wNonShrTtlMonthlyExpenseAmt > 0
	UPDATE #sSMS SET wShrBalAmt =  CASE WHEN wShrBalAmt + wNonShrBalAmt < 0 	THEN 0 ELSE  wShrBalAmt + wNonShrBalAmt END	,	
					wNonShrBalAmt =  CASE WHEN wShrBalAmt + wNonShrBalAmt < 0 	THEN wShrBalAmt + wNonShrBalAmt ELSE  0 END		
	WHERE wShrBalAmt > 0 AND wNonShrBalAmt < 0

	UPDATE #sSMS SET wDebetShareExpense = 	wOrgShrBalAmt - wShrBalAmt	,	wDebetNonShareExpense = wOrgNonShrBalAmt - 	wNonShrBalAmt
	 
	DELETE tmp FROM #ShrBalDtl tmp INNER JOIN 
	(SELECT wAgentCodeIn,wLocationGrp FROM #sSMS WHERE wShrBalAmt <= 0  GROUP BY wAgentCodeIn,wLocationGrp)
	sms ON tmp.wAgentCodeIn  = sms.wAgentCodeIn AND tmp.wDrinkGrp = 0 AND tmp.wLocationGrp =  sms.wLocationGrp

	DELETE tmp FROM #ShrBalDtl tmp INNER JOIN 
	(SELECT wAgentCodeIn,wLocationGrp FROM #sSMS WHERE wNonShrBalAmt <= 0  GROUP BY wAgentCodeIn,wLocationGrp)
	sms ON tmp.wAgentCodeIn  = sms.wAgentCodeIn AND tmp.wDrinkGrp = 1 AND tmp.wLocationGrp =  sms.wLocationGrp


	DECLARE @slDrinkGrp INT,@slLocationGrp NVARCHAR(15),@slAgentCodeIn VARCHAR(20),@slEndDate DATETIME,@slBalShare DECIMAL(18,4)
	DECLARE @sBalAmt  DECIMAL(18,4)
	DECLARE gexp_cursor CURSOR FOR
		
		SELECT b.wDrinkGrp, b.wLocationGrp, b.wAgentCodeIn, wEndDate,wBalShare
			From #ShrBalDtl b 
			ORDER BY b.wDrinkGrp, b.wLocationGrp, b.wAgentCodeIn, wEndDate,wBalShare
	OPEN gexp_cursor;
	FETCH NEXT FROM gexp_cursor INTO  @slDrinkGrp ,@slLocationGrp ,@slAgentCodeIn ,@slEndDate ,@slBalShare 
	WHILE @@FETCH_STATUS = 0
	BEGIN
		IF @slDrinkGrp = 0  BEGIN
			SET @sBalAmt = (SELECT wDebetShareExpense  FROM #sSMS WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn  )
		END
		ELSE BEGIN 
			SET @sBalAmt = (SELECT wDebetNonShareExpense  FROM #sSMS WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn  )
		END

		IF @sBalAmt > 0 BEGIN
			IF @slBalShare - @sBalAmt < 0  BEGIN
				UPDATE #ShrBalDtl SET wBalShare = 0 WHERE 
					wDrinkGrp  = @slDrinkGrp  AND wLocationGrp  = @slLocationGrp  AND wAgentCodeIn  = @slAgentCodeIn  AND wEndDate  = @slEndDate
				IF @slDrinkGrp  = 0  BEGIN
					UPDATE #sSMS SET wDebetShareExpense = (@slBalShare - @sBalAmt) * -1 WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn
				END 
				ELSE BEGIN 
					UPDATE #sSMS SET wDebetNonShareExpense = (@slBalShare - @sBalAmt) * -1 WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn
				END 
			END

			IF @slBalShare - @sBalAmt >= 0  BEGIN
				UPDATE #ShrBalDtl SET wBalShare = @slBalShare - @sBalAmt WHERE 
					wDrinkGrp  = @slDrinkGrp  AND wLocationGrp  = @slLocationGrp  AND wAgentCodeIn  = @slAgentCodeIn  AND wEndDate  = @slEndDate
				IF @slDrinkGrp  = 0  BEGIN
					UPDATE #sSMS SET wDebetShareExpense = 0 WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn
				END 
				ELSE BEGIN 
					UPDATE #sSMS SET wDebetNonShareExpense = 0 * -1 WHERE wLocationGrp = @slLocationGrp AND wAgentCodeIn  = @slAgentCodeIn
				END 
			END
		END

		------
		FETCH NEXT FROM gexp_cursor INTO  @slDrinkGrp ,@slLocationGrp ,@slAgentCodeIn ,@slEndDate ,@slBalShare 
	END;
	CLOSE gexp_cursor;
	DEALLOCATE gexp_cursor;

	DELETE FROM  #ShrBalDtl  WHERE  wBalShare = 0 

	----Update SMS Format------------------------------------------------------------------------------------------
	--GEN 每日集團消費SMS
	UPDATE sms
	SET sms.wSMS = ms.wMessage,
		sms.wSMSType = 'SMS_EXPDAILY'
	FROM #sSMS sms
	LEFT JOIN
		--Get 股本
		(
		SELECT wAgentCodeIn,
			wCapitalAmt = SUM(wCapitalAmt)
		FROM eCreditTran ec
		INNER JOIN mCompany mc
			ON ec.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @sLocationGrp
		WHERE ec.wStatus = 'O'
		GROUP BY wAgentCodeIn
		) mab1
		ON mab1.wAgentCodeIn = sms.wAgentCodeIn
	INNER JOIN dbo.mSMSLanguage ms
		ON sms.wWrittenLang = ms.wLangCode
	WHERE ISNULL(wSMS, '') = ''
		AND ISNULL(mab1.wCapitalAmt, 0) = 0
		AND sms.wLocationGrp = @sLocationGrp
		AND ms.wItemCode = 'SMS_EXPDAILY'

	--GEN 每日集團轉碼SMS
	UPDATE sms
	SET wSMS = ms.wMessage,
		wSMSType = 'SMS_EXPDAILY_SH'
	FROM #sSMS sms
	LEFT JOIN
		--Get 股本
		(
		SELECT wAgentCodeIn,
			wCapitalAmt = SUM(wCapitalAmt)
		FROM eCreditTran ec
		INNER JOIN mCompany mc
			ON ec.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @sLocationGrp
		WHERE ec.wStatus = 'O'
		GROUP BY wAgentCodeIn
		) mab1
		ON mab1.wAgentCodeIn = sms.wAgentCodeIn
	INNER JOIN dbo.mSMSLanguage ms
		ON sms.wWrittenLang = ms.wLangCode
	WHERE ISNULL(wSMS, '') = ''
		AND ISNULL(mab1.wCapitalAmt, 0) != 0
		AND sms.wLocationGrp = @sLocationGrp
		AND ms.wItemCode = 'SMS_EXPDAILY_SH'

	DECLARE @sGroupName NVARCHAR(3000)

	SELECT @sGroupName = wValue
	FROM dbo.mSysTable mst
	WHERE mst.wItemCode = 'COMPANY_GROUP'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wCompGroup>', @sGroupName)
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	--Update Data to SMS------------------------------
	--Thomas
	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDate>', CONVERT(VARCHAR, MONTH(@sDate)) + N'月' + CONVERT(VARCHAR, DAY(@sDate)) + N'日')
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wCMonthlyRollAmt = sms2.wCMonthlyRollAmt
	FROM #sSMS sms
	INNER JOIN (
		SELECT wAgentCodeIn,
			wCMonthlyRollAmt = SUM(wCMonthlyRollAmt)
		FROM #sSMS
		GROUP BY wAgentCodeIn
		) AS sms2
		ON sms.wAgentCodeIn = sms2.wAgentCodeIn
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wtagetRolling>', CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) < 100000000 THEN 1 ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 100000000
							AND ISNULL(sms.wCMonthlyRollAmt, 0) < 500000000 THEN 5 ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 500000000
									AND ISNULL(sms.wCMonthlyRollAmt, 0) < 1000000000 THEN 10 ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 1000000000
											AND ISNULL(sms.wCMonthlyRollAmt, 0) < 1500000000 THEN 15 ELSE 20 END END END END)
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wtargetName>', CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) < 100000000 THEN ms3.wMessage ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 100000000
							AND ISNULL(sms.wCMonthlyRollAmt, 0) < 500000000 THEN ms4.wMessage ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 500000000
									AND ISNULL(sms.wCMonthlyRollAmt, 0) < 1000000000 THEN ms5.wMessage ELSE CASE WHEN ISNULL(sms.wCMonthlyRollAmt, 0) >= 1000000000
											AND ISNULL(sms.wCMonthlyRollAmt, 0) < 1500000000 THEN ms6.wMessage ELSE ms7.wMessage END END END END)
	FROM #sSMS sms
	INNER JOIN mSMSLanguage ms3
		ON sms.wWrittenLang = ms3.wLangCode
	INNER JOIN mSMSLanguage ms4
		ON sms.wWrittenLang = ms4.wLangCode
	INNER JOIN mSMSLanguage ms5
		ON sms.wWrittenLang = ms5.wLangCode
	INNER JOIN mSMSLanguage ms6
		ON sms.wWrittenLang = ms6.wLangCode
	INNER JOIN mSMSLanguage ms7
		ON sms.wWrittenLang = ms7.wLangCode
	WHERE sms.wLocationGrp = @sLocationGrp
		AND ms3.wItemCode = 'vAccountType3'
		AND ms4.wItemCode = 'vAccountType4'
		AND ms5.wItemCode = 'vAccountType5'
		AND ms6.wItemCode = 'vAccountType6'
		AND ms7.wItemCode = 'vAccountType7'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDate>', CONVERT(VARCHAR, MONTH(@sDate)) + N'月' + CONVERT(VARCHAR, DAY(@sDate)) + N'日')
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wAgentCode>', sms.wAgentCode)
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDailyRolling>', CASE WHEN ISNULL(sms.wDailyRollAmt, 0) >= (@sBase * 10000) THEN CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wDailyRollAmt, 0) / (@sBase * 10000), '#,##0.####')) ELSE CONVERT(VARCHAR, FORMAT(ISNULL(sms.wDailyRollAmt, 0) / @sBase, '#,##0.####')) END)
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMthRolling>', CASE WHEN ISNULL(sms.wMonthlyRollAmt, 0) >= (@sBase * 10000) THEN CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wMonthlyRollAmt, 0) / (@sBase * 10000), '#,##0.####')) ELSE CONVERT(VARCHAR, FORMAT(ISNULL(sms.wMonthlyRollAmt, 0) / @sBase, '#,##0.####')) END)
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMonthlyUnit>', CASE WHEN ISNULL(sms.wMonthlyRollAmt, 0) >= (@sBase * 10000) THEN ms2.wMessage ELSE ms.wMessage END)
	FROM #sSMS sms
	INNER JOIN mSMSLanguage ms
		ON ms.wLangCode = 'HKG'
	INNER JOIN mSMSLanguage ms2
		ON ms2.wLangCode = 'HKG'
	WHERE sms.wLocationGrp = @sLocationGrp
		AND ms.wItemCode = 'txtTenK'
		AND ms2.wItemCode = 'txtOneHundM'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDailyRollingUnit>', CASE WHEN ISNULL(sms.wDailyRollAmt, 0) >= (@sBase * 10000) THEN ms2.wMessage ELSE ms.wMessage END)
	FROM #sSMS sms
	INNER JOIN mSMSLanguage ms
		ON ms.wLangCode = 'HKG'
	INNER JOIN mSMSLanguage ms2
		ON ms2.wLangCode = 'HKG'
	WHERE sms.wLocationGrp = @sLocationGrp
		AND ms.wItemCode = 'txtTenK'
		AND ms2.wItemCode = 'txtOneHundM'

	--UPDATE sms
	--SET sms.wSMS = REPLACE(wSMS, '<wMthRolling>', CASE WHEN sms.wSMSType = 'SMS_EXPDAILY' THEN CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wMonthlyRollAmt, 0) / @sBase, '#,##0.####')) ELSE CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wMonthlyRollAmt, 0) / (@sBase * 10000), '#,##0.####')) END)
	--FROM #sSMS sms
	--WHERE sms.wLocationGrp = @sLocationGrp
	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wShare>', CONVERT(VARCHAR, FORMAT(ISNULL(mab1.wCapitalAmt, 0) / (@sBase * 1000), '#,##0.')))
	FROM #sSMS sms
	LEFT JOIN
		--Get 股本
		(
		SELECT wAgentCodeIn,
			wCapitalAmt = SUM(wCapitalAmt)
		FROM eCreditTran ec
		INNER JOIN mCompany mc
			ON ec.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @sLocationGrp
		WHERE ec.wStatus = 'O'
		GROUP BY wAgentCodeIn
		) mab1
		ON mab1.wAgentCodeIn = sms.wAgentCodeIn
	WHERE sms.wLocationGrp = @sLocationGrp
		AND sms.wSMSType = 'SMS_EXPDAILY_SH'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMultiple>', (CASE WHEN ROUND(ISNULL(mab1.wCapitalAmt, 0) / (@sBase * 1000), 0, 1) = 0 THEN '0' ELSE CONVERT(VARCHAR, FORMAT((ROUND(ISNULL(sms.wMonthlyRollAmt, 0) / (@sBase * 1000), 0, 1)) / (ROUND(ISNULL(mab1.wCapitalAmt, 0) / (@sBase * 1000), 0, 1)), '#,##0.#')) END))
	FROM #sSMS sms
	LEFT JOIN
		--Get 股本
		(
		SELECT wAgentCodeIn,
			wCapitalAmt = SUM(wCapitalAmt)
		FROM eCreditTran ec
		INNER JOIN mCompany mc
			ON ec.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @sLocationGrp
		WHERE ec.wStatus = 'O'
		GROUP BY wAgentCodeIn
		) mab1
		ON mab1.wAgentCodeIn = sms.wAgentCodeIn
	WHERE sms.wLocationGrp = @sLocationGrp
		AND sms.wSMSType = 'SMS_EXPDAILY_SH'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDailyCardExpense>', CONVERT(VARCHAR, FORMAT(sms.wDailyCardExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<DailyShareExpense>', CONVERT(VARCHAR, FORMAT(sms.wShrTtlDailyExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDailyNonShareExpense>', CONVERT(VARCHAR, FORMAT(sms.wNonShrTtlDailyExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMthShareExpense>', CONVERT(VARCHAR, FORMAT(sms.wShrTtlMonthlyExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMthNonShareExpense>', CONVERT(VARCHAR, FORMAT(sms.wNonShrTtlMonthlyExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wMthCardExpense>', CONVERT(VARCHAR, FORMAT(sms.wMonthlyCardExpenseAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wSharePoint>', CONVERT(VARCHAR, FORMAT(sms.wShrBalAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wNonSharePoint>', CONVERT(VARCHAR, FORMAT(sms.wNonShrBalAmt, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wDrinkCash>', CONVERT(VARCHAR, FORMAT(sms.wDrinkToCash, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<wBFAmountAgent>', CONVERT(VARCHAR, FORMAT(sms.wBFExpenseAmtAgent, '#,##0.####')))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp
		--包下線Agent
		;

	SELECT wAgentCodeIn = wLvlAgentCodeIn
	INTO #DLAgent
	FROM mAgentLevel
	WHERE wExpireYearMth = ''
		AND wLvlAgentCodeIn != wAgentCodeIn
	GROUP BY wLvlAgentCodeIn

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<TagBFAmount>', ms.wMessage + CONVERT(VARCHAR, FORMAT(sms.wBFExpenseAmt, '#,##0.####')) + N'元')
	FROM #sSMS sms
	INNER JOIN #DLAgent da
		ON sms.wAgentCodeIn = da.wAgentCodeIn
	INNER JOIN mSMSLanguage ms
		ON ms.wLangCode = sms.wWrittenLang
	WHERE sms.wLocationGrp = @sLocationGrp
		AND ms.wItemCode = 'txtDLBFExpense'

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<TagBFAmount>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<TagOtherLocationBF>', (
				SELECT '<' + Bl2.wLocationGrp + 'BFAmountAgent>' + '<' + Bl2.wLocationGrp + 'BFAmount>'
				FROM #sSMS Bl2
				WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
					AND Bl2.wLocationGrp != @sLocationGrp
					AND (
						Bl2.wBFExpenseAmt != 0
						OR Bl2.wBFExpenseAmtAgent != 0
						)
				GROUP BY Bl2.wLocationGrp
				ORDER BY Bl2.wLocationGrp
				FOR XML PATH('')
				))
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp
		AND sms.wAgentCodeIn IN (
			SELECT ss.wAgentCodeIn
			FROM #sSMS ss
			WHERE ss.wLocationGrp != @sLocationGrp
				AND (
					ss.wBFExpenseAmt != 0
					OR ss.wBFExpenseAmtAgent != 0
					)
			)

	UPDATE sms
	SET sms.wSMS = REPLACE(wSMS, '<TagOtherLocationBF>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms
	WHERE sms.wLocationGrp = @sLocationGrp;

	DECLARE @LocationGrp NVARCHAR(15)

	DECLARE LoopLocationGrp CURSOR
	FOR
	SELECT wLocationGrp
	FROM #sSMS ss
	WHERE wLocationGrp != @sLocationGrp
	ORDER BY wLocationGrp

	OPEN LoopLocationGrp

	FETCH NEXT
	FROM LoopLocationGrp
	INTO @LocationGrp

	WHILE @@FETCH_STATUS = 0
	BEGIN
		WITH cteBFAmountAgent
		AS (
			--Gen 當月有積分消費或咭的Agent
			SELECT ss.wAgentCodeIn,
				ss.wLocationGrp,
				ss.wWrittenLang,
				wCountryName = ml.wTitle,
				wCurrCode = mc2.wCName,
				wBFExpenseAmtAgent = SUM(isnull(wBFExpenseAmtAgent, 0))
			FROM #sSMS ss
			INNER JOIN (
				SELECT mc.wLocationGrp,
					mc.wLocation,
					mc.wCurrCode
				FROM dbo.mCompany mc
				GROUP BY mc.wLocationGrp,
					mc.wLocation,
					mc.wCurrCode
				) mc
				ON ss.wLocationGrp = mc.wLocationGrp
			INNER JOIN mCurrency mc2
				ON mc2.wCurrCode = mc.wCurrCode
			INNER JOIN mLookup ml
				ON mc.wLocation = ml.wCode
					AND ml.wType = 'COUNTRY'
			WHERE ss.wLocationGrp = @LocationGrp
			GROUP BY ss.wAgentCodeIn,
				ss.wLocationGrp,
				wWrittenLang,
				ml.wTitle,
				mc2.wCName
			HAVING SUM(isnull(wBFExpenseAmtAgent, 0)) != 0
			)
		UPDATE sms
		SET wSMS = REPLACE(wSMS, '&lt;' + cba.wLocationGrp + 'BFAmountAgent&gt;', REPLACE((
						SELECT Bl2.wCountryName + ms.wMessage + Bl2.wCurrCode + CONVERT(VARCHAR, FORMAT(Bl2.wBFExpenseAmtAgent, '#,##0.####')) + N'元 \n'
						FROM cteBFAmountAgent Bl2
						INNER JOIN dbo.mSMSLanguage ms
							ON bl2.wWrittenLang = ms.wLangCode
						WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
							AND ms.wItemCode = 'txtBFExpense'
						GROUP BY Bl2.wLocationGrp,
							wCountryName,
							wMessage,
							Bl2.wCurrCode,
							bl2.wBFExpenseAmtAgent
						ORDER BY Bl2.wLocationGrp,
							wCountryName,
							wMessage,
							Bl2.wCurrCode,
							bl2.wBFExpenseAmtAgent
						FOR XML PATH('')
						), '\n', CHAR(13) + CHAR(10)))
		FROM #sSMS sms
		INNER JOIN cteBFAmountAgent cba
			ON cba.wAgentCodeIn = sms.wAgentCodeIn
		WHERE sms.wLocationGrp = @sLocationGrp;

		WITH cteBFAmount
		AS (
			--Gen 當月有積分消費或咭的Agent
			SELECT ss.wAgentCodeIn,
				mc.wLocationGrp,
				ss.wWrittenLang,
				wCountryName = ml.wTitle,
				wCurrCode = mc2.wCName,
				wBFExpenseAmt = SUM(isnull(wBFExpenseAmt, 0))
			FROM #sSMS ss
			INNER JOIN (
				SELECT mc.wLocationGrp,
					mc.wLocation,
					mc.wCurrCode
				FROM dbo.mCompany mc
				GROUP BY mc.wLocationGrp,
					mc.wLocation,
					mc.wCurrCode
				) mc
				ON ss.wLocationGrp = mc.wLocationGrp
			INNER JOIN mCurrency mc2
				ON mc2.wCurrCode = mc.wCurrCode
			INNER JOIN mLookup ml
				ON mc.wLocation = ml.wCode
					AND ml.wType = 'COUNTRY'
			WHERE ss.wLocationGrp = @LocationGrp
			GROUP BY ss.wAgentCodeIn,
				mc.wLocationGrp,
				wWrittenLang,
				ml.wTitle,
				mc2.wCName
			HAVING SUM(isnull(wBFExpenseAmt, 0)) != 0
			)
		UPDATE sms
		SET wSMS = REPLACE(wSMS, '&lt;' + cba.wLocationGrp + 'BFAmount&gt;', REPLACE((
						SELECT Bl2.wCountryName + ms.wMessage + Bl2.wCurrCode + ' ' + CONVERT(VARCHAR, FORMAT(Bl2.wBFExpenseAmt, '#,##0.####')) + N'元 \n'
						FROM cteBFAmount Bl2
						INNER JOIN dbo.mSMSLanguage ms
							ON bl2.wWrittenLang = ms.wLangCode
						WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
							AND ms.wItemCode = 'txtDLBFExpense'
						GROUP BY Bl2.wLocationGrp,
							Bl2.wCountryName,
							ms.wMessage,
							Bl2.wCurrCode,
							Bl2.wBFExpenseAmt
						ORDER BY Bl2.wLocationGrp,
							Bl2.wCountryName,
							ms.wMessage,
							Bl2.wCurrCode,
							Bl2.wBFExpenseAmt
						FOR XML PATH('')
						), '\n', CHAR(13) + CHAR(10)))
		FROM #sSMS sms
		INNER JOIN cteBFAmount cba
			ON cba.wAgentCodeIn = sms.wAgentCodeIn
		WHERE sms.wLocationGrp = @sLocationGrp

		UPDATE sms
		SET sms.wSMS = REPLACE(sms.wSMS, '&lt;' + @LocationGrp + 'BFAmountAgent&gt;', '')
		FROM #sSMS sms

		UPDATE sms
		SET sms.wSMS = REPLACE(sms.wSMS, '&lt;' + @LocationGrp + 'BFAmount&gt;', '')
		FROM #sSMS sms

		FETCH NEXT
		FROM LoopLocationGrp
		INTO @LocationGrp
	END

	CLOSE LoopLocationGrp;

	DEALLOCATE LoopLocationGrp;
		-------------------------------------------------------------------------------------------------------
		--Update 海外累積總溑費
		;

	WITH cteExpense
	AS (
		--Gen 當月有積分消費或咭的Agent
		SELECT ss.wAgentCodeIn,
			ss.wLocationGrp,
			ss.wWrittenLang,
			wCountryName = ml.wTitle,
			wCurrCode = mc2.wCName,
			wShrTtlMonthlyExpenseAmt = SUM(isnull(wShrTtlMonthlyExpenseAmt, 0))
		FROM #sSMS ss
		INNER JOIN (
			SELECT mc.wLocationGrp,
				mc.wLocation,
				mc.wCurrCode
			FROM dbo.mCompany mc
			GROUP BY mc.wLocationGrp,
				mc.wLocation,
				mc.wCurrCode
			) mc
			ON ss.wLocationGrp = mc.wLocationGrp
		INNER JOIN mCurrency mc2
			ON mc2.wCurrCode = mc.wCurrCode
		INNER JOIN mLookup ml
			ON mc.wLocation = ml.wCode
				AND ml.wType = 'COUNTRY'
		WHERE ss.wLocationGrp != @sLocationGrp
		GROUP BY ss.wAgentCodeIn,
			ss.wLocationGrp,
			wWrittenLang,
			ml.wTitle,
			mc2.wCName
		HAVING SUM(isnull(wShrTtlMonthlyExpenseAmt, 0)) != 0
		)
	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<wExpense>', REPLACE((
					SELECT wCountryName + ms.wMessage + wCurrCode + ' ' + CONVERT(VARCHAR, FORMAT(wShrTtlMonthlyExpenseAmt, '#,##0.####')) + N'元\n'
					FROM cteExpense Bl2
					INNER JOIN mSMSLanguage ms
						ON bl2.wWrittenLang = ms.wLangCode
					WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
						AND ms.wItemCode = 'txtTtlExpense'
					GROUP BY Bl2.wLocationGrp,
						wCountryName,
						wCurrCode,
						ms.wMessage,
						wShrTtlMonthlyExpenseAmt
					ORDER BY Bl2.wLocationGrp,
						wCountryName,
						wCurrCode,
						ms.wMessage,
						wShrTtlMonthlyExpenseAmt
					FOR XML PATH('')
					), '\n', CHAR(13) + CHAR(10)))
	FROM #sSMS sms
	INNER JOIN (
		SELECT wAgentCodeIn
		FROM cteExpense
		GROUP BY wAgentCodeIn
		) ce
		ON ce.wAgentCodeIn = sms.wAgentCodeIn
	WHERE sms.wLocationGrp = @sLocationGrp
		------------------------------------------------------------------------------------------------------------------------
		--Update 海外累積積分及結餘
	;

	WITH cteDrinkFood
	AS (
		--Gen 海外前月結積分結餘
		SELECT e.wAgentCodeIn,
			e.wCompNo,
			wBalShare = sum(isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0))
		FROM eBFTran e
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN mCompany mc
			ON mc.wCompNo = e.wCompNo
				AND mc.wLocationGrp != @sLocationGrp
		LEFT JOIN (
			SELECT bs.wBFRID,
				wTotSetAmt = SUM(bs.wAmount)
			FROM eBFTranSettle bs
			INNER JOIN eBFTran m
				ON bs.wSettleRID = m.RowID
			GROUP BY bs.wBFRID
			) AS s
			ON s.wBFRID = e.RowID
		WHERE e.wActionType = ''
			AND wItemGrp = 'DRINK'
			--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
			AND (e.wStatus = 'O')
			AND (e.wExpirePeriod >= @sYear + @sMonth)
			AND (isnull(e.wInAmt, 0) - isnull(s.wTotSetAmt, 0)) <> 0
		GROUP BY e.wAgentCodeIn,
			e.wCompNo
		),
	cteCurDrink
	AS (
		SELECT e.wAgentCodeIn,
			e.wCompNo,
			wBalShare = sum(e.wC_Drink + wS_Drink + wI_Drink + wCI_Drink)
		FROM eSettleTran_TryRun e
		INNER JOIN #Agent a
			ON e.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN mCompany mc
			ON mc.wCompNo = e.wCompNo
				AND mc.wLocationGrp != @sLocationGrp
		WHERE e.wStatus = 'O'
			AND (
				wYearMth = @sYear + @sMonth
				OR (
					@sISMthEnd = 'N'
					AND e.wYearMth = @sCutYear + @sCutMonth
					)
				)
		GROUP BY e.wAgentCodeIn,
			e.wCompNo
		),
	cteSumDrinkDtl
	AS (
		SELECT wAgentCodeIn = ISNULL(cdf.wAgentCodeIn, ccd.wAgentCodeIn),
			wCompNo = ISNULL(cdf.wCompNo, ccd.wCompNo),
			wShrBalAmt = SUM(ISNULL(cdf.wBalShare, 0) + ISNULL(ccd.wBalShare, 0))
		FROM cteDrinkFood cdf
		FULL OUTER JOIN cteCurDrink ccd
			ON cdf.wAgentCodeIn = ccd.wAgentCodeIn
		GROUP BY ISNULL(cdf.wAgentCodeIn, ccd.wAgentCodeIn),
			ISNULL(cdf.wCompNo, ccd.wCompNo)
		),
	cteSumDrinkD
	AS (
		SELECT sdd.wAgentCodeIn,
			wLocationGrp,
			mc.wCurrCode,
			wCountryName = ml.wTitle,
			wWrittenLang = LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE ma.wWrittenLang END, 3),
			wShrBalAmt = SUM(wShrBalAmt)
		FROM cteSumDrinkDtl sdd
		INNER JOIN mCompany mc
			ON sdd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sdd.wAgentCodeIn
		INNER JOIN mLookUp ml
			ON mc.wLocation = ml.wCode
				AND ml.wType = 'COUNTRY'
		GROUP BY sdd.wAgentCodeIn,
			wLocationGrp,
			mc.wCurrCode,
			ml.wTitle,
			LEFT(CASE WHEN ISNULL(wWrittenLang, '') = '' THEN 'HKG' ELSE wWRittenLang END, 3)
		),
		cteSumDrink AS (
		SELECT sdd.wAgentCodeIn,
			sdd.wLocationGrp,
			sdd.wCurrCode,
			sdd.wCountryName,
			sdd.wWrittenLang,
			wShrBalAmt = ISNULL(sms.wShrBalAmt,sdd.wShrBalAmt)
		FROM cteSumDrinkD sdd
		LEFT JOIN #sSMS sms ON sdd.wAgentCodeIn = sms.wAgentCodeIn AND sdd.wLocationGrp = sms.wLocationGrp
		)
	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<wPoint>', REPLACE((
					SELECT wCountryName + ms.wMessage + ' ' + ms2.wMessage + ' '+ CONVERT(VARCHAR, FORMAT(wShrBalAmt, '#,##0.####')) + N'分\n' + '<' + wLocationGrp + '_Dtl>'
					FROM cteSumDrink Bl2
					INNER JOIN mSMSLanguage ms
						ON Bl2.wWrittenLang = ms.wLangCode
					INNER JOIN dbo.mSMSLanguage ms2 ON ms2.wLangCode = 'HKG'  AND ms2.wItemCode = Bl2.wCurrCode
					WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
						AND ms.wItemCode = 'txtSumExpense'
					GROUP BY Bl2.wLocationGrp,
						wCountryName,
						ms.wMessage,
						ms2.wMessage,
						wShrBalAmt
					ORDER BY Bl2.wLocationGrp,
						wCountryName,
						ms.wMessage,
						ms2.wMessage,
						wShrBalAmt
					FOR XML PATH('')
					), '\n', CHAR(13) + CHAR(10)))
	FROM #sSMS sms
	INNER JOIN (
		SELECT wAgentCodeIn
		FROM cteSumDrink
		WHERE wShrBalAmt != 0
		GROUP BY wAgentCodeIn
		) ce
		ON ce.wAgentCodeIn = sms.wAgentCodeIn
	WHERE sms.wLocationGrp = @sLocationGrp


	SET @LocationGrp = ''

	DECLARE LoopLocationGrp CURSOR
	FOR
	SELECT wLocationGrp
	FROM #ShrBalDtl
	WHERE wLocationGrp != @sLocationGrp
	ORDER BY wLocationGrp

	OPEN LoopLocationGrp

	FETCH NEXT
	FROM LoopLocationGrp
	INTO @LocationGrp

	WHILE @@FETCH_STATUS = 0
	BEGIN
		UPDATE sms
		SET sms.wSMS = REPLACE(sms.wSMS, '&lt;' + sbd.wLocationGrp + '_Dtl&gt;', REPLACE((
						SELECT Bl2.wCountryName + ms.wMessage + CONVERT(VARCHAR, FORMAT(wBalShare, '#,##0.####')) + N'分 於 ' + CONVERT(VARCHAR, (YEAR(wEndDate))) + N'年' + CONVERT(VARCHAR, (MONTH(wEndDate))) + N'月' + CONVERT(VARCHAR, (DAY(wEndDate))) + N'日 \n'
						FROM #ShrBalDtl Bl2
						INNER JOIN mSMSLanguage ms
							ON Bl2.wWrittenLang = ms.wLangCode
						WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
							AND Bl2.wLocationGrp != @sLocationGrp
							AND ms.wItemCode = 'txtOtherExpenseExpire'
							AND sbd.wLocationGrp = Bl2.wLocationGrp
						GROUP BY Bl2.wLocationGrp,
							wCountryName,
							wEndDate,
							wMessage,
							wBalShare
						ORDER BY Bl2.wLocationGrp,
							wCountryName,
							wEndDate,
							wMessage,
							wBalShare
						FOR XML PATH('')
						), '\n', CHAR(13) + CHAR(10)))
		FROM #sSMS sms
		INNER JOIN #ShrBalDtl sbd
			ON sms.wAgentCodeIn = sbd.wAgentCodeIn
		WHERE sbd.wLocationGrp = @LocationGrp
			AND sms.wLocationGrp = @sLocationGrp

		FETCH NEXT
		FROM LoopLocationGrp
		INTO @LocationGrp
	END

	CLOSE LoopLocationGrp;

	DEALLOCATE LoopLocationGrp;

	-------------------------
	--Update 共通積分Detail
	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<SharePointDetail>', REPLACE((
					SELECT ms.wMessage + CONVERT(VARCHAR, FORMAT(wBalShare, '#,##0.####')) + N'分 於 ' + CONVERT(VARCHAR, (YEAR(wEndDate))) + N'年' + CONVERT(VARCHAR, (MONTH(wEndDate))) + N'月' + CONVERT(VARCHAR, (DAY(wEndDate))) + N'日 \n'
					FROM #ShrBalDtl Bl2
					INNER JOIN mSMSLanguage ms
						ON Bl2.wWrittenLang = ms.wLangCode
					WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
						AND Bl2.wDrinkGrp = 0
						AND Bl2.wLocationGrp = @sLocationGrp
						AND ms.wItemCode = 'txtShareExpenseExpire'
					GROUP BY wEndDate,
						ms.wMessage,
						wBalShare
					ORDER BY wEndDate,
						ms.wMessage,
						wBalShare
					FOR XML PATH('')
					), '\n', CHAR(13) + CHAR(10)))
	FROM #sSMS sms
	INNER JOIN #ShrBalDtl sbd
		ON sms.wAgentCodeIn = sbd.wAgentCodeIn
			AND sbd.wDrinkGrp = 0
	WHERE sbd.wLocationGrp = @sLocationGrp

	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<SharePointDetail>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms

	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<NonShareDrinkFoodDetail>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms

	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<wPoint>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms

	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<ShareDrinkFoodDetail>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms

	UPDATE sms
	SET wSMS = REPLACE(wSMS, '<wExpense>' + CHAR(13) + CHAR(10), '')
	FROM #sSMS sms

	

	DECLARE LoopLocationGrp CURSOR
	FOR
	SELECT wLocationGrp
	FROM dbo.mCompany
	GROUP BY wLocationGrp

	OPEN LoopLocationGrp

	FETCH NEXT
	FROM LoopLocationGrp
	INTO @LocationGrp

	WHILE @@FETCH_STATUS = 0
	BEGIN
		UPDATE sms
		SET sms.wSMS = REPLACE(sms.wSMS, '&lt;' + @LocationGrp + '_Dtl&gt;','')
		FROM #sSMS sms
		WHERE  sms.wLocationGrp = @sLocationGrp

		FETCH NEXT
		FROM LoopLocationGrp
		INTO @LocationGrp
	END

	CLOSE LoopLocationGrp;

	DEALLOCATE LoopLocationGrp;



	UPDATE sms
	SET wSMS = REPLACE(wSMS, CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10), CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10))
	FROM #sSMS sms




	--SELECT * FROM #sSMS WHERE  ISNULL(wSMS,'') !='' AND #sSMS.wLocationGrp = @sLocationGrp
	--return;
	------------------------------------------------------------------------------------------------------------------------
	----SEND SMS
	--/* remark for test
BEGIN TRY
	BEGIN TRAN
	--SELECT * FROM #sSMS
	DECLARE @sUpdateCount AS INT,
		@sCTRowNo AS BIGINT
	DECLARE @sSendDate AS DATETIME = GETDATE();
	DECLARE @sBatchNo AS NVARCHAR(20) = FORMAT(@sSendDate, 'yyyyMMddHHmmssfff')

	SELECT @sUpdateCount = COUNT(*)
	FROM #sSMS
	WHERE ISNULL(wSMS, '') != ''
		AND wLocationGrp = @sLocationGrp

	EXEC dbo.spaGetRowID 10,
		'eSMS',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
		-------------------
		;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY wAgentCodeIn
				) AS wRecNum,
			*
		FROM #sSMS
		WHERE ISNULL(wSMS, '') != ''
			AND wLocationGrp = @sLocationGrp
		)
	--Insert eSMS
	INSERT INTO eSMS (
		RowID,
		wCompNo,
		wCageCodeIn,
		wDate,
		wCurDateTime,
		wShift,
		wSendGrp,
		wMessage,
		wSendDateTime,
		wType,
		wStatus,
		wUpdBy,
		wUpdDt,
		wIsSentUpLvl,
		wBatchNo,
		wLineGrp
		)
	SELECT u.wRecNum + @sCTRowNo,
		10,
		'1000000001',
		@sSendDate,
		@sSendDate,
		4,
		u.wAgentCodeIn + ';',
		u.wSMS,
		@sSendDate,
		u.wSMSType,
		'Q',
		'1000000001',
		@sSendDate,
		'N',
		@sBatchNo,
		''

	FROM UpdList u



	
	-------------------
	--INSERT eSMSDtl
	EXEC dbo.spaGetRowID 10,
		'eSMSDtl',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY u.wAgentCodeIn
				) AS wRecNum,
			e.RowID,
			u.wAgentCodeIn,
			u.wSMSType,
			wTelSMS = dbo.fnFormatTelSMS(wTelSMS)
		FROM #sSMS u
		INNER JOIN eSMS e
		ON u.wAgentCodeIn + ';' = e.wSendGrp
			AND e.wType = u.wSMSType
			AND e.wBatchNo = @sBatchNo
		WHERE ISNULL(wSMS, '') != ''
			AND wLocationGrp = @sLocationGrp
		)
	INSERT INTO eSMSDtl (
		RowID,
		wRefRowID,
		wAgentCodeIn,
		wTel,
		wSendDateTime,
		wStatus,
		wSendSMS,
		wLang
		)
	SELECT u.wRecNum + @sCTRowNo,
		u.RowID,
		u.wAgentCodeIn,
		 dbo.fnFormatTelSMS(u.wTelSMS),
		@sSendDate,
		'O',
		'Y',
		'HKG'
	FROM UpdList u
	
			-------------------
			
	--INSERT TO eSMSMessage
	EXEC dbo.spaGetRowID 10,
		'eSMSMessage',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount

	;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY u.wAgentCodeIn
				) AS wRecNum,
			e.wMessage,e.RowID,esmsd.wLang
		FROM #sSMS u
		INNER JOIN eSMS e
		ON u.wAgentCodeIn + ';' = e.wSendGrp
			AND e.wType = u.wSMSType
			AND e.wBatchNo = @sBatchNo
		INNER JOIN dbo.eSMSDtl esmsd ON e.RowID = esmsd.wRefRowID
		WHERE ISNULL(wSMS, '') != ''
			AND wLocationGrp = @sLocationGrp
		)

	INSERT INTO dbo.eSMSMessage
	        ( RowID, wRefRowID, wLang, wMessage )

	SELECT u.wRecNum + @sCTRowNo,
		RowID,
		wLang,
		wMessage
	FROM UpdList u



	EXEC dbo.spaGetRowID 10, 'eAPILog', @sUpdateCount, @sCTRowNo OUTPUT
	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
	
	;WITH UpdList AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRecNum, wAgentCodeIn,wSMSType,wSMS,wTelSMS
		FROM #sSMS
		WHERE  ISNULL(wSMS,'') !=''
	)
	INSERT INTO RollsMary_Sync.dbo.eAPILog(RowID,wCurDateTime,wApiName,wQueryStr,wPostData,wTranType,wSrc,wResponse,wReferRID,wStatus,wUpdDt)
		SELECT	u.wRecNum + @sCTRowNo,
				@sSendDate,'sms',
				@sSMSURL,
				'type=1&returnMode=1&username=' + @sUsrID + '&password=' + @sUsrPw + '&company=0&number=' + dbo.fnFormatTelSMS(u.wTelSMS) +'&content=' + u.wSMS + '&roomId=101&FromSQL=1',
				'O' ,
				'Rollex',
				'',
				ed.RowID,
				'O',
				@sSendDate 
		FROM UpdList u 		
		INNER JOIN
			eSMS e ON u.wAgentCodeIn + ';'  = e.wSendGrp and e.wType = u.wSMSType and e.wBatchNo = @sBatchNo
		INNER JOIN
			eSMSDtl ed on e.rowID = ed.wRefRowID

	COMMIT
	END TRY
BEGIN CATCH 
	    
	DECLARE @sA NVARCHAR(50);
	SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
	IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        ROLLBACK TRANSACTION;
	END

	DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(MAX)
	SET @vLogInfo = N'<SessionInfo: Daily Expense SMS>' +ERROR_MESSAGE()
    SELECT @sProc = OBJECT_NAME(@@PROCID)
			
	EXEC spa.WriteErrorLog 0, 0, @sProc, @vLogInfo  , @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	--SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
END CATCH	
	--SELECT * FROM #sSMS
--	*/
/* remark for Send Email
	DECLARE @sEmail nvarchar(max)
	SET @sEmail = ISNULL((SELECT wTel +CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) From
								(Select Bl2.wSMS as wTel
									FROM #sSMS Bl2
									
								) as tel
								GROUP BY tel.wTel
								ORDER BY tel.wTel
								FOR XML PATH('')), '')
SET @sEmail = REPLACE(@sEmail,'&#x0D;','')
EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients='jay@alliance.hk',
			@subject = 'Daily Expense Rolling',
			@body = @sEmail,
			@body_format = 'TEXT' ;

			SELECT * FROM #sSMS
			*/
	IF OBJECT_ID('tempdb..#sSMS') IS NOT NULL
		DROP TABLE #sSMS
	IF OBJECT_ID('tempdb..#DrinkFood') IS NOT NULL
		DROP TABLE #DrinkFood
	IF OBJECT_ID('tempdb..#sCompPeriodDateDiff') IS NOT NULL
		DROP TABLE #sCompPeriodDateDiff
	IF OBJECT_ID('tempdb..#Agent') IS NOT NULL
		DROP TABLE #Agent

END
GO
