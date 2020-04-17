SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[DailyAgentAccountTypeUpDownV3]
	/*
		-- Data
		SELECT * FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'AGENT_ACCT_TYPE'
			AND mlu.wCode IN ('G01', 'G02', 'G03', 'N01', 'A01', 'A02', 'A03', 'S01', 'S02')

		尊華會:

		1. 基本卡
			[基本-基本]

			N01

		2. 玩家 (尊悅卡):
			[王者] > [星級] > [標準] 
						
			G01 - [尊悅-標準] 每場本金 <300萬 | 每場業績 <300萬  | 總本金&業績條件 1次或以上
			G02 - [尊悅-星級] 每場本金 >=300 & <1000萬 | 每場業績>=300 & <1000萬  | 總本金&業績條件 1次或以上
			G03 - [尊悅-王者] 每場本金 >1000萬 | 每場業績>1000萬  | 總本金&業績條件 5次或以上

			* 層級保留90天
			* 本月+6個自然月沒有業績便轉到基本卡 (N01)
			* 升級到王者後永久保留層級
			* 手動調整級別後, 如90天內沒有轉碼或不符合(星級層級)條件, 就降級
			轉碼條件不變 :轉碼條件不變 :包括A數,即出數,海外點數，(即除營運外，其他都要)除并且為本戶連下線轉碼.

		3. 代理 (尊盈卡):
			[至尊] > [卓越] > [太陽]

			A01 - [尊盈-太陽] 本戶連下線業績達1億以下
			A02 - [尊盈-卓越] 本戶連下線業績達1億或以上5億以下
			A03 - [尊盈-至尊] 本戶連下線業績達5億或以上

			* 本月+6個自然月沒有業績便轉到基本卡 (N01)
			* 層級保留本月+下月

		4. 股東 (尊皇卡):
			[非凡股東] > [股東]

			S01 - [尊皇-股東]
			S02 - [尊皇-非凡股東] 連續三個月，每個月本戶連下線業績達到或超過股本60倍
			
			* 層級保留本月+下月

		*** OP#12731(old)
		*** OP25342

		Call既地方:
		- 每天早上8AM, Daily Job


		EXEC [spa].[DailyAgentAccountTypeUpDownV3] @pAgentCodeIn = '1000010180', -- varchar(14)
			@pDate = NULL, -- date
			@pReGen = 'Y', -- char(1)
			@pIsDaily = 'N', -- char(1)
			@pIsUpdate = 'N', -- char(1)
			@pIsKeepLog = 'N' -- char(1)
	*/
	@pAgentCodeIn VARCHAR(14) = '', -- 1000010180
	@pDate DATE = NULL, -- null就Get今日
	@pIsUpdate CHAR(1) = 'N', -- Y : update magent, N : Preview
	@pIsKeepLog	CHAR(1) = 'N' -- Y : Insert Log, N : no Log

AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 
		@sCurDateTime				DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurPeriod					VARCHAR(6),
		@sRangeStartDate			DATETIME2(7),		
		@sBase						INT = 10000,
		@sLoopMth					INT = 6,
		@sShareLoopMth				INT = 3,
		@sLoopYearMth				VARCHAR(6),
		@sBeginTranCount			INT = 0,
		@pMainCompNo				INT = 10,
		@sOn_telb					VARCHAR(1);

	SELECT @sOn_telb = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'ON_TELB'
	IF (@sOn_telb = 'Y') BEGIN
		RETURN;
	END 


	SET @sCurDateTime = ISNULL(@pDate, @sCurDateTime);
	SET @pDate = ISNULL(@pDate, @sCurDateTime);
	SET @sCurPeriod = FORMAT(DATEADD(DAY, -1, @sCurDateTime), 'yyyyMM');
	SET @sRangeStartDate = DATEADD(DAY, -90, @sCurDateTime);	
	


	CREATE TABLE #sAcctTypeList (		
		wAgentCodeIn	VARCHAR(14),
		wAccType_Org	VARCHAR(10),	
		wAcctType_New	VARCHAR(10),
		wNormalCount	INT,
		wStarCount		INT,
		wKingCount		INT,
		wRollingAmt		NUMERIC(22,4)		
	)

	CREATE TABLE #sYearMthList (
		wYearMth	VARCHAR(6),
		wMthCount	INT
	)

	CREATE TABLE #sShareAgentList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sGamblersList (		
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel		INT
	)

	CREATE TABLE #sAgentList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sNewAgentList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sOtherLineGrpList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sAgentInvalidList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sSpecSettingList (		
		wAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #sShareRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wYearMth		VARCHAR(6),
		wCapitalAmt		NUMERIC(22,4),
		wRollingAmt		NUMERIC(22,4)
	)

	CREATE TABLE #sAgentRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wYearMth		VARCHAR(6),
		wAccountType	VARCHAR(10),		
		wRollingAmt		NUMERIC(22,4)
	)

	CREATE TABLE #sRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wTranNo			VARCHAR(14),
		wKeyRolling		NUMERIC(22,4),
		wRolling		NUMERIC(22,4)	
	)

	CREATE TABLE #sRollingCountList (		
		wAgentCodeIn	VARCHAR(14),
		wNormalCount	INT,
		wStarCount		INT,
		wKingCount		INT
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
		wNormalCount		INT,
		wStarCount			INT,
		wKingCount			INT,
		wRollingAmt			NUMERIC(22,4),
		wIsManual			CHAR(1)
	)

	CREATE TABLE #sPointExchangeList (
		RowNum				INT,
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sOtherLine (
		wLineGrp	NVARCHAR(10)
	)

	BEGIN TRY
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'舊01N')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'舊R')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'舊S1708')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'RR')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'R')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'F')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'Q')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'V')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'OJ')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'U')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'外OW')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'P')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'F')
		INSERT INTO #sOtherLine (wLineGrp) VALUES (N'N')

		-- 外線 List
		INSERT INTO #sOtherLineGrpList ( wAgentCodeIn )		
		SELECT ma.wAgentCodeIn 
		FROM dbo.mAgent ma
		INNER JOIN #sOtherLine col
			ON (col.wLineGrp = ma.wLineGrp 
				OR col.wLineGrp = ma.wShareGrp)
		WHERE
			ma.wType = 'AGENT'
			AND (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)

		INSERT INTO #sOtherLineGrpList
		(
		    wAgentCodeIn
		)
		VALUES
		('5000013343'), 
		('9500026158')

		--INSERT INTO #sSpecSettingList
		--(
		--    wAgentCodeIn
		--)
		--VALUES
		--('5000034987'),
		--('9000036159'),
		--('5000038402'),
		--('5000033568'),
		--('2100051984'),
		--('2900025436'),
		--('2900025436'),
		--('2100051325'),
		--('2800028149'),
		--('2100049330'),
		--('9000035460'),
		--('8000000703'),
		--('5000038492'),
		--('2100051102'),
		--('5000037820'),
		--('2100052282'),
		--('2900025217'),
		--('8000007544'),
		--('2900023401'),
		--('2100048210'),
		--('2900023363'),
		--('2500036090'),
		--('2800020904'),
		--('2800024992'),
		--('2800025409'),
		--('2100033655'),
		--('2100037902'),
		--('2100041650'),
		--('2100046597'),
		--('9000033703'),
		--('9000030975'),
		--('9000034030'),
		--('2900021465'),
		--('2900020403'),
		--('9500030426'),
		--('3400022912'),
		--('3300023275'),
		--('9700020783'),
		--('9700021541'),
		--('9700021596'),
		--('3400027543'),
		--('3400028120'),
		--('9500029720'),
		--('3400025968'),
		--('9500029766'),
		--('1600037938'),
		--('1000064123'),
		--('1600040653'),
		--('1000071985'),
		--('1000065458'),
		--('1600041727'),
		--('1600023880'),
		--('1000065060'),
		--('6100026903'),
		--('1600043279'),
		--('7000037621'),
		--('6100026361'),
		--('7000037166'),
		--('1600025844'),
		--('1600041828'),
		--('6100022493'),
		--('8600021703'),
		--('6100024934'),
		--('7000033846'),
		--('7000030281'),
		--('9500027329'),
		--('5200020184')

		IF (@pAgentCodeIn = '') BEGIN
			-- 如果唔係ReGen的話, 拎返過期既Agent出黎, ReGen就睇晒全世界
		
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
			WHERE eaattv.wValidDate <= @pDate		


			-- 最近3日先有轉碼既尊華會, 先skip唔睇
			INSERT INTO #sNewAgentList ( wAgentCodeIn )
			SELECT
				ma.wAgentCodeIn
			FROM dbo.mAgent ma
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
				ON ert.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND ma.wAccountType = 'N01'
			GROUP BY ma.wAgentCodeIn
			HAVING DATEDIFF(DAY, MIN(ert.wInDateTime), dbo.fnUTC8Now()) < 3


			-- 股東List
			INSERT INTO #sShareAgentList ( wAgentCodeIn )
			SELECT 
				DISTINCT
				mab.wAgentCodeIn
			FROM dbo.mAgentBal mab
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
			LEFT JOIN #sNewAgentList snal
				ON snal.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				(ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
				AND (@pAgentCodeIn = '' OR mab.wAgentCodeIn = @pAgentCodeIn)
				AND snal.wAgentCodeIn IS NULL
				AND ma.wStatus IN ('A', 'I')

			-- Agent List
			;WITH ctetmpAgentList AS (
				SELECT ma.wAgentCodeIn 
				FROM dbo.mAgent ma
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sOtherLineGrpList solgl
					ON solgl.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wAgentType = 'AGENT'
					AND ma.wType = 'AGENT'
					AND sl.wAgentCodeIn IS NULL
					AND solgl.wAgentCodeIn IS NULL
					AND ma.wAgentLevel = 3
					AND (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
					AND ma.wStatus IN ('A', 'I')

				UNION ALL
            
				SELECT wAgentCodeIn FROM #sShareAgentList
			)
			INSERT INTO #sAgentList	( wAgentCodeIn )
			SELECT 
				mal.wAgentCodeIn
			FROM ctetmpAgentList ctal
			INNER JOIN dbo.mAgentLevel mal
				ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mal.wAgentCodeIn
			LEFT JOIN #sShareAgentList sl
				ON sl.wAgentCodeIn = mal.wAgentCodeIn
			LEFT JOIN #sNewAgentList snal
				ON snal.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				ma.wAgentLevel >= 3
				AND mal.wExpireYearMth = ''
				AND sl.wAgentCodeIn IS NULL
				AND snal.wAgentCodeIn IS NULL
				AND ma.wStatus IN ('A', 'I')
			GROUP BY
				mal.wAgentCodeIn


			-- 玩家List
			;WITH ctetmpAgentList AS (			
				SELECT ma.wAgentCodeIn 
				FROM dbo.mAgent ma
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sOtherLineGrpList solgl
					ON solgl.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wAgentType = 'GAMBLERS'
					AND ma.wType = 'AGENT'
					AND sl.wAgentCodeIn IS NULL
					AND solgl.wAgentCodeIn IS NULL
					AND ma.wAgentLevel = 3
					AND (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
			)
			INSERT INTO #sGamblersList ( wAgentCodeIn, wAgentLevel )
			SELECT 
				mal.wAgentCodeIn, ma.wAgentLevel
			FROM ctetmpAgentList ctal
			INNER JOIN dbo.mAgentLevel mal
				ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mal.wAgentCodeIn			
			LEFT JOIN #sShareAgentList sl
				ON sl.wAgentCodeIn = mal.wAgentCodeIn
			LEFT JOIN #sNewAgentList snal
				ON snal.wAgentCodeIn = ma.wAgentCodeIn
			WHERE 
				ma.wAgentLevel >= 3
				AND mal.wExpireYearMth = ''
				AND sl.wAgentCodeIn IS NULL
				AND snal.wAgentCodeIn IS NULL
				AND ma.wStatus IN ('A', 'I')
			GROUP BY
				mal.wAgentCodeIn, ma.wAgentLevel
		END
		ELSE BEGIN
			DECLARE 
				@sLv3Agent		VARCHAR(14),
				@sAgentType		VARCHAR(15),
				@sIsShare		VARCHAR(1)

			SELECT 
				@sLv3Agent = ma.wAgentCodeIn,
				@sAgentType = ma.wAgentType
			FROM dbo.mAgentLevel mal
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
			WHERE 
				mal.wAgentCodeIn = @pAgentCodeIn
				AND mal.wAgentLevel = 3
				AND mal.wExpireYearMth = ''

			-- 股東List
			INSERT INTO #sShareAgentList ( wAgentCodeIn )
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
				AND mab.wAgentCodeIn = @sLv3Agent
				AND ma.wStatus IN ('A', 'I')

			IF (@sAgentType = 'AGENT') BEGIN
				-- Agent List			
				INSERT INTO #sAgentList	( wAgentCodeIn )
				SELECT 
					mal.wAgentCodeIn
				FROM dbo.mAgentLevel mal
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = mal.wAgentCodeIn
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = mal.wAgentCodeIn
				WHERE 
					ma.wAgentLevel >= 3
					AND mal.wLvlAgentCodeIn = @sLv3Agent
					AND mal.wExpireYearMth = ''
					AND sl.wAgentCodeIn IS NULL
					AND ma.wStatus IN ('A', 'I')
				GROUP BY
					mal.wAgentCodeIn
			END
			ELSE BEGIN
				-- 玩家List			
				INSERT INTO #sGamblersList ( wAgentCodeIn, wAgentLevel )
				SELECT 
					mal.wAgentCodeIn, ma.wAgentLevel
				FROM dbo.mAgentLevel mal				
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = mal.wAgentCodeIn			
				LEFT JOIN #sShareAgentList sl
					ON sl.wAgentCodeIn = mal.wAgentCodeIn
				WHERE 
					ma.wAgentLevel >= 3
					AND mal.wLvlAgentCodeIn = @sLv3Agent
					AND mal.wExpireYearMth = ''
					AND sl.wAgentCodeIn IS NULL
					AND ma.wStatus IN ('A', 'I')
				GROUP BY
					mal.wAgentCodeIn, ma.wAgentLevel
			END

		END


		-- Get Loop Period
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sCurDateTime) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END

		
		-- 股東, 拎連續三個月, 本戶連下線轉碼&股本
		SET @sLoopMth = 3
		WHILE @sLoopMth >= 0 BEGIN
			SET @sLoopYearMth = (SELECT syml.wYearMth FROM #sYearMthList syml WHERE syml.wMthCount = @sLoopMth)			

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
					v.wLvlAgentCodeIn AS wAgentCodeIn,
					mabrm.wYearMth,
					SUM(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD + mabrm.wForeignTranHKD) AS wRollingInHKD
				FROM dbo.mAgentBalRollingMonth mabrm				
				INNER JOIN mAgentLevel v
					ON v.wAgentCodeIn = mabrm.wAgentCodeIn
				INNER JOIN #sShareAgentList ssal
					ON ssal.wAgentCodeIn = v.wLvlAgentCodeIn
				WHERE 
					mabrm.wYearMth = @sLoopYearMth
					AND (v.wEffectYearMth <= mabrm.wYearMth AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= mabrm.wYearMth))
				GROUP BY 
					v.wLvlAgentCodeIn,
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


		-- 計連續三個月, 本戶連下線轉碼>=股本的60倍
		;WITH cteCurrMthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) / 2 AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) * 60 AND SUM(ssrl.wCapitalAmt) <> 0 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = @sCurPeriod
				--OR ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -1, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		),
		cteLastMthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) * 60 AND SUM(ssrl.wCapitalAmt) <> 0 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -1, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		),
		cteLast2MthOverList AS (
			SELECT 
				ssrl.wAgentCodeIn,
				SUM(ssrl.wCapitalAmt) AS wCapitalAmt,
				SUM(ssrl.wRollingAmt) AS wRollingAmt,
				CASE WHEN SUM(ssrl.wRollingAmt) >= SUM(ssrl.wCapitalAmt) * 60 AND SUM(ssrl.wCapitalAmt) <> 0 THEN 'Y' ELSE 'N' END AS wIsOver
			FROM #sShareRollingList ssrl
			WHERE 
				ssrl.wYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(ms, -3, DATEADD(mm, DATEDIFF(m, 0, DATEADD(MONTH, -2, @sCurDateTime)) + 1, 0)) AS DATETIME2), 112)
			GROUP BY
				ssrl.wAgentCodeIn
		)
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNormalCount, wStarCount, wKingCount, wRollingAmt )				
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
		-- 拎左本月 + 6個月轉碼數
		INSERT INTO #sAgentRollingList
		(
		    wAgentCodeIn,
		    wYearMth,
		    wAccountType,
		    wRollingAmt
		)
		SELECT 
			ma.wAgentCodeIn,
			syml.wYearMth,
			ma.wAccountType,
			SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wForeignTranHKD, 0)) AS wRollingInHKD
		FROM #sAgentList al
		INNER JOIN #sYearMthList syml
			ON 1 =1
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN dbo.mAgentLevel mal
			ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
			AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
		LEFT JOIN dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
			AND mabrm.wYearMth = syml.wYearMth
		GROUP BY
			ma.wAgentCodeIn, ma.wAccountType, syml.wYearMth
		ORDER BY ma.wAgentCodeIn, syml.wYearMth


		;WITH cteAgentList AS (
			SELECT 
				sarl.wAgentCodeIn,
				sarl.wAccountType,
				sarl.wRollingAmt
			FROM #sAgentRollingList sarl
			WHERE sarl.wYearMth = @sCurPeriod
		)
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNormalCount, wStarCount, wKingCount, wRollingAmt )
		SELECT 
			cal.wAgentCodeIn, 
			cal.wAccountType, 
			CASE WHEN cal.wRollingAmt >= 500000000 THEN
				'A03'
			ELSE 
				CASE WHEN cal.wRollingAmt >= 100000000 THEN
					'A02'
				ELSE
					'A01'
				END
			END,
			0,
			0,
			0,
			cal.wRollingAmt
		FROM cteAgentList cal

		-- 尊盈卡, 本月+6個自然月沒有業績便轉到基本卡 (N01)
		;WITH cteNoRollingList AS (
			SELECT 
				wAgentCodeIn,
				SUM(wRollingAmt) AS wRollingAmt
			FROM #sAgentRollingList
			GROUP BY wAgentCodeIn
		)
		UPDATE satl
		SET satl.wAcctType_New = 'N01'
		FROM #sAcctTypeList satl
		INNER JOIN cteNoRollingList cnr
			ON cnr.wAgentCodeIn = satl.wAgentCodeIn
		WHERE 
			cnr.wRollingAmt <= 0


		-- 玩家
		INSERT INTO #sRollingCountList ( wAgentCodeIn, wNormalCount, wStarCount, wKingCount )
		SELECT 
			sgl.wAgentCodeIn, 0, 0, 0
		FROM #sGamblersList sgl

		-- 拎玩家每場Rolling資料in HKD (睇轉碼卡), Level 3
		INSERT INTO #sRollingList ( wAgentCodeIn, wTranNo, wKeyRolling, wRolling )
		SELECT 
			ma.wAgentCodeIn, 
			ertd.wTranNo,
			SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wKeyRolling,
			SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRolling
		FROM #sGamblersList ma
		INNER JOIN dbo.eRollTran ert
			ON ert.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE 
			ertd.wDate >= @sRangeStartDate
			AND ertd.wDate <= @sCurDateTime
			AND ertd.wRolling <> 0
			AND ert.wShowType NOT IN ('B', 'BX', 'BE')
			AND ertd.wSettleInstantTranNo = ''
			AND ma.wAgentLevel = 3
		GROUP BY
			ma.wAgentCodeIn, 
			ertd.wTranNo


		-- 計總本金 & 總轉碼次數
		;WITH cteUpdateList AS (
			SELECT	
				srl.wAgentCodeIn,
				SUM(CASE WHEN srl.wKeyRolling < 3000000 AND srl.wRolling < 3000000 THEN 1 ELSE 0 END) AS wNormalCount,
				SUM(CASE WHEN (srl.wKeyRolling >= 3000000) AND (srl.wRolling >= 3000000) THEN 1 ELSE 0 END) AS wStarCount,
				SUM(CASE WHEN srl.wKeyRolling >= 10000000 AND srl.wRolling >= 10000000 THEN 1 ELSE 0 END) AS wKingCount
			FROM #sRollingList srl
			GROUP BY
				srl.wAgentCodeIn
		)
		UPDATE srcl
		SET 
			srcl.wNormalCount = cu.wNormalCount, 
			srcl.wStarCount = cu.wStarCount,
			srcl.wKingCount = cu.wKingCount
		FROM #sRollingCountList srcl
		INNER JOIN cteUpdateList cu
			ON cu.wAgentCodeIn = srcl.wAgentCodeIn

		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNormalCount, wStarCount, wKingCount, wRollingAmt )
		SELECT 
			srcl.wAgentCodeIn, 
			ma.wAccountType, 
			CASE WHEN srcl.wKingCount >= 5 THEN
				'G03'
			ELSE 
				CASE WHEN srcl.wStarCount >= 1 THEN
					'G02'
				ELSE					
					'G01'					
				END
			END,
			srcl.wNormalCount,
			srcl.wStarCount,
			srcl.wKingCount,
			0
		FROM #sRollingCountList srcl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = srcl.wAgentCodeIn

		UPDATE satl
		SET satl.wAcctType_New = 'G01'
		FROM #sGamblersList sgl
		INNER JOIN #sAcctTypeList satl
			ON satl.wAgentCodeIn = sgl.wAgentCodeIn
		WHERE sgl.wAgentLevel >= 4

		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNormalCount, wStarCount, wKingCount, wRollingAmt )
		SELECT 
			sgl.wAgentCodeIn, 
			ma.wAccountType, 
			'G01',
			0,
			0,
			0,
			0
		FROM #sGamblersList sgl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sgl.wAgentCodeIn
		LEFT JOIN #sAcctTypeList satl
			ON satl.wAgentCodeIn = sgl.wAgentCodeIn
		WHERE
			satl.wAgentCodeIn IS NULL


		;WITH cteHaveRollingList AS (
			SELECT 
				ma.wAgentCodeIn
			FROM #sGamblersList ma			
			INNER JOIN dbo.eRollTran ert
				ON ert.wAgentCodeIn = ma.wAgentCodeIn		
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			WHERE 
				ertd.wDate >= DATEADD(DAY, -180, @sCurDateTime)
				AND ertd.wSettleInstantTranNo = ''
				AND ert.wShowType NOT IN ('B', 'BX', 'BE')
			GROUP BY
				ma.wAgentCodeIn
			HAVING SUM(ertd.wRolling) <> 0
		)
		UPDATE satl
		SET satl.wAcctType_New = 'N01'
		FROM #sGamblersList sgl
		INNER JOIN #sAcctTypeList satl
			ON satl.wAgentCodeIn = sgl.wAgentCodeIn
		LEFT JOIN cteHaveRollingList chrl
			ON chrl.wAgentCodeIn = sgl.wAgentCodeIn
		WHERE 
			chrl.wAgentCodeIn IS NULL
			AND satl.wNormalCount + satl.wStarCount + satl.wKingCount = 0


		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNormalCount, wStarCount, wKingCount, wRollingAmt )
		SELECT 
			solgl.wAgentCodeIn,
			ma.wAccountType,
			'N01',
			0,
			0,
			0,
			0
		FROM #sOtherLineGrpList solgl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = solgl.wAgentCodeIn
		LEFT JOIN #sAcctTypeList satl
			ON satl.wAgentCodeIn = solgl.wAgentCodeIn
		WHERE 
			satl.wAgentCodeIn IS NULL

		UPDATE satl SET satl.wAcctType_New = 'N01'
		FROM #sAcctTypeList satl
		INNER JOIN #sOtherLineGrpList solgl
			ON solgl.wAgentCodeIn = satl.wAgentCodeIn
		WHERE satl.wAcctType_New <> 'N01'
		
		;WITH cteCompRel AS (
			SELECT macr.wAgentCodeIn
			FROM dbo.mAgentCompRelate macr
			WHERE macr.wIsCompRelate = 'Y'
		)
		UPDATE satl
		SET satl.wAcctType_New = 'N01'
		FROM #sAcctTypeList satl
		INNER JOIN cteCompRel ccr
			ON ccr.wAgentCodeIn = satl.wAgentCodeIn

	
		UPDATE satl SET satl.wAcctType_New = 'G02'
		FROM #sAcctTypeList satl
		INNER JOIN #sSpecSettingList sssl
			ON sssl.wAgentCodeIn = satl.wAgentCodeIn


		-- 睇唔同情況去加入#sRtnList
		/*
			1. 過期
			2. 升級
			3. 轉身份
		*/

		-- 過期
		INSERT INTO #sRtnList ( wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wUpdBy, wUpdDt, wNormalCount, wStarCount, wKingCount, wRollingAmt, wIsManual )
		SELECT 
			@pDate AS wDate,
			satl.wAgentCodeIn, 
			satl.wAccType_Org AS wAccountTypeFm, 
			satl.wAcctType_New AS wAccountTypeTo, 
			1000000000 AS wUpdBy,
			@sCurDateTime AS wUpdDt,
			satl.wNormalCount AS wNormalCount, 
			satl.wStarCount AS wStarCount, 
			satl.wKingCount AS wKingCount,
			satl.wRollingAmt AS wRollingAmt,			
			'N' AS wIsManual							
		FROM #sAcctTypeList satl 
		INNER JOIN #sAgentInvalidList sail
			ON sail.wAgentCodeIn = satl.wAgentCodeIn

		-- 升級 + 轉身份
		INSERT INTO #sRtnList ( wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wUpdBy, wUpdDt, wNormalCount, wStarCount, wKingCount, wRollingAmt, wIsManual )
		SELECT 
			@pDate AS wDate,
			satl.wAgentCodeIn, 
			satl.wAccType_Org AS wAccountTypeFm, 
			satl.wAcctType_New AS wAccountTypeTo, 
			1000000000 AS wUpdBy,
			dbo.fnUTC8Now() AS wUpdDt,
			satl.wNormalCount AS wNormalCount, 
			satl.wStarCount AS wStarCount, 
			satl.wKingCount AS wKingCount,
			satl.wRollingAmt AS wRollingAmt,			
			'N' AS wIsManual							
		FROM #sAcctTypeList satl 
		LEFT JOIN #sRtnList srl
			ON srl.wAgentCodeIn = satl.wAgentCodeIn
		WHERE 
			srl.wAgentCodeIn IS NULL
			AND (satl.wAccType_Org != satl.wAcctType_New)
			AND 
			(	@pAgentCodeIn <> ''
				OR (
					@pAgentCodeIn = ''
					AND 
					(
						LEFT(satl.wAccType_Org, 1) <> LEFT(satl.wAcctType_New, 1)
						OR (LEFT(satl.wAccType_Org, 1) = LEFT(satl.wAcctType_New, 1) AND RIGHT(satl.wAccType_Org, 2) < RIGHT(satl.wAcctType_New, 2))
					)
					AND satl.wAcctType_New <> 'N01'
				)
			)


		IF (@pIsUpdate = 'Y') BEGIN

			DECLARE 
					@pErrCode		INT = 0,
					@pErrMsg		NVARCHAR(200)


			IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			-- Keep Log
			DECLARE @sXml XML
			SELECT @sXml = (
				SELECT 
					srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wNormalCount,
					srl.wStarCount, srl.wKingCount, srl.wRollingAmt, srl.wIsManual, '' AS wRemark			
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

			-- Call 積分轉換
			INSERT INTO #sPointExchangeList
			(
				RowNum,
				wAgentCodeIn
			)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY wAgentCodeIn) AS RowNum, 
				wAgentCodeIn 
			FROM #sRtnList
			WHERE 
				LEFT(wAccountTypeFm, 1) <> 'G' 
				AND LEFT(wAccountTypeTo, 1) = 'G'	

			DECLARE 
				@sActionType		VARCHAR(30) = 'NONSHARE_TO_SHARE',
				@sSpParam			VARCHAR(2000),
				@sRowID				BIGINT,
				@sAgentCodeIn		VARCHAR(14) = '',
				@sLoopAgentCount	INT = 1,
				@sLoopTotalCount	INT = 0

			SELECT @sLoopTotalCount = COUNT(*) FROM #sPointExchangeList

			WHILE @sLoopAgentCount < @sLoopTotalCount BEGIN
				SELECT @sAgentCodeIn = wAgentCodeIn FROM #sPointExchangeList WHERE RowNum = @sLoopAgentCount

				SET @sSpParam = '@pAgentCodeIn='''+ CONVERT(VARCHAR(14), @sAgentCodeIn) + '''' +
								',@pActionType=''' + CONVERT(VARCHAR(30), @sActionType) + '''' +
								',@pUpdBy=''' + CONVERT(VARCHAR(20), 1000000000) + '''' +
								',@pYearMth=''' + CONVERT(VARCHAR(6), ISNULL(@sCurPeriod,'')) + '''' +
								', @pErrCode=@pErrCode OUTPUT' + 
								', @pErrMsg=@pErrMsg OUTPUT' 


				EXEC spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				INSERT INTO dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
				VALUES
				( 
					@sRowID,	--RowId bigint
					10,	-- wCompNo - int
					'SETWYNNPOINTEXCHANGE',	-- wProcsType - varchar(50)
					'spa.SetWynnPointExchange',	-- wSpName - varchar(50)
					@sSpParam,	--wSpParam - nvarchar(max)
					'O',	-- wStatus - varchar(1)
					SYSDATETIME(), -- wCrtDt - datetime2(7)
					1000000000, -- wCrtBy - bigint
					SYSDATETIME(), -- wUpdDt - datetime2(7)
					1000000000, -- wUpdBy - bigint
					N'', -- wResponse - nvarchar(max)
					5 -- wPriority - int
				)

				SET @sLoopAgentCount = @sLoopAgentCount + 1
			END


			-- Update AgentAccTypeSnapshot
			DECLARE
				@sSnapshotXML			XML

			SET @sSnapshotXML = ''
			SELECT @sSnapshotXML = (
				SELECT 
					r.wAgentCodeIn AS AgentCodeIn,
					@sCurPeriod AS YearMth,
					r.wAccountTypeTo AS AccountType,
					SYSDATETIME() AS UpdDT,
					CASE WHEN aats.AgentCodeIn IS NOT NULL THEN 'U' ELSE 'I' END AS RecordState
				FROM #sRtnList r
				LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats
					ON r.wAgentCodeIn = aats.AgentCodeIn
					AND aats.YearMth = @sCurPeriod
				WHERE 
					(wAccountTypeFm = 'N01' AND wAccountTypeTo <> 'N01')
					AND 
					(
						aats.AgentCodeIn IS NULL
						OR aats.AccountType = 'N01')
				FOR XML RAW('Record'),
					ROOT('DataSet')
				);

			EXEC SUNERP.spa.SetAgentAccTypeSnapshot @pXML = @sXML,                 -- xml
												 @pMainCompNo = 10,             -- int
												 @pTestMode = 0,               -- int
												 @pNonceToken = NULL,            -- varchar(64)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	      		COMMIT
			END
		END

		SELECT 
			srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wNormalCount,
			srl.wStarCount, srl.wKingCount, srl.wRollingAmt, srl.wIsManual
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

	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sNewAgentList') IS NOT NULL
		DROP TABLE #sNewAgentList

	IF OBJECT_ID('tempdb..#sGamblersList') IS NOT NULL
		DROP TABLE #sGamblersList

	IF OBJECT_ID('tempdb..#sAgentInvalidList') IS NOT NULL
		DROP TABLE #sAgentInvalidList

	IF OBJECT_ID('tempdb..#sShareRollingList') IS NOT NULL
		DROP TABLE #sShareRollingList

	IF OBJECT_ID('tempdb..#sAgentRollingList') IS NOT NULL
		DROP TABLE #sAgentRollingList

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

	IF OBJECT_ID('tempdb..#sOtherLine') IS NOT NULL
		DROP TABLE #sOtherLine

	IF OBJECT_ID('tempdb..#sPointExchangeList') IS NOT NULL
		DROP TABLE #sPointExchangeList

	IF OBJECT_ID('tempdb..#sSpecSettingList') IS NOT NULL
		DROP TABLE #sSpecSettingList

	IF OBJECT_ID('tempdb..#sOtherLineGrpList') IS NOT NULL
		DROP TABLE #sOtherLineGrpList
END



GO
