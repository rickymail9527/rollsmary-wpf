SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPerformanceV2] (
    /*
		API for 一熊獲取戶口的業績

		EXEC [apiGet].[SUNCRM_GetAgentPerformanceV2] '1000010180'
		EXEC [apiGet].[SUNCRM_GetAgentPerformanceV2]  '1000010226'
		/*
			Update 2018-01-25 修改 ,參考了報表[spq].[GetRptMDWinLossMthDtl]的算法
			1.營運的數據有算匯率
			2.WinLoss &  Rolling金額有加上InstantSettle的部分
		*/
		解說 : 
		1. "殺數率"部份 : 
		   - 如果戶口的wAgentType = GAMBLERS, 數據是只計本戶, 公式是 : (上下數/轉碼數)*100
		   - 如果戶口的 wAgentType = AGENT, 數據是連下線方式計算, 公式是 : (上下數/轉碼數)*100
		2. "上下數"部份 : 
		   - 如果戶口的wAgentType = GAMBLERS, 數據是只計本戶
		   - 如果戶口的 wAgentType = AGENT, 數據是連下線方式計算
		3. "平均6個月"部份 : 
		   - 如果戶口的wAgentType = GAMBLERS, 數據是只計本戶
		   - 如果戶口的 wAgentType = AGENT, 數據是連下線方式計算
		4. "pastSixMonthsRollingDetail" 的部份 :
		   - 如果戶口的wAgentType = GAMBLERS, 數據是只計本戶
		   - 如果戶口的 wAgentType = AGENT, 數據是連下線方式計算
		5. pastSixMonthsCreditDetail 的部份 :
		   - monthEndCreditAmountHKD (不包含臨時額)
	*/
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	DECLARE @sAgentType VARCHAR(15)
	DECLARE @sAgentCodeIn VARCHAR(14)
	SET @sAgentCodeIn = @pAgentCodeIn

	DECLARE @sCurrentYearMonth	VARCHAR(6),--當前月
		    @sLastYearMonth     VARCHAR(6),--上個月
			@sPastSixYearMonth  VARCHAR(6),--過去第6個月
		    @sNow				DATETIME2 = dbo.fnUTC8Now(),--當前時間
			@sPastSixMonth      DATE,--近6個月
			@sLastYear			DATE,
			--@sPastSixTtlOutStanding    NUMERIC(18,4) = 0,--全年  @sAvgPastSixMonthsRollingAndCreditRatio平均6個月轉碼倍數除批額, 而不是借貸額,所以@sPastSixTtlOutStanding不用
			@sPastSixCredit		  NUMERIC(18,4) = 0; --批額  @sAvgPastSixMonthsRollingAndCreditRatio平均6個月轉碼倍數除批額, 而不是借貸額,所以@sPastSixTtlOutStanding不用.

	DECLARE @sThisMonthWinLossRatio NUMERIC(18, 4) = 0, --本月殺數率
			@sThisMonthWinLossAmountHKD NUMERIC(18, 4) = 0, --本月上下數
			@sLastMonthWinLossRatio NUMERIC(18, 4) = 0, --上月殺數率
			@sLastMonthWinLossAmountHKD NUMERIC(18,4) = 0, --上月上下數
			@sPastSixMonthsWinLossRatio NUMERIC(18,4) = 0, --近6個月殺數率
			@sPastSixMonthsWinLossAmountHKD NUMERIC(18, 4) = 0, --近6個月上下數
			@sPastTwelveMonthsWinLossRatio NUMERIC(18, 4) = 0, --全年（即是過去12個月）殺數率
			@sPastTwelveMonthsWinLossAmountHKD NUMERIC(18, 4) = 0, --全年（即是過去12個月）上下數
			@sWinLossRatio NUMERIC(18, 4) = 0, --開戶殺數率
			@sWinLossAmountHKD NUMERIC(18, 4) = 0, --開戶上下數
			@sAvgPastSixMonthsRollingAmountHKD NUMERIC(18, 4) = 0, --平均6個月轉碼數
			@sAvgPastSixMonthsCheckInCount NUMERIC(18, 4) = 0, --平均6個月場次
			@sAvgPastSixMonthsCheckInAmountHKD NUMERIC(18, 4) = 0, --平均6個月本金
			@sAvgPastSixMonthsRollingAndCreditRatio NUMERIC(18, 4) = 0, --平均6個月轉碼倍數
			@sHasCredit CHAR(1) = 'N', --信貸狀況-->是否 批額 'Y'是， 'N'否
			@sHasLargeDeposit CHAR(1) = 'N', --信貸狀況-->是否 大額批戶 'Y'是， 'N'否
			@sHasSpecialApprovedCredit CHAR(1) = 'N', --信貸狀況-->是否 特批戶口 'Y'是， 'N'否
			@sHasCreditExpired CHAR(1) = 'N', --信貸狀況-->是否 過期 'Y'是， 'N'否
			@sIsSeniorAccount CHAR(1) = 'N', --是否 資深戶口 'Y'是， 'N'否
			@sActivePeriodInDays INT, --活躍週期
			@sHasMacau CHAR(1) = 'N', --是否 澳門 'Y'是， 'N'否
			@sHasAustralia CHAR(1) = 'N', --是否 墨爾本 'Y'是， 'N'否
			@sHasManila CHAR(1) = 'N', --是否 馬尼拉 'Y'是， 'N'否
			@sHasKorea CHAR(1) = 'N', --是否 韓國 'Y'是， 'N'否
			@sHasVietnam CHAR(1) = 'N', --是否 越南 'Y'是， 'N'否
			@sHasCambodia CHAR(1) = 'N', --是否 柬埔寨 'Y'是， 'N'否
			@sHasForeign CHAR(1) = 'N', --是否 海外 'Y'
			@sHasCNY CHAR(1) = 'N'; ----是否 人民幣 'Y'是， 'N'否

	DECLARE @RtnData TABLE(
		wType VARCHAR(15), --Value有 LST, ROLLING_DTL, CREDIT_DTL, LST代表本身的數據， ROLLING_DTL代表最近6個月的轉碼詳情， CREDIT_DTL代表最近6個月的批額詳情

		--wType 為 LST的信息
		wThisMonthWinLossRatio NUMERIC(18, 4), --本月殺數率
		wThisMonthWinLossAmountHKD NUMERIC(18, 4), --本月上下數
		wLastMonthWinLossRatio NUMERIC(18, 4), --上月殺數率
		wLastMonthWinLossAmountHKD NUMERIC(18,4), --上月上下數
		wPastSixMonthsWinLossRatio NUMERIC(18,4), --近6個月殺數率
		wPastSixMonthsWinLossAmountHKD NUMERIC(18, 4), --近6個月上下數
		wPastTwelveMonthsWinLossRatio NUMERIC(18, 4), --全年（即是過去12個月）殺數率
		wPastTwelveMonthsWinLossAmountHKD NUMERIC(18, 4), --全年（即是過去12個月）上下數
		wWinLossRatio NUMERIC(18, 4), --開戶殺數率
		wWinLossAmountHKD NUMERIC(18, 4), --開戶上下數
		wAvgPastSixMonthsRollingAmountHKD NUMERIC(18, 4), --平均6個月轉碼數
		wAvgPastSixMonthsCheckInCount NUMERIC(18, 4), --平均6個月場次
		wAvgPastSixMonthsCheckInAmountHKD NUMERIC(18, 4), --平均6個月本金
		wAvgPastSixMonthsRollingAndCreditRatio NUMERIC(18, 4), --平均6個月轉碼倍數
		wHasCredit CHAR(1), --信貸狀況-->是否 批額 'Y'是， 'N'否
		wHasLargeDeposit CHAR(1), --信貸狀況-->是否 大額批戶 'Y'是， 'N'否
		wHasSpecialApprovedCredit CHAR(1), --信貸狀況-->是否 特批戶口 'Y'是， 'N'否
		wHasCreditExpired CHAR(1), --信貸狀況-->是否 過期 'Y'是， 'N'否
		wIsSeniorAccount CHAR(1), --是否 資深戶口 'Y'是， 'N'否
		wActivePeriodInDays INT, --活躍週期
		wHasMacau CHAR(1), --是否 澳門 'Y'是， 'N'否
		wHasAustralia CHAR(1), --是否 墨爾本 'Y'是， 'N'否
		wHasManila CHAR(1), --是否 馬尼拉 'Y'是， 'N'否
		wHasKorea CHAR(1), --是否 韓國 'Y'是， 'N'否
		wHasVietnam CHAR(1), --是否 越南 'Y'是， 'N'否
		wHasCambodia CHAR(1), --是否 柬埔寨 'Y'是， 'N'否
		wHasForeign CHAR(1), --是否 海外 'Y'
		wHasCNY CHAR(1), --是否 人民幣 'Y'是， 'N'否

		--wType 為 ROLLING_DTL 或 CREDIT_DTL
		wYear VARCHAR(4), --年
		wMonth VARCHAR(2), --月

		--wType為ROLLING_DTL的信息
		wLocation VARCHAR(50), --地區
		wRollingAmountHKD NUMERIC(18,4), --轉碼
		wCheckInCount INT, --
		wTotalCheckInAmountHKD NUMERIC(18,4), --總本金
		wAvgCheckInAmountHKD NUMERIC(18,4), --平均本金
		wHighestCheckInAmountHKD NUMERIC(18,4), --最高本金
		wCreditWinLossAmountHKD NUMERIC(18,4), --輸贏數
		--wType為CREDIT_DTL的信息
		wMonthEndCreditAmount NUMERIC(18,4)
	)
	--demo
	--SELECT * FROM @RtnData ;RETURN;
	

	--獲取近一年以來的轉碼數和上下數
	CREATE TABLE #sPastYearRollingAndWinLoss(
		wYearMonth VARCHAR(6),
		wRollingHKD NUMERIC(18,4),
		wWinLossHKD NUMERIC(18,4)
	)

	--近6個月的信息,本金，入場次數，最高本金，地區等
	CREATE TABLE #sPastSixMonthsData(
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wLocation VARCHAR(50),
		wRollingAmountHKD NUMERIC(18,4), --轉碼數
		wCheckInCount INT, --入場次數
		wTotalCheckInAmountHKD NUMERIC(18,4), --總本金
		wAvgCheckInAmountHKD NUMERIC(18,4), --平均本金
		wHighestCheckInAmountHKD NUMERIC(18,4), --最高本金
		wWinLossAmountHKD NUMERIC(18,4) --上下數
	)

	--近6個月的批額
	CREATE TABLE #sPastSixMonthsCreditDetail(
		wYearMonth VARCHAR(6), 
		wMonthEndCreditAmount NUMERIC(18,4)
	);

	--Add the period range in temp table
	CREATE TABLE #sTmpPastSixGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
        wYearMth VARCHAR(6),
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	);



	CREATE TABLE #sLocation(
		wLocation VARCHAR(50)
	)
	
	CREATE TABLE #sYearMonth (
		wYearMonth VARCHAR(6),
		wStartDateTime DATETIME2,
		wEndDateTime DATETIME2
	);
    CREATE CLUSTERED INDEX idx_YearMonth
    ON #sYearMonth (wYearMonth);

	--近6個月
	CREATE TABLE #sPastSixMonth(
		wYearMonth VARCHAR(6),
		wStartDateTime DATETIME2,
		wEndDateTime DATETIME2
	);
	CREATE CLUSTERED INDEX idx_PastSixMonth
    ON #sPastSixMonth (wYearMonth);


	SELECT @sAgentType = IIF(ma.wAgentType IN ('AGENT','GAMBLERS'), ma.wAgentType, 'GAMBLERS')
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn 

	--SELECT @sNow = wDate FROM dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	SET @sPastSixMonth = CAST(DATEADD(MONTH, -5, @sNow) AS DATE);
	SET @sLastYear = CAST(DATEADD(MONTH, -11, @sNow) AS DATE);

    SELECT @sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2));
	SELECT @sLastYearMonth = CONCAT(LEFT(CAST(DATEADD(MONTH, -1,@sNow) AS VARCHAR(10)), 4), SUBSTRING(CAST(DATEADD(MONTH, -1,@sNow) AS VARCHAR(10)), 6, 2));
	SELECT @sPastSixYearMonth = CONCAT(LEFT(CAST(DATEADD(MONTH, -5,@sNow) AS VARCHAR(10)), 4), SUBSTRING(CAST(DATEADD(MONTH, -5,@sNow) AS VARCHAR(10)), 6, 2));

	--所有地區
	INSERT INTO #sLocation
	        ( wLocation )
	VALUES  ( 'macau'),('australia'),('manila'),('korea' ),('vietnam'),('cambodia'),('foreign')

    INSERT INTO #sYearMonth
    SELECT (msp.wYear + msp.wMonth), msp.wStartDateTime, msp.wEndDateTime
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95 AND
		  msp.wEndDate >= @sLastYear AND
		  msp.wStartDate <= @sNow

		  
    INSERT INTO #sPastSixMonth
	SELECT (msp.wYear + msp.wMonth), msp.wStartDateTime, msp.wEndDateTime
		FROM dbo.mSettlePeriod AS msp
		WHERE msp.wCompNo = 95 AND
			  msp.wEndDate >= @sPastSixMonth AND
			  msp.wStartDate <= @sNow

    /**********Start Update20180125 **************/
	  --修改 用于處理匯率,  因為有開戶的數據,  需要取得Agent從開戶到現在的匯率
	DECLARE @AllStartDate DATE
	SELECT @AllStartDate = wCreateDate FROM dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);

	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6)
	);

	CREATE TABLE #sAllYearMonth (
		wRowID  INT,
		wYearMth VARCHAR(6),
		wStartDateTime DATETIME2,
		wEndDateTime DATETIME2
	)
   CREATE CLUSTERED INDEX idx_AllYearMonth
    ON #sAllYearMonth (wYearMth);

	

	-- 修改 Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	--Add the period range in temp table
	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
        wYearMth VARCHAR(6),
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	);



	WITH cteDateRange AS (
	SELECT 0 AS RowID, @AllStartDate AS dt
	UNION ALL
	SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, s.dt) <= @sNow
	)
	INSERT INTO #sAllYearMonth (wRowID, wYearMth)
	SELECT cteDateRange.RowID, CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(cteDateRange.dt)),2) AS wYearMTH
	FROM cteDateRange 
	OPTION (maxrecursion 0)
	;

	
	WITH cteDateRange AS (

	SELECT 0 AS RowID, @AllStartDate AS dt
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


	INSERT INTO #tmpCurrRate
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct SY.wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1, #sAllYearMonth SY
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode;


	DECLARE @CountMth INT,
			@sCurYearMth VARCHAR(6),
			@sCount INT = 0
	SELECT @CountMth = COUNT(*) FROM #tmpShowYear

	--WHILE (@sCount <= @CountMth - 1) BEGIN 
	--	SELECT @sCurYearMth =  wYearMth FROM #tmpShowYear WHERE wRowID = @sCount

	--	IF @sAgentType = 'GAMBLERS' BEGIN
	--		INSERT 
	--			#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	--		VALUES
	--			(@sAgentCodeIn, @sAgentCodeIn, @sCurYearMth)
	--	END
	--	ELSE BEGIN
	--		---------------------------------------------------
	--		--get 本戶連下線		
	--		INSERT 
	--			#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	--		SELECT 
	--			mal.wAgentCodeIn, mal.wLvlAgentCodeIn, @sCurYearMth
	--		FROM 
	--			dbo.mAgentLevel mal
	--		WHERE 
	--			mal.wEffectYearMth <= @sCurYearMth
	--		AND (
	--			mal.wExpireYearMth = ''
	--			OR mal.wExpireYearMth >= @sCurYearMth
	--			)
	--		AND 
	--			mal.wLvlAgentCodeIn = @sAgentCodeIn
	--		AND 
	--			(@sAgentType = 'AGENT' OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn)
	--		GROUP BY
	--			mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
	--	END
	--	SET @sCount += 1;
	--END;

	INSERT 
		  #sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
		 SELECT 
		  mal.wAgentCodeIn, mal.wLvlAgentCodeIn,  ym.wYearMonth
		 FROM 
		  dbo.mAgentLevel mal
		 INNER JOIN #sYearMonth ym ON 1 = 1
		 WHERE 
		  mal.wEffectYearMth <= ym.wYearMonth
		 AND (
		  mal.wExpireYearMth = ''
		  OR mal.wExpireYearMth >= ym.wYearMonth
		  )
		 AND 
		  mal.wLvlAgentCodeIn = @sAgentCodeIn
		 AND 
		  (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn))
		 GROUP BY
		  mal.wAgentCodeIn, mal.wLvlAgentCodeIn, ym.wYearMonth;



	INSERT INTO #sTmpPastSixGrpLevelList
	        ( wAgentCodeIn ,
	          wLvlAgentCodeIn ,
	          wYearMth
	        )
	SELECT tgll.wAgentCodeIn,tgll.wLvlAgentCodeIn,tgll.wYearMth
	FROM #sTmpGrpLevelList tgll
	INNER JOIN #sPastSixMonth paym ON paym.wYearMonth = tgll.wYearMth

	/***********End Update20180125*********************/

    CREATE TABLE #sTmpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wShareLevel	    INT,
	   wYearMonth	    VARCHAR(6)
    );
    CREATE CLUSTERED INDEX idx_TmpLevelList
    ON #sTmpLevelList
    (
	   wAgentCodeIn,
	   wYearMonth
    );



    INSERT INTO #sTmpLevelList
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   sym.wYearMonth
    FROM dbo.mAgentLevel AS mal
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (	 mal.wEffectYearMth <= sym.wYearMonth
								 AND (   mal.wExpireYearMth = ''
									    OR mal.wExpireYearMth >= sym.wYearMonth
							   )
							  )
    WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn;



	-- Operate
	--營運的轉碼數和上下數
	SELECT
		v.wYearMth as wYearMonth,
		SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD, --Update20180125 加上匯率
		SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD --Update20180125 加上匯率
	INTO #sPastYearOperate
	FROM
		opt.eOPTranDtlSection rd --20170615 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
	INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
	INNER JOIN #sTmpGrpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn
							AND (msp.wYear + msp.wMonth) = v.wYearMth
	LEFT JOIN #tmpCurrRate curr ON rd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth) --Update20180125 加上匯率
		
	WHERE rd.wStatusPlace = '2'
		AND rd.wStatusOperate = '11'
		AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND v.wAgentCodeIn = @sAgentCodeIn))
	GROUP BY v.wYearMth;


	--所有的轉碼數和上下數
	;WITH cteRollingAndWinLoss AS(
		SELECT
			mabrm.wYearMth AS wYearMonth,
			SUM(ISNULL(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1) + mabrm.wRollingBPlayHKD + mabrm.wForeignTranHKD, 0)) AS wRollingHKD,  --Update20180125 Rolling 加上RollingInstant部分 (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)
			SUM(ISNULL(mabrm.wWinLossAPlayHKD  + mabrm.wWinLossBPlayHKD + mabrm.wWinLossForeignHKD, 0)) AS wWinLossHKD   --Update20180125 上下數加上海外
		FROM dbo.mAgentBalRollingMonth AS mabrm 
		INNER JOIN #sTmpGrpLevelList v  ON v.wAgentCodeIn = mabrm.wAgentCodeIn
									AND mabrm.wYearMth = v.wYearMth
		WHERE (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND v.wAgentCodeIn = @sAgentCodeIn))
		GROUP BY mabrm.wYearMth
		UNION
		SELECT co.wYearMonth,
			SUM(co.wRollingHKD) AS wRollingHKD,
			SUM(co.wWinLossHKD) AS wWinLossHKD
		FROM #sPastYearOperate co
		GROUP BY co.wYearMonth 
	),cteRollingAndWinLossYearMonth AS(
		SELECT ym.wYearMonth, ISNULL(SUM(craw.wRollingHKD),0) AS wRollingHKD, ISNULL(SUM(craw.wWinLossHKD),0) AS wWinLossHKD
		FROM #sYearMonth ym
		LEFT JOIN cteRollingAndWinLoss craw ON craw.wYearMonth = ym.wYearMonth
		GROUP BY ym.wYearMonth
	)

	INSERT INTO #sPastYearRollingAndWinLoss(wYearMonth,wRollingHKD,wWinLossHKD)
	SELECT rawym.wYearMonth,rawym.wRollingHKD,rawym.wWinLossHKD
	FROM cteRollingAndWinLossYearMonth rawym
	
    
	--本月殺數率和上下數
	SELECT @sThisMonthWinLossRatio = IIF(ISNULL(SUM(pyraw.wRollingHKD),0) = 0,0,ISNULL(SUM(pyraw.wWinLossHKD),0)/SUM(pyraw.wRollingHKD) * 100),
		   @sThisMonthWinLossAmountHKD = ISNULL(SUM(pyraw.wWinLossHKD),0)
	FROM #sPastYearRollingAndWinLoss pyraw
	WHERE pyraw.wYearMonth = @sCurrentYearMonth

	--上月殺數率和上下數
	SELECT @sLastMonthWinLossRatio = IIF(ISNULL(SUM(pyraw.wRollingHKD),0) = 0,0,ISNULL(SUM(pyraw.wWinLossHKD),0)/SUM(pyraw.wRollingHKD) * 100),
		   @sLastMonthWinLossAmountHKD = ISNULL(SUM(pyraw.wWinLossHKD),0)
	FROM #sPastYearRollingAndWinLoss pyraw
	WHERE pyraw.wYearMonth = @sLastYearMonth 

	--近6個月殺數率和上下數
	SELECT @sPastSixMonthsWinLossRatio = IIF(ISNULL(SUM(pyraw.wRollingHKD),0) = 0,0,ISNULL(SUM(pyraw.wWinLossHKD),0)/SUM(pyraw.wRollingHKD) * 100),
		   @sPastSixMonthsWinLossAmountHKD = ISNULL(SUM(pyraw.wWinLossHKD),0)
	FROM #sPastYearRollingAndWinLoss pyraw
	WHERE pyraw.wYearMonth >= @sPastSixYearMonth 

	--全年殺數率和上下數
	SELECT @sPastTwelveMonthsWinLossRatio = IIF(SUM(pyraw.wRollingHKD) = 0,0,SUM(pyraw.wWinLossHKD)/SUM(pyraw.wRollingHKD) * 100),
		   @sPastTwelveMonthsWinLossAmountHKD = ISNULL(SUM(pyraw.wWinLossHKD),0)
	FROM #sPastYearRollingAndWinLoss pyraw

	--開戶殺數率和上下數
	;WITH cteOperateData AS(
		SELECT
			SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD,  --Update20180125 加上匯率
			SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD --Update20180125 加上匯率
		FROM
			opt.eOPTranDtlSection rd 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = rd.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= (msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		LEFT JOIN #tmpCurrRate curr ON rd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)       --Update20180125 加上匯率
		WHERE rd.wStatusPlace = '2'
			AND rd.wStatusOperate = '11'
			AND mal.wLvlAgentCodeIn = @sAgentCodeIn
			AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn))
	),cteAllRollingAndWinLoss AS(
		SELECT
			SUM(ISNULL(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1) + mabrm.wForeignTranHKD, 0)) AS wRollingHKD,  --20180125 Rolling 加上RollingInstant部分 (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)
			SUM(ISNULL(mabrm.wWinLossAPlayHKD + mabrm.wWinLossBPlayHKD + mabrm.wWinLossForeignHKD, 0)) AS wWinLossHKD --Update20180125  上下數加上海外
		FROM dbo.mAgentBalRollingMonth AS mabrm 
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = mabrm.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= mabrm.wYearMth AND ((mabrm.wYearMth <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			 (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn))
		UNION
		SELECT
			od.wRollingHKD,
			od.wWinLossHKD
		FROM cteOperateData od
	),cteRollingAndWinLoss AS(
		SELECT ISNULL(SUM(araw.wRollingHKD),0) AS wRollingHKD, ISNULL(SUM(araw.wWinLossHKD),0) AS wWinLossHKD
		FROM cteAllRollingAndWinLoss araw
	)
	SELECT @sWinLossRatio = IIF(ISNULL(SUM(craw.wRollingHKD),0) = 0,0,ISNULL(SUM(craw.wWinLossHKD),0)/SUM(craw.wRollingHKD) * 100),
		   @sWinLossAmountHKD = ISNULL(SUM(craw.wWinLossHKD),0)
	FROM cteRollingAndWinLoss craw



	--獲取近6個月的本金和轉碼數，上下數等
	--因為沒數據都要顯示0，所以先插入數據為0
	INSERT INTO #sPastSixMonthsData
	        ( wYear ,
	          wMonth ,
	          wLocation ,
	          wRollingAmountHKD ,
	          wCheckInCount ,
	          wTotalCheckInAmountHKD ,
	          wAvgCheckInAmountHKD ,
	          wHighestCheckInAmountHKD,
			  wWinLossAmountHKD
	        )
	SELECT LEFT(ym.wYearMonth,4), RIGHT(ym.wYearMonth,2), l.wLocation, 0, 0, 0, 0, 0, 0
	FROM #sYearMonth ym
	INNER JOIN #sLocation l ON 1 = 1
	WHERE ym.wYearMonth >= @sPastSixYearMonth 

	;WITH cteRollTranDtl AS
	(
		SELECT ertd.RowID,ertd.wCompNo,ertd.wPeriodCodeIn,ertd.wTranNo,ertd.wAgentCodeIn,ertd.wSetType,ertd.wRollingHKD
		FROM dbo.eRollTranDtl ertd
		UNION ALL
		SELECT vrtd.RowID,vrtd.wCompNo,vrtd.wPeriodCodeIn,vrtd.wTranNo,vrtd.wAgentCodeIn,vrtd.wSetType,vrtd.wRollingHKD
		FROM arch.vwRollTranDtl vrtd
	),cteAllRollTran AS
	(
		SELECT msp.wYear,  msp.wMonth, IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation)) AS wLocation,ertd.wTranNo,
			   ISNULL(SUM(ISNULL(ertd.wRollingHKD,0)),0) AS wTotalCheckInAmountHKD
		FROM cteRollTranDtl ertd 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ertd.wPeriodCodeIn
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ertd.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= (msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = ertd.wCompNo
		WHERE ertd.wSetType = 'KEY' AND
			  mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			  (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn)) AND
			  (msp.wYear + msp.wMonth) >= @sPastSixYearMonth
		GROUP BY msp.wYear, msp.wMonth, IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation)),ertd.wTranNo
	),cteAllRollTranYearMonth AS(
		SELECT ar.wYear,  ar.wMonth, ar.wLocation, 
			   ISNULL(MAX(ar.wTotalCheckInAmountHKD),0) AS wHighestCheckInAmountHKD, 
			   ISNULL(SUM(ar.wTotalCheckInAmountHKD),0) AS wTotalCheckInAmountHKD, COUNT(ar.wTranNo) AS wCheckInCount, 
			   (ISNULL(SUM(ar.wTotalCheckInAmountHKD),0)/COUNT(ar.wTranNo)) AS wAvgCheckInAmountHKD
		FROM cteAllRollTran ar
		GROUP BY ar.wYear, ar.wMonth, ar.wLocation
	),cteForeignTran AS(
		SELECT eft.wForeignTourNo, eft.RowID, eft.wPeriodCodeIn, eft.wAgentCodeIn
		FROM dbo.eForeignTran eft
		UNION ALL
		SELECT vft.wForeignTourNo, vft.RowID, vft.wPeriodCodeIn, vft.wAgentCodeIn
		FROM arch.vwForeignTran vft	 
	),cteForeignTranDtl AS(
		SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wCapital, eftd.wRolling, eftd.wWinLoss, eftd.wGameSite, eftd.wStatusForeign, eftd.wCustCurrCode
		FROM dbo.eForeignTranDtl eftd
		UNION ALL
		SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wCapital, vftd.wRolling, vftd.wWinLoss, vftd.wGameSite, vftd.wStatusForeign, vftd.wCustCurrCode
		FROM arch.vwForeignTranDtl vftd
	),cteForeignTranDtlYearMonth_TourNo AS(
		SELECT msp.wYear, msp.wMonth, ft.wForeignTourNo, (SUM(ftd.wCapital * ISNULL(curr.wFxRate,mfgs.wCustFxRate / mfgs.wCustFxRateDiv))) AS wCheckInAmountHKD, --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
			  (SUM(ftd.wRolling * ISNULL(curr.wFxRate,mfgs.wCustFxRate / mfgs.wCustFxRateDiv))) AS wRollingHKD,--R#43824,OP#16255 Report : 業績報表海外數計算logic修改
			  (SUM(ftd.wWinLoss * ISNULL(curr.wFxRate,mfgs.wCustFxRate / mfgs.wCustFxRateDiv))) AS wWinLossHKD --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
		FROM cteForeignTran ft
		INNER JOIN cteForeignTranDtl ftd ON ftd.wForeignTranRID = ft.RowID
		INNER JOIN dbo.mForeignGameSite mfgs ON ftd.wGameSite = mfgs.wGameSiteCode 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ft.wPeriodCodeIn
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ft.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= (msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = ftd.wCustCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth) --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
		WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			  (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn)) AND
			  (msp.wYear + msp.wMonth) >= @sPastSixYearMonth AND
			  ftd.wStatusForeign NOT IN ('4', '9')
		GROUP BY msp.wYear, msp.wMonth, ft.wForeignTourNo
	),cteLocationAllRollTranYearMonth AS(
		SELECT artym.wYear, artym.wMonth, artym.wLocation, artym.wHighestCheckInAmountHKD,artym.wTotalCheckInAmountHKD,artym.wCheckInCount,artym.wAvgCheckInAmountHKD
		FROM cteAllRollTranYearMonth artym
		UNION
		SELECT ftdymt.wYear, ftdymt.wMonth,'foreign',MAX(ftdymt.wCheckInAmountHKD) AS wHighestCheckInAmountHKD, SUM(ftdymt.wCheckInAmountHKD) AS wTotalCheckInAmountHKD, COUNT(1) AS wCheckInCount, SUM(ftdymt.wCheckInAmountHKD)/COUNT(1)
		FROM cteForeignTranDtlYearMonth_TourNo ftdymt
		GROUP BY ftdymt.wYear, ftdymt.wMonth
	), cteOperateData AS(
		SELECT
			msp.wYear,
			msp.wMonth,
			mc.wLocation,
			ISNULL(SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)),0) AS wRollingHKD,  --Update20180125 加上匯率
			ISNULL(SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)),0) AS wWinLossHKD
		FROM
			opt.eOPTranDtlSection rd 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = rd.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= (msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
		LEFT JOIN #tmpCurrRate curr ON rd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)       --Update20180125 加上匯率
		WHERE rd.wStatusPlace = '2'
			AND rd.wStatusOperate = '11'
			AND mal.wLvlAgentCodeIn = @sAgentCodeIn
			AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn))
			AND (msp.wYear + msp.wMonth) >= @sPastSixYearMonth
		GROUP BY msp.wYear, msp.wMonth, mc.wLocation
	),cteAllRollingAndWinLoss AS(
		SELECT
			LEFT(mabrm.wYearMth,4) AS wYear,
			RIGHT(mabrm.wYearMth,2) AS wMonth,
			mc.wLocation,
			ISNULL(SUM(ISNULL(mabrm.wRollingAPlayHKD +(mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1) + mabrm.wRollingBPlayHKD , 0)),0) AS wRollingHKD,  --20180125 Rolling 加上RollingInstant部分 (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)
			ISNULL(SUM(ISNULL(mabrm.wWinLossAPlayHKD + mabrm.wWinLossBPlayHKD , 0)),0) AS wWinLossHKD, --Update20180125 海外部分因為會獨立一條, 所以不能加上 mabrm.wWinLossForeignHKD,但匯總時如果沒有另外Join下面兩個Field就要加上
			ISNULL(SUM(ISNULL(mabrm.wForeignTranHKD, 0)),0) AS wForeignRollingHKD,
			ISNULL(SUM(ISNULL(mabrm.wWinLossForeignHKD, 0)),0) AS wForeignWinLossHKD
		FROM dbo.mAgentBalRollingMonth AS mabrm 
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = mabrm.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= mabrm.wYearMth AND ((mabrm.wYearMth <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = mabrm.wCompNo
		WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			 (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn)) AND
			 mabrm.wYearMth >= @sPastSixYearMonth
		GROUP BY LEFT(mabrm.wYearMth,4),RIGHT(mabrm.wYearMth,2),mc.wLocation
		UNION
		SELECT
			od.wYear,
			od.wMonth,
			od.wLocation,
			od.wRollingHKD,
			od.wWinLossHKD,
			0,
			0
		FROM cteOperateData od
	),cteRollingAndWinLoss AS(
		SELECT araw.wYear, araw.wMonth, araw.wLocation,ISNULL(SUM(araw.wRollingHKD),0) AS wRollingHKD, ISNULL(SUM(araw.wWinLossHKD),0) AS wWinLossHKD
		FROM cteAllRollingAndWinLoss araw
		GROUP BY araw.wYear, araw.wMonth, araw.wLocation
	),cteLocationRollingAndWinLoss AS(
		SELECT craw.wYear, craw.wMonth, IIF(craw.wLocation IN ('australia','australia_hkd'),'australia',IIF(craw.wLocation IN ('manila','philippines'),'manila',craw.wLocation)) AS wLocation,ISNULL(SUM(craw.wRollingHKD),0) AS wRollingHKD, ISNULL(SUM(craw.wWinLossHKD),0) AS wWinLossHKD
		FROM cteRollingAndWinLoss craw
		GROUP BY craw.wYear, craw.wMonth, IIF(craw.wLocation IN ('australia','australia_hkd'),'australia',IIF(craw.wLocation IN ('manila','philippines'),'manila',craw.wLocation))
		UNION
		SELECT caraw.wYear, caraw.wMonth,'foreign',ISNULL(SUM(caraw.wForeignRollingHKD),0) AS wRollingHKD, ISNULL(SUM(caraw.wForeignWinLossHKD),0) AS wWinLossHKD
		FROM cteAllRollingAndWinLoss caraw
		GROUP BY caraw.wYear, caraw.wMonth
	)
	UPDATE psmd
	SET psmd.wRollingAmountHKD = ISNULL(craw.wRollingHKD,0),
		psmd.wCheckInCount = ISNULL(lartym.wCheckInCount,0),
		psmd.wTotalCheckInAmountHKD = ISNULL(lartym.wTotalCheckInAmountHKD,0),
		psmd.wAvgCheckInAmountHKD = ISNULL(lartym.wAvgCheckInAmountHKD,0),
		psmd.wHighestCheckInAmountHKD = ISNULL(lartym.wHighestCheckInAmountHKD,0),
		psmd.wWinLossAmountHKD = ISNULL(craw.wWinLossHKD,0)
	FROM #sPastSixMonthsData psmd
	LEFT JOIN cteLocationAllRollTranYearMonth lartym ON lartym.wYear = psmd.wYear AND lartym.wMonth = psmd.wMonth AND lartym.wLocation = psmd.wLocation
	LEFT JOIN cteLocationRollingAndWinLoss craw ON craw.wYear = psmd.wYear AND craw.wMonth = psmd.wMonth AND craw.wLocation = psmd.wLocation

	/**********Update20180125************************/
	-- wPlaceCnt 需要以賬房出碼來count入場次數 
	;WITH cteRolllTran AS (
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wPeriodCodeIn, wAgentCodeIn FROM dbo.eRollTran WITH(NOLOCK)
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wPeriodCodeIn, wAgentCodeIn FROM arch.vwRollTran WITH(NOLOCK)
		),cteCheckInCount AS(SELECT 
			(msp.wYear + msp.wMonth) as wYearMth,
			COUNT(1) AS wCheckInCount,ert.wCompNo--IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation)) AS wLocation
		FROM cteRolllTran ert
		INNER JOIN dbo.mSettlePeriod msp
			ON ert.wCompNo = msp.wCompNo
				AND ert.wCageCodeIn = msp.wCageCodeIn
				AND ert.wPeriodCodeIn = msp.wPeriodCodeIn
		--INNER JOIN #sPastSixYearMonth psym ON psym.wYearMonth = (msp.wYear + msp.wMonth)
		--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ert.wCompNo
		INNER JOIN #sTmpPastSixGrpLevelList ULL
			ON ULL.wAgentCodeIn = ert.wAgentCodeIn
				AND (msp.wYear + msp.wMonth) = ULL.wYearMth
		GROUP BY msp.wYear + msp.wMonth,ert.wCompNo--IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation))
		),cteLocation AS(
			SELECT cic.wYearMth, IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation)) AS wLocation,SUM(cic.wCheckInCount) AS wCheckInCount
			FROM cteCheckInCount cic
			LEFT JOIN dbo.mCompany mc ON mc.wCompNo = cic.wCompNo
			GROUP BY cic.wYearMth,IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation))
		)
	UPDATE psmd
	SET psmd.wCheckInCount = ISNULL(c.wCheckInCount,0)
	FROM #sPastSixMonthsData psmd
	LEFT JOIN cteLocation as c ON c.wYearMth = (psmd.wYear + psmd.wMonth) AND c.wLocation = psmd.wLocation;


	-- Info(I) - Get each custwinloss max capital
		DECLARE @sPastSixMonthAddExt DATE ;
		SET @sPastSixMonthAddExt = DATEADD(MONTH,-1,@sPastSixMonth);

		;WITH cteAllCustWinLossRemark AS (
			SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			WHERE wDate >= @sPastSixMonthAddExt
			UNION ALL
			SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
			WHERE wDate >= @sPastSixMonthAddExt
		), cteAllPlaceShift AS (
			SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps
			UNION ALL
			SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps
		), cteWinLossCapList AS
		(
			SELECT (msp.wYear + msp.wMonth) AS wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt,
			 ert.wCompNo
				--,IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation)) AS wLocation
			FROM cteAllCustWinLossTran ecwlt
			INNER JOIN cteAllCustWinLossRemark ecwlr
				ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
				AND ecwlr.wInputType = ''
			INNER JOIN dbo.eRollTran ert
				ON ecwlt.wRollTranNo = ert.wTranNo
			INNER JOIN cteAllPlaceShift eps
				ON ecwlt.wCompNo = eps.wCompNo
					AND ecwlt.wCageCodeIn = eps.wCageCodeIn
					AND eps.wDate = ecwlt.wDate
			INNER JOIN dbo.mSettlePeriod msp
				ON eps.wCompNo = msp.wCompNo
					AND eps.wCageCodeIn = msp.wCageCodeIn
					AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			INNER JOIN #sTmpPastSixGrpLevelList ULL
				ON ULL.wAgentCodeIn = ert.wAgentCodeIn
					AND (msp.wYear + msp.wMonth) = ULL.wYearMth
			LEFT JOIN #tmpCurrRate curr
				ON ert.wCurrCode = curr.wCurrCode
					AND curr.wYearMth = (msp.wYear + msp.wMonth)
			--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ert.wCompNo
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
			GROUP BY (msp.wYear + msp.wMonth), ecwlt.RowID,ert.wCompNo--,IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation))
		),
		cteMaxCustCapital AS(
			SELECT cwlcl.wYearMth,
			MAX(cwlcl.wCapitalAmt) AS MaxCustCapital--,cwlcl.wLocation	
			,wCompNo	
			FROM cteWinLossCapList cwlcl
			GROUP BY cwlcl.wYearMth,wCompNo--,wLocation
		),cteMaxCustCapitalLoc AS(
			select c.wYearMth,MAX(c.MaxCustCapital) AS MaxCustCapital,IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation))  AS wLocation
				from cteMaxCustCapital AS c
				INNER JOIN dbo.mCompany mc ON mc.wCompNo = c.wCompNo
				group by wYearMth,IIF(mc.wLocation IN ('australia','australia_hkd'),'australia',IIF(mc.wLocation IN ('manila','philippines'),'manila',mc.wLocation))
		)
		UPDATE psmd
			SET psmd.wHighestCheckInAmountHKD = ISNULL(c.MaxCustCapital,psmd.wHighestCheckInAmountHKD)
			FROM #sPastSixMonthsData psmd
			LEFT JOIN cteMaxCustCapitalLoc as c ON c.wYearMth = (psmd.wYear + psmd.wMonth) AND c.wLocation = psmd.wLocation;

		
    /**********End Update20180125************************/


	--INSERT INTO #sPastSixMonthsData
	--        ( wYear ,
	--          wMonth ,
	--          wLocation ,
	--          wRollingAmountHKD ,
	--          wCheckInCount ,
	--          wTotalCheckInAmountHKD ,
	--          wAvgCheckInAmountHKD ,
	--          wHighestCheckInAmountHKD,
	--		  wWinLossAmountHKD
	--        )
	--SELECT LEFT(ym.wYearMonth,4), RIGHT(ym.wYearMonth,2), artym.wLocation, craw.wRollingHKD, 
	--	   artym.wCheckInCount, artym.wTotalCheckInAmountHKD,artym.wAvgCheckInAmountHKD,
	--	   artym.wHighestCheckInAmountHKD, craw.wWinLossHKD
	--FROM #sYearMonth ym
	--LEFT JOIN cteAllRollTranYearMonth artym ON (artym.wYear + artym.wMonth) = ym.wYearMonth
	--LEFT JOIN cteRollingAndWinLoss craw ON craw.wYear = artym.wYear AND craw.wMonth = artym.wMonth AND craw.wLocation = artym.wLocation
	--WHERE ym.wYearMonth >= @sPastSixYearMonth 

	SELECT @sAvgPastSixMonthsRollingAmountHKD = ISNULL(SUM(psmd.wRollingAmountHKD),0)/6,
		   @sAvgPastSixMonthsCheckInCount = ISNULL(SUM(psmd.wCheckInCount),0)/6,
		   @sAvgPastSixMonthsCheckInAmountHKD = ISNULL(SUM(psmd.wTotalCheckInAmountHKD),0)/6
	FROM #sPastSixMonthsData psmd
	--WHERE psmd.wLocation <> 'foreign'  --2018-01-26 因為#sPastSixMonthsData 正常Location 沒有包含了foreign的數據, 所以不用加上這個Filter


	-- CurrLst
    SELECT
	   wCurrCode,
	   wCName,
	   wEName,
	   wFxRate,
	   wFxRateDivide,
	   wFxRate_Mth,
	   wFxRateDivide_Mth,
	   wToCurrCode,
	   wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

	;WITH cteAgentDeposit AS(
	   SELECT
		  ma.wAgentCodeIn,
		  SUM((ISNULL(mab.wStoreCashChip, 0) + ISNULL(mab.wMthInterestAmt, 0)) * cu.wFxRate) AS wDeposit
	   FROM dbo.mAgent ma
	   LEFT JOIN dbo.mAgentBal mab ON ma.wAgentCodeIn = mab.wAgentCodeIn
	   INNER JOIN #sCurrLst cu ON mab.wCurrCode = cu.wCurrCode
							AND cu.wToCurrCode = 'HKD'
	   WHERE ma.wAgentCodeIn = @sAgentCodeIn
	   GROUP BY ma.wAgentCodeIn
    ),cteIsSpecialAcct AS(
	   SELECT COUNT(1) AS wCnt
	   FROM dbo.mAgentIdentity AS mai
	   LEFT JOIN dbo.mDepartment AS md ON md.RowID = mai.wDeptRid
	   WHERE mai.wAgentCodeIn = @sAgentCodeIn
		    AND mai.wType = 'SPECIAL_ACCT'
		    AND mai.wValue = 'Y'
		    AND md.wCode = 'DEVELOP'
    )
    SELECT
	   @sHasLargeDeposit = CASE WHEN ma.wIsDirectCreditAcc = 'Y' AND (ISNULL(ad.wDeposit, 0)) >= 10000000 THEN 'Y' ELSE 'N' END, --大額批戶
	   @sIsSeniorAccount = CASE WHEN DATEDIFF(MONTH, ma.wCreateDate, @sNow) >= 30 THEN 'Y' ELSE 'N' END,--資深戶口
	   @sHasSpecialApprovedCredit = CASE WHEN sa.wCnt > 0 THEN 'Y' ELSE 'N' END --特批戶口
    FROM dbo.mAgent AS ma
    --INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteIsSpecialAcct AS sa ON 1 = 1
    LEFT JOIN cteAgentDeposit AS ad ON ma.wAgentCodeIn = ad.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @sAgentCodeIn;

	;WITH cteAgentInOutPeriod AS
    (
	   SELECT
		  maiop.wAgentCodeIn,
		  ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
		  ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
	   FROM dbo.mAgentInOutPeriod AS maiop
	   WHERE maiop.wAgentCodeIn = @sAgentCodeIn AND maiop.wType = 'A'
	   GROUP BY maiop.wAgentCodeIn
    )
    SELECT @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END
    FROM cteAgentInOutPeriod iop;

	--取得批額  FUNCTION fnGetMonthEndCreditAmountHKD
	;WITH cteYearMonthCredit AS(
	   SELECT ym.wYearMonth,wMonthEndCreditAmount =  dbo.fnGetMonthEndCreditAmountHKD(@sAgentCodeIn,ym.wYearMonth,ym.wEndDateTime)
	
	   FROM #sYearMonth AS ym 
	   WHERE ym.wYearMonth >= @sPastSixYearMonth
	)
	INSERT INTO #sPastSixMonthsCreditDetail(wYearMonth,wMonthEndCreditAmount)
	SELECT cymc.wYearMonth,cymc.wMonthEndCreditAmount  FROM cteYearMonthCredit AS cymc;


	--直接信貸才有批額和過期額？
	IF EXISTS(SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn AND wIsDirectCreditAcc = 'Y')
	BEGIN
		SELECT  @sHasCredit = IIF(SUM(wCreditAmt + wCapitalAmt --批額
                                              + wMthInterestAmt
                                              + wCreditCapitalAmt
                                              + wCashLoanAmt
                                              + wMasterCasinoCreditAmt
                                              + wCreditAmtYellow
                                              + wCreditAmtForeign
											  + wPokerCreditAmt)>0,'Y','N') ,
                @sHasCreditExpired = IIF(SUM(wRealOutstanding_CAP_OD --過期額
                                                + wRealOutstanding_MTH_OD
                                                + wRealOutstanding_MASTER_OD
                                                + wRealOutstanding_CREDIT_OD
                                                + wRealOutstanding_IOU_OD
                                                + wRealOutstanding_CIO_OD
                                                + wOutstanding_CH_OD
                                                + wRealOutstanding_Y_OD
                                                + wRealOutstanding_F_OD
												+ mac.wRealOutstanding_POKER_OD)>0,'Y','N')
        FROM dbo.mAgentCredit mac
        WHERE mac.wAgentCodeIn = @sAgentCodeIn AND 
				mac.wType = 'LIVE'

		
		--2018-01-26要用批額, 不是 借貸額 		
		--近6個月的總借貸額
		/* 原來的取值有問題,所以去掉.	SELECT @sPastSixTtlOutStanding = ISNULL(SUM(wRealOutstanding_CAP
	                                                       + wRealOutstanding_MTH
	                                                       + wRealOutstanding_MASTER
	                                                       + wRealOutstanding_CREDIT
	                                                       + wRealOutstanding_IOU
	                                                       + wRealOutstanding_CIO
	                                                       + wOutstanding_CH
	                                                       + wRealOutstanding_Y
	                                                       + wRealOutstanding_F),0)*/


	-- 2018-01-26要用批額, 不是 借貸額,  #sPastSixMonthsCreditDetail,  @sAvgPastSixMonthsRollingAndCreditRatio
	   SELECT @sPastSixCredit =  SUM(ISNULL(wMonthEndCreditAmount,0)) FROM  #sPastSixMonthsCreditDetail;

	--2018-01-26 近6個月的總轉碼數/近6個月的總批額 因為@sAvgPastSixMonthsRollingAmountHKD是6個月的平均,所以要乘回來,即@sAvgPastSixMonthsRollingAmountHKD * 6
		SELECT @sAvgPastSixMonthsRollingAndCreditRatio = IIF(ISNULL(@sPastSixCredit,0) = 0,0,(@sAvgPastSixMonthsRollingAmountHKD * 6)/@sPastSixCredit * 100) 
	END

	--判斷每個戶口地區是否有轉碼,即是從開戶到現在
	;WITH cteOperateData AS(
		SELECT
			mc.wLocationGrp,
			rd.wSettleCurrCode,
			SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD
		FROM
			opt.eOPTranDtlSection rd 
		INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = rd.wAgentCodeIn AND 
										  (mal.wEffectYearMth <=(msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
		LEFT JOIN #tmpCurrRate curr ON rd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)       --Update20180125 加上匯率
		WHERE /*rd.wStatusPlace = '2'
		        			AND */
			rd.wStatusOperate NOT IN ( '4', '9' )
			AND mal.wLvlAgentCodeIn = @sAgentCodeIn
			AND rd.wRolling > 0
			AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn))
		GROUP BY mc.wLocationGrp,rd.wSettleCurrCode
	),cteAllRollingAndWinLoss AS(
		SELECT
			mc.wLocationGrp,
			mabrm.wCurrCode,
			SUM(ISNULL(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1) + mabrm.wRollingBPlayHKD, 0)) AS wRollingHKD, --20180125 Rolling 加上RollingInstant部分 (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)
			SUM(ISNULL(mabrm.wForeignTranHKD, 0)) AS wForeignRollingHKD
		FROM dbo.mAgentBalRollingMonth AS mabrm 
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = mabrm.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= mabrm.wYearMth AND ((mabrm.wYearMth <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = mabrm.wCompNo
		WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			  --(mabrm.wRollingAPlayHKD>0 OR mabrm.wRollingBPlayHKD>0 OR mabrm.wForeignTranHKD>0 OR mabrm.wRollingInstantSettledAPlayHKD > 0 OR mabrm.wRollingInstantSettledBPlayHKD > 0) AND
			 (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @sAgentCodeIn))
		GROUP BY mc.wLocationGrp,mabrm.wCurrCode
		UNION
		SELECT
			od.wLocationGrp,
			od.wSettleCurrCode,
			od.wRollingHKD,
			0
		FROM cteOperateData od
	),cteHasLoaction AS(
		SELECT IIF(SUM(IIF(araw.wLocationGrp ='mac01',1,0)) > 0,'Y','N') AS wHasMacau,
			   IIF(SUM(IIF(araw.wLocationGrp IN ('aust01','aust02'),1,0)) > 0,'Y','N') AS wHasAustralia,
			   IIF(SUM(IIF(araw.wLocationGrp IN ('philip01','philip02'),1,0)) > 0,'Y','N') AS wHasManila,
			   IIF(SUM(IIF(araw.wLocationGrp = 'kor01',1,0)) > 0,'Y','N') AS wHasKorea,
			   IIF(SUM(IIF(araw.wLocationGrp = 'viet01',1,0)) > 0,'Y','N') AS wHasVietnam,
			   IIF(SUM(IIF(araw.wLocationGrp = 'camb01',1,0)) > 0,'Y','N') AS wHasCambodia,
			   IIF(SUM(IIF(araw.wForeignRollingHKD <> 0,1,0)) > 0,'Y','N') AS wHasForeign,--除了澳門和菲律賓 之外的都是海外廳
			   IIF(SUM(IIF(araw.wCurrCode = 'CNY',1,0)) > 0,'Y','N') AS wHasCNY--除了澳門和菲律賓 之外的都是海外廳
		FROM cteAllRollingAndWinLoss araw 
		--WHERE araw.wRollingHKD > 0
	)

	SELECT @sHasMacau = hl.wHasMacau, @sHasAustralia = hl.wHasAustralia,
		   @sHasManila = hl.wHasManila, @sHasKorea = hl.wHasKorea,
		   @sHasVietnam = hl.wHasVietnam, @sHasCambodia = hl.wHasCambodia,
		   @sHasForeign = hl.wHasForeign, @sHasCNY = hl.wHasCNY
	FROM cteHasLoaction hl

	
	INSERT INTO @RtnData
	        ( wType ,
	          wThisMonthWinLossRatio ,
	          wThisMonthWinLossAmountHKD ,
	          wLastMonthWinLossRatio ,
	          wLastMonthWinLossAmountHKD ,
	          wPastSixMonthsWinLossRatio ,
	          wPastSixMonthsWinLossAmountHKD ,
	          wPastTwelveMonthsWinLossRatio ,
	          wPastTwelveMonthsWinLossAmountHKD ,
	          wWinLossRatio ,
	          wWinLossAmountHKD ,
	          wAvgPastSixMonthsRollingAmountHKD ,
	          wAvgPastSixMonthsCheckInCount ,
	          wAvgPastSixMonthsCheckInAmountHKD ,
	          wAvgPastSixMonthsRollingAndCreditRatio ,
	          wHasCredit ,
	          wHasLargeDeposit ,
	          wHasSpecialApprovedCredit ,
	          wHasCreditExpired ,
	          wIsSeniorAccount ,
	          wActivePeriodInDays ,
	          wHasMacau ,
	          wHasAustralia ,
	          wHasManila ,
	          wHasKorea ,
	          wHasVietnam ,
			  wHasCambodia ,
	          wHasForeign ,
	          wHasCNY ,
	          wYear ,
	          wMonth ,
	          wLocation ,
	          wRollingAmountHKD ,
	          wCheckInCount ,
			  wTotalCheckInAmountHKD,
	          wAvgCheckInAmountHKD ,
			  wHighestCheckInAmountHKD,
			  wCreditWinLossAmountHKD,
	          wMonthEndCreditAmount
	        )
	VALUES  ( 'LST' , -- wType - varchar(15)
			 --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
	          @sThisMonthWinLossRatio * (-1) , -- wThisMonthWinLossRatio - numeric  
	          @sThisMonthWinLossAmountHKD * (-1) , -- wThisMonthWinLossAmountHKD - numeric
	          @sLastMonthWinLossRatio * (-1) , -- wLastMonthWinLossRatio - numeric
	          @sLastMonthWinLossAmountHKD * (-1) , -- wLastMonthWinLossAmountHKD - numeric
	          @sPastSixMonthsWinLossRatio * (-1) , -- wPastSixMonthsWinLossRatio - numeric
	          @sPastSixMonthsWinLossAmountHKD * (-1) , -- wPastSixMonthsWinLossAmountHKD - numeric
	          @sPastTwelveMonthsWinLossRatio * (-1) , -- wPastTwelveMonthsWinLossRatio - numeric
	          @sPastTwelveMonthsWinLossAmountHKD * (-1) , -- wPastTwelveMonthsWinLossAmountHKD - numeric
	          @sWinLossRatio * (-1) , -- wWinLossRatio - numeric
	          @sWinLossAmountHKD * (-1) , -- wWinLossAmountHKD - numeric
	          @sAvgPastSixMonthsRollingAmountHKD , -- wAvgPastSixMonthsRollingAmountHKD - numeric
	          @sAvgPastSixMonthsCheckInCount , -- wAvgPastSixMonthsCheckInCount - numeric
	          @sAvgPastSixMonthsCheckInAmountHKD , -- wAvgPastSixMonthsCheckInAmountHKD - numeric
	          @sAvgPastSixMonthsRollingAndCreditRatio , -- wAvgPastSixMonthsRollingAndCreditRatio - numeric
	          @sHasCredit , -- wHasCredit - char(1)
	          @sHasLargeDeposit , -- wHasLargeDeposit - char(1)
	          @sHasSpecialApprovedCredit , -- wHasSpecialApprovedCredit - char(1)
	          @sHasCreditExpired , -- wHasCreditExpired - char(1)
	          @sIsSeniorAccount , -- wIsSeniorAccount - char(1)
	          ISNULL(@sActivePeriodInDays, 0) , -- wActivePeriodInDays - int
	          @sHasMacau , -- wHasMacau - char(1)
	          @sHasAustralia , -- wHasAustralia - char(1)
	          @sHasManila , -- wHasManila - char(1)
	          @sHasKorea , -- wHasKorea - char(1)
	          @sHasVietnam , -- wHasVietnam - char(1)
			  @sHasCambodia , -- wHasCambodia - char(1)
	          @sHasForeign , -- wHasForeign - char(1)
	          @sHasCNY , -- wHasCNY - char(1)
	          '' , -- wYear - varchar(4)
	          '' , -- wMonth - varchar(2)
	          '' , -- wLocation - varchar(50)
	          0 , -- wRollingAmountHKD - numeric
	          0 , -- wCheckInCount - int
			  0 , -- wTotalCheckInAmountHKD NUMERIC(18,4), --總本金
	          0 , -- wAvgCheckInAmountHKD - numeric
			  0, -- wHighestCheckInAmountHKD - numeric
			  0, -- wCreditWinLossAmountHKD - numeric
	          0  -- wMonthEndCreditAmount - numeric
	        )

	INSERT INTO @RtnData
	        ( wType ,
	          wThisMonthWinLossRatio ,
	          wThisMonthWinLossAmountHKD ,
	          wLastMonthWinLossRatio ,
	          wLastMonthWinLossAmountHKD ,
	          wPastSixMonthsWinLossRatio ,
	          wPastSixMonthsWinLossAmountHKD ,
	          wPastTwelveMonthsWinLossRatio ,
	          wPastTwelveMonthsWinLossAmountHKD ,
	          wWinLossRatio ,
	          wWinLossAmountHKD ,
	          wAvgPastSixMonthsRollingAmountHKD ,
	          wAvgPastSixMonthsCheckInCount ,
	          wAvgPastSixMonthsCheckInAmountHKD ,
	          wAvgPastSixMonthsRollingAndCreditRatio ,
	          wHasCredit ,
	          wHasLargeDeposit ,
	          wHasSpecialApprovedCredit ,
	          wHasCreditExpired ,
	          wIsSeniorAccount ,
	          wActivePeriodInDays ,
	          wHasMacau ,
	          wHasAustralia ,
	          wHasManila ,
	          wHasKorea ,
	          wHasVietnam ,
			  wHasCambodia ,
	          wHasForeign ,
	          wHasCNY ,
	          wYear ,
	          wMonth ,
	          wLocation ,
	          wRollingAmountHKD ,
	          wCheckInCount ,
			  wTotalCheckInAmountHKD,
	          wAvgCheckInAmountHKD,
			  wHighestCheckInAmountHKD,
			  wCreditWinLossAmountHKD,
	          wMonthEndCreditAmount
	        )
	SELECT   'ROLLING_DTL' , -- wType - varchar(15)
	          NULL , -- wThisMonthWinLossRatio - numeric
	          NULL , -- wThisMonthWinLossAmountHKD - numeric
	          NULL , -- wLastMonthWinLossRatio - numeric
	          NULL , -- wLastMonthWinLossAmountHKD - numeric
	          NULL , -- wPastSixMonthsWinLossRatio - numeric
	          NULL , -- wPastSixMonthsWinLossAmountHKD - numeric
	          NULL , -- wPastTwelveMonthsWinLossRatio - numeric
	          NULL , -- wPastTwelveMonthsWinLossAmountHKD - numeric
	          NULL , -- wWinLossRatio - numeric
	          NULL , -- wWinLossAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsRollingAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsCheckInCount - numeric
	          NULL , -- wAvgPastSixMonthsCheckInAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsRollingAndCreditRatio - numeric
	          '' , -- wHasCredit - char(1)
	          '' , -- wHasLargeDeposit - char(1)
	          '' , -- wHasSpecialApprovedCredit - char(1)
	          '' , -- wHasCreditExpired - char(1)
	          '' , -- wIsSeniorAccount - char(1)
	          0 , -- wActivePeriodInDays - int
	          '' , -- wHasMacau - char(1)
	          '' , -- wHasAustralia - char(1)
	          '' , -- wHasManila - char(1)
	          '' , -- wHasKorea - char(1)
	          '' , -- wHasVietnam - char(1)
			  '' , -- wHasCambodia - char(1)
	          '' , -- wHasForeign - char(1)
	          '' , -- wHasCNY - char(1)
	          psmd.wYear , -- wYear - varchar(4)
	          psmd.wMonth , -- wMonth - varchar(2)
	          psmd.wLocation , -- wLocation - varchar(50)
	          ISNULL(psmd.wRollingAmountHKD,0) , -- wRollingAmountHKD - numeric
	          ISNULL(psmd.wCheckInCount,0) , -- wCheckInCount - int
			  ISNULL(psmd.wTotalCheckInAmountHKD,0),-- wTotalCheckInAmountHKD NUMERIC(18,4), --總本金
	          ISNULL(psmd.wAvgCheckInAmountHKD,0) , -- wAvgCheckInAmountHKD - numeric			
	          ISNULL(psmd.wHighestCheckInAmountHKD,0),  -- wHighestCheckInAmountHKD - numeric
			  ISNULL(psmd.wWinLossAmountHKD,0) * (-1), -- wCreditWinLossAmountHKD -numeric --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
			  0 -- wMonthEndCreditAmount - numeric
	FROM #sPastSixMonthsData psmd

	INSERT INTO @RtnData
	        ( wType ,
	          wThisMonthWinLossRatio ,
	          wThisMonthWinLossAmountHKD ,
	          wLastMonthWinLossRatio ,
	          wLastMonthWinLossAmountHKD ,
	          wPastSixMonthsWinLossRatio ,
	          wPastSixMonthsWinLossAmountHKD ,
	          wPastTwelveMonthsWinLossRatio ,
	          wPastTwelveMonthsWinLossAmountHKD ,
	          wWinLossRatio ,
	          wWinLossAmountHKD ,
	          wAvgPastSixMonthsRollingAmountHKD ,
	          wAvgPastSixMonthsCheckInCount ,
	          wAvgPastSixMonthsCheckInAmountHKD ,
	          wAvgPastSixMonthsRollingAndCreditRatio ,
	          wHasCredit ,
	          wHasLargeDeposit ,
	          wHasSpecialApprovedCredit ,
	          wHasCreditExpired ,
	          wIsSeniorAccount ,
	          wActivePeriodInDays ,
	          wHasMacau ,
	          wHasAustralia ,
	          wHasManila ,
	          wHasKorea ,
	          wHasVietnam ,
			  wHasCambodia ,
	          wHasForeign ,
	          wHasCNY ,
	          wYear ,
	          wMonth ,
	          wLocation ,
	          wRollingAmountHKD ,
	          wCheckInCount ,
			  wTotalCheckInAmountHKD,
	          wAvgCheckInAmountHKD,
			  wHighestCheckInAmountHKD,
			  wCreditWinLossAmountHKD,
	          wMonthEndCreditAmount
	        )
	SELECT   'CREDIT_DTL' , -- wType - varchar(15)
	          NULL , -- wThisMonthWinLossRatio - numeric
	          NULL , -- wThisMonthWinLossAmountHKD - numeric
	          NULL , -- wLastMonthWinLossRatio - numeric
	          NULL , -- wLastMonthWinLossAmountHKD - numeric
	          NULL , -- wPastSixMonthsWinLossRatio - numeric
	          NULL , -- wPastSixMonthsWinLossAmountHKD - numeric
	          NULL , -- wPastTwelveMonthsWinLossRatio - numeric
	          NULL , -- wPastTwelveMonthsWinLossAmountHKD - numeric
	          NULL , -- wWinLossRatio - numeric
	          NULL , -- wWinLossAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsRollingAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsCheckInCount - numeric
	          NULL , -- wAvgPastSixMonthsCheckInAmountHKD - numeric
	          NULL , -- wAvgPastSixMonthsRollingAndCreditRatio - numeric
	          '' , -- wHasCredit - char(1)
	          '' , -- wHasLargeDeposit - char(1)
	          '' , -- wHasSpecialApprovedCredit - char(1)
	          '' , -- wHasCreditExpired - char(1)
	          '' , -- wIsSeniorAccount - char(1)
	          0 , -- wActivePeriodInDays - int
	          '' , -- wHasMacau - char(1)
	          '' , -- wHasAustralia - char(1)
	          '' , -- wHasManila - char(1)
	          '' , -- wHasKorea - char(1)
	          '' , -- wHasVietnam - char(1)
			  '' , -- wHasCambodia - char(1)
	          '' , -- wHasForeign - char(1)
	          '' , -- wHasCNY - char(1)
	          LEFT(psmcd.wYearMonth,4), -- wYear - varchar(4)
	          RIGHT(psmcd.wYearMonth,2) , -- wMonth - varchar(2)
	          '' , -- wLocation - varchar(50)
	          0 , -- wRollingAmountHKD - numeric
	          0 , -- wCheckInCount - int
			  0 , -- wTotalCheckInAmountHKD NUMERIC(18,4), --總本金
	          0 , -- wAvgCheckInAmountHKD - numeric
			  0, -- wHighestCheckInAmountHKD - numeric
			  0, -- wCreditWinLossAmountHKD - numeric
	          ISNULL(psmcd.wMonthEndCreditAmount,0)  -- wMonthEndCreditAmount - numeric
	FROM #sPastSixMonthsCreditDetail psmcd

	SELECT *
	FROM @RtnData rd

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	   DROP TABLE #sTmpLevelList;
	IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;
	IF OBJECT_ID('tempdb..#sPastYearOperate') IS NOT NULL
	   DROP TABLE #sPastYearOperate;
	IF OBJECT_ID('tempdb..#sPastYearRollingAndWinLoss') IS NOT NULL
	   DROP TABLE #sPastYearRollingAndWinLoss;
	IF OBJECT_ID('tempdb..#sPastSixMonthsData') IS NOT NULL
	   DROP TABLE #sPastSixMonthsData;
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
	   DROP TABLE #sCurrLst;
	IF OBJECT_ID('tempdb..#sPastSixMonthsCreditDetail') IS NOT NULL
	   DROP TABLE #sPastSixMonthsCreditDetail;
	IF OBJECT_ID('tempdb..#sLocation') IS NOT NULL
	   DROP TABLE #sLocation;
	IF OBJECT_ID('tempdb..#sAllYearMonth') IS NOT NULL  
       DROP TABLE #sAllYearMonth;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL  
       DROP TABLE #tmpCurrRate;
	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL     
	   DROP TABLE #sTmpGrpLevelList;
	IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL    
	   DROP TABLE #tmpShowYear
	IF OBJECT_ID('tempdb..#sPastSixMonth') IS NOT NULL    
	   DROP TABLE #sPastSixMonth
	 IF OBJECT_ID('tempdb..#sTmpPastSixGrpLevelList') IS NOT NULL    
	   DROP TABLE #sTmpPastSixGrpLevelList

END




GO
