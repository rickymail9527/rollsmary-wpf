SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSMSDailyAccount_All_WinLoss]
    (
      -- EXEC spa.SetSMSDailyAccount_All_WinLoss '2018-01-8', 0,1000000000, 'SMS_DAILY_ACCOUNT_ALL_WINLOSS','','','N','', 0, ''
      @pDate DATE ,
      @pMainCompNo INT ,
      @pUpdby BIGINT ,
      @pSMSType VARCHAR(50) ,
      @pSMSGrp VARCHAR(50) ,
      @pUserType VARCHAR(10) ,
      @pNoOp CHAR(1) = 'N' ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS --DECLARE @pDate DATE = '2018-09-01' ,
--    @pMainCompNo INT = 10 ,
--    @pUpdby BIGINT = 1000000000 ,
--    @pSMSType VARCHAR(50) = 'SMS_DAILY_ACCOUNT_ALL_WINLOSS' ,
--    @pSMSGrp VARCHAR(50) = '' ,
--    @pUserType VARCHAR(10) = '' ,
--    @pNoOp CHAR(1)		 = 'N' ,
--    @pNonceToken VARCHAR(64) ,
--    @pErrCode INT		 = 0 ,
--    @pErrMsg NVARCHAR(200);
    
    SET NOCOUNT ON;
    
    DECLARE @sExcludeCompLst TABLE ( wCompNo INT );
    DECLARE @sEarlyMthEndCompLst TABLE ( wCompNo INT );
    DECLARE @sCustWinLossCompLst TABLE ( wCompNo INT );
    DECLARE @sCompWinLossCompLst TABLE ( wCompNo INT );

    -- 不包括CompNo List
    INSERT  INTO @sExcludeCompLst
            ( wCompNo
            )
            SELECT  CAST(item AS INT)
            FROM    dbo.fnSplit('15, 19, 22, 24, 60, 62, 95, 38, 41, 96, 97', ',');	  
    
    WITH    cteEarlyOneDaySettle
              AS ( SELECT  DISTINCT
                            wCompNo
                   FROM     dbo.mAccountingSettle
                   WHERE    wStatus = 'A'
                            AND wType = 'WINLOSS_SMS_EARLY_MTHEND'
                            AND wEffectYearMth <= FORMAT(@pDate, 'yyyyMM')
                            AND ( wExpiryYearMth = ''
                                  OR wExpiryYearMth >= FORMAT(@pDate, 'yyyyMM')
                                )
                 )
        -- 月前一天Month End
    INSERT  INTO @sEarlyMthEndCompLst
            ( wCompNo
            )
            SELECT  wCompNo
            FROM    cteEarlyOneDaySettle;
         --   WHERE   wCompNo NOT IN ( 52, 43 );

     --       SELECT  CAST(item AS INT)
     --       FROM    dbo.fnSplit('40, 51,52, 25, 26, 85, 27, 33, 34, 36, 43, 90', ',');
			    
	-- 取 場面上下數  (A+B)
    INSERT  INTO @sCustWinLossCompLst
            ( wCompNo
            )
            SELECT  CAST(item AS INT)
            FROM    dbo.fnSplit('10, 50, 61, 70, 90, 16, 86, 21, 29, 23, 25,26, 28, 80, 85, 27, 31, 51, 53, 35, 42, 52', ',');

    
	-- 取 賭場上下數 -> 上下數
    INSERT  INTO @sCompWinLossCompLst
            ( wCompNo
            )
            SELECT  CAST(item AS INT)
            FROM    dbo.fnSplit('18, 40, 33, 34, 36, 43, 30', ',');



    SELECT  ecwltr.wType ,
            ecwltr.wCode ,
            ecwltr.wRatio ,
            ecwltr.wYearMth ,
            N'(佔' + CAST(ecwltr.wRatio AS NVARCHAR(30)) + '%)' AS wContent
    INTO    #sRatio
    FROM    dbo.eCompWinLossTranRatio AS ecwltr
    WHERE   ecwltr.wStatus = 'A'
            AND ecwltr.wYearMth = FORMAT(@pDate, 'yyyyMM');


-- Test---------------------------
--SELECT  *
--FROM    #sRatio;
--SELECT  * FROM    dbo.mCompany;

/*
WITH    cteCompWinLossTranRatio
          AS ( SELECT   '25' AS wCode ,
                        CAST(79.52 AS NUMERIC(18, 2)) AS wRatio
               UNION
               SELECT   '85' ,
                        99.79
               UNION
               SELECT   '21' ,
                        99.25
               UNION
               SELECT   '40' ,
                        89.50
               UNION
               SELECT   '18' ,
                        85.95
               UNION
               SELECT   '36' ,
                        99.01
               UNION
               SELECT   '43' ,
                        82.66
             )
    SELECT  'COMP' AS wType ,
            ecwltr.wCode ,
            ecwltr.wRatio ,
            FORMAT(@pDate, 'yyyyMM') AS wYearMth ,
            N'(佔' + CAST(ecwltr.wRatio AS NVARCHAR(30)) + '%)' AS wContent
    INTO    #sRatio
    FROM    cteCompWinLossTranRatio AS ecwltr; 

----------------------------------
*/



    DECLARE @sBeginTranCount INT = 0 ,
        @sLoopStart INT = 1;

    
    DECLARE @sMessage NVARCHAR(4000) = '';
    DECLARE @sUpdbyID VARCHAR(15);

    DECLARE @sCompCName NVARCHAR(30) ,
        @sSpecialContent NVARCHAR(200);


    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

    DECLARE @sLastMonth DATE;
    DECLARE @sLastYear DATE;   

    SET @sLastMonth = DATEADD(MONTH, -1, @pDate);
 -- (上月)
    SET @sLastYear = DATEADD(YEAR, -1, @pDate);
		-- (上年同月)


    DECLARE @sMonthVisit NUMERIC	    = 0 ,
        @sLastMonthVisit NUMERIC	    = 0 ,
        @sTotVisit NUMERIC	    = 0 ,
        @sVisitRateComparedToLastMonth NUMERIC(18, 2) = 0;

    DECLARE @sTotADailyWinLoss NUMERIC(18, 4) = 0 ,
        @sTotBDailyWinLoss NUMERIC(18, 4)= 0 ,
        @sTotAMonthlyWinLoss NUMERIC(18, 4)= 0 ,
        @sTotBMonthlyWinLoss NUMERIC(18, 4)= 0 ,
        @sTotARealDailyRolling NUMERIC(18, 4)= 0 ,
        @sTotBRealDailyRolling NUMERIC(18, 4)= 0 ,
        @sTotARealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sTotBRealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sTotLastARealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sTotLastBRealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sTotLastYearARealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sTotLastYearBRealMonthlyRolling NUMERIC(18, 4) = 0 ,
        @sLastDateAPlayRolling NUMERIC(18, 4)= 0 ,
        @sLastDateBPlayRolling NUMERIC(18, 4)= 0;

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
	
  

    SET @sLastMonth = DATEADD(MONTH, -1, @pDate);
	-- (上月)
	   
    SET @sLastYear = DATEADD(YEAR, -1, @pDate);
		-- (上年同月)


    SELECT  @sUpdbyID = mu.wUsrId
    FROM    dbo.mUsr mu
    WHERE   mu.RowID = @pUpdby;
	 

    DECLARE @pYearMth VARCHAR(6);
    DECLARE @sStartDate DATE;
    DECLARE @sEndDate DATE;
    DECLARE @sCurrencyDate DATE;
    DECLARE @sDailyWL NUMERIC(18, 4)= 0;
    DECLARE @sMonthlyWL NUMERIC(18, 4)= 0;
    DECLARE @sBuyChipAmt NUMERIC(18, 4)= 0;

    DECLARE @sLastMthOfYearMth VARCHAR(6);
    DECLARE @sLastMthStartDate DATE;
    DECLARE @sLastMthEndDate DATE;

    DECLARE @sLastYearOfYearMth VARCHAR(6);
    DECLARE @sLastYearStartDate DATE;
    DECLARE @sLastYearEndDate DATE;

    CREATE TABLE #sCompanyLstWithRate
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(30) ,
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );
	
    CREATE TABLE #sCompanyLstWithRateOrg
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(30) ,
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );

    DECLARE @sCurrRate TABLE
        (
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );

   

    CREATE TABLE #sSettlePeriod
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );

    CREATE TABLE #sSettlePeriodRolling
        (
          wCompNo INT ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wLocationGrp VARCHAR(15)
        );

    CREATE TABLE #sLastSettlePeriodRolling
        (
          wCompNo INT ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL
        );
    CREATE TABLE #sLastYearSettlePeriodRolling
        (
          wCompNo INT ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL
        );


    CREATE TABLE #sSettlePeriodByLastMth
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );

    CREATE TABLE #sSettlePeriodByLastYear
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );

    CREATE TABLE #sCompanyLstWithRateByLastMth
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(30) ,
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );

    CREATE TABLE #sCompanyLstWithRateByLastYear
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(30) ,
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );

    BEGIN TRY
        SET @pYearMth = CONVERT(VARCHAR(6), @pDate, 112);
        SET @sStartDate = CONVERT(DATE, @pYearMth + '01', 112);
        SET @sCurrencyDate = DATEADD(DAY, -1, @sStartDate);
        SET @sEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sStartDate));

        SET @sStartDate = CONVERT(DATE, @pYearMth + '01', 112);

        INSERT  #sSettlePeriodRolling
                ( wCompNo ,
                  wStartDate ,
                  wEndDate ,
                  wLocationGrp
	            )
                SELECT DISTINCT
                        sp.wCompNo ,
                        sp.wStartDate ,
                        sp.wEndDate ,
                        mc.wLocationGrp
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = sp.wCompNo
                WHERE   sp.wYear + sp.wMonth = @pYearMth;


        INSERT  #sLastSettlePeriodRolling
                ( wCompNo ,
                  wStartDate ,
                  wEndDate
	            )
                SELECT DISTINCT
                        wCompNo ,
                        wStartDate ,
                        wEndDate
                FROM    dbo.mSettlePeriod
                WHERE   wYear + wMonth = FORMAT(@sLastMonth, 'yyyyMM');

        INSERT  #sLastYearSettlePeriodRolling
                ( wCompNo ,
                  wStartDate ,
                  wEndDate
	            )
                SELECT DISTINCT
                        wCompNo ,
                        wStartDate ,
                        wEndDate
                FROM    dbo.mSettlePeriod
                WHERE   wYear + wMonth = FORMAT(@sLastYear, 'yyyyMM');


			
        INSERT  INTO @sCurrRate
                ( wCurrCode ,
                  wToCurrCode ,
                  wFxRate ,
                  wFxRateDivide
                )
                SELECT  fgcla.wCurr ,
                        fgcla.wToCurr ,
                        fgcla.wFxRate ,
                        fgcla.wFxRateDivide
                FROM    dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') AS fgcla;

        INSERT  INTO #sCompanyLstWithRate
                ( wCompNo ,
                  wLocationGrp ,
                  wCurrCode ,
                  wToCurrCode ,
                  wFxRate ,
                  wFxRateDivide
                )
                SELECT  mc.wCompNo ,
                        mc.wLocationGrp ,
                        cu.wCurrCode ,
                        cu.wToCurrCode ,
                        cu.wFxRate ,
                        cu.wFxRateDivide
                FROM    dbo.mCompany mc
                        CROSS JOIN @sCurrRate cu
                WHERE   mc.wCompNo NOT IN ( SELECT  wCompNo
                                            FROM    @sExcludeCompLst )
                        AND mc.wStatus = 'A';

        IF ( ISNULL(@pYearMth, '') <> '' )
            BEGIN
                INSERT  INTO #sSettlePeriod
                        ( wCompNo ,
                          wLocationGrp ,
                          wStartDate ,
                          wEndDate ,
                          wYearMth
                        )
                        SELECT  mc.wCompNo ,
                                mc.wLocationGrp ,
                                @sStartDate ,
                                @sEndDate ,
                                @pYearMth AS wYearMth
                        FROM    dbo.mCompany mc
                        WHERE   mc.wStatus = 'A'
                                AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                                        FROM    @sExcludeCompLst );

    -- 上月最後一日 至 下個月月尾前一日
                UPDATE  s
                SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
                        s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
                FROM    #sSettlePeriod s
                        INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;
                
            END;
	
	 INSERT  INTO #sCompanyLstWithRateOrg
                ( wCompNo ,
                  wLocationGrp ,
                  wCurrCode ,
                  wToCurrCode ,
                  wFxRate ,
                  wFxRateDivide
                )
                SELECT  wCompNo ,
                        wLocationGrp ,
                        wCurrCode ,
                        wToCurrCode ,
                        wFxRate ,
                        wFxRateDivide
                FROM    #sCompanyLstWithRate;


        UPDATE  c
        SET     c.wFxRate = 1 ,
                c.wFxRateDivide = 1
        FROM    #sCompanyLstWithRate c
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = c.wCompNo
--AND mc.wStatus = 'A'
        WHERE   c.wCurrCode = 'CNY'
                AND c.wToCurrCode = 'HKD'
                AND mc.wLocationGrp NOT IN ( 'philip01', 'philip02' );

--SELECT * FROM #sSettlePeriod  WHERE wCompNo IN (33,34);

        SELECT  @sStartDate = MIN(wStartDate) ,
                @sEndDate = MAX(wEndDate)
        FROM    #sSettlePeriod;

	
	-- For Last Month Rolling---------------------------------------------------------------
	
        WITH    cteCurrRate
                  AS ( SELECT   fgcla.wCurr ,
                                fgcla.wToCurr ,
                                fgcla.wFxRate ,
                                fgcla.wFxRateDivide
                       FROM     dbo.fnGetCurrList('', 'HKD', FORMAT(@sLastMonth, 'yyyyMM'), '', '') AS fgcla
                     )
            INSERT  INTO #sCompanyLstWithRateByLastMth
                    ( wCompNo ,
                      wLocationGrp ,
                      wCurrCode ,
                      wToCurrCode ,
                      wFxRate ,
                      wFxRateDivide
                    )
                    SELECT  mc.wCompNo ,
                            mc.wLocationGrp ,
                            cu.wCurr ,
                            cu.wToCurr ,
                            cu.wFxRate ,
                            cu.wFxRateDivide
                    FROM    #sCompanyLstWithRate mc
                            CROSS JOIN cteCurrRate cu;
     
        SET @sLastMthOfYearMth = FORMAT(@sLastMonth, 'yyyyMM');
        SET @sLastMthStartDate = CONVERT(DATE, @sLastMthOfYearMth + '01', 112);    
        SET @sLastMthEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastMthStartDate));      
		   
        INSERT  INTO #sSettlePeriodByLastMth
                ( wCompNo ,
                  wLocationGrp ,
                  wStartDate ,
                  wEndDate ,
                  wYearMth
                )
                SELECT  mc.wCompNo ,
                        mc.wLocationGrp ,
                        @sLastMthStartDate ,
                        @sLastMthEndDate ,
                        @sLastMthOfYearMth AS wYearMth
                FROM    #sCompanyLstWithRateByLastMth mc;
                    

    -- 上月最後一日 至 下個月月尾前一日
        UPDATE  s
        SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
                s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
        FROM    #sSettlePeriodByLastMth s
                INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;
	

        UPDATE  c
        SET     c.wFxRate = 1 ,
                c.wFxRateDivide = 1
        FROM    #sCompanyLstWithRateByLastMth c
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = c.wCompNo
        WHERE   c.wCurrCode = 'CNY'
                AND c.wToCurrCode = 'HKD'
                AND mc.wLocationGrp NOT IN ( 'philip01', 'philip02' );

        SELECT  @sLastMthStartDate = MIN(wStartDate) ,
                @sLastMthEndDate = MAX(wEndDate)
        FROM    #sSettlePeriodByLastMth;

	-------------------------------------------------------------------------------------------------------------------

	-- For Last Year Rolling Setting---------------------------------------------------------------
	
        WITH    cteCurrRate
                  AS ( SELECT   fgcla.wCurr ,
                                fgcla.wToCurr ,
                                fgcla.wFxRate ,
                                fgcla.wFxRateDivide
                       FROM     dbo.fnGetCurrList('', 'HKD', FORMAT(@sLastYear, 'yyyyMM'), '', '') AS fgcla
                     )
            INSERT  INTO #sCompanyLstWithRateByLastYear
                    ( wCompNo ,
                      wLocationGrp ,
                      wCurrCode ,
                      wToCurrCode ,
                      wFxRate ,
                      wFxRateDivide
                    )
                    SELECT  mc.wCompNo ,
                            mc.wLocationGrp ,
                            cu.wCurr ,
                            cu.wToCurr ,
                            cu.wFxRate ,
                            cu.wFxRateDivide
                    FROM    #sCompanyLstWithRate mc
                            CROSS JOIN cteCurrRate cu;
     
        SET @sLastYearOfYearMth = FORMAT(@sLastYear, 'yyyyMM');
        SET @sLastYearStartDate = CONVERT(DATE, @sLastYearOfYearMth + '01', 112);    
        SET @sLastYearEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastYearStartDate));      
		   
        INSERT  INTO #sSettlePeriodByLastYear
                ( wCompNo ,
                  wLocationGrp ,
                  wStartDate ,
                  wEndDate ,
                  wYearMth
                )
                SELECT  mc.wCompNo ,
                        mc.wLocationGrp ,
                        @sLastYearStartDate ,
                        @sLastYearEndDate ,
                        @sLastYearOfYearMth AS wYearMth
                FROM    #sCompanyLstWithRateByLastYear mc;
                    

    -- 上月最後一日 至 下個月月尾前一日
        UPDATE  s
        SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
                s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
        FROM    #sSettlePeriodByLastYear s
                INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;
	

        UPDATE  c
        SET     c.wFxRate = 1 ,
                c.wFxRateDivide = 1
        FROM    #sCompanyLstWithRateByLastYear c
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = c.wCompNo
        WHERE   c.wCurrCode = 'CNY'
                AND c.wToCurrCode = 'HKD'
                AND mc.wLocationGrp NOT IN ( 'philip01', 'philip02' );

        SELECT  @sLastYearStartDate = MIN(wStartDate) ,
                @sLastYearEndDate = MAX(wEndDate)
        FROM    #sSettlePeriodByLastYear;
	--------------------------------
	
  /*  UPDATE  ra
    SET     ra.wFxRate = CASE WHEN ra.wLocationGrp IN ( 'philip01', 'philip02' ) THEN 1
                              ELSE ra.wFxRate
                         END ,
            ra.wFxRateDivide = CASE WHEN ra.wLocationGrp NOT IN ( 'philip01', 'philip02' ) THEN 1
                                    ELSE ra.wFxRateDivide
                               END
    FROM    #sCompanyLstWithRate ra;

    UPDATE  ra
    SET     ra.wFxRate = CASE WHEN ra.wLocationGrp IN ( 'philip01', 'philip02' ) THEN 1
                              ELSE ra.wFxRate
                         END ,
            ra.wFxRateDivide = CASE WHEN ra.wLocationGrp NOT IN ( 'philip01', 'philip02' ) THEN 1
                                    ELSE ra.wFxRateDivide
                               END
    FROM    #sCompanyLstWithRateByLastMth ra;

    UPDATE  ra
    SET     ra.wFxRate = CASE WHEN ra.wLocationGrp IN ( 'philip01', 'philip02' ) THEN 1
                              ELSE ra.wFxRate
                         END ,
            ra.wFxRateDivide = CASE WHEN ra.wLocationGrp NOT IN ( 'philip01', 'philip02' ) THEN 1
                                    ELSE ra.wFxRateDivide
                               END
    FROM    #sCompanyLstWithRateByLastYear ra;*/
	-----------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #tmpPitTranWinLoss(
		PitTranRowID BIGINT,
		wDate DATE,
		wCompNo INT,
		wCurrCode VARCHAR(3),
		wWinLoss NUMERIC(18,4),
		wRollTranNo VARCHAR(14)
	)

	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			pt.CompNo, 
			pt.CageCodeIn, 
			ptr.PitDate, 
			ptr.PitYear, 
			ptr.PitMonth, 
			pt.RollTranNo, 
			pt.CurrCode, 
			pt.FxRate, 
			ptr.WinLoss 
		FROM sunerp.dbo.PitTranRoll ptr
		INNER JOIN SUNERP.dbo.PitTran pt
			ON pt.RowID = ptr.PitTranRID
		WHERE    ptr.PitDate >= @sStartDate
                                AND ptr.PitDate <= @sEndDate
	)
	INSERT INTO #tmpPitTranWinLoss
	(
	    PitTranRowID,
	    wDate,
	    wCompNo,
	    wCurrCode,
	    wWinLoss,
		wRollTranNo
	)
	SELECT cptr.PitTranRID,
		cptr.PitDate,
		cptr.CompNo,
		cptr.CurrCode,
		cptr.WinLoss,
		cptr.RollTranNo
	FROM cteTmpPitTranRoll cptr
	WHERE cptr.RowNum = 1
	AND cptr.PitDate >= @sStartDate
    AND cptr.PitDate <= @sEndDate

	-- 場面數 (A+ B)
        ;WITH    cteWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                cwl.wCurrCode ,
                                cwl.wWinLoss
                       FROM     #tmpPitTranWinLoss cwl
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                       WHERE    cwl.wDate >= @sStartDate
                                AND cwl.wDate <= @sEndDate
                        --AND s.wLocationGrp IN ( 'philip01', 'philip02', 'vietnam' )
                            --    AND s.wLocationGrp IN ( 'philip01', 'viet01' )		-- Date: 12/07/2018 Change Logic viet01 to  賭場 --> 公務數
                                AND s.wLocationGrp IN ( 'philip01' )
                     ),
                cteLastWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLoss * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                               ELSE 1 / mc.wFxRateDivide
                                                          END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= DATEADD(DAY, -1, @pDate)
                       GROUP BY cwl.wCompNo
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLoss * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                               ELSE 1 / mc.wFxRateDivide
                                                          END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= @pDate
                       GROUP BY cwl.wCompNo
                     ),
                cteCurrRoll
                  AS ( SELECT   rd.wCompNo ,
                                rd.wCageCodeIn ,
                                SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
                       FROM     dbo.eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = rd.wCompNo
                                                                      AND mc.wCurrCode = rd.wCurrCode
                                INNER JOIN #sSettlePeriodRolling sp ON sp.wCompNo = rd.wCompNo
                                                                       AND rd.wDate >= sp.wStartDate
                                                                       AND rd.wDate <= @pDate
                       WHERE    rr.wRollRatio <> 0
                                AND sp.wLocationGrp IN ( 'philip02' )
                       GROUP BY rd.wCompNo ,
                                rd.wCageCodeIn

			   /* SELECT   r.wCompNo ,
                            CAST(SUM(ISNULL(r.wRollingAPlayHKD + r.wRollingBPlayHKD, 0)) AS NUMERIC(18, 6)) / 10000 AS wRolling
                           -- CAST(SUM(ISNULL(( r.wRollingAPlay + r.wRollingBPlay ), 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                           --                                                                    ELSE 1 / mc.wFxRateDivide
                           --                                                               END )) AS NUMERIC(18, 6)) / 10000 AS wRolling
                   FROM     dbo.mAgentBalRollingDay r
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                                  AND mc.wCurrCode = r.wCurrCode
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = r.wCompNo
                                                            AND r.wDate >= sp.wStartDate
                                                            AND r.wDate <= @pDate
                   WHERE    sp.wLocationGrp IN ( 'philip02' )
                   GROUP BY r.wCompNo */
                     ),
                cteCurrRollRoundDown
                  AS ( SELECT   wCompNo ,
                                wCageCodeIn ,
                                ROUND(wRolling, 0, 1) AS wRolling
                       FROM     cteCurrRoll
                     ),
                cteCurrRolling
                  AS ( SELECT   wCompNo ,
                                SUM(wRolling) AS wRolling
                       FROM     cteCurrRollRoundDown
                       GROUP BY wCompNo
                     ),
                cteMergeLst
                  AS ( SELECT   wCompNo
                       FROM     cteLastWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrRolling
                     ),
	    -- 公務數
                cteCompWinLoss
                  AS ( SELECT   cwlt.wDate ,
                                cwlt.wCompNo ,
                                cwltd.wCurrCode ,
                                cwltd.wWinLossAmt * -1 AS wWinLoss ,
                                cwltd.wCasinoWinLossAmt * -1 AS wCasinoWinLoss ,
                        --CASE WHEN cwlt.wCompNo IN (33,34,36,43) THEN 0 ELSE cwltd.wBuyChipAmt END AS wBuyChipAmt
                                CASE WHEN s.wLocationGrp IN ( 'philip02' ) THEN 0
                                     ELSE cwltd.wBuyChipAmt
                                END AS wBuyChipAmt
                       -- cwltd.wBuyChipAmt
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate >= @sStartDate
                                AND cwlt.wDate <= @sEndDate
                        --AND s.wLocationGrp NOT IN ( 'philip02' )
                        --AND s.wLocationGrp NOT IN ( 'philip01', 'philip02', 'vietnam' )
                        --AND s.wLocationGrp NOT IN ( 'vietnam' )										
                     ),
                cteLastCompWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                              --  WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0	-- Change Logic 12/07/2018  R#29985 越南要由場面數改用公務數
                                                WHEN sp.wLocationGrp IN ( 'philip01' ) THEN 0
                                                ELSE cwl.wCasinoWinLoss
                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                          ELSE 1 / mc.wFxRateDivide
                                                     END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= DATEADD(DAY, -1, @pDate)
                       GROUP BY cwl.wCompNo
                     ),
                cteCurrCompWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                              --  WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0	-- Change Logic 12/07/2018  R#29985 越南要由場面數改用公務數
                                                WHEN sp.wLocationGrp IN ( 'philip01' ) THEN 0
                                                ELSE cwl.wCasinoWinLoss
                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                          ELSE 1 / mc.wFxRateDivide
                                                     END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= @pDate
                       GROUP BY cwl.wCompNo
                     ),
                cteCurrCompBuyChip
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(ISNULL(cwl.wBuyChipAmt, 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                             ELSE 1 / mc.wFxRateDivide
                                                                        END )) AS NUMERIC(18, 6)) / 10000 AS wBuyChipAmt
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= @pDate
                       GROUP BY cwl.wCompNo
                     ),
                cteMergeCompLst
                  AS ( SELECT   wCompNo
                       FROM     cteLastCompWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrCompWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrCompBuyChip
                     ),
                cteWL
                  AS ( ( SELECT mgcomp.wCompNo ,
                                SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1) - ROUND(ISNULL(lcwl.wWinLoss, 0), 0, 1)) AS wWinlossDay ,
                                SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1)) AS wWinlossMth ,
                                SUM(ISNULL(cr.wRolling, 0)) AS wBuyChipAmtMth
                         FROM   cteMergeLst mgcomp
                                LEFT JOIN cteCurrWinLoss ccwl ON ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteLastWinLoss lcwl ON lcwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrRolling cr ON cr.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wCompNo
                       )
                       UNION ALL
                       ( SELECT mgcomp.wCompNo ,
                                SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1) - ROUND(ISNULL(lcwl.wWinLoss, 0), 0, 1)) AS wWinlossDay ,
                                SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1)) AS wWinlossMth ,
                                SUM(ISNULL(cbc.wBuyChipAmt, 0)) AS wBuyChipAmtMth
                         FROM   cteMergeCompLst mgcomp
                                LEFT JOIN cteCurrCompWinLoss ccwl ON ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteLastCompWinLoss lcwl ON lcwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrCompBuyChip cbc ON cbc.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wCompNo
                       )
                     ),
                cteWinLossAdj
                  AS ( SELECT   wl.wCompNo ,
                                wl.wWinlossDay ,
                                wl.wWinlossMth ,
                                ROUND(wl.wBuyChipAmtMth, 0, 1) AS wBuyChipAmtMth
                       FROM     cteWL wl
                     ),
                cteFinal
                  AS ( SELECT   CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END AS wCompNo ,
                                SUM(wl.wWinlossDay) AS wWinLossDay ,
                                SUM(wl.wWinlossMth) AS wWinLossMth ,
                                SUM(wl.wBuyChipAmtMth) AS wBuyChipMth
                       FROM     cteWinLossAdj wl
                       GROUP BY CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END
                     )
            --SELECT * FROM cteCompWinLoss WHERE wcompNo IN (33,34) AND cteCompWinLoss.wDate<='2018-03-25' ORDER BY cteCompWinLoss.RowID
			-- SELECT * FROM dbo.mCompany
	
    SELECT  mc.wCompNo ,
            mc.wLocation ,
            CASE WHEN mc.wCompNo = 25 THEN N'凱旋門'
                 WHEN mc.wCompNo = 34 THEN N'菲律賓晨麗'
                 WHEN mc.wCompNo = 36 THEN N'菲律賓COD'
                 WHEN mc.wCompNo = 18 THEN N'吉利'
                 WHEN mc.wCompNo = 61 THEN N'永利'
                 WHEN mc.wCompNo = 42 THEN N'韓國'
                 WHEN mc.wCompNo = 43 THEN N'菲律賓岡田'
                 WHEN mc.wCompNo = 40 THEN N'葡京'
                 WHEN mc.wCompNo = 30 THEN N'菲律賓卡卡灣'
                 WHEN mc.wCompNo = 51 THEN N'越南'
                 WHEN mc.wCompNo = 52 THEN N'柬埔寨'
                 WHEN mc.wCompNo = 53 THEN N'悉尼'
                 WHEN mc.wCompNo = 31 THEN N'墨爾本'
                 ELSE mc.wCName
            END AS wCompName ,
            ROUND(f.wWinLossDay, 0, 1) AS wWinLossDay ,
            ROUND(f.wWinLossMth, 0, 1) AS wWinLossMth ,
            ROUND(f.wBuyChipMth, 0, 1) AS wBuyChipMth
    INTO    #sDtlList
    FROM    cteFinal f
            INNER JOIN dbo.mCompany mc ON mc.wCompNo = f.wCompNo;

	
/*	

	-- test  柬埔寨 買碼  2018-04-01 Start Date
    WITH    cteRoll
              AS ( SELECT   cwlt.wDate ,
                            cwlt.wCompNo ,
                            cwltd.wCurrCode ,
                            cwltd.wWinLossAmt * -1 AS wWinLoss ,
                            cwltd.wCasinoWinLossAmt * -1 AS wCasinoWinLoss ,
                            CASE WHEN s.wLocationGrp IN ( 'philip02' ) THEN 0
                                 ELSE cwltd.wBuyChipAmt
                            END AS wBuyChipAmt
                   FROM     dbo.eCompWinLossTran cwlt
                            INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                   WHERE    cwlt.wDate >= @sStartDate
                            AND cwlt.wDate <= @sEndDate
                            AND cwlt.wCompNo = 52
                 )
        SELECT  cwl.wCompNo ,
                CAST(SUM(ISNULL(cwl.wBuyChipAmt, 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                             ELSE 1 / mc.wFxRateDivide
                                                        END )) AS NUMERIC(18, 6)) / 10000 AS wBuyChipAmt
        FROM    cteRoll cwl
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                      AND mc.wCurrCode = cwl.wCurrCode
                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                AND cwl.wDate >='2018-03-31'
                                                AND cwl.wDate <= @pDate
												GROUP BY cwl.wCompNo;
*/

	-- test  岡田 winloss  2018-04-01 Start Date
	/*
	 WITH cteCompWinLoss
              AS ( SELECT   cwlt.wDate ,
                            cwlt.wCompNo ,
                            cwltd.wCurrCode ,
                            cwltd.wWinLossAmt * -1 AS wWinLoss ,
                            cwltd.wCasinoWinLossAmt * -1 AS wCasinoWinLoss ,          
                            CASE WHEN s.wLocationGrp IN ( 'philip02' ) THEN 0
                                 ELSE cwltd.wBuyChipAmt
                            END AS wBuyChipAmt          
                   FROM     dbo.eCompWinLossTran cwlt
                            INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                   WHERE    cwlt.wDate >= @sStartDate
                            AND cwlt.wDate <= @sEndDate
							AND cwlt.wCompNo=43
                 ),
            cteLastCompWinLoss
              AS ( SELECT   cwl.wCompNo ,
                            CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                            WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0
                                            ELSE cwl.wCasinoWinLoss
                                       END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                      ELSE 1 / mc.wFxRateDivide
                                                 END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                   FROM     cteCompWinLoss cwl
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                  AND mc.wCurrCode = cwl.wCurrCode
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                            AND cwl.wDate >= '2018-04-01'
                                                            AND cwl.wDate <= DATEADD(DAY, -1, @pDate)
                   GROUP BY cwl.wCompNo
                 ),
            cteCurrCompWinLoss
              AS ( SELECT   cwl.wCompNo ,
                            CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                            WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0
                                            ELSE cwl.wCasinoWinLoss
                                       END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                      ELSE 1 / mc.wFxRateDivide
                                                 END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLoss
                   FROM     cteCompWinLoss cwl
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                  AND mc.wCurrCode = cwl.wCurrCode
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                            AND cwl.wDate >= '2018-04-01'
                                                            AND cwl.wDate <= @pDate
                   GROUP BY cwl.wCompNo
                 ),
            cteCurrCompBuyChip
              AS ( SELECT   cwl.wCompNo ,
                            CAST(SUM(ISNULL(cwl.wBuyChipAmt, 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                         ELSE 1 / mc.wFxRateDivide
                                                                    END )) AS NUMERIC(18, 6)) / 10000 AS wBuyChipAmt
                   FROM     cteCompWinLoss cwl
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                  AND mc.wCurrCode = cwl.wCurrCode
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                            AND cwl.wDate >= sp.wStartDate
                                                            AND cwl.wDate <= @pDate
                   GROUP BY cwl.wCompNo
                 ),
            cteMergeCompLst
              AS ( SELECT   wCompNo
                   FROM     cteLastCompWinLoss
                   UNION
                   SELECT   wCompNo
                   FROM     cteCurrCompWinLoss
                   UNION
                   SELECT   wCompNo
                   FROM     cteCurrCompBuyChip
                 )
              SELECT mgcomp.wCompNo ,
                            SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1) - ROUND(ISNULL(lcwl.wWinLoss, 0), 0, 1)) AS wWinlossDay ,
                            SUM(ROUND(ISNULL(ccwl.wWinLoss, 0), 0, 1)) AS wWinlossMth ,
                            SUM(ISNULL(cbc.wBuyChipAmt, 0)) AS wBuyChipAmtMth
                     FROM   cteMergeCompLst mgcomp
                            LEFT JOIN cteCurrCompWinLoss ccwl ON ccwl.wCompNo = mgcomp.wCompNo
                            LEFT JOIN cteLastCompWinLoss lcwl ON lcwl.wCompNo = mgcomp.wCompNo
                            LEFT JOIN cteCurrCompBuyChip cbc ON cbc.wCompNo = mgcomp.wCompNo
                     GROUP BY mgcomp.wCompNo
            
			*/


   /* SELECT  rd.wCageCodeIn ,
            SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) AS wRolling
    FROM    dbo.eRollTranDtl rd
            INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
            INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
    WHERE   --rd.wYear + rd.wMonth = @pYearMth
            rd.wDate >= '2018-03-31'
            AND rd.wDate <= @pDate
            AND rd.wCageCodeIn IN ( '3600000001', '3600000002' )
            AND rr.wRollRatio <> 0
    GROUP BY rd.wCageCodeIn;


    SELECT  r.wCageCodeIn ,
                           -- CAST(SUM(ISNULL(r.wRollingAPlayHKD + r.wRollingBPlayHKD, 0)) AS NUMERIC(18, 6)) / 10000 AS wRolling
            CAST(SUM(ISNULL(( r.wRollingAPlay + r.wRollingBPlay ), 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                               ELSE 1 / mc.wFxRateDivide
                                                                          END )) AS NUMERIC(18, 6)) / 10000 AS wRolling
    FROM    dbo.mAgentBalRollingDay r
            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                  AND mc.wCurrCode = r.wCurrCode
            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = r.wCompNo
                                            AND r.wDate >= sp.wStartDate
                                            AND r.wDate <= @pDate
    WHERE   sp.wLocationGrp IN ( 'philip02' )
            AND r.wCageCodeIn IN ( '3600000001', '3600000002' )
    GROUP BY r.wCageCodeIn; */
	/*

	SELECT cwltd.wCurrCode, SUM(cwltd.wBuyChipAmt * cu.wFxRate)
	FROM dbo.eCompWinLossTran cwl 
	INNER JOIN  dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID=cwl.RowID 
	INNER JOIN dbo.fnGetCurrList('','HKD','201804','','') AS cu ON cu.wCurr = cwltd.wCurrCode
	WHERE cwl.wDate>='2018-03-31' and cwl.wDate<='2018-04-05' AND cwl.wCompNo IN(33,34,39) GROUP BY cwltd.wCurrCode
	
	
	SELECT   r.wCompNo ,
                            CAST(SUM(ISNULL(( r.wRollingAPlay + r.wRollingBPlay ), 0) * cu.wFxRate) AS NUMERIC(18, 6)) / 10000 AS wRolling
                   FROM     dbo.mAgentBalRollingDay r                            
				   INNER JOIN dbo.fnGetCurrList('','HKD','201804','','') AS cu ON cu.wCurr = r.wCurrCode
                   WHERE   r.wCompNo IN(33,34,39) AND r.wDate>='2018-03-31' and r.wDate<='2018-04-05' 
                   
				   GROUP BY r.wCompNo

				   SELECT 84826.958722000000 + 85343.879351000000*/

        IF DAY(@pDate) = 1
            BEGIN
                UPDATE  t
                SET     t.wWinLossDay = t.wWinLossMth
                FROM    #sDtlList t;
            END; 

        SELECT  * ,
                wSort = ROW_NUMBER() OVER ( ORDER BY t.wBuyChipMth DESC )
        INTO    #sDtilList_Macau
        FROM    #sDtlList t
        WHERE   wLocation = 'macau';
    

        SELECT  * ,
                wSort = ROW_NUMBER() OVER ( ORDER BY t.wBuyChipMth DESC )
        INTO    #sDtilList_Oversea
        FROM    #sDtlList t
        WHERE   wLocation != 'macau';


        SET @sMessage = N'老闆: ' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日太陽城集團上下數如下:' + CHAR(13);
        SET @sMessage = @sMessage + N'(澳門地區)' + CHAR(13);
  

        SET @sLoopStart = 1;
        WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                 FROM   #sDtilList_Macau
                               ) )
            BEGIN
		
                SELECT  @sCompCName = scwd.wCompName ,
                        @sDailyWL = scwd.wWinLossDay ,
                        @sMonthlyWL = scwd.wWinLossMth ,
                        @sBuyChipAmt = scwd.wBuyChipMth ,
                        @sSpecialContent = ISNULL(sr.wContent, '')
                FROM    #sDtilList_Macau scwd
                        LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wCompNo
                                                   AND sr.wType = 'COMP'
                WHERE   @sLoopStart = scwd.wSort; 
            

                IF ISNULL(@sCompCName, '') <> ''
                    BEGIN
                        SET @sMessage = @sMessage + @sCompCName + N' 日' + ( dbo.fnGetWinLossTemplate(@sDailyWL, DEFAULT) ) + N'萬全月' + ( dbo.fnGetWinLossTemplate(@sMonthlyWL, DEFAULT) ) + N'萬買碼' + dbo.FormatNumber(@sBuyChipAmt, 0, 0) + N'萬;' + @sSpecialContent + CHAR(13);                        
                    END;

                SET @sLoopStart = @sLoopStart + 1;
            END; 
		-- (海外地區)
        SET @sMessage = @sMessage + N'(海外地區)' + CHAR(13);

        SELECT  @sCompCName = '' ,
                @sDailyWL = 0 ,
                @sMonthlyWL = 0 ,
                @sBuyChipAmt = 0 ,
                @sSpecialContent = '';

        SET @sLoopStart = 1;
        WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                 FROM   #sDtilList_Oversea
                               ) )
            BEGIN
		
                SELECT  @sCompCName = scwd.wCompName ,
                        @sDailyWL = scwd.wWinLossDay ,
                        @sMonthlyWL = scwd.wWinLossMth ,
                        @sBuyChipAmt = scwd.wBuyChipMth ,
                        @sSpecialContent = ISNULL(sr.wContent, '')
                FROM    #sDtilList_Oversea scwd
                        LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wCompNo
                                                   AND sr.wType = 'COMP'
                    --LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wLocation
                    --                           AND sr.wType = 'LOCATIONGRP'
                WHERE   @sLoopStart = scwd.wSort; 
            

                IF ISNULL(@sCompCName, '') <> ''
                    BEGIN
                        SET @sMessage = @sMessage + @sCompCName + N' 日' + ( dbo.fnGetWinLossTemplate(@sDailyWL, DEFAULT) ) + N'萬全月' + ( dbo.fnGetWinLossTemplate(@sMonthlyWL, DEFAULT) ) + N'萬買碼' + dbo.FormatNumber(@sBuyChipAmt, 0, 0) + N'萬;' + @sSpecialContent + CHAR(13);                        
                    END;

                SET @sLoopStart = @sLoopStart + 1;
            END; 

	-- 

	-- Daily Part I
        WITH    -- 場面數 (A+ B)
                cteWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                cwl.wCurrCode ,
                                ( CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN cwl.wWinLoss
                                       ELSE 0
                                  END ) AS wWinLossA ,
                                ( CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN cwl.wWinLoss
                                       ELSE 0
                                  END ) AS wWinLossB
                       FROM     #tmpPitTranWinLoss cwl
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = s.wCompNo
                                INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwl.wRollTranNo
                       WHERE    cwl.wDate >= @sStartDate
                                AND cwl.wDate <= @sEndDate					
                                --AND s.wCompNo IN ( 10, 50, 61, 70, 90, 16, 86, 21, 29, 23, 25, 28, 80, 85, 27, 31, 51, 35, 42 )
                     ),
                cteLastWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLossA * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossA ,
                                CAST(SUM(cwl.wWinLossB * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossB
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= DATEADD(DAY, -1, @pDate)
                       GROUP BY cwl.wCompNo
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLossA * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossA ,
                                CAST(SUM(cwl.wWinLossB * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossB
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= @pDate
                       GROUP BY cwl.wCompNo
                     ),
				 -- 外團 數
                cteLastWinLossExt
                  AS ( SELECT   cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) * -1 AS wWinLossA ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossB
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                                                               AND cwlt.wDate >= s.wStartDate
                                                               AND cwlt.wDate < @pDate
                       WHERE    cwltd.wCompName != 'SUNCITY'
                       GROUP BY cwlt.wCompNo

						/*SELECT   cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossA ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossB
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                                                               AND cwlt.wDate >= s.wStartDate
                                                               AND cwlt.wDate < @pDate
                       WHERE    cwltd.wCompName != 'SUNCITY'
                       GROUP BY cwlt.wCompNo*/
                     ),
                cteCurrWinLossExt
                  AS ( SELECT   cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) * -1 AS wWinLossA ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossB
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                                                               AND cwlt.wDate >= s.wStartDate
                                                               AND cwlt.wDate <= @pDate
                       WHERE    cwltd.wCompName != 'SUNCITY'
                       GROUP BY cwlt.wCompNo
				       /*SELECT   cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossA ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / 10000, 0) AS wWinLossB
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                                                               AND cwlt.wDate >= s.wStartDate
                                                               AND cwlt.wDate <= @pDate
                       WHERE    cwltd.wCompName != 'SUNCITY'
                       GROUP BY cwlt.wCompNo*/
                     ),
                cteMergeLst
                  AS ( SELECT   wCompNo
                       FROM     cteLastWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrWinLoss
                       UNION
                       SELECT   wCompNo
                       FROM     cteLastWinLossExt
                       UNION
                       SELECT   wCompNo
                       FROM     cteCurrWinLossExt
                     ),
                cteWL
                  AS ( SELECT   SUM(( ( ISNULL(ccwl.wWinLossA, 0) + ISNULL(ccwlExt.wWinLossA, 0) ) - ( ISNULL(lcwl.wWinLossA, 0) + ISNULL(lcwlExt.wWinLossA, 0) ) ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                                                                                                                             ELSE 1
                                                                                                                                                                        END )) AS wWinlossA_Day ,
                                SUM(( ( ISNULL(ccwl.wWinLossB, 0) + ISNULL(ccwlExt.wWinLossB, 0) ) - ( ISNULL(lcwl.wWinLossB, 0) + ISNULL(lcwlExt.wWinLossB, 0) ) )) AS wWinlossB_Day
                       FROM     cteMergeLst mgcomp
                                LEFT JOIN cteCurrWinLoss ccwl ON ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteLastWinLoss lcwl ON lcwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrWinLossExt ccwlExt ON ccwlExt.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteLastWinLossExt lcwlExt ON lcwlExt.wCompNo = mgcomp.wCompNo
                                LEFT JOIN #sRatio ra ON ra.wCode = mgcomp.wCompNo
                                                        AND ra.wType = 'COMP'
                     )
            SELECT  @sTotADailyWinLoss = ISNULL(wWinlossA_Day, 0) ,
                    @sTotBDailyWinLoss = ISNULL(wWinlossB_Day, 0)
            FROM    cteWL wl;

	-- Daily Part II
        SELECT  @sTotADailyWinLoss = @sTotADailyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                                            ELSE 0
                                                                       END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                      ELSE 1 / mc.wFxRateDivide
                                                                                 END ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                                                ELSE 1
                                                                                           END )) / 10000, 0) ,
                @sTotBDailyWinLoss = @sTotBDailyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                                            ELSE 0
                                                                       END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                      ELSE 1 / mc.wFxRateDivide
                                                                                 END )) / 10000, 0)
        FROM    dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                      AND mc.wCurrCode = cwltd.wCurrCode
                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                LEFT JOIN #sRatio ra ON ra.wCode = cwlt.wCompNo
                                        AND ra.wType = 'COMP'
        WHERE   --cwlt.wCompNo IN ( 18, 40, 30, 33, 34, 36, 43, 52 )
                cwlt.wDate = @pDate;
	
        SET @sTotADailyWinLoss = ROUND(@sTotADailyWinLoss, 0, 1);
        SET @sTotBDailyWinLoss = ROUND(@sTotBDailyWinLoss, 0, 1);

	-- Monthly Part I
        WITH    -- 場面數 (A+ B)
                cteWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                cwl.wCurrCode ,
                                ( CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN cwl.wWinLoss
                                       ELSE 0
                                  END ) AS wWinLossA ,
                                ( CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN cwl.wWinLoss
                                       ELSE 0
                                  END ) AS wWinLossB
                       FROM     #tmpPitTranWinLoss cwl WITH ( NOLOCK )
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = s.wCompNo
                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = cwl.wRollTranNo
                       WHERE    cwl.wDate >= @sStartDate
                                AND cwl.wDate <= @sEndDate
                                --AND s.wCompNo IN ( 10, 50, 61, 70, 90, 16, 86, 21, 29, 23, 25, 28, 80, 85, 27, 31, 51, 35, 42 )
                     ),
                cteCurrWinLoss
                  AS ( SELECT   CAST(SUM(cwl.wWinLossA * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                          ELSE 1
                                                                     END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossA_Mth ,
                                CAST(SUM(cwl.wWinLossB * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossB_Mth
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= @pDate
                                LEFT JOIN #sRatio ra ON ra.wCode = cwl.wCompNo
                                                        AND ra.wType = 'COMP'
                     )
            --'Monthly-Part I' 
		SELECT  @sTotAMonthlyWinLoss = wWinLossA_Mth ,
                @sTotBMonthlyWinLoss = wWinLossB_Mth
        FROM    cteCurrWinLoss;
	

	--'Monthly-Part Ia' 外團數
        --SELECT  @sTotAMonthlyWinLoss = ISNULL(@sTotAMonthlyWinLoss, 0) + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
        --                                                                                   ELSE 0
        --                                                                              END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
        --                                                                                             ELSE 1 / mc.wFxRateDivide
        --                                                                                        END ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
        --                                                                                                       ELSE 1
        --                                                                                                  END )) / 10000, 0) ,
        --        @sTotBMonthlyWinLoss = ISNULL(@sTotBMonthlyWinLoss, 0) + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
        --                                                                                   ELSE 0
        --                                                                              END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
        --                                                                                             ELSE 1 / mc.wFxRateDivide
        --                                                                                        END )) / 10000, 0)

        SELECT  @sTotAMonthlyWinLoss = ISNULL(@sTotAMonthlyWinLoss, 0) - ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                                                           ELSE 0
                                                                                      END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                                     ELSE 1 / mc.wFxRateDivide
                                                                                                END ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                                                               ELSE 1
                                                                                                          END )) / 10000, 0) ,
                @sTotBMonthlyWinLoss = ISNULL(@sTotBMonthlyWinLoss, 0) + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                                                           ELSE 0
                                                                                      END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                                     ELSE 1 / mc.wFxRateDivide
                                                                                                END )) / 10000, 0)
        FROM    dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                      AND mc.wCurrCode = cwltd.wCurrCode
                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                LEFT JOIN #sRatio ra ON ra.wCode = cwlt.wCompNo
                                        AND ra.wType = 'COMP'
        WHERE   cwltd.wCompName != 'SUNCITY'
                AND cwlt.wDate >= s.wStartDate
                AND cwlt.wDate <= @pDate; 

   

	--'Monthly-Part II' 
        SELECT  @sTotAMonthlyWinLoss = @sTotAMonthlyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                                                ELSE 0
                                                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                          ELSE 1 / mc.wFxRateDivide
                                                                                     END ) * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                                                    ELSE 1
                                                                                               END )) / 10000, 0) ,
                @sTotBMonthlyWinLoss = @sTotBMonthlyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                                                ELSE 0
                                                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                          ELSE 1 / mc.wFxRateDivide
                                                                                     END )) / 10000, 0)
        FROM    dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                      AND mc.wCurrCode = cwltd.wCurrCode
                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                LEFT JOIN #sRatio ra ON ra.wCode = cwlt.wCompNo
                                        AND ra.wType = 'COMP'
        WHERE   --cwlt.wCompNo IN ( 18, 40, 30, 33, 34, 36, 43, 52 )
                cwlt.wDate >= s.wStartDate
                AND cwlt.wDate <= @pDate; 

        SET @sTotAMonthlyWinLoss = ROUND(@sTotAMonthlyWinLoss, 0, 1);
        SET @sTotBMonthlyWinLoss = ROUND(@sTotBMonthlyWinLoss, 0, 1);


    ---test
	-- test Monthly Part I
	/*
    WITH    -- 場面數 (A+ B)
            cteWinLoss
              AS ( SELECT   cwl.wDate ,
                            cwl.wCompNo ,
                            cwl.wCurrCode ,
                            ( CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN cwl.wWinLoss
                                   ELSE 0
                              END ) AS wWinLossA ,
                            ( CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN cwl.wWinLoss
                                   ELSE 0
                              END ) AS wWinLossB
                   FROM     eCustWinLossTran cwl
                            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                            INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = s.wCompNo
                            INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwl.wRollTranNo
                   WHERE    cwl.wDate >= @sStartDate
                            AND cwl.wDate <= @sEndDate
                 ),
            cteCurrWinLoss
              AS ( SELECT   cwl.wCompNo ,
                            CAST(SUM(cwl.wWinLossA * mc.wFxRate * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                         ELSE 1
                                                                    END )) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossA_Mth ,
                            CAST(SUM(cwl.wWinLossA * mc.wFxRate) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossA_Org_Mth ,
                            CAST(SUM(cwl.wWinLossB * mc.wFxRate) AS NUMERIC(18, 6)) / 10000 * -1 AS wWinLossB_Mth
                   FROM     cteWinLoss cwl
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                  AND mc.wCurrCode = cwl.wCurrCode
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                            AND cwl.wDate >= sp.wStartDate
                                                            AND cwl.wDate <= @pDate
                            LEFT JOIN #sRatio ra ON ra.wCode = cwl.wCompNo
                                                    AND ra.wType = 'COMP'
                   GROUP BY cwl.wCompNo
                 )
        --'Monthly-Part I' 
		SELECT  mc.wCName ,
                wl.wCompNo ,
                wWinLossA_Mth ,
                wl.wWinLossA_Org_Mth ,
                wWinLossB_Mth
        FROM    cteCurrWinLoss wl
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = wl.wCompNo;

		--'Monthly-Part II' 
    WITH    cteTran
              AS ( SELECT   cwlt.wCompNo ,
                            ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                              ELSE 0
                                         END ) * mc.wFxRate * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                     ELSE 1
                                                                END )) / 10000, 0) AS wWinLossA ,
                            ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                              ELSE 0
                                         END ) * mc.wFxRate) / 10000, 0) AS wWinLossA_Org ,
                            ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                              ELSE 0
                                         END ) * mc.wFxRate) / 10000, 0) AS wWinLossB
                   FROM     dbo.eCompWinLossTran cwlt
                            INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                            INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                  AND mc.wCurrCode = cwltd.wCurrCode
                            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                            LEFT JOIN #sRatio ra ON ra.wCode = cwlt.wCompNo
                                                    AND ra.wType = 'COMP'
                   WHERE    --cwlt.wCompNo IN ( 18, 40, 30, 33, 34, 36, 43, 52 )
                            cwlt.wDate >= s.wStartDate
                            AND cwlt.wDate <= @pDate
                   GROUP BY cwlt.wCompNo
                 )
        SELECT  mc.wCName ,
                t.*
        FROM    cteTran t
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo; 
*/
-------------------------------------------------------------------------------	

   
   /*
	--'Monthly-Part II' 
    SELECT  @sTotAMonthlyWinLoss = @sTotAMonthlyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                                            ELSE 0
                                                                       END ) * mc.wFxRate * ( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
                                                                                                   ELSE 1
                                                                                              END )) / 10000, 0) ,
            @sTotBMonthlyWinLoss = @sTotBMonthlyWinLoss + ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                                            ELSE 0
                                                                       END ) * mc.wFxRate) / 10000, 0)
    FROM    dbo.eCompWinLossTran cwlt
            INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
            INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                  AND mc.wCurrCode = cwltd.wCurrCode
            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
            LEFT JOIN #sRatio ra ON ra.wCode = cwlt.wCompNo
                                    AND ra.wType = 'COMP'
    WHERE   --cwlt.wCompNo IN ( 18, 40, 30, 33, 34, 36, 43, 52 )
            cwlt.wDate >= s.wStartDate
            AND cwlt.wDate <= @pDate; 

    SET @sTotAMonthlyWinLoss = ROUND(@sTotAMonthlyWinLoss, 0, 1);
    SET @sTotBMonthlyWinLoss = ROUND(@sTotBMonthlyWinLoss, 0, 1);
	*/

  
	--Daily Rolling
	/*
    SELECT  @sTotARealDailyRolling = ISNULL(SUM(r.wRollingAPlay * mc.wFxRate) / 10000, 0) ,
            @sTotBRealDailyRolling = ISNULL(SUM(r.wRollingBPlay * mc.wFxRate) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                  AND mc.wCurrCode = r.wCurrCode
    WHERE   r.wDate = @pDate;

    SET @sTotARealDailyRolling = ROUND(@sTotARealDailyRolling, 0);
    SET @sTotBRealDailyRolling = ROUND(@sTotBRealDailyRolling, 0);

	*/

	/*
    SELECT  @sLastDateAPlayRolling = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
            @sLastDateBPlayRolling = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
    WHERE   r.wYearMth = @pYearMth
            AND r.wDate < @pDate;*/

        SELECT  @sLastDateAPlayRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                         ELSE 0
                                                    END), 0) ,
                @sLastDateBPlayRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E', 'BE' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                         ELSE 0
                                                    END), 0)
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN dbo.eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = rd.wCompNo
                                                                       AND sp.wStartDate <= rd.wDate
                                                                       AND rd.wDate <= sp.wEndDate
        WHERE   rr.wRollRatio <> 0
        --    AND rd.wYear + rd.wMonth = @pYearMth
                AND rd.wDate < @pDate;
 


		
/*
    SELECT  @sTotARealMonthlyRolling = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
            @sTotARealMonthlyRolling = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
    WHERE   r.wYearMth = @pYearMth
            AND r.wDate <=  @pYearMth; */
	
	
        SELECT  @sTotARealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                           ELSE 0
                                                      END), 0) ,
                @sTotBRealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E', 'BE' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                           ELSE 0
                                                      END), 0)
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = rd.wCompNo
                                                                       AND sp.wStartDate <= rd.wDate
                                                                       AND rd.wDate <= sp.wEndDate
        WHERE   rr.wRollRatio <> 0
           -- AND rd.wYear + rd.wMonth = @pYearMth
                AND rd.wDate <= @pDate;



 -- Easy-Bet Rolling ------------------------------------------------------------------------
        DECLARE @sLastDateAPlayRolling_EasyBet NUMERIC(18, 4);
        DECLARE @sLastDateBPlayRolling_EasyBet NUMERIC(18, 4);
        DECLARE @sTotARealMonthlyRolling_EasyBet NUMERIC(18, 4);
        DECLARE @sTotBRealMonthlyRolling_EasyBet NUMERIC(18, 4);

		-- Daily 
        SELECT  @sLastDateAPlayRolling_EasyBet = SUM(CASE WHEN ett.wRatio = 0 THEN ettieb.wRolling * ISNULL(sclwro.wFxRate, 0)
                                                          ELSE 0
                                                     END) ,
                @sLastDateBPlayRolling_EasyBet = SUM(CASE WHEN ett.wRatio > 0 THEN ettieb.wRolling * ISNULL(sclwro.wFxRate, 0)
                                                          ELSE 0
                                                     END)
        FROM    dbo.eTelebetTranInfo_EasyBet ettieb WITH ( NOLOCK )
                INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = ettieb.wCompNo
                                                                       AND sp.wStartDate <= ettieb.wDate
                                                                       AND ettieb.wDate <= sp.wEndDate
                INNER JOIN #sCompanyLstWithRateOrg sclwro ON sclwro.wCompNo = ettieb.wCompNo
                                                             AND sclwro.wCurrCode = ett.wCurrCode
        WHERE   ettieb.wType = 'DAY_END_SETTLE'
                AND ettieb.wDate < @pDate
        GROUP BY ettieb.wCompNo ,
                ettieb.wDate;

		-- Monthly 
        SELECT  @sTotARealMonthlyRolling_EasyBet = SUM(CASE WHEN ett.wRatio = 0 THEN ettieb.wRolling * ISNULL(sclwro.wFxRate, 0)
                                                            ELSE 0
                                                       END) ,
                @sTotBRealMonthlyRolling_EasyBet = SUM(CASE WHEN ett.wRatio > 0 THEN ettieb.wRolling * ISNULL(sclwro.wFxRate, 0)
                                                            ELSE 0
                                                       END)
        FROM    dbo.eTelebetTranInfo_EasyBet ettieb WITH ( NOLOCK )
                INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = ettieb.wCompNo
                                                                       AND sp.wStartDate <= ettieb.wDate
                                                                       AND ettieb.wDate <= sp.wEndDate
                INNER JOIN #sCompanyLstWithRateOrg sclwro ON sclwro.wCompNo = ettieb.wCompNo
                                                             AND sclwro.wCurrCode = ett.wCurrCode
        WHERE   ettieb.wType = 'DAY_END_SETTLE'
                AND ettieb.wDate <= @pDate
        GROUP BY ettieb.wCompNo ,
                ettieb.wDate;

        SET @sLastDateAPlayRolling = @sLastDateAPlayRolling + ISNULL(@sLastDateAPlayRolling_EasyBet, 0);
        SET @sLastDateBPlayRolling = @sLastDateBPlayRolling + ISNULL(@sLastDateBPlayRolling_EasyBet, 0);
        SET @sTotARealMonthlyRolling = @sTotARealMonthlyRolling + ISNULL(@sTotARealMonthlyRolling_EasyBet, 0);
        SET @sTotBRealMonthlyRolling = @sTotBRealMonthlyRolling + ISNULL(@sTotBRealMonthlyRolling_EasyBet, 0);

---------------------------------------------------------------------------------------------------------

-- SCMv3 Rolling ------------------------------------------------------------------------
        DECLARE @sLastDateAPlayRolling_SCMv3 NUMERIC(18, 4);
        DECLARE @sLastDateBPlayRolling_SCMv3 NUMERIC(18, 4);
        DECLARE @sTotARealMonthlyRolling_SCMv3 NUMERIC(18, 4);
        DECLARE @sTotBRealMonthlyRolling_SCMv3 NUMERIC(18, 4);

		-- Daily 
        SELECT  @sLastDateAPlayRolling_SCMv3 = SUM(CASE WHEN tt.Ratio = 0 THEN ttds.Rolling * ISNULL(sclwro.wFxRate, 0)
                                                          ELSE 0
                                                     END) ,
                @sLastDateBPlayRolling_SCMv3 = SUM(CASE WHEN tt.Ratio > 0 THEN ttds.Rolling * ISNULL(sclwro.wFxRate, 0)
                                                          ELSE 0
                                                     END)
        FROM    SUNERP.dbo.TelebetTranDailySnapshot ttds WITH ( NOLOCK )
                INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = ttds.CompNo
                                                                       AND sp.wStartDate <= ttds.PitDate
                                                                       AND ttds.PitDate <= sp.wEndDate
                INNER JOIN #sCompanyLstWithRateOrg sclwro ON sclwro.wCompNo = ttds.CompNo
                                                             AND sclwro.wCurrCode = tt.CurrCode
        WHERE   ttds.PitDate < @pDate
        GROUP BY ttds.CompNo ,
                ttds.PitDate;

		-- Monthly 
        SELECT  @sTotARealMonthlyRolling_SCMv3 = SUM(CASE WHEN tt.Ratio = 0 THEN ttds.Rolling * ISNULL(sclwro.wFxRate, 0)
                                                            ELSE 0
                                                       END) ,
                @sTotBRealMonthlyRolling_SCMv3 = SUM(CASE WHEN tt.Ratio > 0 THEN ttds.Rolling * ISNULL(sclwro.wFxRate, 0)
                                                            ELSE 0
                                                       END)
        FROM    SUNERP.dbo.TelebetTranDailySnapshot ttds WITH ( NOLOCK )
                INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = ttds.CompNo
                                                                       AND sp.wStartDate <= ttds.PitDate
                                                                       AND ttds.PitDate <= sp.wEndDate
                INNER JOIN #sCompanyLstWithRateOrg sclwro ON sclwro.wCompNo = ttds.CompNo
                                                             AND sclwro.wCurrCode = tt.CurrCode
        WHERE   ttds.PitDate <= @pDate
        GROUP BY ttds.CompNo ,
                ttds.PitDate;

        SET @sLastDateAPlayRolling = @sLastDateAPlayRolling + ISNULL(@sLastDateAPlayRolling_SCMv3, 0);
        SET @sLastDateBPlayRolling = @sLastDateBPlayRolling + ISNULL(@sLastDateBPlayRolling_SCMv3, 0);
        SET @sTotARealMonthlyRolling = @sTotARealMonthlyRolling + ISNULL(@sTotARealMonthlyRolling_SCMv3, 0);
        SET @sTotBRealMonthlyRolling = @sTotBRealMonthlyRolling + ISNULL(@sTotBRealMonthlyRolling_SCMv3, 0);

---------------------------------------------------------------------------------------------------------

		      


		

        SELECT  @sTotARealDailyRolling = ROUND(@sTotARealMonthlyRolling, 0, 1) - ROUND(@sLastDateAPlayRolling, 0, 1);
        SELECT  @sTotBRealDailyRolling = ROUND(@sTotBRealMonthlyRolling, 0, 1) - ROUND(@sLastDateBPlayRolling, 0, 1);




	/*--Test 2
    SELECT  rd.wCompNo ,
            rd.wCageCodeIn ,
            rd.wDate ,
            SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
    FROM    dbo.eRollTranDtl rd
            INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
            INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rd.wCompNo
                                            AND rd.wDate >= sp.wStartDate
                                            AND rd.wDate <= @pDate
    WHERE   rr.wRollRatio <> 0
            AND rd.wCompNo = 33
    GROUP BY rd.wCompNo ,
            rd.wCageCodeIn ,
            rd.wDate
    ORDER BY rd.wDate;*/
	/*
    WITH    cteRolling
              AS ( SELECT   rd.wCompNo ,
                            rd.wCageCodeIn ,
                            rd.wDate ,
                            SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
                   FROM     dbo.eRollTranDtl rd
                            INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                            INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rd.wCompNo
                                                            AND rd.wDate >= sp.wStartDate
                                                            AND rd.wDate <= @pDate
                   WHERE    rr.wRollRatio <> 0
                            AND rd.wCompNo = 34
                   GROUP BY rd.wCompNo ,
                            rd.wCageCodeIn ,
                            rd.wDate
                 ),
            cteRollAdj
              AS ( SELECT   CASE WHEN r.wCageCodeIn='3400000002' THEN  39 ELSE r.wCompNo END AS wCompNo,
                            wDate ,
                           -- ROUND(wRolling, 0, 1) AS wRolling
						    wRolling
                   FROM     cteRolling r
                 )
        SELECT  r.wCompNo ,
                r.wDate ,
                SUM(r.wRolling) AS wRolling
        FROM    cteRollAdj r
        GROUP BY r.wCompNo ,
                r.wDate
        ORDER BY r.wCompNo, wDate;
		*/

	 
	----Test
 --   SELECT  rd.wCompNo ,
 --           rd.wCageCodeIn ,
 --           SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
 --   FROM    dbo.eRollTranDtl rd
 --           INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
 --           INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
 --           INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rd.wCompNo
 --                                           AND rd.wDate >= sp.wStartDate
 --                                           AND rd.wDate <= @pDate
 --   WHERE   rr.wRollRatio <> 0
 --   GROUP BY rd.wCompNo ,
 --           rd.wCageCodeIn;

-------------------------------------------------------------------

	--'Monthly Rolling' 
    --WITH    cteRolling
    --          AS ( SELECT   r.wCompNo ,
    --                        wRollingAPlayHKD = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
    --                        wRollingBPlayHKD = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    --               FROM     dbo.mAgentBalRollingDay r
    --               WHERE    r.wYearMth = @pYearMth
    --                        AND r.wDate <= @pDate
    --               GROUP BY r.wCompNo
    --             ),
    --        cteRollingAdj
    --          AS ( SELECT   ROUND(wRollingAPlayHKD, 0, 1) AS wRollingAPlayHKD ,
    --                        ROUND(wRollingBPlayHKD, 0, 1) AS wRollingBPlayHKD
    --               FROM     cteRolling
    --             )
    --    SELECT  @sTotARealMonthlyRolling = SUM(r.wRollingAPlayHKD) ,
    --            @sTotBRealMonthlyRolling = SUM(r.wRollingBPlayHKD)
    --    FROM    cteRollingAdj r;
				-- /*

/*
    SELECT  @sTotARealMonthlyRolling = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
            @sTotBRealMonthlyRolling = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
    WHERE   r.wYearMth = @pYearMth
            AND r.wDate <= @pDate;*/

        SELECT  @sTotARealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                           ELSE 0
                                                      END), 0) ,
                @sTotBRealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E', 'BE' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                           ELSE 0
                                                      END), 0)
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                INNER JOIN #sSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = rd.wCompNo
                                                                       AND sp.wStartDate <= rd.wDate
                                                                       AND rd.wDate <= sp.wEndDate
        WHERE   rr.wRollRatio <> 0
           -- AND rd.wYear + rd.wMonth = @pYearMth
                AND rd.wDate <= @pDate;

	-- Easy-Bet
        SET @sTotARealMonthlyRolling = @sTotARealMonthlyRolling + ISNULL(@sTotARealMonthlyRolling_EasyBet, 0);
        SET @sTotBRealMonthlyRolling = @sTotBRealMonthlyRolling + ISNULL(@sTotBRealMonthlyRolling_EasyBet, 0);

	-- SCMv3
        SET @sTotARealMonthlyRolling = @sTotARealMonthlyRolling + ISNULL(@sTotARealMonthlyRolling_SCMv3, 0);
        SET @sTotBRealMonthlyRolling = @sTotBRealMonthlyRolling + ISNULL(@sTotBRealMonthlyRolling_SCMv3, 0);



	/*
    SELECT  @sTotARealMonthlyRolling = SUM(r.wRollingAPlay * mc.wFxRate) / 10000 ,
            @sTotBRealMonthlyRolling = SUM(r.wRollingBPlay * mc.wFxRate) / 10000
    FROM    dbo.mAgentBalRollingDay r
            INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                  AND mc.wCurrCode = r.wCurrCode
            INNER JOIN #sSettlePeriod s ON s.wCompNo = mc.wCompNo
                                           AND s.wStartDate >= r.wDate
                                           AND r.wDate <= @pDate;*/
	
        SET @sTotARealMonthlyRolling = ROUND(@sTotARealMonthlyRolling, 0, 1);
        SET @sTotBRealMonthlyRolling = ROUND(@sTotBRealMonthlyRolling, 0, 1);

	/*
    SELECT  @sTotARealDailyRolling ,
            @sTotBRealDailyRolling ,
            @sTotARealDailyRolling + @sTotBRealDailyRolling ,
            ROUND(@sTotARealMonthlyRolling, 0, 1) ,
            ROUND(@sTotBRealMonthlyRolling, 0, 1) ,
            ROUND(@sTotARealMonthlyRolling, 0, 1) + ROUND(@sTotBRealMonthlyRolling, 0, 1);
			*/

    --'Last Monthly Rolling'
	/*
    WITH    cteRolling
              AS ( SELECT   r.wCompNo ,
                            r.wCurrCode ,
                            r.wRollingAPlay ,
                            r.wRollingBPlay
                   FROM     dbo.mAgentBalRollingDay r
                            INNER JOIN #sSettlePeriodByLastMth s ON s.wCompNo = r.wCompNo
                                                                    AND s.wStartDate >= r.wDate
                                                                    AND r.wDate <= s.wEndDate
                 )
        SELECT  @sTotLastARealMonthlyRolling = SUM(r.wRollingAPlay * mc.wFxRate) / 10000 ,
                @sTotLastBRealMonthlyRolling = SUM(r.wRollingBPlay * mc.wFxRate) / 10000
        FROM    cteRolling r
                INNER JOIN #sCompanyLstWithRateByLastMth mc ON mc.wCompNo = r.wCompNo
                                                               AND mc.wCurrCode = r.wCurrCode;
    */
   /* SELECT  @sTotLastARealMonthlyRolling = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
            @sTotLastBRealMonthlyRolling = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
    WHERE   r.wYearMth = FORMAT(@sLastMonth, 'yyyyMM')
            AND r.wDate <= @sLastMonth;*/

        SELECT  @sTotLastARealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                               ELSE 0
                                                          END), 0) ,
                @sTotLastBRealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                               ELSE 0
                                                          END), 0)
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                INNER JOIN #sLastSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = rd.wCompNo
                                                                           AND sp.wStartDate <= rd.wDate
                                                                           AND rd.wDate <= sp.wEndDate
        WHERE   rr.wRollRatio <> 0
           -- AND rd.wYear + rd.wMonth = FORMAT(@sLastMonth, 'yyyyMM')
                AND rd.wDate <= @sLastMonth;

		
		    
        SET @sTotLastARealMonthlyRolling = ROUND(@sTotLastARealMonthlyRolling, 0, 1);
        SET @sTotLastBRealMonthlyRolling = ROUND(@sTotLastBRealMonthlyRolling, 0, 1);
	--------------------------------------------------------------------------------
	

	
	--'Last Year Rolling'------------------------------------------------------------ 
   /*
    WITH    cteRolling
              AS ( SELECT   r.wCompNo ,
                            r.wCurrCode ,
                            r.wRollingAPlay ,
                            r.wRollingBPlay
                   FROM     dbo.mAgentBalRollingDay r
                            INNER JOIN #sSettlePeriodByLastYear s ON s.wCompNo = r.wCompNo
                                                                     AND s.wStartDate >= r.wDate
                                                                     AND r.wDate <= s.wEndDate
                 )
        SELECT  @sTotLastYearARealMonthlyRolling = SUM(r.wRollingAPlay * mc.wFxRate) / 10000 ,
                @sTotLastYearBRealMonthlyRolling = SUM(r.wRollingBPlay * mc.wFxRate) / 10000
        FROM    dbo.mAgentBalRollingDay r
                INNER JOIN #sCompanyLstWithRateByLastYear mc ON mc.wCompNo = r.wCompNo
                                                                AND mc.wCurrCode = r.wCurrCode;
     */   
	 /*
    SELECT  @sTotLastYearARealMonthlyRolling = ISNULL(SUM(( r.wRollingAPlayHKD )) / 10000, 0) ,
            @sTotLastYearBRealMonthlyRolling = ISNULL(SUM(( r.wRollingBPlayHKD )) / 10000, 0)
    FROM    dbo.mAgentBalRollingDay r
    WHERE   r.wYearMth = FORMAT(@sLastYear, 'yyyyMM')
            AND r.wDate <= @sLastYear;
			*/

        SELECT  @sTotLastYearARealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                                   ELSE 0
                                                              END), 0) ,
                @sTotLastYearBRealMonthlyRolling = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip / 10000
                                                                   ELSE 0
                                                              END), 0)
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                INNER JOIN #sLastYearSettlePeriodRolling sp WITH ( NOLOCK ) ON sp.wCompNo = rd.wCompNo
                                                                               AND sp.wStartDate <= rd.wDate
                                                                               AND rd.wDate <= sp.wEndDate
        WHERE   rr.wRollRatio <> 0
         --   AND rd.wYear + rd.wMonth = FORMAT(@sLastYear, 'yyyyMM')
                AND rd.wDate <= @sLastYear;

        SET @sTotLastYearARealMonthlyRolling = ROUND(@sTotLastYearARealMonthlyRolling, 0, 1);
        SET @sTotLastYearBRealMonthlyRolling = ROUND(@sTotLastYearBRealMonthlyRolling, 0, 1);
	--------------------------------------------------------------------------------
    
        IF DAY(@pDate) = 1
            BEGIN
                SET @sTotADailyWinLoss = @sTotAMonthlyWinLoss;
                SET @sTotBDailyWinLoss = @sTotBMonthlyWinLoss;
                SET @sTotARealDailyRolling = @sTotARealMonthlyRolling;
                SET @sTotBRealDailyRolling = @sTotBRealMonthlyRolling;
            END; 

        SET @sMessage = @sMessage + CHAR(13);
        SET @sMessage = @sMessage + N'太陽城集團A數全日' + ( dbo.fnGetWinLossTemplate(@sTotADailyWinLoss, DEFAULT) ) + N'萬總月' + ( dbo.fnGetWinLossTemplate(@sTotAMonthlyWinLoss, DEFAULT) ) + N'萬;' + N'A數日轉' + dbo.FormatNumber(@sTotARealDailyRolling, 0, 0) + +N'萬總月轉' + dbo.FormatNumber(@sTotARealMonthlyRolling, 0, 0) + N'萬;' + CHAR(13);
        SET @sMessage = @sMessage + N'太陽城集團B數全日' + ( dbo.fnGetWinLossTemplate(@sTotBDailyWinLoss, DEFAULT) ) + N'萬總月' + ( dbo.fnGetWinLossTemplate(@sTotBMonthlyWinLoss, DEFAULT) ) + N'萬;' + N'B數日轉' + dbo.FormatNumber(@sTotBRealDailyRolling, 0, 0) + +N'萬總月轉' + dbo.FormatNumber(@sTotBRealMonthlyRolling, 0, 0) + N'萬;' + CHAR(13);
        SET @sMessage = @sMessage + CHAR(13);
        SET @sMessage = @sMessage + N'太陽城集團A+B數全日' + ( dbo.fnGetWinLossTemplate(@sTotADailyWinLoss + @sTotBDailyWinLoss, DEFAULT) ) + N'萬總月' + ( dbo.fnGetWinLossTemplate(@sTotAMonthlyWinLoss + @sTotBMonthlyWinLoss, DEFAULT) ) + N'萬;' + CHAR(13); 
        SET @sMessage = @sMessage + N'太陽城集團A+B數全日轉' + dbo.FormatNumber(@sTotARealDailyRolling + @sTotBRealDailyRolling, 0, 0) + N'萬';    
        SET @sMessage = @sMessage + N'總月轉達' + dbo.FormatNumber(@sTotARealMonthlyRolling + @sTotBRealMonthlyRolling, 0, 0) + N'萬;';
			 
        SET @sMessage = @sMessage + N'(對比上月同期增長' + CASE WHEN ( @sTotLastARealMonthlyRolling + @sTotLastBRealMonthlyRolling ) = 0 THEN '0'
                                                        ELSE dbo.FormatNumber(( ( ( ( @sTotARealMonthlyRolling + @sTotBRealMonthlyRolling ) - ( @sTotLastARealMonthlyRolling + @sTotLastBRealMonthlyRolling ) ) * 100 ) / ( @sTotLastARealMonthlyRolling + @sTotLastBRealMonthlyRolling ) ), 0, 0)
                                                   END + N'%,';              
        SET @sMessage = @sMessage + N'同年比增長' + CASE WHEN ( @sTotLastYearARealMonthlyRolling + @sTotLastYearBRealMonthlyRolling = 0 ) THEN '0'
                                                    ELSE dbo.FormatNumber(( ( ( ( @sTotARealMonthlyRolling + @sTotBRealMonthlyRolling ) - ( @sTotLastYearARealMonthlyRolling + @sTotLastYearBRealMonthlyRolling ) ) * 100 ) / ( @sTotLastYearARealMonthlyRolling + @sTotLastYearBRealMonthlyRolling ) ), 0, 0)
                                               END + N'%)' + CHAR(13);	
        SET @sMessage = @sMessage + N'太陽城集團實際殺數比例為' + CASE WHEN @sTotARealMonthlyRolling = 0 THEN '0'
                                                           ELSE dbo.FormatNumber(( @sTotAMonthlyWinLoss / @sTotARealMonthlyRolling ) * 100, 2, 0)
                                                      END + N'%;' + CHAR(13);
															  
	-- 本日總到訪人次
        WITH    cteAllRoll
                  AS ( SELECT   rd.wAgentCodeIn ,
                                rd.wCompNo ,
                                rd.wDate
                       FROM     eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                                     )
                                )
                                AND rr.wRollRatio <> 0
                                AND ( rd.wDate = @pDate )
                     ),
                cteRollSum
                  AS ( SELECT   r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                       FROM     cteAllRoll r
                       GROUP BY r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                     )
            SELECT  @sMonthVisit = COUNT(*)
            FROM    cteRollSum;
		
        SET @sMonthVisit = ISNULL(@sMonthVisit, 0);

				 /*
        SELECT  MAX(mc.wCName) AS wCompName ,
                s.wCompNo ,
                s.wDate ,
                COUNT(*) AS wCnt
        FROM    cteRollSum s
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = s.wCompNo
        GROUP BY s.wCompNo ,
                s.wDate;*/
	
		


	/*
    SELECT DISTINCT
            @sMonthVisit = COUNT(*) OVER ( )
    FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
            INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                                                   AND rr.wRollRatio <> 0
            INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
            INNER JOIN dbo.mCompany AS mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
    WHERE   rd.wDate = @pDate
            AND ( ( mc.wLocation IN ( 'manila', 'philippines' ) )
                  OR ( mc.wLocation NOT IN ( 'manila', 'philippines' )
                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                     )
                )
    GROUP BY rd.wCompNo ,
            rd.wAgentCodeIn; */


	-- 上月同日總到訪人次
    --IF DAY(@pDate) > 1
    --    BEGIN
    --        WITH    cteAllRoll
    --                  AS ( SELECT   rd.wAgentCodeIn ,
    --                                --CASE WHEN rd.wCageCodeIn = 3600000002 THEN 37
    --                                --     WHEN rd.wCageCodeIn = 3400000002 THEN 39
    --                                --     ELSE rd.wCompNo
    --                                --END AS wCompNo ,
    --                                rd.wCompNo ,
    --                                rd.wDate
    --                       FROM     eRollTranDtl rd WITH ( NOLOCK )
    --                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
    --                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
    --                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
    --                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
    --                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
    --                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
    --                                     )
    --                                )
    --                                AND rr.wRollRatio <> 0
    --                                AND ( rd.wDate = @sLastMonth )
    --                     ),
    --                cteRollSum
    --                  AS ( SELECT   r.wAgentCodeIn ,
    --                                r.wCompNo ,
    --                                r.wDate
    --                       FROM     cteAllRoll r
    --                       GROUP BY r.wAgentCodeIn ,
    --                                r.wCompNo ,
    --                                r.wDate
    --                     )
    --            SELECT  @sLastMonthVisit = COUNT(*)
    --            FROM    cteRollSum;
		
    --    END; 
    --ELSE
       -- BEGIN
		-- 上月同日 累計總到訪人次
        WITH    cteAllRoll
                  AS ( SELECT   rd.wAgentCodeIn ,
                                    --CASE WHEN rd.wCageCodeIn = 3600000002 THEN 37
                                    --     WHEN rd.wCageCodeIn = 3400000002 THEN 39
                                    --     ELSE rd.wCompNo
                                    --END AS wCompNo ,
                                rd.wCompNo ,
                                rd.wDate
                       FROM     eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = rd.wCompNo
                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                                     )
                                )
                                AND rr.wRollRatio <> 0
                                AND rd.wDate >= CONVERT(DATE, FORMAT(@sLastMonth, 'yyyyMM') + '01', 112)
                                AND rd.wDate <= @sLastMonth
                     ),
                cteRollSum
                  AS ( SELECT   r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                       FROM     cteAllRoll r
                       GROUP BY r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                     )
            SELECT  @sLastMonthVisit = COUNT(*)
            FROM    cteRollSum s;
       -- END; 

        SET @sLastMonthVisit = ISNULL(@sLastMonthVisit, 0);


    /*SELECT DISTINCT
            @sLastMonthVisit = COUNT(*) OVER ( )
    FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
            INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                                                   AND rr.wRollRatio <> 0
            INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
            INNER JOIN dbo.mCompany AS mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
    WHERE   rd.wDate = @sLastMonth
            AND ( ( mc.wLocation IN ( 'manila', 'philippines' ) )
                  OR ( mc.wLocation NOT IN ( 'manila', 'philippines' )
                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                     )
                )
    GROUP BY rd.wCompNo ,
            rd.wAgentCodeIn;*/

	-- 累計總到訪人次
        WITH    cteAllRoll
                  AS ( SELECT   rd.wAgentCodeIn ,
                                CASE WHEN rd.wCageCodeIn = 3600000002 THEN 37
                                     WHEN rd.wCageCodeIn = 3400000002 THEN 39
                                     ELSE rd.wCompNo
                                END AS wCompNo ,
                                rd.wDate
                       FROM     eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = rd.wCompNo
                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                                     )
                                )
                                AND rr.wRollRatio <> 0
                           -- AND rd.wYear + rd.wMonth = '201804'
                                AND rd.wDate >= CONVERT(DATE, @pYearMth + '01', 112)
                                AND rd.wDate <= @pDate
                     ),
                cteRollSum
                  AS ( SELECT   r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                       FROM     cteAllRoll r
                       GROUP BY r.wAgentCodeIn ,
                                r.wCompNo ,
                                r.wDate
                     )
            SELECT  @sTotVisit = COUNT(*)
            FROM    cteRollSum s;
        --SELECT  MAX(mc.wCName) AS wCompName ,
        --        s.wCompNo ,
        --        s.wDate ,
        --        COUNT(*) AS wCnt
        --FROM    cteRollSum s
        --        INNER JOIN dbo.mCompany mc ON mc.wCompNo = s.wCompNo
        --GROUP BY s.wCompNo ,
        --        s.wDate;
      

        SET @sTotVisit = ISNULL(@sTotVisit, 0);


	/*
    SELECT DISTINCT
            @sTotVisit = COUNT(*) OVER ( )
    FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
            INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                                                   AND rr.wRollRatio <> 0
            INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
            INNER JOIN dbo.mCompany AS mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
            INNER JOIN #sSettlePeriod s ON s.wCompNo = rd.wCompNo
    WHERE   --rd.wYear + rd.wMonth = @pYearMth
            rd.wDate >= s.wStartDate
            AND rd.wDate <= @pDate
            AND ( ( mc.wLocation IN ( 'manila', 'philippines' ) )
                  OR ( mc.wLocation NOT IN ( 'manila', 'philippines' )
                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                     )
                )
    GROUP BY rd.wDate ,
            rd.wCompNo ,
            rd.wAgentCodeIn;*/

   
        IF DAY(@pDate) = 1
            BEGIN
                SET @sMonthVisit = @sTotVisit;
            END;

		

        SET @sVisitRateComparedToLastMonth = CASE WHEN @sLastMonthVisit <> 0 THEN ( ( @sTotVisit - @sLastMonthVisit ) / @sLastMonthVisit ) * 100
                                                  ELSE 0
                                             END;

   -- SET @sVisitRateComparedToLastMonth = CASE WHEN @sLastMonthVisit <> 0 THEN ( ( @sMonthVisit - @sLastMonthVisit ) / @sLastMonthVisit ) * 100
    --                                          ELSE 0
    --                                     END;

    
        

        SET @sMessage = @sMessage + N'太陽城集團本日總到訪人次' + dbo.FormatNumber(@sMonthVisit, 0, 0) + N',累計總到訪人次' + dbo.FormatNumber(@sTotVisit, 0, 0) + N';(對比上月同期增長' + dbo.FormatNumber(@sVisitRateComparedToLastMonth, 0, 0) + N'%)' + CHAR(13);
          

        SET @sMessage = @sMessage + N'(以上數據均以港幣結算)…會計' + @sUpdbyID;

		
		-----create transaction -------------------------------------------------------------    
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
			   
        DECLARE @sInsertXml XML;

        SET @sInsertXml = ( SELECT  0 AS RowID ,
                                    'I' AS RecordState ,
                                    @pDate AS wDate ,
                                    @pSMSType AS wSMSType ,
                                    @pSMSGrp AS wSMSGrp ,
                                    @pUserType AS wUserType ,
                                    '' AS wAgentCodeIn ,
                                    @sMessage AS wMessage ,
                                    NULL AS wSendDateTime ,
                                    'A' AS wStatus ,
                                    @pUpdby AS wUpdBy ,
                                    GETDATE() AS wUpdDt
                          FOR
                            XML RAW('Record') ,
                                ROOT('DataSet')
                          );

        EXEC spa.SetSpecialSMS @pXML = @sInsertXml, @pMainCompNo = @pMainCompNo, @pNonceToken = NULL, @pErrCode = @pErrCode OUT, @pErrMsg = @pErrMsg OUT;
		

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
		
    --SELECT  @sMessage;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);

        SELECT  @sErrorNum = ERROR_NUMBER() ,
                @sCatchErrorMessage = ERROR_MESSAGE() ,
                @xstate = XACT_STATE() ,
                @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            AND ( @xstate = 1
                  OR @xstate = -1
                )
            BEGIN
		  -- transaction created within this sp
                ROLLBACK;
            END;

	   -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;

    --/***************To Del*******************/
    --SELECT @pErrMsg, @pErrCode;

    --PRINT @sMessage;
    --/***************To Del*******************/

    IF OBJECT_ID('tempdb..#sRatio') IS NOT NULL
        DROP TABLE #sRatio;
    IF OBJECT_ID('tempdb..#sDtlList') IS NOT NULL
        DROP TABLE #sDtlList;
    IF OBJECT_ID('tempdb..#sDtilList_Oversea') IS NOT NULL
        DROP TABLE #sDtilList_Oversea;
    IF OBJECT_ID('tempdb..#sDtilList_Macau') IS NOT NULL
        DROP TABLE #sDtilList_Macau;
    IF OBJECT_ID('tempdb..#sCompanyLstWithRate') IS NOT NULL
        DROP TABLE #sCompanyLstWithRate;
    IF OBJECT_ID('tempdb..#sCompanyLstWithRateOrg') IS NOT NULL
        DROP TABLE #sCompanyLstWithRateOrg;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
        DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sSettlePeriodByLastMth') IS NOT NULL
        DROP TABLE #sSettlePeriodByLastMth;
    IF OBJECT_ID('tempdb..#sCompanyLstWithRateByLastMth') IS NOT NULL
        DROP TABLE #sCompanyLstWithRateByLastMth;
    IF OBJECT_ID('tempdb..#sSettlePeriodByLastYear') IS NOT NULL
        DROP TABLE #sSettlePeriodByLastYear;	
    IF OBJECT_ID('tempdb..#sCompanyLstWithRateByLastYear') IS NOT NULL
        DROP TABLE #sCompanyLstWithRateByLastYear;
    IF OBJECT_ID('tempdb..#sSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sSettlePeriodRolling;
    IF OBJECT_ID('tempdb..#sLastSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sLastSettlePeriodRolling;
    IF OBJECT_ID('tempdb..#sLastYearSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sLastYearSettlePeriodRolling;
GO
