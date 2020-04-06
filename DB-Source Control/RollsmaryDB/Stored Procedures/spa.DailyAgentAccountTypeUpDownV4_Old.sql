SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[DailyAgentAccountTypeUpDownV4_Old]
	/*
	  2019-10-09,OP#32175,FEATURE [新會籍] 尊華會條件優化

		-- Data
		SELECT * FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'AGENT_ACCT_TYPE'
			AND mlu.wCode IN ('G01', 'G02', 'G03','G04', 'G05','G06', 'N01', 'A01', 'A02', 'A03','A04', 'S01', 'S02')

		尊華會:

		1. 基本卡
			[基本-基本]

			N01

		2. 玩家 (尊悅卡):
			[王者] > [星級] > [準星級] > [明星] > [準明星] > [新星] 

			 層級              條件1	                     條件2	            
			新星 G01	玩家身份開工				      --                       
			準明星 G02	單場轉碼達150萬	    當月+向前2個月內轉碼達到600萬		
			明星 G03	單場轉碼達300萬	    當月+向前2個月內轉碼達到1200萬		 
			準星級 G04	單場轉碼達600萬	    當月+向前2個月內轉碼達到2400萬	 
			星級 G05	單場轉碼達900萬  	當月+向前2個月內轉碼達到3600萬		 
			王者 G06	單場轉碼達3000萬	當月+向前2個月內轉碼達到1.2億	

			* 層級保留:本月+2個月
			* 會籍保留:本月+6個月
			* 轉碼條件:包括A數,即出數,海外點數的本戶轉碼.
			* 升級必需符合條件1 或 條件2 
            * 層級週期內不滿足條件1 或 條件2 之一則降級，新星 會籍日期內不滿足條件 降到N01

		3. 代理 (尊盈卡):
			[至尊] > [卓越] > [金太陽] > [太陽]

			A01 - [尊盈-太陽]   本戶連下線業績達 < 2千萬
			A02 - [尊盈-金太陽] 本戶連下線業績達 >= 2千萬 & 小於5千萬,或者本月轉碼天數 >= 10天
			A03 - [尊盈-卓越]   本戶連下線業績達 >= 5千萬 & 小於3億
			A04 - [尊盈-至尊]   本戶連下線業績達 >= 3億
			

			* 層級保留:本月+1個月
			* 會籍保留:本月+6個月
			* 轉碼條件:包括A數,B數,即出數,海外點數的本戶連下線轉碼.
			* 升級必需符合條件1 或 條件2
			* 層級週期內不滿足條件1 或 條件2則降級，“尊盈-太陽”會籍日期內 不滿足條件 降到N01

		4. 股東 (尊皇卡):
			[非凡股東] > [股東]

			S01 - [尊皇-股東]
			S02 - [尊皇-非凡股東] 本戶連下線月轉碼8億或以上戶口   |    欠M不超過60天
			
			* 層級保留本月+1月
			* 會籍保留:有股本即是股東
			* 升級必需符合條件1+條件2
            * 層級週期內不滿足條件1+條件2則降級

		EXEC [spa].[DailyAgentAccountTypeUpDownV4] 
		    @pAgentCodeIn = '1000010180', -- varchar(14)
			@pDate = NULL, -- date
			@pIsUpdate = 'N', -- char(1)
			@pIsKeepLog = 'N' -- char(1)

		--2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
	*/
	@pAgentCodeIn VARCHAR(14) = '', -- 1000010180
	@pDate DATE = NULL, -- null就Get今日
	@pIsUpdate CHAR(1) = 'N', -- Y : update magent, N : Preview
	@pIsKeepLog	CHAR(1) = 'N' -- Y : Insert Log, N : no Log

AS
BEGIN
	SET NOCOUNT ON;

	/*--For DBML
	  DECLARE @sRtnList TABLE (
		wDate				DATE,
		wAgentCodeIn		VARCHAR(14),
		wAccountTypeFm		VARCHAR(10),	
		wAccountTypeTo		VARCHAR(10),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7),
		wNewStarCount 	    INT,
		wPrePopStarCount    INT,
		wPopStarCount       INT,
		wPreStarCount		INT,
		wStarCount			INT,
		wKingCount			INT,
		wRollingAmt			NUMERIC(22,4),
		wIsManual			CHAR(1),
        wMemberDate         DATETIME2,
        wLevelDate          DATETIME2
	) 
	SELECT * FROM @sRtnList;RETURN;
	--*/
	
	DECLARE 
		@sCurDateTime				DATETIME2(7) = dbo.fnUTC8Now(),
		@sNow                       DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurPeriod					VARCHAR(6),
		@sAgentCurPeriod			VARCHAR(6),
		@sRangeStartDate			DATETIME2(7),		
		@sBeginTranCount			INT = 0,
		@pMainCompNo				INT = 10,
		@sOn_telb					VARCHAR(1),
		@sMthEndDateTime            DATETIME2; --本月截止時間

	SELECT @sOn_telb = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'ON_TELB'
	IF (@sOn_telb = 'Y') BEGIN
		RETURN;
	END 

	SET @sCurDateTime = ISNULL(@pDate, @sCurDateTime);
	SET @sCurPeriod = FORMAT(DATEADD(DAY, -1, @sCurDateTime), 'yyyyMM');
	SET @sAgentCurPeriod = FORMAT(DATEADD(DAY, -1, @sCurDateTime), 'yyyyMM');
	SET @sMthEndDateTime = DATEADD(DAY,-DAY(DATEADD(MONTH,1,@sCurDateTime)) + 1,DATEADD(MONTH,1,@sCurDateTime));  --本月截止時間
	SET @sRangeStartDate = DATEADD(MONTH,-2,DATEADD(DAY,-DAY(DATEADD(DAY, -1, @sCurDateTime))+1,DATEADD(DAY, -1, @sCurDateTime)));	

	CREATE TABLE #sAcctTypeList (		
		wAgentCodeIn	VARCHAR(14),
		wAccType_Org	VARCHAR(10),	
		wAcctType_New	VARCHAR(10),
		wNewStarCount 	INT,
		wPrePopStarCount INT,
		wPopStarCount   INT,
		wPreStarCount	INT,
		wStarCount		INT,
		wKingCount		INT,
		wRollingAmt		NUMERIC(22,4)		
	)

	--CREATE TABLE #sYearMthList (
	--	wYearMth	VARCHAR(6),
	--	wMthCount	INT
	--)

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

	CREATE TABLE #sRollingList (		
		wAgentCodeIn	VARCHAR(14),
		wTranNo			VARCHAR(14),
		wYearMth        VARCHAR(6),
		wKeyRolling		NUMERIC(22,4),
		wRolling		NUMERIC(22,4)	
	)

	CREATE TABLE #sRollingCountList (		
		wAgentCodeIn	VARCHAR(14),
		wNewStarCount 	INT,
		wPrePopStarCount INT,
		wPopStarCount   INT,
		wPreStarCount	INT,
		wStarCount		INT,
		wKingCount		INT
	)

	CREATE TABLE #sRtnList (
		wDate				DATE,
		wAgentCodeIn		VARCHAR(14),
		wAccountTypeFm		VARCHAR(10),	
		wAccountTypeTo		VARCHAR(10),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7),
		wNewStarCount 	    INT,
		wPrePopStarCount    INT,
		wPopStarCount       INT,
		wPreStarCount		INT,
		wStarCount			INT,
		wKingCount			INT,
		wRollingAmt			NUMERIC(22,4),
		wIsManual			CHAR(1),
        wMemberDate         DATETIME2,
        wLevelDate          DATETIME2
	) 

	CREATE TABLE #sPointExchangeList (
		RowNum				INT,
		wAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sOtherLine (
		wLineGrp	NVARCHAR(10)
	)

	CREATE TABLE #sSynRecToOtherParties_AgentList (
		RowNum				INT,
		wAgentCodeIn		VARCHAR(14)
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


		IF (ISNULL(@pAgentCodeIn,'') = '') BEGIN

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


		--股東,拎本月轉碼數,貸款過期天數
		;WITH cteRollingAmt AS (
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
					mabrm.wYearMth = @sCurPeriod
					AND (v.wEffectYearMth <= mabrm.wYearMth AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= mabrm.wYearMth))
				GROUP BY 
					v.wLvlAgentCodeIn,
					mabrm.wYearMth
		),cteIOU AS (
			SELECT wAgentCodeIn,
				  MAX(DATEDIFF(DAY,ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime),@sCurDateTime) + 1 - miou.wCreditDay) AS wOverdueDays --貸款過期天數
			FROM RollsMary.dbo.mAgentIOU miou
			WHERE miou.wOutstanding - miou.wFreezeAmt > 0
			GROUP BY wAgentCodeIn
		)
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNewStarCount, wPrePopStarCount,wPopStarCount, wPreStarCount,wStarCount, wKingCount, wRollingAmt )				
		SELECT 
			ssal.wAgentCodeIn,
			ma.wAccountType,
			CASE WHEN ISNULL(cra.wRollingInHKD, 0) >= 800000000 AND ISNULL(iou.wOverdueDays, 0) < 60 THEN
				'S02'
			ELSE 
				'S01'
			END,
			0, 0, 0, 0, 0, 0,0
		FROM #sShareAgentList ssal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ssal.wAgentCodeIn
		LEFT JOIN cteRollingAmt cra
			ON cra.wAgentCodeIn = ssal.wAgentCodeIn
        LEFT JOIN cteIOU iou
			ON iou.wAgentCodeIn = ssal.wAgentCodeIn

		--代理,拎本月轉碼數,轉碼天數
		;WITH cteAgentRollingDay AS (
		  SELECT wAgentCodeIn,COUNT(wDate) AS wRollingDayCount FROM (
			  SELECT wAgentCodeIn, wDate 
			  FROM dbo.mAgentBalRollingDay
			  WHERE wYearMth = @sAgentCurPeriod 
				 AND (ISNULL(wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(wRollingBPlayHKD_WithoutInstant, 0) + ISNULL(wForeignTranHKD, 0)) > 0
			  GROUP BY wAgentCodeIn,wDate
		  ) d GROUP BY wAgentCodeIn
		),cteAgentList AS (
		    SELECT 
				ma.wAgentCodeIn,
				@sAgentCurPeriod AS wYearMth,
				ma.wAccountType,
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wForeignTranHKD, 0)) AS wRollingInHKD,
				MAX(ISNULL(ard.wRollingDayCount,0)) AS wRollingDayCount
			FROM #sAgentList al
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= @sAgentCurPeriod AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sAgentCurPeriod))
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth = @sAgentCurPeriod
			LEFT JOIN cteAgentRollingDay ard ON ard.wAgentCodeIn = al.wAgentCodeIn
			GROUP BY
				ma.wAgentCodeIn, ma.wAccountType
		)
		INSERT INTO #sAcctTypeList (wAgentCodeIn, wAccType_Org, wAcctType_New, wNewStarCount, wPrePopStarCount,wPopStarCount, wPreStarCount,wStarCount, wKingCount, wRollingAmt)
		SELECT 
			cal.wAgentCodeIn, 
			cal.wAccountType, 
			CASE WHEN cal.wRollingInHKD >= 300000000 THEN 'A04'
			     WHEN cal.wRollingInHKD >= 50000000 THEN 'A03'
                 WHEN cal.wRollingInHKD >= 20000000 OR cal.wRollingDayCount >= 10  THEN 'A02'
                 WHEN cal.wRollingInHKD > 0 THEN 'A01'
				 ELSE 'N01' END,
			0,0,0,0,0,0,
			cal.wRollingInHKD
		FROM cteAgentList cal

		--玩家
		INSERT INTO #sRollingCountList ( wAgentCodeIn, wNewStarCount, wPrePopStarCount, wPopStarCount, wPreStarCount, wStarCount, wKingCount )
		SELECT sgl.wAgentCodeIn, 0, 0, 0, 0, 0, 0
		FROM #sGamblersList sgl

		-- 拎玩家每場Rolling資料in HKD (睇轉碼卡)
		INSERT INTO #sRollingList ( wAgentCodeIn, wTranNo,wYearMth, wKeyRolling, wRolling )
		SELECT 
			ma.wAgentCodeIn, 
			ertd.wTranNo,
			CONVERT(VARCHAR(6),ertd.wDate,112) AS wYearMth,
			SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wKeyRolling,
			SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRolling
		FROM #sGamblersList ma
		INNER JOIN dbo.eRollTran ert
			ON ert.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE 
			ertd.wDate >= @sRangeStartDate
			AND ertd.wDate < @sCurDateTime
			AND ertd.wRolling <> 0
			AND ert.wShowType NOT IN ('B', 'BX', 'BE')
			AND ertd.wSettleInstantTranNo = ''
			--AND ma.wAgentLevel = 3
		GROUP BY
			ma.wAgentCodeIn, 
			ertd.wTranNo,
			CONVERT(VARCHAR(6),ertd.wDate,112)


		--玩家:計總轉碼達標次數
		;WITH cteKeyRolling AS (
			SELECT	
				srl.wAgentCodeIn,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) > 0 THEN 1 ELSE 0 END) AS wNewStarCount ,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) >= 1500000  THEN 1 ELSE 0 END) AS wPrePopStarCount,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) >= 3000000  THEN 1 ELSE 0 END) AS wPopStarCount,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) >= 60000000  THEN 1 ELSE 0 END) AS wPreStarCount,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) >= 90000000  THEN 1 ELSE 0 END) AS wStarCount,
				SUM(CASE WHEN ISNULL(srl.wRolling,0) >= 300000000 THEN 1 ELSE 0 END) AS wKingCount
			FROM #sRollingList srl
			WHERE srl.wYearMth = @sCurPeriod
			GROUP BY srl.wAgentCodeIn
		)
		UPDATE srcl
		SET 
			srcl.wNewStarCount = ISNULL(cu.wNewStarCount,0), 
			srcl.wPrePopStarCount = ISNULL(cu.wPrePopStarCount,0), 
			srcl.wPopStarCount = ISNULL(cu.wPopStarCount,0), 
			srcl.wPreStarCount = ISNULL(cu.wPreStarCount,0),
			srcl.wStarCount = ISNULL(cu.wStarCount,0),
			srcl.wKingCount = ISNULL(cu.wKingCount,0)
		FROM #sRollingCountList srcl
		LEFT JOIN cteKeyRolling cu
			ON cu.wAgentCodeIn = srcl.wAgentCodeIn

        ;WITH cteRolling AS (
		    SELECT srl.wAgentCodeIn,SUM(srl.wRolling) AS wRolling
			FROM #sRollingList srl
			GROUP BY srl.wAgentCodeIn
		),cteAcctType AS (
		    SELECT srcl.wAgentCodeIn, 
					CASE WHEN srcl.wKingCount > 0 OR ISNULL(ro.wRolling,0) > 120000000 THEN 'G06'
						 WHEN srcl.wStarCount > 0 OR ISNULL(ro.wRolling,0) > 36000000  THEN 'G05'
						 WHEN srcl.wPreStarCount > 0 OR ISNULL(ro.wRolling,0) > 24000000 THEN 'G04'
						 WHEN srcl.wPopStarCount > 0 OR ISNULL(ro.wRolling,0) > 12000000  THEN 'G03'
						 WHEN srcl.wPrePopStarCount > 0 OR ISNULL(ro.wRolling,0) > 6000000  THEN 'G02'
						 WHEN srcl.wNewStarCount > 0  THEN 'G01'
						 ELSE 'N01'					
						 END AS wAcctType_New
			FROM #sRollingCountList srcl
			LEFT JOIN cteRolling ro ON srcl.wAgentCodeIn = ro.wAgentCodeIn
		)
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNewStarCount,wPrePopStarCount, wPopStarCount, wPreStarCount,wStarCount, wKingCount, wRollingAmt )
		SELECT 
			srcl.wAgentCodeIn, 
			ma.wAccountType, 
            at.wAcctType_New,
			srcl.wNewStarCount,
			srcl.wPrePopStarCount,
            srcl.wPopStarCount,
			srcl.wPreStarCount,
			srcl.wStarCount,
			srcl.wKingCount,
			0
		FROM #sRollingCountList srcl
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = srcl.wAgentCodeIn
        INNER JOIN cteAcctType at ON at.wAgentCodeIn = srcl.wAgentCodeIn

		-- wAgentLevel >= 4 設為G01 （原有邏輯）
		--UPDATE satl
		--SET satl.wAcctType_New = 'G01'
		--FROM #sGamblersList sgl
		--INNER JOIN #sAcctTypeList satl
		--	ON satl.wAgentCodeIn = sgl.wAgentCodeIn
		--WHERE sgl.wAgentLevel >= 4 AND  satl.wAcctType_New <> 'N01' AND  satl.wAcctType_New <> 'G01' 

		--外線設為N01（原有邏輯）
		INSERT INTO #sAcctTypeList ( wAgentCodeIn, wAccType_Org, wAcctType_New, wNewStarCount, wPopStarCount, wStarCount, wKingCount, wRollingAmt )
		SELECT solgl.wAgentCodeIn,ma.wAccountType,'N01',0,0,0,0,0
		FROM #sOtherLineGrpList solgl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = solgl.wAgentCodeIn
		LEFT JOIN #sAcctTypeList satl
			ON satl.wAgentCodeIn = solgl.wAgentCodeIn
		WHERE satl.wAgentCodeIn IS NULL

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


		-- 睇唔同情況去加入#sRtnList
		/*
			1. 過期
			2. 升級
			3. 轉身份
		*/

		  ;WITH cteAgentAccountTypeList AS (
				SELECT eaattv.wAgentCodeIn, MAX(eaattv.wUpdDt) AS wUpdDt
				FROM dbo.eAgentAccountTypeTranV2 eaattv
				GROUP BY eaattv.wAgentCodeIn
			),cteCurAccountTypeList AS (
				SELECT att.wAgentCodeIn, att.wAccountTypeTo, att.wMemberDate, att.wLevelDate
				FROM dbo.eAgentAccountTypeTranV2 att
				INNER JOIN cteAgentAccountTypeList atl ON att.wAgentCodeIn = atl.wAgentCodeIn AND atl.wUpdDt = att.wUpdDt
			),cteUpdateList AS (
				SELECT  @sCurDateTime AS wDate,
						satl.wAgentCodeIn, 
						satl.wAccType_Org AS wAccountTypeFm, 
						CASE WHEN ISNULL(@pAgentCodeIn,'') <> '' OR atl.wAgentCodeIn IS NULL  THEN satl.wAcctType_New 
						     WHEN ((atl.wLevelDate IS NULL OR atl.wLevelDate < @sCurDateTime) AND LEFT(atl.wAccountTypeTo, 1) = LEFT(satl.wAcctType_New, 1) AND RIGHT(atl.wAccountTypeTo, 2) > RIGHT(satl.wAcctType_New, 2)) 
						          OR (atl.wMemberDate IS NULL OR atl.wMemberDate < @sCurDateTime) THEN satl.wAcctType_New   --過期降級
							 WHEN (atl.wAccountTypeTo = 'N01' AND satl.wAcctType_New <> 'N01') OR (LEFT(atl.wAccountTypeTo, 1) = LEFT(satl.wAcctType_New, 1) AND RIGHT(atl.wAccountTypeTo, 2) <= RIGHT(satl.wAcctType_New, 2))  THEN satl.wAcctType_New   --保留或升級
							 WHEN (atl.wAccountTypeTo = 'G01' AND satl.wAcctType_New <> 'G01') OR (atl.wAccountTypeTo <> satl.wAcctType_New AND atl.wAccountTypeTo <> 'N01' AND satl.wAcctType_New <> 'N01') THEN satl.wAcctType_New --股東&轉會籍
							 ELSE '' END 
						 AS wAccountTypeTo, 
						1000000000 AS wUpdBy,
						@sNow AS wUpdDt,
						satl.wNewStarCount, 
						satl.wPrePopStarCount,
						satl.wPopStarCount,
						satl.wPreStarCount,
						satl.wStarCount, 
						satl.wKingCount,
						satl.wRollingAmt,			
						'N' AS wIsManual
				FROM #sAcctTypeList satl
				LEFT JOIN cteCurAccountTypeList atl ON atl.wAgentCodeIn = satl.wAgentCodeIn
			)
			INSERT INTO #sRtnList ( wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wUpdBy, wUpdDt, wNewStarCount,wPrePopStarCount, wPopStarCount, wPreStarCount, wStarCount, wKingCount, wRollingAmt, wIsManual,wMemberDate,wLevelDate)
			SELECT ul.*, 
			       wMemberDate = CASE WHEN ul.wAccountTypeTo IN ('N01','S01') THEN '2099-12-31 23:59:59' 
			                          ELSE DATEADD(SECOND,-1,DATEADD(MONTH,6,@sMthEndDateTime)) END,
                   wLevelDate  = CASE WHEN ul.wAccountTypeTo IN ('N01','A01','G01','S01') THEN '2099-12-31 23:59:59' 
				                          WHEN ul.wAccountTypeTo IN ('G02','G03','G04','G05','G06') THEN DATEADD(SECOND,-1,DATEADD(MONTH,2,@sMthEndDateTime)) 
										  ELSE DATEADD(SECOND,-1,DATEADD(MONTH,1,@sMthEndDateTime)) END
			FROM cteUpdateList ul
			LEFT JOIN  cteCurAccountTypeList ctl ON ul.wAgentCodeIn = ctl.wAgentCodeIn
			WHERE ul.wAccountTypeTo <> '' 
			  AND ( (ul.wAccountTypeTo <> ISNULL(ctl.wAccountTypeTo,'')) 
			     OR (   ctl.wMemberDate <> CASE WHEN ul.wAccountTypeTo IN ('N01','S01') THEN '2099-12-31 23:59:59' 
			                               ELSE DATEADD(SECOND,-1,DATEADD(MONTH,6,@sMthEndDateTime)) END   --會籍日期:本月+6個月
			         OR ctl.wLevelDate <> CASE WHEN ul.wAccountTypeTo IN ('N01','A01','G01','S01') THEN '2099-12-31 23:59:59' 
				                          WHEN ul.wAccountTypeTo IN ('G02','G03','G04','G05','G06') THEN DATEADD(SECOND,-1,DATEADD(MONTH,2,@sMthEndDateTime)) --層級日期(尊悅):當月+2個月 
										  ELSE DATEADD(SECOND,-1,DATEADD(MONTH,1,@sMthEndDateTime)) END  --層級日期(尊盈,尊皇):本月+1個月 
		          )) 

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
					srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wNewStarCount, srl.wPrePopStarCount,srl.wPopStarCount,
					srl.wPreStarCount, srl.wStarCount, srl.wKingCount, srl.wRollingAmt, srl.wIsManual, '' AS wRemark			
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
					
				IF @pErrCode <> 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
				END				
			END

			DECLARE @sContext_info VARBINARY(128);
			SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
			SET CONTEXT_INFO @sContext_info;
			-- Update Agent
			UPDATE ma
			SET
				ma.wAccountType = srl.wAccountTypeTo,					
				ma.wUpdDt = @sNow
			FROM dbo.mAgent ma
			INNER JOIN #sRtnList srl
				ON ma.wAgentCodeIn = srl.wAgentCodeIn
			WHERE
				ma.wAccountType != srl.wAccountTypeTo					
    
			UPDATE me
			SET 
				me.wUpdDt = @sNow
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

			WHILE @sLoopAgentCount <= @sLoopTotalCount BEGIN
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

			EXEC SUNERP.spa.SetAgentAccTypeSnapshot @pXML = @sSnapshotXML,                 -- xml
												 @pMainCompNo = 10,             -- int
												 @pTestMode = 0,               -- int
												 @pNonceToken = NULL,            -- varchar(64)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode <> 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);	
			END	

			--2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
			INSERT INTO #sSynRecToOtherParties_AgentList
			(
			    RowNum,
			    wAgentCodeIn
			)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY wAgentCodeIn) AS RowNum, 
				wAgentCodeIn 
			FROM #sRtnList

			SET @sLoopAgentCount = 1
			SELECT @sLoopTotalCount = COUNT(*) FROM #sSynRecToOtherParties_AgentList

			WHILE @sLoopAgentCount <= @sLoopTotalCount 
			BEGIN
				SELECT @sAgentCodeIn = wAgentCodeIn FROM #sSynRecToOtherParties_AgentList WHERE RowNum = @sLoopAgentCount

				EXEC [spa].[SynRecToOtherParties]
					@pCompMainNo = 10,
					@pActionName = N'AGENT',
					@pSyncRefRowID = @sAgentCodeIn,
					@pSyncData = NULL,
					@pActionType = N'U',
					@pErrCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT	

				IF @pErrCode <> 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
				END	

				SET @sLoopAgentCount = @sLoopAgentCount + 1
			END
			
					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	      		COMMIT
			END
		END

		SELECT 
			srl.wDate, srl.wAgentCodeIn, srl.wAccountTypeFm, srl.wAccountTypeTo, srl.wUpdBy, srl.wUpdDt, srl.wNewStarCount,srl.wPrePopStarCount,srl.wPopStarCount,
			srl.wPreStarCount,srl.wStarCount, srl.wKingCount, srl.wRollingAmt, srl.wIsManual, wMemberDate, wLevelDate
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

	IF OBJECT_ID('tempdb..#sNewAgentList') IS NOT NULL
		DROP TABLE #sNewAgentList

	IF OBJECT_ID('tempdb..#sGamblersList') IS NOT NULL
		DROP TABLE #sGamblersList

	IF OBJECT_ID('tempdb..#sAcctTypeList') IS NOT NULL
		DROP TABLE #sAcctTypeList

	IF OBJECT_ID('tempdb..#sRollingList') IS NOT NULL
		DROP TABLE #sRollingList

	IF OBJECT_ID('tempdb..#sRollingCountList') IS NOT NULL
		DROP TABLE #sRollingCountList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList

	IF OBJECT_ID('tempdb..#sOtherLine') IS NOT NULL
		DROP TABLE #sOtherLine

	IF OBJECT_ID('tempdb..#sPointExchangeList') IS NOT NULL
		DROP TABLE #sPointExchangeList

	IF OBJECT_ID('tempdb..#sSynRecToOtherParties_AgentList') IS NOT NULL
		DROP TABLE #sSynRecToOtherParties_AgentList

	IF OBJECT_ID('tempdb..#sOtherLineGrpList') IS NOT NULL
		DROP TABLE #sOtherLineGrpList


		
END



GO
