SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[DailyAgentAccountTypeUpDownV3]
	/*
		-- Data
		SELECT * FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'AGENT_ACCT_TYPE'
			AND mlu.wCode IN ('G01', 'G02', 'G03', 'G04', 'A01', 'A02', 'A03', 'S01', 'S02')

		1. 玩家 (尊華會 Ace Club):
			[明星] > [星級] > [基本] > [待激活]

			G01 - [待激活]
			G02 - [基本]
			G03 - [星級]
			G04 - [明星]

			*需要符合所有條件下即時生效 (離場時計算)
			*平均本金以總現金&月息本金/總入場日期 (calendar date)
			*平均入場天數以總現金&月息入場次數/有入場日數 (calendar date)
			*平均轉碼以總現金&月息轉碼/總入場日期 (calendar date)
			*身份有效180天
			*可以手動調整級別 (升/降); 調整升級後有效期一樣是180天

		2. 代理 (尊盈會):
			[至尊] > [卓越] > [太陽]

			A01 - [太陽]
			A02 - [卓越]
			A03 - [至尊]

			*本戶連下線轉碼 (本月)
			*身份保留本月加一個月

		3. 股東 (尊皇會):
			[非凡股東] > [股東]

			S01 - [股東]
			S02 - [非凡股東]

			*本戶連下線轉碼(只有非凡股東睇轉碼數)
			*身份保留本月加一個月

		*** OP#12731

		Call既地方:
		- 每天早上8AM, Daily Job
		- 離場時會call, sp: [spa].[SetCounterRollingCheckOut]


		EXEC [spa].[DailyAgentAccountTypeUpDownV3] @pAgentCodeIn = '1000010180', -- varchar(14)
			@pDate = NULL, -- date
			@pReGen = 'Y', -- char(1)
			@pIsDaily = 'N', -- char(1)
			@pIsUpdate = 'N', -- char(1)
			@pIsKeepLog = 'N' -- char(1)
	*/
	@pAgentCodeIn VARCHAR(14) = '', -- 1000010180
	@pDate date, -- null就Get今日
	@pReGen CHAR(1) = 'Y', -- Y : 所有Agent, N : 過期Agent
	@pIsDaily CHAR(1) = 'N', -- Y : 0800行, N : 離場行
	@pIsUpdate CHAR(1) = 'N', -- Y : update magent, N : Preview
	@pIsKeepLog	CHAR(1) = 'N' -- Y : Insert Log, N : no Log

AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 
		@sCurDateTime				DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurPeriod					VARCHAR(6),
		@sRangeStartDate			DATETIME2(7),
		@sShareRangeStartPeriod		VARCHAR(6),
		@sBase						INT = 10000,
		@sLoopMth					INT = 3,
		@sLoopYearMth				VARCHAR(6),
		@sLoopDate					DATE,
		@sBeginTranCount			INT = 0,
		@pMainCompNo				INT = 10;


	SET @sCurPeriod = FORMAT(@sCurDateTime, 'yyyyMM');
	SET @sRangeStartDate = DATEADD(DAY, -90, @sCurDateTime);
	SET @sShareRangeStartPeriod = FORMAT(DATEADD(MONTH, - 3, @sCurDateTime), 'yyyyMM');
	SET @pDate = ISNULL(@pDate, @sCurDateTime);


	CREATE TABLE #sAcctTypeList (		
		wAgentCodeIn	VARCHAR(14),
		wAccType_Org	VARCHAR(10),	
		wAcctType_New	VARCHAR(10),
		wKeyAmt			NUMERIC(22,4),
		wCheckInCount	INT,
		wRollingAmt		NUMERIC(22,4),
		wCapitalAmt		NUMERIC(22,4)
	)

	CREATE TABLE #sShareAgentList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sGamblersList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sAgentList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sAgentInvalidList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sShareRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wYearMth		VARCHAR(6),
		wCapitalAmt		NUMERIC(22,4),
		wRollingAmt		NUMERIC(22,4)
	)

	CREATE TABLE #sRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wTranNo			VARCHAR(14),
		wDate			DATE,
		wInDateTime		DATETIME2(7),
		wOutDateTime	DATETIME2(7),
		wSetType		VARCHAR(5),
		wRolling		NUMERIC(22,4)	
	)

	CREATE TABLE #sRollingCountList (		
		wAgentCodeIn			VARCHAR(14),
		wCheckInDateCount		INT,
		wCheckInCount			INT,
		wKeyRolling_Ttl			NUMERIC(22,4),
		wRolling_Ttl			NUMERIC(22,4),
		wKeyAmt_Avg				NUMERIC(22,4),
		wCheckInCount_Avg		INT,
		wRollingAmt_Avg			NUMERIC(22,4)
	)

	CREATE TABLE #sAgentCheckInDateList (
		wAgentCodeIn		VARCHAR(14),
		wDate				DATE,
		wDayCount			INT
	)

	CREATE TABLE #sRtnList (
		wDate				DATE,
		wAgentCodeIn		VARCHAR(14),
		wAccountTypeFm		VARCHAR(10),	
		wAccountTypeTo		VARCHAR(10),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7),
		wKeyAmt				NUMERIC(22,4),
		wCheckInCount		INT,
		wRollingAmt			NUMERIC(22,4),
		wCapitalAmt			NUMERIC(22,4),
		wIsManual			CHAR(1)
	)

	BEGIN TRY

		-- 如果唔係ReGen的話, 拎返過期既Agent出黎, ReGen就睇晒全世界
		IF (@pReGen = 'N') BEGIN
			;WITH cteAgentValidList AS (
				SELECT 
					eaattv.wAgentCodeIn,
					MAX(eaattv.wUpdDt) AS wUpdDt
				FROM dbo.eAgentAccountTypeTranV2 eaattv
				GROUP BY
					eaattv.wAgentCodeIn
			)
			INSERT INTO #sAgentInvalidList	( wAgentCodeIn )
			SELECT cavl.wAgentCodeIn 
			FROM cteAgentValidList cavl
			INNER JOIN dbo.eAgentAccountTypeTranV2 eaattv
				ON eaattv.wAgentCodeIn = cavl.wAgentCodeIn
				AND eaattv.wUpdDt = cavl.wUpdDt
			WHERE eaattv.wValidDate < @pDate
		END

		-- 股東List
		INSERT INTO #sShareAgentList ( wAgentCodeIn)
		SELECT 
			DISTINCT
			mab.wAgentCodeIn
		FROM dbo.mAgentBal mab
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		LEFT JOIN #sAgentInvalidList sail
			ON sail.wAgentCodeIn = ma.wAgentCodeIn
		WHERE 
			(ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
			AND (@pAgentCodeIn = '' OR mab.wAgentCodeIn = @pAgentCodeIn)
			AND (@pReGen = 'Y' OR (@pReGen = 'N' AND sail.wAgentCodeIn IS NOT NULL))

		-- Agent List
		INSERT INTO #sAgentList	( wAgentCodeIn )
		SELECT 
			ma.wAgentCodeIn
		FROM dbo.mAgent ma
		LEFT JOIN #sShareAgentList ssl
			ON ssl.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN #sAgentInvalidList sail
			ON sail.wAgentCodeIn = ma.wAgentCodeIn
		WHERE 
			ma.wAgentType = 'AGENT'
			AND ma.wType = 'AGENT'
			AND ssl.wAgentCodeIn IS NULL
			AND (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
			AND (@pReGen = 'Y' OR (@pReGen = 'N' AND sail.wAgentCodeIn IS NOT NULL))

		-- 玩家List
		INSERT INTO #sGamblersList ( wAgentCodeIn )
		SELECT 
			ma.wAgentCodeIn
		FROM dbo.mAgent ma
		LEFT JOIN #sShareAgentList ssl
			ON ssl.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN #sAgentInvalidList sail
			ON sail.wAgentCodeIn = ma.wAgentCodeIn
		WHERE 
			ma.wAgentType = 'GAMBLERS'
			AND ma.wType = 'AGENT'
			AND ssl.wAgentCodeIn IS NULL
			AND (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
			AND (@pReGen = 'Y' OR (@pReGen = 'N' AND sail.wAgentCodeIn IS NOT NULL))



		-- 股東, 拎連續三個月, 本戶連下線轉碼&股本
		WHILE @sLoopMth >= 0 BEGIN
			SET @sLoopDate = DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, @sLoopMth*-1, @sCurDateTime)) + 1, 0))
			SET @sLoopYearMth = CONVERT(VARCHAR(6), CAST(@sLoopDate AS DATETIME2), 112)

			;WITH cteFxRate AS (
				SELECT * FROM dbo.fnGetCurrList_All('', 'HKD', @sLoopYearMth, '') fgcla
			),
			cteCapitalList AS (
				SELECT 
					ect.wAgentCodeIn,
					@sLoopYearMth AS wYearMth, 
					SUM(CASE WHEN ect.wTranType = 'CR' THEN -1 ELSE 1 END * ect.wAmount * cf.wFxRate) AS wCapitalAmount
				FROM dbo.eCapitalTran ect
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
				INNER JOIN cteFxRate cf
					ON cf.wCurrCode = ect.wCurrCode
				INNER JOIN #sShareAgentList ssal
					ON ssal.wAgentCodeIn = ect.wAgentCodeIn
				WHERE 
					ect.wType IN ('S', 'C')
					AND msp.wYear + msp.wMonth <= @sLoopYearMth
				GROUP BY ect.wAgentCodeIn
			),
			cteRollingAmt AS (
				SELECT 
					ssal.wAgentCodeIn,
					mabrm.wYearMth,
					SUM(mabrm.wRollingAPlayHKD + mabrm.wRollingInstantSettledAPlayHKD + mabrm.wRollingBPlayHKD + mabrm.wRollingInstantSettledBPlayHKD) AS wRollingInHKD
				FROM dbo.mAgentBalRollingMonth mabrm
				INNER JOIN #sShareAgentList ssal
					ON ssal.wAgentCodeIn = mabrm.wAgentCodeIn
				INNER JOIN mAgentLevel v
					ON v.wLvlAgentCodeIn = ssal.wAgentCodeIn
				WHERE 
					mabrm.wYearMth = @sLoopYearMth
					AND (v.wEffectYearMth <= @sLoopYearMth AND (v.wExpireYearMth='' OR v.wExpireYearMth>= @sLoopYearMth))
				GROUP BY 
					ssal.wAgentCodeIn,
					mabrm.wYearMth
			)
			INSERT INTO #sShareRollingList ( wAgentCodeIn, wYearMth, wCapitalAmt, wRollingAmt )
			SELECT 
				ssal.wAgentCodeIn,
				@sLoopYearMth,
				ISNULL(cl.wCapitalAmount, 0),
				ISNULL(ra.wRollingInHKD, 0)
			FROM #sShareAgentList ssal
			LEFT JOIN cteRollingAmt ra
				ON ra.wAgentCodeIn = ssal.wAgentCodeIn
			LEFT JOIN cteCapitalList cl
				ON cl.wAgentCodeIn = ssal.wAgentCodeIn

			SET @sLoopMth = @sLoopMth -1
		END


		-- 計連續三個月, 本戶連下線轉碼>=股本的50倍
		;WITH cteCurrMthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) *50 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = @sCurPeriod
				OR ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -1, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		),
		cteLastMthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) *50 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -2, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		),
		cteLast2MthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) *50 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -3, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		)
		INSERT INTO #sAcctTypeList
				( wAgentCodeIn, wAccType_Org, wAcctType_New, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt )
		SELECT 
			ssal.wAgentCodeIn,
			ma.wAccountType,
			CASE WHEN ISNULL(cmo.wIsOver, 'N') = 'Y' AND ISNULL(lmo.wIsOver, 'N') = 'Y' AND ISNULL(lmo2.wIsOver, 'N') = 'Y' THEN
				'S02'
			ELSE 
				'S01'
			END,
			0, 0, 0, 0
		FROM #sShareAgentList ssal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ssal.wAgentCodeIn
		LEFT JOIN cteCurrMthOverList cmo
			ON cmo.wAgentCodeIn = ssal.wAgentCodeIn
		LEFT JOIN cteLastMthOverList lmo
			ON lmo.wAgentCodeIn = ssal.wAgentCodeIn
		LEFT JOIN cteLast2MthOverList lmo2
			ON lmo2.wAgentCodeIn = ssal.wAgentCodeIn





		-- 代理, 睇本月轉碼數Only
		;WITH cteAgentList AS (
			SELECT 
				ma.wAgentCodeIn,
				ma.wAccountType,
				SUM(ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0)) AS wRollingInHKD
			FROM #sAgentList al
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth = @sCurPeriod
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType
		)
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt )
		SELECT 
			cal.wAgentCodeIn, 
			cal.wAccountType, 
			CASE WHEN cal.wRollingInHKD >= 500000000 THEN
				'A03'
			ELSE 
				CASE WHEN cal.wRollingInHKD >= 100000000 THEN
					'A02'
				ELSE
					'A01'
				END
			END,
			0,
			0,
			cal.wRollingInHKD,
			0
		FROM cteAgentList cal



		-- 玩家
		INSERT INTO #sRollingCountList
				( wAgentCodeIn, wCheckInDateCount, wCheckInCount, wKeyRolling_Ttl, wRolling_Ttl, wKeyAmt_Avg, wCheckInCount_Avg,
					wRollingAmt_Avg )
		SELECT 
			sgl.wAgentCodeIn,
			0, 0, 0, 0, 0, 0, 0
		FROM #sGamblersList sgl

		-- 拎玩家Rolling資料
		INSERT INTO #sRollingList ( wAgentCodeIn, wTranNo, wDate, wInDateTime, wOutDateTime, wSetType, wRolling )
		SELECT 
			ert.wAgentCodeIn, 
			ert.wTranNo,
			ert.wDate, 
			ert.wInDateTime, 
			ert.wOutDateTime,
			ertd.wSetType,
			SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRolling
		FROM #sGamblersList ma
		INNER JOIN dbo.eRollTran ert
			ON ert.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE 
			ert.wInDateTime >= @sRangeStartDate
			AND ertdr.wRollTypeCode IN ('C', 'MI')
			AND ertdr.wRollRatio <> 0
			AND ertd.wSettleInstantTranNo = ''
		GROUP BY
			ert.wAgentCodeIn,
			ert.wTranNo,
			ert.wDate, 
			ert.wInDateTime, 
			ert.wOutDateTime, 
			ertd.wSetType

		-- 計總現金&月息本金 & 總現金&月息轉碼
		;WITH cteUpdateList AS (
		SELECT	
			srcl.wAgentCodeIn,
			SUM(CASE WHEN srl.wSetType = 'KEY' THEN srl.wRolling ELSE 0 END) AS wKeyRolling_Ttl,
			SUM(srl.wRolling) AS wRolling_Ttl
			FROM #sRollingCountList srcl
			INNER JOIN #sRollingList srl
				ON srl.wAgentCodeIn = srcl.wAgentCodeIn
			GROUP BY
				srcl.wAgentCodeIn
		)
		UPDATE srcl
		SET 
			srcl.wKeyRolling_Ttl = cu.wKeyRolling_Ttl, 
			srcl.wRolling_Ttl = cu.wRolling_Ttl
		FROM #sRollingCountList srcl
		INNER JOIN cteUpdateList cu
			ON cu.wAgentCodeIn = srcl.wAgentCodeIn

		-- 計總現金&月息入場次數
		;WITH cteUpdateList AS (
		SELECT	
			srcl.wAgentCodeIn,
			COUNT(srl.wTranNo) AS wCheckInCount
			FROM #sRollingCountList srcl
			INNER JOIN #sRollingList srl
				ON srl.wAgentCodeIn = srcl.wAgentCodeIn
			GROUP BY
				srcl.wAgentCodeIn
		)
		UPDATE srcl
		SET 
			srcl.wCheckInCount = cu.wCheckInCount
		FROM #sRollingCountList srcl
		INNER JOIN cteUpdateList cu
			ON cu.wAgentCodeIn = srcl.wAgentCodeIn

		-- 要計返入場日子, 睇轉碼咭入場離場時間, 同1日幾場當1日計
		INSERT INTO #sAgentCheckInDateList ( wAgentCodeIn, wDate, wDayCount )
		SELECT	
			srl.wAgentCodeIn,
			srl.wDate,
			MAX(DATEDIFF(DAY, srl.wInDateTime, srl.wOutDateTime)) AS wDayCount
		FROM #sRollingList srl
		GROUP BY
			srl.wAgentCodeIn,
			srl.wDate

		-- Loop to cal date
		DECLARE
			@sAgentCodeIn	VARCHAR(14),
			@sDate			DATE,
			@sDayCount		INT
		DECLARE locdk_cursor CURSOR FOR
			SELECT wAgentCodeIn, wDate, wDayCount FROM #sAgentCheckInDateList
			WHERE wDayCount > 0
		OPEN locdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @sAgentCodeIn, @sDate, @sDayCount
		WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE @sLoopCount INT = 1
			WHILE @sLoopCount <= @sDayCount BEGIN
		
				INSERT INTO #sAgentCheckInDateList	( wAgentCodeIn, wDate, wDayCount )
				SELECT @sAgentCodeIn, DATEADD(DAY, @sLoopCount, @sDate), 0

				SET @sLoopCount = @sLoopCount +1
			END

		FETCH NEXT FROM locdk_cursor INTO @sAgentCodeIn, @sDate, @sDayCount
		END;
		CLOSE locdk_cursor;
		DEALLOCATE locdk_cursor;

		-- Count 入場日期
		;WITH cteDayList AS (
			SELECT sacidl.wAgentCodeIn, sacidl.wDate 
			FROM #sAgentCheckInDateList sacidl
			GROUP BY sacidl.wAgentCodeIn, sacidl.wDate
		),
		cteDayCount AS (
		SELECT 
			dl.wAgentCodeIn, 
			COUNT(dl.wAgentCodeIn) AS wDayCount
		FROM cteDayList dl
		GROUP BY dl.wAgentCodeIn
		)
		UPDATE srcl
		SET srcl.wCheckInDateCount = dc.wDayCount
		FROM #sRollingCountList srcl
		INNER JOIN cteDayCount dc
			ON dc.wAgentCodeIn = srcl.wAgentCodeIn


		-- 計算條件, 平均本金 / 平均入場天數 / 平均轉碼
		UPDATE srcl
		SET
			srcl.wKeyAmt_Avg = CASE WHEN srcl.wCheckInDateCount > 0 THEN srcl.wKeyRolling_Ttl / srcl.wCheckInDateCount ELSE 0 END,
			srcl.wCheckInCount_Avg = CASE WHEN srcl.wCheckInDateCount > 0 THEN srcl.wCheckInCount / srcl.wCheckInDateCount ELSE 0 END,
			srcl.wRollingAmt_Avg = CASE WHEN srcl.wCheckInDateCount > 0 THEN srcl.wRolling_Ttl / srcl.wCheckInDateCount ELSE 0 END 
		FROM #sRollingCountList srcl


		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt )
		SELECT 
			srcl.wAgentCodeIn, 
			ma.wAccountType, 
			CASE WHEN srcl.wKeyAmt_Avg >= 3000000 AND srcl.wCheckInCount_Avg >= 10 AND srcl.wRollingAmt_Avg >= 50000000 THEN
				'G04'
			ELSE 
				CASE WHEN srcl.wKeyAmt_Avg >= 1000000 AND srcl.wCheckInCount_Avg >= 4 AND srcl.wRollingAmt_Avg >= 10000000 THEN
					'G03'
				ELSE
					CASE WHEN srcl.wKeyAmt_Avg >= 10000 AND srcl.wCheckInCount_Avg >= 1 AND srcl.wRollingAmt_Avg >= 0 THEN
						'G02'
					ELSE
						'G01'
					END
				END
			END,
			srcl.wKeyAmt_Avg / @sBase,
			srcl.wCheckInCount_Avg,
			srcl.wRollingAmt_Avg / @sBase,
			0
		FROM #sRollingCountList srcl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = srcl.wAgentCodeIn

		-- 每日Daily Job會出晒 ... 
		-- 唔係的話, 只會出有修改既資料
		INSERT INTO #sRtnList ( wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wUpdBy, wUpdDt, wKeyAmt, wCheckInCount, wRollingAmt, wCapitalAmt, wIsManual )
		SELECT 
			@pDate AS wDate,
			satl.wAgentCodeIn, 
			satl.wAccType_Org AS wAccountTypeFm, 
			satl.wAcctType_New AS wAccountTypeTo, 
			1000000000 AS wUpdBy,
			@sCurDateTime AS wUpdDt,
			satl.wKeyAmt AS wKeyAmt, 
			satl.wCheckInCount AS wCheckInCount, 
			satl.wRollingAmt AS wRollingAmt,
			satl.wCapitalAmt AS wCapitalAmt,
			'N' AS wIsManual							
		FROM #sAcctTypeList satl 
		WHERE 
			@pIsDaily = 'Y'
			OR (@pIsDaily = 'N' AND satl.wAccType_Org != satl.wAcctType_New)


		IF (@pIsUpdate = 'Y') BEGIN

			DECLARE 
					@pErrCode		INT = 0,
					@pErrMsg		NVARCHAR(200)


			--IF @sBeginTranCount = 0 BEGIN
	  --      	BEGIN TRAN
	  --      END

			-- Keep Log
			DECLARE @sXml XML
			SELECT @sXml = (
				SELECT 
					srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wKeyAmt,
					srl.wCheckInCount, srl.wRollingAmt, srl.wCapitalAmt, srl.wIsManual					
				FROM #sRtnList srl
				FOR XML RAW('Record'), ROOT('DataSet'));

			IF (@pIsKeepLog = 'Y') BEGIN
				EXEC [spa].[SetAgentAccountTypeTranV2] 
					@pXML = @sXml, -- xml
					@pActionType = 'I', -- char(1)
					@pMainCompNo = 10, -- int
					@pNonceToken = NULL, -- varchar(64)
					@pErrCode = @pErrCode OUT, -- int
					@pErrMsg = @pErrMsg OUT -- nvarchar(200)					
			END

			DECLARE @sContext_info VARBINARY(128);
			SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
			SET CONTEXT_INFO @sContext_info;
			-- Update Agent
			UPDATE ma
			SET
				ma.wAccountType = srl.wAccountTypeTo,					
				ma.wUpdDt = @sCurDateTime
			FROM dbo.mAgent ma
			INNER JOIN #sRtnList srl
				ON ma.wAgentCodeIn = srl.wAgentCodeIn
			WHERE
				ma.wAccountType != srl.wAccountTypeTo					
    
			UPDATE me
			SET 
				me.wUpdDt = @sCurDateTime
			FROM mAgentExt me
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = me.wAgentCodeIn
			INNER JOIN #sRtnList srl
				ON me.wAgentCodeIn = srl.wAgentCodeIn
			WHERE
				ma.wAccountType != srl.wAccountTypeTo
					
		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	--      	COMMIT
		--END
		END

		SELECT 
			srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wKeyAmt,
			srl.wCheckInCount, srl.wRollingAmt, srl.wCapitalAmt, srl.wIsManual 
		FROM #sRtnList srl
	
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sShareAgentList') IS NOT NULL
		DROP TABLE #sShareAgentList

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sGamblersList') IS NOT NULL
		DROP TABLE #sGamblersList

	IF OBJECT_ID('tempdb..#sAgentInvalidList') IS NOT NULL
		DROP TABLE #sAgentInvalidList

	IF OBJECT_ID('tempdb..#sShareRollingList') IS NOT NULL
		DROP TABLE #sShareRollingList

	IF OBJECT_ID('tempdb..#sAcctTypeList') IS NOT NULL
		DROP TABLE #sAcctTypeList

	IF OBJECT_ID('tempdb..#sRollingList') IS NOT NULL
		DROP TABLE #sRollingList

	IF OBJECT_ID('tempdb..#sRollingCountList') IS NOT NULL
		DROP TABLE #sRollingCountList

	IF OBJECT_ID('tempdb..#sAgentCheckInDateList') IS NOT NULL
		DROP TABLE #sAgentCheckInDateList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList

END
GO
