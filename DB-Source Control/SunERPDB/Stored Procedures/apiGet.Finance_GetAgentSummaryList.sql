SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentSummaryList]
(
    @pAgentCodeIn VARCHAR(14),
	@pType        VARCHAR(20),    --類型(ROLLING(轉碼數)/WINLOSS(上下數))
	@pAppType VARCHAR(20)=''

	/*
        Finance App
		2.3 Get Agent Summary List 戶口概況-戶口轉碼/戶口上下數

		Finance App V2
		7.3 Get Agent Summary List 戶口概況-戶口轉碼/戶口上下數

	   EXEC [apiGet].[Finance_GetAgentSummaryList] '10000000015824', 'ROLLING',''
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	(    
	    TotalAmountHKDCurMth   NUMERIC(18,4) NOT NULL,   -- 本月總金額
		TotalAmountHKDLastMth  NUMERIC(18,4) NOT NULL,   -- 上月總金額
		CurrCode			   VARCHAR(3),               -- 貨幣
		AmountCurMth           NUMERIC(18,4) NOT NULL,	 -- 本月金額
		AmountLastMth          NUMERIC(18,4) NOT NULL,	 -- 上月金額 
		AmountAPlayCurMth      NUMERIC(18,4) NOT NULL,	 -- 本月A數                            
		AmountAPlayLastMth     NUMERIC(18,4) NOT NULL,   -- 上月A數                            
		AmountBPlayCurMth      NUMERIC(18,4) NOT NULL,   -- 本月B數                              
		AmountBPlayLastMth     NUMERIC(18,4) NOT NULL,   -- 上月B數                          
		ShowType               VARCHAR(20),				 -- 金額類型 (ROLLING(轉碼)/ROLLING_INS(即出轉碼)/WINLOSS(上下數) 
		SelfAmountAPlayCurMth  NUMERIC(18,4) NOT NULL,   -- A數個人本月金額  
		SelfAmountAPlayLastMth NUMERIC(18,4) NOT NULL,   -- A數個人上月金額  
		SubAmountAPlayCurMth   NUMERIC(18,4) NOT NULL,   -- A數下線本月金額  
		SubAmountAPlayLastMth  NUMERIC(18,4) NOT NULL,   -- A數下線上月金額  
		SelfAmountBPlayCurMth  NUMERIC(18,4) NOT NULL,   -- B數個人本月金額  
		SelfAmountBPlayLastMth NUMERIC(18,4) NOT NULL,   -- B數個人上月金額  
		SubAmountBPlayCurMth   NUMERIC(18,4) NOT NULL,   -- B數下線本月金額  
		SubAmountBPlayLastMth  NUMERIC(18,4) NOT NULL    -- B數下線上月金額                        
	);

	
	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')


	--FOR DBML 
	 
	  --Select * from @sRtnLst
	  --RETURN

    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	--日期
	CREATE TABLE #sYearMthList (
		wYearMth VARCHAR(6),
		wMthCount INT 
	);
	----------CREATE TABLE END --------------


    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),
			@sLoopMth INT = 1,
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime


	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	WHILE @sLoopMth >= 0 BEGIN
	INSERT INTO #sYearMthList (wYearMth, wMthCount)
	   SELECT
		CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sYearMth + '01') AS DATETIME2), 112), 
		@sLoopMth

        SET @sLoopMth = @sLoopMth -1
	END

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    -- 下線戶口 ------------------	
	SELECT *
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel mal
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND
            (mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  )

	IF @pType = 'ROLLING' 
	BEGIN
	    --轉碼
		;WITH cteAllRoll AS(   
			SELECT mabrm.wAgentCodeIn,
				   syl.wMthCount,   
				   mabrm.wCurrCode,  -- 貨幣 
				   SUM(mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant) AS wRollingHKD_WithoutInstant,--轉碼HKD不包即出
				   SUM(mabrm.wRollingAPlay_WithoutInstant + mabrm.wRollingBPlay_WithoutInstant) AS wRolling_WithoutInstant,  --轉碼不包即出
				   SUM(mabrm.wRollingAPlay_WithoutInstant) AS wRollingAPlay_WithoutInstant,  --A轉碼不包即出
				   SUM(mabrm.wRollingBPlay_WithoutInstant) AS wRollingBPlay_WithoutInstant,   --B轉碼不包即出
				   SUM(mabrm.wRollingAPlay + mabrm.wRollingBPlay) AS wRolling, --A轉碼
				   SUM(mabrm.wRollingAPlay) AS wRollingAPlay, --A轉碼
				   SUM(mabrm.wRollingBPlay) AS wRollingBPlay, --B轉碼
				   SUM(mabrm.wRollingAPlay - mabrm.wRollingAPlay_WithoutInstant + mabrm.wRollingBPlay - mabrm.wRollingBPlay_WithoutInstant) AS wRolling_Instant ,--即出轉碼
				   SUM(mabrm.wRollingAPlay - mabrm.wRollingAPlay_WithoutInstant) AS wRollingAPlay_Instant,  --A即出轉碼
				   SUM(mabrm.wRollingBPlay - mabrm.wRollingBPlay_WithoutInstant) AS wRollingBPlay_Instamt   --B即出轉碼
		    FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm	 	
		    INNER JOIN #sYearMthList syl ON syl.wYearMth = mabrm.wYearMth 
		    INNER JOIN #sSubAgentCodeIn sba ON sba.wAgentCodeIn = mabrm.wAgentCodeIn
		    GROUP BY mabrm.wAgentCodeIn,syl.wMthCount,mabrm.wCurrCode
			HAVING SUM(ISNULL(mabrm.wRollingAPlay_WithoutInstant,0) + ISNULL(mabrm.wRollingBPlay_WithoutInstant,0)) <> 0 --有轉碼數的才顯示
		),cteShowTypeRoll AS(
			SELECT car.wCurrCode AS CurrCode,
			       'ROLLING' AS ShowType,
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 0, car.wRollingAPlay,0)) AS SelfAmountAPlayCurMth, --A數個人本月金額 
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 1, car.wRollingAPlay,0)) AS SelfAmountAPlayLastMth, --A數個人上月金額 
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 0, car.wRollingAPlay,0)) AS SubAmountAPlayCurMth, --A數下線本月金額 
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 1, car.wRollingAPlay,0)) AS SubAmountAPlayLastMth, --A數下線上月金額   
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 0, car.wRollingBPlay,0)) AS SelfAmountBPlayCurMth, --B數個人本月金額 
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 1, car.wRollingBPlay,0)) AS SelfAmountBPlayLastMth, --B數個人上月金額  
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 0, car.wRollingBPlay,0)) AS SubAmountBPlayCurMth, --B數下線本月金額  
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 1, car.wRollingBPlay,0)) AS SubAmountBPlayLastMth --B數下線上月金額  
			FROM cteAllRoll car
			GROUP BY car.wCurrCode

			UNION ALL

			SELECT car.wCurrCode AS CurrCode,
				   'ROLLING_INS' AS ShowType,
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 0, car.wRollingAPlay_Instant,0)) AS SelfAmountAPlayCurMth, --A數個人本月金額 
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 1, car.wRollingAPlay_Instant,0)) AS SelfAmountAPlayLastMth, --A數個人上月金額 
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 0, car.wRollingAPlay_Instant,0)) AS SubAmountAPlayCurMth, --A數下線本月金額 
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 1, car.wRollingAPlay_Instant,0)) AS SubAmountAPlayLastMth, --A數下線上月金額   
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 0, car.wRollingBPlay_Instamt,0)) AS SelfAmountBPlayCurMth, --B數個人本月金額 
				   SUM(IIF(car.wAgentCodeIn = @sAgentCodeIn AND car.wMthCount = 1, car.wRollingBPlay_Instamt,0)) AS SelfAmountBPlayLastMth, --B數個人上月金額  
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 0, car.wRollingBPlay_Instamt,0)) AS SubAmountBPlayCurMth, --B數下線本月金額  
				   SUM(IIF(car.wAgentCodeIn <> @sAgentCodeIn AND car.wMthCount = 1, car.wRollingBPlay_Instamt,0)) AS SubAmountBPlayLastMth --B數下線上月金額  
			FROM cteAllRoll car
			GROUP BY car.wCurrCode
		),cteCurrCodeRoll AS(
			--SELECT car.wCurrCode AS CurrCode,
			--	   SUM(IIF(car.wMthCount = 0,car.wRolling_WithoutInstant,0)) AS AmountCurMth,
			--	   SUM(IIF(car.wMthCount = 1,car.wRolling_WithoutInstant,0)) AS AmountLastMth,
			--	   SUM(IIF(car.wMthCount = 0,car.wRollingAPlay_WithoutInstant,0)) AS AmountAPlayCurMth,
			--	   SUM(IIF(car.wMthCount = 1,car.wRollingAPlay_WithoutInstant,0)) AS AmountAPlayLastMth,
			--	   SUM(IIF(car.wMthCount = 0,car.wRollingBPlay_WithoutInstant,0)) AS AmountBPlayCurMth,
			--	   SUM(IIF(car.wMthCount = 1,car.wRollingBPlay_WithoutInstant,0)) AS AmountBPlayLastMth
			--FROM cteAllRoll car 
			--GROUP BY car.wCurrCode

			SELECT car.wCurrCode AS CurrCode,
				   SUM(IIF(car.wMthCount = 0,car.wRolling,0)) AS AmountCurMth,
				   SUM(IIF(car.wMthCount = 1,car.wRolling,0)) AS AmountLastMth,
				   SUM(IIF(car.wMthCount = 0,car.wRollingAPlay,0)) AS AmountAPlayCurMth,
				   SUM(IIF(car.wMthCount = 1,car.wRollingAPlay,0)) AS AmountAPlayLastMth,
				   SUM(IIF(car.wMthCount = 0,car.wRollingBPlay,0)) AS AmountBPlayCurMth,
				   SUM(IIF(car.wMthCount = 1,car.wRollingBPlay,0)) AS AmountBPlayLastMth
			FROM cteAllRoll car 
			GROUP BY car.wCurrCode
		),cteTotalRoll AS(
			--SELECT SUM(IIF(car.wMthCount = 0,car.wRollingHKD_WithoutInstant,0)) AS TotalAmountHKDCurMth,
			--	   SUM(IIF(car.wMthCount = 1,car.wRollingHKD_WithoutInstant,0)) AS TotalAmountHKDLastMth
			--FROM cteAllRoll car
			SELECT (SUM(IIF(car.wMthCount = 0,car.wRolling,0)*(1/cr.wFxRate))) AS TotalAmountHKDCurMth,
				   (SUM(IIF(car.wMthCount = 1,car.wRolling,0)*(1/cr.wFxRate))) AS TotalAmountHKDLastMth
			FROM cteAllRoll car
			inner JOIN #tmpCurrRate cr ON cr.wToCurrCode = car.wCurrCode
		)
		INSERT INTO @sRtnLst (
			TotalAmountHKDCurMth,    -- 本月總金額
			TotalAmountHKDLastMth,   -- 上月總金額
			CurrCode,                -- 貨幣
			AmountCurMth,			 -- 本月金額
			AmountLastMth,			 -- 上月金額 
			AmountAPlayCurMth,		 -- 本月A數                            
			AmountAPlayLastMth,		 -- 上月A數                            
			AmountBPlayCurMth,		 -- 本月B數                              
			AmountBPlayLastMth,		 -- 上月B數                          
			ShowType,				 -- 金額類型 (ROLLING(轉碼)/ROLLING_INS(即出轉碼)/WINLOSS(上下數) 
			SelfAmountAPlayCurMth ,  -- A數個人本月金額  
			SelfAmountAPlayLastMth , -- A數個人上月金額  
			SubAmountAPlayCurMth ,   -- A數下線本月金額  
			SubAmountAPlayLastMth ,  -- A數下線上月金額  
			SelfAmountBPlayCurMth ,  -- B數個人本月金額  
			SelfAmountBPlayLastMth , -- B數個人上月金額  
			SubAmountBPlayCurMth ,   -- B數下線本月金額  
			SubAmountBPlayLastMth    -- B數下線上月金額   
		)
		SELECT
			ctr.TotalAmountHKDCurMth,    -- 本月總金額
			ctr.TotalAmountHKDLastMth,   -- 上月總金額
			cccr.CurrCode,                -- 貨幣
			cccr.AmountCurMth,			 -- 本月金額
			cccr.AmountLastMth,			 -- 上月金額 
			cccr.AmountAPlayCurMth,		 -- 本月A數                            
			cccr.AmountAPlayLastMth,		 -- 上月A數                            
			cccr.AmountBPlayCurMth,		 -- 本月B數                              
			cccr.AmountBPlayLastMth,		 -- 上月B數                          
			cstr.ShowType,				 -- 金額類型 (ROLLING(轉碼)/ROLLING_INS(即出轉碼)/WINLOSS(上下數) 
			cstr.SelfAmountAPlayCurMth ,  -- A數個人本月金額  
			cstr.SelfAmountAPlayLastMth , -- A數個人上月金額  
			cstr.SubAmountAPlayCurMth ,   -- A數下線本月金額  
			cstr.SubAmountAPlayLastMth ,  -- A數下線上月金額  
			cstr.SelfAmountBPlayCurMth ,  -- B數個人本月金額  
			cstr.SelfAmountBPlayLastMth , -- B數個人上月金額  
			cstr.SubAmountBPlayCurMth ,   -- B數下線本月金額  
			cstr.SubAmountBPlayLastMth    -- B數下線上月金額   
		FROM cteTotalRoll ctr
		INNER JOIN cteCurrCodeRoll cccr ON 1 = 1
		INNER JOIN cteShowTypeRoll cstr ON cstr.CurrCode = cccr.CurrCode

	END

	IF @pType = 'WINLOSS' 
	BEGIN
        --上下數
		;WITH cteAllWinLoss AS(   
			SELECT mabrm.wAgentCodeIn,
				   syl.wMthCount,   
				   mabrm.wCurrCode,  -- 貨幣 
				   SUM(mabrm.wWinLossAPlayHKD + mabrm.wWinLossBPlayHKD) AS wWinLossHKD,--上下數HKD
				   SUM(mabrm.wWinLossAPlay + mabrm.wWinLossBPlay) AS wWinLoss,  --上下數
				   SUM(mabrm.wWinLossAPlay) AS wWinLossAPlay, --A數上下數
				   SUM(mabrm.wWinLossBPlay) AS wWinLossBPlay --B數上下數
		    FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm	 	
		    INNER JOIN #sYearMthList syl ON syl.wYearMth = mabrm.wYearMth 
		    INNER JOIN #sSubAgentCodeIn sba ON sba.wAgentCodeIn = mabrm.wAgentCodeIn
		    GROUP BY mabrm.wAgentCodeIn,syl.wMthCount,mabrm.wCurrCode
			HAVING SUM(ISNULL(mabrm.wWinLossAPlayHKD,0) + ISNULL(mabrm.wWinLossBPlayHKD,0)) <> 0 --有上下數的才顯示
		),cteCurrCodeWinLoss AS(
			SELECT caw.wCurrCode AS CurrCode,
				   SUM(IIF(caw.wMthCount = 0,caw.wWinLoss,0)) AS AmountCurMth,
				   SUM(IIF(caw.wMthCount = 1,caw.wWinLoss,0)) AS AmountLastMth,
				   SUM(IIF(caw.wMthCount = 0,caw.wWinLossAPlay,0)) AS AmountAPlayCurMth,
				   SUM(IIF(caw.wMthCount = 1,caw.wWinLossAPlay,0)) AS AmountAPlayLastMth,
				   SUM(IIF(caw.wMthCount = 0,caw.wWinLossBPlay,0)) AS AmountBPlayCurMth,
				   SUM(IIF(caw.wMthCount = 1,caw.wWinLossBPlay,0)) AS AmountBPlayLastMth,
				   'WINLOSS' AS ShowType,
				   SUM(IIF(caw.wAgentCodeIn = @sAgentCodeIn AND caw.wMthCount = 0, caw.wWinLossAPlay,0)) AS SelfAmountAPlayCurMth, --A數個人本月金額 
				   SUM(IIF(caw.wAgentCodeIn = @sAgentCodeIn AND caw.wMthCount = 1, caw.wWinLossAPlay,0)) AS SelfAmountAPlayLastMth, --A數個人上月金額 
				   SUM(IIF(caw.wAgentCodeIn <> @sAgentCodeIn AND caw.wMthCount = 0, caw.wWinLossAPlay,0)) AS SubAmountAPlayCurMth, --A數下線本月金額 
				   SUM(IIF(caw.wAgentCodeIn <> @sAgentCodeIn AND caw.wMthCount = 1, caw.wWinLossAPlay,0)) AS SubAmountAPlayLastMth, --A數下線上月金額   
				   SUM(IIF(caw.wAgentCodeIn = @sAgentCodeIn AND caw.wMthCount = 0, caw.wWinLossBPlay,0)) AS SelfAmountBPlayCurMth, --B數個人本月金額 
				   SUM(IIF(caw.wAgentCodeIn = @sAgentCodeIn AND caw.wMthCount = 1, caw.wWinLossBPlay,0)) AS SelfAmountBPlayLastMth, --B數個人上月金額  
				   SUM(IIF(caw.wAgentCodeIn <> @sAgentCodeIn AND caw.wMthCount = 0, caw.wWinLossBPlay,0)) AS SubAmountBPlayCurMth, --B數下線本月金額  
				   SUM(IIF(caw.wAgentCodeIn <> @sAgentCodeIn AND caw.wMthCount = 1, caw.wWinLossBPlay,0)) AS SubAmountBPlayLastMth --B數下線上月金額  
			FROM cteAllWinLoss caw 
			GROUP BY caw.wCurrCode
		),cteTotalWinLoss AS(
			SELECT SUM(IIF(caw.wMthCount = 0,caw.wWinLossHKD,0)) AS TotalAmountHKDCurMth,
				   SUM(IIF(caw.wMthCount = 1,caw.wWinLossHKD,0)) AS TotalAmountHKDLastMth
			FROM cteAllWinLoss caw
		)

		INSERT INTO @sRtnLst (
			TotalAmountHKDCurMth,    -- 本月總金額
			TotalAmountHKDLastMth,   -- 上月總金額
			CurrCode,                -- 貨幣
			AmountCurMth,			 -- 本月金額
			AmountLastMth,			 -- 上月金額 
			AmountAPlayCurMth,		 -- 本月A數                            
			AmountAPlayLastMth,		 -- 上月A數                            
			AmountBPlayCurMth,		 -- 本月B數                              
			AmountBPlayLastMth,		 -- 上月B數                          
			ShowType,				 -- 金額類型 (ROLLING(轉碼)/ROLLING_INS(即出轉碼)/WINLOSS(上下數) 
			SelfAmountAPlayCurMth ,  -- A數個人本月金額  
			SelfAmountAPlayLastMth , -- A數個人上月金額  
			SubAmountAPlayCurMth ,   -- A數下線本月金額  
			SubAmountAPlayLastMth ,  -- A數下線上月金額  
			SelfAmountBPlayCurMth ,  -- B數個人本月金額  
			SelfAmountBPlayLastMth , -- B數個人上月金額  
			SubAmountBPlayCurMth ,   -- B數下線本月金額  
			SubAmountBPlayLastMth    -- B數下線上月金額   
		)
		SELECT
			ctw.TotalAmountHKDCurMth,    -- 本月總金額
			ctw.TotalAmountHKDLastMth,   -- 上月總金額
			cccw.CurrCode,                -- 貨幣
			cccw.AmountCurMth,			 -- 本月金額
			cccw.AmountLastMth,			 -- 上月金額 
			cccw.AmountAPlayCurMth,		 -- 本月A數                            
			cccw.AmountAPlayLastMth,		 -- 上月A數                            
			cccw.AmountBPlayCurMth,		 -- 本月B數                              
			cccw.AmountBPlayLastMth,		 -- 上月B數                          
			cccw.ShowType,				 -- 金額類型 (ROLLING(轉碼)/ROLLING_INS(即出轉碼)/WINLOSS(上下數) 
			cccw.SelfAmountAPlayCurMth ,  -- A數個人本月金額  
			cccw.SelfAmountAPlayLastMth , -- A數個人上月金額  
			cccw.SubAmountAPlayCurMth ,   -- A數下線本月金額  
			cccw.SubAmountAPlayLastMth ,  -- A數下線上月金額  
			cccw.SelfAmountBPlayCurMth ,  -- B數個人本月金額  
			cccw.SelfAmountBPlayLastMth , -- B數個人上月金額  
			cccw.SubAmountBPlayCurMth ,   -- B數下線本月金額  
			cccw.SubAmountBPlayLastMth    -- B數下線上月金額   
		FROM cteTotalWinLoss ctw
		INNER JOIN cteCurrCodeWinLoss cccw ON 1 = 1

	END

	SELECT * 
	FROM @sRtnLst

	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END

GO
