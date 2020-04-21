SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDWinLossRate]
(
	@pAgentCodeIn varchar(14) = ''
)
AS
BEGIN
	/*
	exec [spq].[GetRptMDWinLossRate] '1000010180'
	*/

	SET NOCOUNT ON;


	DECLARE @sAgentType VARCHAR(15),
		@sLastYearMth varchar(6) = FORMAT(DATEADD(MONTH,-1,dbo.fnUTC8Now()),'yyyyMM')

	SELECT @sAgentType = IIF(ma.wAgentType IN ('AGENT','GAMBLERS'), ma.wAgentType, 'GAMBLERS')
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn 

	CREATE TABLE #sYearMonth (
		wYearMonth VARCHAR(6),
		wStartDateTime DATETIME2,
		wEndDateTime DATETIME2
	);
    CREATE CLUSTERED INDEX idx_YearMonth
    ON #sYearMonth (wYearMonth);


	INSERT INTO #sYearMonth
    SELECT (msp.wYear + msp.wMonth), msp.wStartDateTime, msp.wEndDateTime
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95 AND
		  msp.wYear + msp.wMonth = @sLastYearMth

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
		Select distinct SY.wYearMonth AS wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1, #sYearMonth SY
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode;

	--Add the period range in temp table
	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
        wYearMth VARCHAR(6),
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn, wYearMth)
	);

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
	mal.wLvlAgentCodeIn = @pAgentCodeIn
	AND 
	(@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn))
	GROUP BY
	mal.wAgentCodeIn, mal.wLvlAgentCodeIn, ym.wYearMonth;


	--獲取近一年以來的轉碼數和上下數
	CREATE TABLE #sPastYearRollingAndWinLoss(
		wYearMonth VARCHAR(6),
		wRollingHKD NUMERIC(18,4),
		wWinLossHKD NUMERIC(18,4)
	)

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
		AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND v.wAgentCodeIn = @pAgentCodeIn))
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
		WHERE (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND v.wAgentCodeIn = @pAgentCodeIn))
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

	DECLARE @sLastMonthWinLossRatio NUMERIC(18, 4) = 0, --上月殺數率
			@sLastMonthWinLossAmountHKD NUMERIC(18,4) = 0 --上月上下數

	--上月殺數率和上下數
	SELECT @sLastMonthWinLossRatio = IIF(ISNULL(SUM(pyraw.wRollingHKD),0) = 0,0,ISNULL(SUM(pyraw.wWinLossHKD),0)/SUM(pyraw.wRollingHKD) * 100),
		   @sLastMonthWinLossAmountHKD = ISNULL(SUM(pyraw.wWinLossHKD),0)
	FROM #sPastYearRollingAndWinLoss pyraw
	WHERE pyraw.wYearMonth = @sLastYearMth 

	SELECT @sLastMonthWinLossRatio AS wLastMonthWinLossRatio
END

GO
