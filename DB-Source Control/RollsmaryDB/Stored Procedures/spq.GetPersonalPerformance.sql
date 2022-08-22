SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPersonalPerformance](
	@pAgentCodeIn VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE
		@sTargetPeriodFrom varchar(10),
		@sTargetPeriodTo varchar(10),
		@sThisPeriodFrom varchar(10),
		@sThisPeriodTo varchar(10),

		@RowNum INT,
		@wAgentCodeIn VARCHAR(14),
		@wDate date,
		@DiffDays smallint,
		@TripStart tinyint,
		@TripEnd tinyint,
		@RollAmt numeric(18,4), 
		@MaxRollAmt numeric(18,4),

		@sAgentCodeIn VARCHAR(14) = ISNULL(@pAgentCodeIn,''),
		@sTripGroupDate DATE,
		@sIsMeetTarget VARCHAR(1),
		@sMaxDate VARCHAR(10)

	DECLARE @sReturn table(
		RowNum int,
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AccountType VARCHAR(10),
		SeqNo SMALLINT,
		AccountTypeTitle NVARCHAR(50),
		TargetRollAmt numeric(18,4), 
		ThisRollAmt numeric(18,4), 
		IsMeetTarget VARCHAR(1),
		MeetTargetDate DATE,
		MeetTargetNum INT 		
	)

	
	--SELECT * FROM @sReturn
	--ORDER BY SeqNo, AccountType, AgentCName
	--RETURN;
	--for dbml

	SET @sTargetPeriodFrom = '2013-01-01'
	SET @sTargetPeriodTo = '2013-02-01'
	SET @sThisPeriodFrom = '2014-01-01'
	SET @sThisPeriodTo = '2014-02-01'

	SET @sMaxDate = '2099-12-31'

	--------------
	CREATE TABLE #tmpMaxAmt (
		wAgentCodeIn VARCHAR(14),
		MaxRollAmt numeric(18,4)
	)

	CREATE TABLE #tmpThisAmt (
		wAgentCodeIn VARCHAR(14),
		RollAmt numeric(18,4),
		TripNo INT
	)

	SELECT ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn ORDER BY wDate) RowNum ,wAgentCodeIn, wDate, PreviousGameDate = LAG(wDate, 1, NULL) OVER	(PARTITION BY wAgentCodeIn ORDER BY wDate)
		, NextGameDate = LEAD(wDate, 1, NULL) OVER	(PARTITION BY wAgentCodeIn ORDER BY wDate)
		, PreviousRollAmt = LAG(SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD), 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, RollAmt = SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD)
		INTO #sLagSelectSA
		FROM dbo.mAgentBalRollingDay
		WHERE wDate between CONVERT(DATETIME,@sThisPeriodFrom,126) AND CONVERT(DATETIME,@sThisPeriodTo,126)
		AND wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.mAgent WHERE LEFT(wAccountType, 1) IN ('S','A'))
		AND (@sAgentCodeIn = '' OR wAgentCodeIn = @sAgentCodeIn)
		GROUP BY wAgentCodeIn, wDate

	SELECT wAgentCodeIn, wDate, PreviousGameDate = LAG(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, NextGameDate = LEAD(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, PreviousRollAmt = LAG(SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD), 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, RollAmt = SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD)
		INTO #sLagSelectG
		FROM dbo.mAgentBalRollingDay
		WHERE wDate between CONVERT(DATETIME,@sThisPeriodFrom,126) AND CONVERT(DATETIME,@sThisPeriodTo,126)
		AND wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.mAgent WHERE LEFT(wAccountType, 1) ='G')
		AND (@sAgentCodeIn = '' OR wAgentCodeIn = @sAgentCodeIn)
		GROUP BY wAgentCodeIn, wDate

	
	
	CREATE TABLE #tmpThisTrip (		
		wAgentCodeIn VARCHAR(14),
		wDate date,
		RollAmt numeric(18,4), 
		AccuTripTotal numeric(18,4),
		IsMeetTarget VARCHAR(1),
		TripNo INT
	)

	CREATE TABLE #tmpThisSA (
		Lv TINYINT,
		wAgentCodeIn VARCHAR(14),
		RowNum TINYINT,
		wDate date,
		RollAmt numeric(18,4), 
		AccuTotal numeric(18,4),
		IsMeetTarget VARCHAR(1)
	)


	--// Final v2
	INSERT INTO #tmpMaxAmt
	(
	    wAgentCodeIn,
	    MaxRollAmt
	)
	SELECT wAgentCodeIn, MaxRollAmt=MAX(TranSA.RollAmt)
	FROM (
		SELECT wAgentCodeIn, abrd.wYearMth, RollAmt = SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD)
		FROM dbo.mAgentBalRollingDay abrd
		WHERE abrd.wDate BETWEEN CONVERT(DATETIME,@sTargetPeriodFrom,126) AND CONVERT(DATETIME,@sTargetPeriodTo,126)
		AND abrd.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.mAgent WHERE LEFT(wAccountType, 1) IN ('S','A'))
		AND (@sAgentCodeIn = '' OR abrd.wAgentCodeIn = @sAgentCodeIn)
		GROUP BY abrd.wAgentCodeIn, abrd.wYearMth
	) TranSA
	GROUP BY TranSA.wAgentCodeIn
	
	;WITH cteLagSelect AS(
		SELECT wAgentCodeIn, wDate, PreviousGameDate = LAG(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, NextGameDate = LEAD(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, PreviousRollAmt = LAG(SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD), 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate)
		, RollAmt = SUM(wRollingAPlayHKD) + SUM(wRollingBPlayHKD)
		FROM dbo.mAgentBalRollingDay
		WHERE wDate between CONVERT(DATETIME,@sTargetPeriodFrom,126) AND CONVERT(DATETIME,@sTargetPeriodTo,126)
		AND wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.mAgent WHERE LEFT(wAccountType, 1) ='G')
		AND (@sAgentCodeIn = '' OR wAgentCodeIn = @sAgentCodeIn)
		GROUP BY wAgentCodeIn, wDate
		),cteResult AS (
		SELECT Rn=ROW_NUMBER() OVER (ORDER BY wAgentCodeIn, wDate), wAgentCodeIn, wDate, DiffDays = DATEDIFF(DAY, PreviousGameDate, wDate)
		, TripStart = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN 1 ELSE 0 END
		, TripEnd = CASE WHEN (NextGameDate IS NULL OR DATEDIFF(DAY, wDate, NextGameDate) > 3) THEN 1 ELSE 0 END
		, LagSelect.RollAmt
		, TripTotal = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN RollAmt ELSE RollAmt + PreviousRollAmt END
		FROM cteLagSelect LagSelect
		),cteTripCount AS (
		SELECT ROW_NUMBER() OVER (PARTITION BY cteResult.wAgentCodeIn ORDER BY cteResult.wDate) TripNo, cteResult.wDate 
		,NextTripDate = LEAD(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate), cteResult.wAgentCodeIn
		FROM cteResult
		WHERE cteResult.TripStart=1
		), cteMaxAmt AS (
		SELECT cterc.TripNo,
		cterc.wDate,
		ISNULL(cterc.NextTripDate,@sMaxDate) NextTripDate,
		cterc.wAgentCodeIn,
		SUM(RollAmt) TripRollAmt
		FROM cteTripCount cterc
		INNER JOIN cteResult cter ON cter.wAgentCodeIn=cterc.wAgentCodeIn AND cter.wDate>=cterc.wDate AND cter.wDate<ISNULL(cterc.NextTripDate,@sMaxDate)
		GROUP BY cterc.TripNo,
		cterc.wDate,
		ISNULL(cterc.NextTripDate,@sMaxDate),
		cterc.wAgentCodeIn
	)
	INSERT INTO #tmpMaxAmt
	(
	    wAgentCodeIn,
	    MaxRollAmt
	)
	SELECT wAgentCodeIn, MaxTripAmt=MAX(TripRollAmt) FROM cteMaxAmt GROUP BY wAgentCodeIn


	/*

	INSERT INTO #tmpThisTrip
	(
	    RowNum,
	    wAgentCodeIn,
	    wDate,
	    DiffDays,
	    TripStart,
	    TripEnd,
	    RollAmt,
	    AccuTripTotal,
	    IsMeetTarget
	)
	SELECT Rn=ROW_NUMBER() OVER (ORDER BY LagSelect.wAgentCodeIn, wDate), LagSelect.wAgentCodeIn, wDate, DiffDays = DATEDIFF(DAY, PreviousGameDate, wDate)
	, TripStart = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN 1 ELSE 0 END
	, TripEnd = CASE WHEN (NextGameDate IS NULL OR DATEDIFF(DAY, wDate, NextGameDate) > 3) THEN 1 ELSE 0 END
	, LagSelect.RollAmt
	, TripTotal = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN RollAmt ELSE RollAmt + PreviousRollAmt END
	, IsMeetTarget = CASE WHEN (CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN RollAmt ELSE RollAmt + PreviousRollAmt END) >= tma.MaxRollAmt THEN 'Y' ELSE 'N' END 
	FROM #sLagSelectG LagSelect 
	LEFT JOIN #tmpMaxAmt tma ON tma.wAgentCodeIn=LagSelect.wAgentCodeIn
	*/

	
	-- Debug
	--SELECT * FROM #tmpThisTrip ORDER BY wAgentCodeIn, wDate


	;WITH cteResult AS (
		SELECT Rn=ROW_NUMBER() OVER (ORDER BY wAgentCodeIn, wDate), wAgentCodeIn, wDate, DiffDays = DATEDIFF(DAY, PreviousGameDate, wDate)
		, TripStart = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN 1 ELSE 0 END
		, TripEnd = CASE WHEN (NextGameDate IS NULL OR DATEDIFF(DAY, wDate, NextGameDate) > 3) THEN 1 ELSE 0 END
		, LagSelect.RollAmt
		, TripTotal = CASE WHEN (PreviousGameDate IS NULL OR DATEDIFF(DAY, PreviousGameDate, wDate) > 3) THEN RollAmt ELSE RollAmt + PreviousRollAmt END
		FROM #sLagSelectG LagSelect
	),cteTripCount AS (
		SELECT ROW_NUMBER() OVER (PARTITION BY cteResult.wAgentCodeIn ORDER BY cteResult.wDate) TripNo, cteResult.wDate 
		,NextTripDate = LEAD(wDate, 1, NULL) OVER (PARTITION BY wAgentCodeIn ORDER BY wDate), cteResult.wAgentCodeIn
		FROM cteResult
		WHERE cteResult.TripStart=1
	), cteGroupByTripNo AS (
		SELECT  ROW_NUMBER() OVER (PARTITION BY cter.wAgentCodeIn,cterc.TripNo ORDER BY cter.wAgentCodeIn) RowNum,
				cterc.TripNo,
				cter.wDate,
				cterc.wAgentCodeIn,
				cter.RollAmt
		FROM cteTripCount cterc
		INNER JOIN cteResult cter ON cter.wAgentCodeIn=cterc.wAgentCodeIn AND cter.wDate>=cterc.wDate AND cter.wDate<ISNULL(cterc.NextTripDate,@sMaxDate)	
	)
	SELECT cteGroupByTripNo.RowNum,
           cteGroupByTripNo.TripNo,
           cteGroupByTripNo.wDate,
           cteGroupByTripNo.wAgentCodeIn,
           cteGroupByTripNo.RollAmt
    INTO #sGroupByTripNo
	FROM cteGroupByTripNo
	

	;WITH cteDayAccu AS (
		SELECT 1 AS level, LagSelect.wAgentCodeIn,LagSelect.RowNum,LagSelect.wDate, LagSelect.RollAmt, AccuTotal = RollAmt ,LagSelect.TripNo
				FROM #sGroupByTripNo LagSelect 
				WHERE LagSelect.RowNum=1
				UNION ALL
				SELECT s.level+1,LagSelect.wAgentCodeIn,LagSelect.RowNum,LagSelect.wDate, LagSelect.RollAmt, AccuTotal=  LagSelect.RollAmt + s.AccuTotal  ,s.TripNo
				FROM #sGroupByTripNo LagSelect 
				INNER JOIN cteDayAccu s ON LagSelect.wAgentCodeIn = s.wAgentCodeIn AND LagSelect.TripNo=s.TripNo
				WHERE LagSelect.RowNum=s.RowNum+1
	)
	INSERT INTO #tmpThisTrip
	(
	    wAgentCodeIn,
	    wDate,
	    RollAmt,
	    AccuTripTotal,
	    IsMeetTarget,
	    TripNo
	)	
	SELECT  cteDayAccu.wAgentCodeIn,
			cteDayAccu.wDate,
			cteDayAccu.RollAmt,       
            cteDayAccu.AccuTotal,
			CASE WHEN cteDayAccu.AccuTotal >= tmp.MaxRollAmt THEN 'Y' ELSE 'N' END IsMeetTarget,
			cteDayAccu.TripNo		   
	 FROM cteDayAccu
	 INNER JOIN #tmpMaxAmt tmp ON tmp.wAgentCodeIn=cteDayAccu.wAgentCodeIn
     ORDER BY   cteDayAccu.wAgentCodeIn,cteDayAccu.TripNo

	--// SA . ThisAmt . Accu 
	;WITH cteDayAccu AS (
		SELECT 1 AS level, LagSelect.wAgentCodeIn,LagSelect.RowNum,LagSelect.wDate, LagSelect.RollAmt, AccuTotal = CASE WHEN PreviousGameDate IS NULL THEN RollAmt ELSE RollAmt + PreviousRollAmt END 
				FROM #sLagSelectSA LagSelect 
				WHERE LagSelect.RowNum=1
				UNION ALL
				SELECT s.level+1,LagSelect.wAgentCodeIn,LagSelect.RowNum,LagSelect.wDate, LagSelect.RollAmt, AccuTotal= CASE WHEN LagSelect.PreviousGameDate IS NULL THEN LagSelect.RollAmt ELSE LagSelect.RollAmt + s.AccuTotal END 
				FROM #sLagSelectSA LagSelect 
				INNER JOIN cteDayAccu s ON LagSelect.wAgentCodeIn = s.wAgentCodeIn 
				WHERE LagSelect.RowNum=s.RowNum+1
		)
		INSERT INTO #tmpThisSA
		(
		    Lv,
		    wAgentCodeIn,
		    RowNum,
		    wDate,
		    RollAmt,
		    AccuTotal,
		    IsMeetTarget
		)
		SELECT da.*, IsMeetTarget = CASE WHEN da.AccuTotal >= tma.MaxRollAmt THEN 'Y' ELSE 'N' END 
		FROM cteDayAccu da LEFT JOIN #tmpMaxAmt tma ON tma.wAgentCodeIn=da.wAgentCodeIn
		ORDER BY wAgentCodeIn,RowNum 

		-- Debug
		--SELECT * FROM #tmpThisSA ORDER BY wAgentCodeIn, wDate

		--// Final v2
		INSERT INTO #tmpThisAmt
		(
			wAgentCodeIn,
			RollAmt,
			TripNo
		)
		SELECT wAgentCodeIn, ThisAmt = SUM(wRollingAPlayHKD + wRollingBPlayHKD),1
		FROM dbo.mAgentBalRollingDay
		WHERE wDate between CONVERT(DATETIME,@sThisPeriodFrom,126) AND CONVERT(DATETIME,@sThisPeriodTo,126)
		AND wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.mAgent WHERE LEFT(wAccountType, 1) IN ('S','A'))
		AND (@sAgentCodeIn = '' OR wAgentCodeIn = @sAgentCodeIn)
		GROUP BY wAgentCodeIn
		UNION ALL	
		SELECT wAgentCodeIn, MaxRollAmt=MAX(AccuTripTotal),TripNo
		FROM #tmpThisTrip 
		GROUP BY wAgentCodeIn,TripNo

	
	--SELECT * FROM #tmpThisAmt ORDER BY wAgentCodeIn

	INSERT INTO @sReturn
	SELECT 
	    RowNum = ROW_NUMBER() OVER (ORDER BY mlu.wSeqNo, ma.wAccountType, ma.wCName),
		AgentCodeIn =ma.wAgentCodeIn,
	    ma.wAgentCode_Display,
	    AgentCName=ma.wCName,
		AccountType=ma.wAccountType,
		SeqNo=mlu.wSeqNo,
	    AccountTypeTitle=mlu.wTitle,
	    TargetRollAmt=tma.MaxRollAmt,
	    ThisRollAmt=tta.RollAmt,
	    IsMeetTarget = CASE WHEN tta.RollAmt >= tma.MaxRollAmt THEN 'Y' ELSE 'N' END
	    , MeetTargetDate = CASE WHEN LEFT(ma.wAccountType, 1) = 'G' THEN 
						(SELECT MIN(ttt.wDate) FROM #tmpThisTrip ttt WHERE ttt.wAgentCodeIn=ma.wAgentCodeIn AND ttt.IsMeetTarget='Y' AND ttt.TripNo=tta.TripNo GROUP BY ttt.wAgentCodeIn)
					ELSE 
						(SELECT MIN(ttt.wDate) FROM #tmpThisSA ttt WHERE ttt.wAgentCodeIn=ma.wAgentCodeIn AND ttt.IsMeetTarget='Y' GROUP BY ttt.wAgentCodeIn)
					END 
	    , MeetTargetNum=0
	FROM #tmpMaxAmt tma 
	INNER JOIN #tmpThisAmt  tta ON tta.wAgentCodeIn=tma.wAgentCodeIn
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn=tma.wAgentCodeIn
	INNER JOIN dbo.mLookUp mlu ON ma.wAccountType=mlu.wCode
	 WHERE mlu.wType='AGENT_ACCT_TYPE' 

	SELECT * FROM @sReturn
	ORDER BY SeqNo, AccountType, AgentCName

	IF OBJECT_ID('tempdb..#tmpMaxAmt') IS NOT NULL
		DROP TABLE #tmpMaxAmt

	IF OBJECT_ID('tempdb..#tmpThisAmt') IS NOT NULL
		DROP TABLE #tmpThisAmt

	IF OBJECT_ID('tempdb..#tmpThisSA') IS NOT NULL
		DROP TABLE #tmpThisSA

	IF OBJECT_ID('tempdb..#tmpThisTrip') IS NOT NULL
		DROP TABLE #tmpThisTrip

	IF OBJECT_ID('tempdb..#sLagSelectSA') IS NOT NULL
		DROP TABLE #sLagSelectSA

	IF OBJECT_ID('tempdb..#sLagSelectG') IS NOT NULL
		DROP TABLE #sLagSelectG

	IF OBJECT_ID('tempdb..#sGroupByTripNo') IS NOT NULL
		DROP TABLE #sGroupByTripNo 
END;
GO
