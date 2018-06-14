SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*集團上下數報表 -- 會計用 */
-- exec [spq].[GetRptCompWinLossRollingTran] 0,'','','201510','HKD'

CREATE PROCEDURE [spq].[GetRptCompWinLossRollingTran]
    (
      @pCompNo INT = 0 ,
      @pCageCodeIn VARCHAR(14) ,
      @pLocation VARCHAR(50) = '' ,
      @pYearMth VARCHAR(6) = '' ,
      @pCurrCode VARCHAR(3) = 'HKD'
	)
AS
    BEGIN

--DECLARE @pCompNo INT = 0 ,
--    @pCageCodeIn VARCHAR(14) ,
--    @pLocation VARCHAR(50) = '' ,
--    @pYearMth VARCHAR(6) = '201804' ,
--    @pCurrCode VARCHAR(3) = 'HKD';

        SET NOCOUNT ON;
        DECLARE @sCurDate DATE;
        DECLARE @sCurYearMth VARCHAR(6)= '';
        DECLARE @sStartDate DATE;
        DECLARE @sEndDate DATE;
        DECLARE @sBase NUMERIC(18, 6)= 10000;

        --Test
        --SET @sCurDate = CAST('2015-10-02' AS DATE);
		
        SET @sCurDate = CAST(DATEADD(DAY, -1, SYSDATETIME()) AS DATE);

        SET NOCOUNT ON;

		--For dbml
		/*
		DECLARE @sRtn TABLE
			(
			  wType VARCHAR(30) ,
			  wCompNo INT ,
			  wName NVARCHAR(30) ,
			  wDate DATE ,
			  wCode VARCHAR(30) ,
			  wToCode VARCHAR(30) ,
			  wAmount NUMERIC(18, 6)
			);
		SELECT  *
		FROM    @sRtn;

		RETURN;*/

		
        CREATE TABLE #sRtn
            (
              wType VARCHAR(30) ,
              wCompNo INT ,
              wName NVARCHAR(30) ,
              wDate DATE ,
              wCode VARCHAR(30) ,
              wToCode VARCHAR(30) ,
              wAmount NUMERIC(18, 6)
            );     
		
		
		--Test Return
    /*    INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
		        )
                SELECT  wType ,
                        wCompNo ,
                        wName ,
                        wDate ,
                        wCode ,
                        wToCode ,
                        wAmount
                FROM    test.tmpRptData;

			
       

        SELECT  *
        FROM    #sRtn;
        DROP TABLE #sRtn;
        RETURN;*/
		

        DECLARE @sExcludeCompLst TABLE ( wCompNo INT );
        DECLARE @sEarlyMthEndCompLst TABLE ( wCompNo INT );
        DECLARE @sCustWinLossCompLst TABLE ( wCompNo INT );
        DECLARE @sCompWinLossCompLst TABLE ( wCompNo INT );
        DECLARE @sUsedCurrencyLst TABLE ( wCurrCode VARCHAR(3) );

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
                                AND wEffectYearMth <= @pYearMth
                                AND ( wExpiryYearMth = ''
                                      OR wExpiryYearMth >= @pYearMth
                                    )
                     )
            -- 月前一天Month End
		INSERT  INTO @sEarlyMthEndCompLst
                ( wCompNo
				)
                SELECT  wCompNo
                FROM    cteEarlyOneDaySettle;


		/*-- 月前一天Month End
        INSERT  INTO @sEarlyMthEndCompLst
                ( wCompNo
                )
                SELECT  CAST(item AS INT)
                FROM    dbo.fnSplit('40, 51,52, 25, 26, 85, 27, 33, 34, 36, 43, 90', ',');
		*/
			    
		-- 取 場面上下數  (A+B)
        INSERT  INTO @sCustWinLossCompLst
                ( wCompNo
                )
                SELECT  CAST(item AS INT)
                FROM    dbo.fnSplit('10, 50, 61, 70, 90, 16, 86, 21, 29, 23, 25, 26, 28, 80, 85, 27, 31, 51, 53, 35, 42, 30, 52', ',');

    
		-- 取 賭場上下數 -> 上下數
        INSERT  INTO @sCompWinLossCompLst
                ( wCompNo
                )
                SELECT  CAST(item AS INT)
                FROM    dbo.fnSplit('18, 40, 33, 34, 36, 43', ',');



        SELECT  ecwltr.wType ,
                ecwltr.wCode ,
                ecwltr.wRatio ,
                ecwltr.wYearMth ,
                N'(佔' + CAST(ecwltr.wRatio AS NVARCHAR(30)) + '%)' AS wContent
        INTO    #sRatio
        FROM    dbo.eCompWinLossTranRatio AS ecwltr WITH ( NOLOCK )
        WHERE   ecwltr.wStatus = 'A'
                AND ecwltr.wYearMth = @pYearMth;

		
        DECLARE @sBeginTranCount INT = 0 ,
            @sLoopStart INT = 1;

    
        DECLARE @sMessage NVARCHAR(4000) = '';
        DECLARE @sUpdbyID VARCHAR(15);

        DECLARE @sCompCName NVARCHAR(30) ,
            @sSpecialContent NVARCHAR(200);

			     
        DECLARE @sLastMonth DATE;
        DECLARE @sLastYear DATE;   
        DECLARE @sNextMonth DATE;

        SET @sLastMonth = DATEADD(MONTH, -1, CONVERT(DATE, @pYearMth + '01', 112));
		-- (上月)
        SET @sLastYear = DATEADD(YEAR, -1, CONVERT(DATE, @pYearMth + '01', 112));
		-- (上年同月)

        SET @sNextMonth = DATEADD(MONTH, 1, CONVERT(DATE, @pYearMth + '01', 112));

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


        DECLARE @sCurrencyDate DATE;
        DECLARE @sDailyWL NUMERIC(18, 4)= 0;
        DECLARE @sMonthlyWL NUMERIC(18, 4)= 0;
        DECLARE @sBuyChipAmt NUMERIC(18, 4)= 0;

        DECLARE @sLastMthOfYearMth VARCHAR(6);
        DECLARE @sLastMthStartDate DATE;
        DECLARE @sLastMthEndDate DATE;

        --DECLARE @sLastYearOfYearMth VARCHAR(6);
        --DECLARE @sLastYearStartDate DATE;
        --DECLARE @sLastYearEndDate DATE;

        CREATE TABLE #sCompanyLstWithRate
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

        CREATE TABLE #sSettlePeriodRolling
            (
              wCompNo INT ,
              wStartDate DATE NOT NULL ,
              wEndDate DATE NOT NULL ,
              wLocationGrp VARCHAR(15)
            );
        CREATE TABLE #sSettlePeriod
            (
              wCompNo INT ,
              wLocationGrp VARCHAR(15) ,
              wStartDate DATE NOT NULL ,
              wEndDate DATE NOT NULL ,
              wYearMth VARCHAR(6) NOT NULL
            );

      --  SET @pYearMth = CONVERT(VARCHAR(6), @pDate, 112);
        SET @sStartDate = CONVERT(DATE, @pYearMth + '01', 112);
        SET @sCurrencyDate = DATEADD(DAY, -1, @sStartDate);
        SET @sEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sStartDate));

        SET @sStartDate = CONVERT(DATE, @pYearMth + '01', 112);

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
                FROM    dbo.mCompany mc WITH ( NOLOCK )
                        CROSS JOIN @sCurrRate cu
                WHERE   mc.wCompNo NOT IN ( SELECT  wCompNo
                                            FROM    @sExcludeCompLst )
                        AND mc.wStatus = 'A'
                        AND ( mc.wLocation = @pLocation
                              OR @pLocation = ''
                            )
                        AND ( mc.wCompNo = @pCompNo
                              OR @pCompNo = 0
                            );

        IF ( ISNULL(@pYearMth, '') <> '' )
            BEGIN
				-- Settle Period for Rolling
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
                        FROM    dbo.mCompany mc WITH ( NOLOCK )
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

	

     
        SET @sLastMthOfYearMth = FORMAT(@sLastMonth, 'yyyyMM');
        SET @sLastMthStartDate = CONVERT(DATE, @sLastMthOfYearMth + '01', 112);    
        SET @sLastMthEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastMthStartDate));      
		   
--------------------------------------
        --UPDATE  ra
        --SET     ra.wFxRate = CASE WHEN ra.wLocationGrp IN ( 'philip01', 'philip02' ) THEN 1
        --                          ELSE ra.wFxRate
        --                     END ,
        --        ra.wFxRateDivide = CASE WHEN ra.wLocationGrp NOT IN ( 'philip01', 'philip02' ) THEN 1
        --                                ELSE ra.wFxRateDivide
        --                           END
        --FROM    #sCompanyLstWithRate ra;
------------------------------------------

 
-- 場面數 (A+ B)
        WITH    cteWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                cwl.wCurrCode ,
                                cwl.wWinLoss
                       FROM     eCustWinLossTran cwl WITH ( NOLOCK )
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                       WHERE    cwl.wDate >= @sStartDate
                                AND cwl.wDate <= @sEndDate
                                AND s.wLocationGrp IN ( 'philip01', 'viet01' )
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLoss * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                               ELSE 1 / mc.wFxRateDivide
                                                          END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLoss
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= sp.wEndDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteCurrRolling
                  AS ( SELECT   rd.wDate ,
                                rd.wCompNo ,
                                SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
                       FROM     dbo.eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = rd.wCompNo
                                                                      AND mc.wCurrCode = rd.wCurrCode
                                INNER JOIN #sSettlePeriodRolling sp ON sp.wCompNo = rd.wCompNo
                                                                       AND rd.wDate >= sp.wStartDate
                                                                       AND rd.wDate <= sp.wEndDate
                       WHERE    rr.wRollRatio <> 0
                                AND sp.wLocationGrp IN ( 'philip02' )
                       GROUP BY rd.wDate ,
                                rd.wCompNo 
				  
				  
				  /*SELECT   r.wDate ,
                                r.wCompNo ,
                                CAST(SUM(ISNULL(( r.wRollingAPlay + r.wRollingBPlay ), 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                                   ELSE 1 / mc.wFxRateDivide
                                                                                              END )) AS NUMERIC(18, 6)) / @sBase AS wRolling
                       FROM     dbo.mAgentBalRollingDay r WITH ( NOLOCK )
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                                      AND mc.wCurrCode = r.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = r.wCompNo
                                                                AND r.wDate >= sp.wStartDate
                                                                AND r.wDate <= sp.wEndDate
                       WHERE    sp.wLocationGrp IN ( 'philip02' )
                       GROUP BY r.wDate ,
                                r.wCompNo*/
                     ),
                cteMergeLst
                  AS ( SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrWinLoss
                       UNION
                       SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrRolling
                     ),
	    -- 公務數
                cteCompWinLoss
                  AS ( SELECT   cwlt.wDate ,
                                cwlt.wCompNo ,
                                cwltd.wCurrCode ,
                                cwltd.wWinLossAmt * -1 AS wWinLoss ,
                                cwltd.wCasinoWinLossAmt * -1 AS wCasinoWinLoss ,
                                CASE WHEN s.wLocationGrp IN ( 'philip02' ) THEN 0
                                     ELSE cwltd.wBuyChipAmt
                                END AS wBuyChipAmt
                       FROM     dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate >= @sStartDate
                                AND cwlt.wDate <= @sEndDate
                     ),
                cteCurrCompWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                                WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0
                                                ELSE cwl.wCasinoWinLoss
                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                          ELSE 1 / mc.wFxRateDivide
                                                     END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLoss
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= sp.wEndDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteCurrCompBuyChip
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(ISNULL(cwl.wBuyChipAmt, 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                             ELSE 1 / mc.wFxRateDivide
                                                                        END )) AS NUMERIC(18, 6)) / @sBase AS wBuyChipAmt
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= sp.wEndDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteMergeCompLst
                  AS ( SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrCompWinLoss
                       UNION
                       SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrCompBuyChip
                     ),
                cteWL
                  AS ( ( SELECT mgcomp.wDate ,
                                mgcomp.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLoss, 0)) AS wWinlossDay ,
                                SUM(ISNULL(cr.wRolling, 0)) AS wBuyChipAmt
                         FROM   cteMergeLst mgcomp
                                LEFT JOIN cteCurrWinLoss ccwl ON ccwl.wDate = mgcomp.wDate
                                                                 AND ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrRolling cr ON cr.wDate = mgcomp.wDate
                                                               AND cr.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wDate ,
                                mgcomp.wCompNo
                       )
                       UNION ALL
                       ( SELECT mgcomp.wDate ,
                                mgcomp.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLoss, 0)) AS wWinlossDay ,
                                SUM(ISNULL(cbc.wBuyChipAmt, 0)) AS wBuyChipAmt
                         FROM   cteMergeCompLst mgcomp
                                LEFT JOIN cteCurrCompWinLoss ccwl ON ccwl.wDate = mgcomp.wDate
                                                                     AND ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrCompBuyChip cbc ON cbc.wDate = mgcomp.wDate
                                                                    AND cbc.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wDate ,
                                mgcomp.wCompNo
                       )
                     ),
                cteFinal
                  AS ( SELECT   wl.wDate ,
                                CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END AS wCompNo ,
                                SUM(wl.wWinlossDay) AS wWinLossDay ,
                                SUM(wl.wBuyChipAmt) AS wBuyChipAmt
                       FROM     cteWL wl
                       GROUP BY wl.wDate ,
                                CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END
                     )
            SELECT  f.wDate ,
                    mc.wCompNo ,
           -- mc.wLocation ,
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
                    f.wWinLossDay AS wWinLossDay ,
                    f.wBuyChipAmt AS wBuyChipDay
            INTO    #sRptDtlList
            FROM    cteFinal f
                    INNER JOIN dbo.mCompany mc ON mc.wCompNo = f.wCompNo;


-- 當日  場面數 (A+ B)
        WITH    cteWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                cwl.wCurrCode ,
                                cwl.wWinLoss
                       FROM     eCustWinLossTran cwl WITH ( NOLOCK )
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                       WHERE    cwl.wDate = @sCurDate
                                AND s.wLocationGrp IN ( 'philip01', 'viet01' )
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLoss * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                               ELSE 1 / mc.wFxRateDivide
                                                          END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLoss
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                --                                AND cwl.wDate >= sp.wStartDate
                                --                                AND cwl.wDate <= sp.wEndDate
                       WHERE    cwl.wDate = @sCurDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteCurrRolling
                  AS ( SELECT   rd.wDate ,
                                rd.wCompNo ,
                                SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) / 10000 AS wRolling
                       FROM     dbo.eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = rd.wCompNo
                                                                      AND mc.wCurrCode = rd.wCurrCode
                                INNER JOIN #sSettlePeriodRolling sp ON sp.wCompNo = rd.wCompNo
                                                                       AND rd.wDate >= sp.wStartDate
                                                                       AND rd.wDate <= sp.wEndDate
                       WHERE    rr.wRollRatio <> 0
                                AND sp.wLocationGrp IN ( 'philip02' )
                                AND rd.wDate = @sCurDate
                       GROUP BY rd.wDate ,
                                rd.wCompNo 
						/*SELECT   r.wDate ,
                                r.wCompNo ,
                                CAST(SUM(ISNULL(( r.wRollingAPlay + r.wRollingBPlay ), 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                                   ELSE 1 / mc.wFxRateDivide
                                                                                              END )) AS NUMERIC(18, 6)) / @sBase AS wRolling
                       FROM     dbo.mAgentBalRollingDay r WITH ( NOLOCK )
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = r.wCompNo
                                                                      AND mc.wCurrCode = r.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = r.wCompNo
                                                              --  AND r.wDate >= sp.wStartDate
                                                              --  AND r.wDate <= sp.wEndDate
                       WHERE    sp.wLocationGrp IN ( 'philip02' )
                                AND r.wDate = @sCurDate
                       GROUP BY r.wDate ,
                                r.wCompNo*/
                     ),
                cteMergeLst
                  AS ( SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrWinLoss
                       UNION
                       SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrRolling
                     ),
	    -- 公務數
                cteCompWinLoss
                  AS ( SELECT   cwlt.wDate ,
                                cwlt.wCompNo ,
                                cwltd.wCurrCode ,
                                cwltd.wWinLossAmt * -1 AS wWinLoss ,
                                cwltd.wCasinoWinLossAmt * -1 AS wCasinoWinLoss ,
                                CASE WHEN s.wLocationGrp IN ( 'philip02' ) THEN 0
                                     ELSE cwltd.wBuyChipAmt
                                END AS wBuyChipAmt
                       FROM     dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate = @sCurDate
                     ),
                cteCurrCompWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(( CASE WHEN sp.wLocationGrp IN ( 'philip02' ) THEN cwl.wWinLoss
                                                WHEN sp.wLocationGrp IN ( 'philip01', 'viet01' ) THEN 0
                                                ELSE cwl.wCasinoWinLoss
                                           END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                          ELSE 1 / mc.wFxRateDivide
                                                     END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLoss
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                              --  AND cwl.wDate >= sp.wStartDate
                                                              --  AND cwl.wDate <= sp.wEndDate
                       WHERE    cwl.wDate = @sCurDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteCurrCompBuyChip
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(ISNULL(cwl.wBuyChipAmt, 0) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                             ELSE 1 / mc.wFxRateDivide
                                                                        END )) AS NUMERIC(18, 6)) / @sBase AS wBuyChipAmt
                       FROM     cteCompWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                --INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                --                                AND cwl.wDate >= sp.wStartDate
                                --                                AND cwl.wDate <= sp.wEndDate
                       WHERE    cwl.wDate = @sCurDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteMergeCompLst
                  AS ( SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrCompWinLoss
                       UNION
                       SELECT   wDate ,
                                wCompNo
                       FROM     cteCurrCompBuyChip
                     ),
                cteWL
                  AS ( ( SELECT mgcomp.wDate ,
                                mgcomp.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLoss, 0)) AS wWinlossDay ,
                                SUM(ISNULL(cr.wRolling, 0)) AS wBuyChipAmt
                         FROM   cteMergeLst mgcomp
                                LEFT JOIN cteCurrWinLoss ccwl ON ccwl.wDate = mgcomp.wDate
                                                                 AND ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrRolling cr ON cr.wDate = mgcomp.wDate
                                                               AND cr.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wDate ,
                                mgcomp.wCompNo
                       )
                       UNION ALL
                       ( SELECT mgcomp.wDate ,
                                mgcomp.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLoss, 0)) AS wWinlossDay ,
                                SUM(ISNULL(cbc.wBuyChipAmt, 0)) AS wBuyChipAmt
                         FROM   cteMergeCompLst mgcomp
                                LEFT JOIN cteCurrCompWinLoss ccwl ON ccwl.wDate = mgcomp.wDate
                                                                     AND ccwl.wCompNo = mgcomp.wCompNo
                                LEFT JOIN cteCurrCompBuyChip cbc ON cbc.wDate = mgcomp.wDate
                                                                    AND cbc.wCompNo = mgcomp.wCompNo
                         GROUP BY mgcomp.wDate ,
                                mgcomp.wCompNo
                       )
                     ),
                cteFinal
                  AS ( SELECT   wl.wDate ,
                                CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END AS wCompNo ,
                                SUM(wl.wWinlossDay) AS wWinLossDay ,
                                SUM(wl.wBuyChipAmt) AS wBuyChipAmt
                       FROM     cteWL wl
                       GROUP BY wl.wDate ,
                                CASE WHEN wl.wCompNo = 33 THEN 34
                                     WHEN wl.wCompNo = 35 THEN 42
                                     ELSE wl.wCompNo
                                END
                     )
            SELECT  f.wDate ,
                    mc.wCompNo ,
           -- mc.wLocation ,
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
                    f.wWinLossDay AS wWinLossDay ,
                    f.wBuyChipAmt AS wBuyChipDay
            INTO    #sRptDtlList_Cur
            FROM    cteFinal f
                    INNER JOIN dbo.mCompany mc ON mc.wCompNo = f.wCompNo;



--SELECT * FROM #sRptDtlList;

-- Get Used Currency
------------------------------------------------------------------------
        INSERT  INTO @sUsedCurrencyLst
                ( wCurrCode
                )
                SELECT  cwl.wCurrCode
                FROM    eCustWinLossTran cwl WITH ( NOLOCK )
                        INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                WHERE   cwl.wDate >= @sStartDate
                        AND cwl.wDate <= @sEndDate
                        AND s.wLocationGrp IN ( 'philip01', 'viet01' )
                GROUP BY cwl.wCurrCode; 

        INSERT  INTO @sUsedCurrencyLst
                ( wCurrCode
                )
                SELECT  cwltd.wCurrCode
                FROM    dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                        INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwltd.wCompWLTranRowID = cwlt.RowID
                        INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                WHERE   cwlt.wDate >= @sStartDate
                        AND cwlt.wDate <= @sEndDate
                        AND NOT EXISTS ( SELECT wCurrCode
                                         FROM   @sUsedCurrencyLst cur
                                         WHERE  cur.wCurrCode = cwltd.wCurrCode )
                GROUP BY cwltd.wCurrCode;


        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'CURRENCY' ,
                        0 ,
                        '' ,
                        NULL ,
                        mc.wCurrCode ,
                        mc.wToCurrCode ,
                        mc.wFxRateDivide
                FROM    #sCompanyLstWithRate mc
                        INNER JOIN @sUsedCurrencyLst cu ON cu.wCurrCode = mc.wCurrCode
                WHERE   mc.wCurrCode != 'HKD'
                GROUP BY mc.wCurrCode ,
                        mc.wToCurrCode ,
                        mc.wFxRateDivide;

        UPDATE  t
        SET     t.wName = N'菲律賓/卡卡灣'
        FROM    #sRtn t
        WHERE   wType = 'CURRENCY'
                AND wCode = 'CNY'
                AND wToCode = 'HKD'
                AND wAmount != 1;

        UPDATE  t
        SET     t.wName = N'(乘)' ,
                t.wAmount = cu.wFxRate
        FROM    #sRtn t
                INNER JOIN @sCurrRate cu ON cu.wCurrCode = t.wCode
                                            AND cu.wToCurrCode = t.wToCode
        WHERE   wType = 'CURRENCY'
                AND wCode = 'USD'
                AND wToCode = 'HKD';

	

        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'DTL_WL' AS wType ,
                        wCompNo ,
                        wCompName ,
                        wDate ,
                        '' ,
                        '' ,
                        wWinLossDay
                FROM    #sRptDtlList
                UNION ALL
                SELECT  'DTL_BUYCHIP' AS wType ,
                        wCompNo ,
                        wCompName ,
                        wDate ,
                        '' ,
                        '' ,
                        wBuyChipDay
                FROM    #sRptDtlList
                UNION ALL
                SELECT  'DTL_WL_CUR' AS wType ,
                        wCompNo ,
                        wCompName ,
                        wDate ,
                        '' ,
                        '' ,
                        wWinLossDay
                FROM    #sRptDtlList_Cur
                UNION ALL
                SELECT  'DTL_BUYCHIP_CUR' AS wType ,
                        wCompNo ,
                        wCompName ,
                        wDate ,
                        '' ,
                        '' ,
                        wBuyChipDay
                FROM    #sRptDtlList_Cur;

		-- For Sorting ---> Need in Fillzero Soriting
        UPDATE  s
        SET     s.wCode = dbo.fnFillZero(mc.wSortSeq, 10)
        FROM    #sRtn s
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = s.wCompNo
        WHERE   wType IN ( 'DTL_WL', 'DTL_BUYCHIP' );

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
                       FROM     eCustWinLossTran cwl WITH ( NOLOCK )
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = s.wCompNo
                                INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwl.wRollTranNo
                       WHERE    cwl.wDate >= @sStartDate
                                AND cwl.wDate <= @sEndDate
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLossA * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLossA ,
                                CAST(SUM(cwl.wWinLossB * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLossB
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                                INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                                                                AND cwl.wDate >= sp.wStartDate
                                                                AND cwl.wDate <= sp.wEndDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteWL
                  AS ( SELECT   ccwl.wDate ,
                                ccwl.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLossA, 0)) AS wWinLossADay ,
                                SUM(ISNULL(ccwl.wWinLossB, 0)) AS wWinlossBDay
                       FROM     cteCurrWinLoss ccwl
                       GROUP BY ccwl.wDate ,
                                ccwl.wCompNo
                     )
            SELECT  'Daily Part I' AS wType ,
                    wDate ,
                    wl.wCompNo ,
                    CAST(wl.wWinLossADay AS NUMERIC(18, 6)) AS wWinLossADay ,
            --CAST(( CASE WHEN ra.wCode IS NOT NULL THEN ra.wRatio / 100
            --            ELSE 1
            --       END ) AS NUMERIC(18, 6)) AS wRatio ,
                    CAST(wl.wWinlossBDay AS NUMERIC(18, 6)) AS wWinlossBDay
            INTO    #sDailyPartI
            FROM    cteWL wl;
            --LEFT JOIN #sRatio ra ON ra.wCode = wl.wCompNo
             --                       AND ra.wType = 'COMP';

        WITH    -- 當日 場面數 (A+ B)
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
                       FROM     eCustWinLossTran cwl WITH ( NOLOCK )
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                                INNER JOIN @sCustWinLossCompLst c ON c.wCompNo = s.wCompNo
                                INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwl.wRollTranNo
                       WHERE    cwl.wDate = @sCurDate
                     ),
                cteCurrWinLoss
                  AS ( SELECT   cwl.wDate ,
                                cwl.wCompNo ,
                                CAST(SUM(cwl.wWinLossA * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLossA ,
                                CAST(SUM(cwl.wWinLossB * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                ELSE 1 / mc.wFxRateDivide
                                                           END )) AS NUMERIC(18, 6)) / @sBase * -1 AS wWinLossB
                       FROM     cteWinLoss cwl
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                                      AND mc.wCurrCode = cwl.wCurrCode
                        --INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwl.wCompNo
                        --                                AND cwl.wDate >= sp.wStartDate
                         --                               AND cwl.wDate <= sp.wEndDate
                       WHERE    cwl.wDate = @sCurDate
                       GROUP BY cwl.wDate ,
                                cwl.wCompNo
                     ),
                cteWL
                  AS ( SELECT   ccwl.wDate ,
                                ccwl.wCompNo ,
                                SUM(ISNULL(ccwl.wWinLossA, 0)) AS wWinLossADay ,
                                SUM(ISNULL(ccwl.wWinLossB, 0)) AS wWinlossBDay
                       FROM     cteCurrWinLoss ccwl
                       GROUP BY ccwl.wDate ,
                                ccwl.wCompNo
                     )
            SELECT  'Daily Part I Current' AS wType ,
                    wDate ,
                    wl.wCompNo ,
                    CAST(wl.wWinLossADay AS NUMERIC(18, 6)) AS wWinLossADay ,
                    CAST(wl.wWinlossBDay AS NUMERIC(18, 6)) AS wWinlossBDay
            INTO    #sDailyPartI_Cur
            FROM    cteWL wl;
            


        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
	            )
                SELECT  'GRP_WL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wWinLossADay
                FROM    #sDailyPartI
                UNION ALL
                SELECT  'GRP_WL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wWinlossBDay
                FROM    #sDailyPartI
                UNION ALL
                SELECT  'GRP_WL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wWinLossADay
                FROM    #sDailyPartI_Cur
                UNION ALL
                SELECT  'GRP_WL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wWinlossBDay
                FROM    #sDailyPartI_Cur;

	

	-- Daily Part II
        WITH    cteDailyDtl
                  AS ( SELECT   cwlt.wDate ,
                                cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / @sBase, 0) AS wWinLossADay ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / @sBase, 0) AS wWinLossBDay
                       FROM     dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate >= s.wStartDate
                                AND cwlt.wDate <= s.wEndDate
                       GROUP BY cwlt.wDate ,
                                cwlt.wCompNo
                     )
            SELECT  wl.wDate ,
                    wl.wCompNo ,
                    CAST(wl.wWinLossADay AS NUMERIC(18, 6)) AS wWinLossADay ,
                    CAST(wl.wWinLossBDay AS NUMERIC(18, 6)) AS wWinLossBDay
            INTO    #sDailyPartII
            FROM    cteDailyDtl wl;

	-- Daily Part II Current
        WITH    cteDailyDtl
                  AS ( SELECT   cwlt.wDate ,
                                cwlt.wCompNo ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'A' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / @sBase, 0) AS wWinLossADay ,
                                ISNULL(SUM(( CASE WHEN cwltd.wChipType = 'B' THEN cwltd.wWinLossAmt
                                                  ELSE 0
                                             END ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                            ELSE 1 / mc.wFxRateDivide
                                                       END )) / @sBase, 0) AS wWinLossBDay
                       FROM     dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                                INNER JOIN @sCompWinLossCompLst c ON c.wCompNo = cwlt.wCompNo
                                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwlt.wCompNo
                                                                      AND mc.wCurrCode = cwltd.wCurrCode
                        --INNER JOIN #sSettlePeriod s ON s.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate = @sCurDate
                       GROUP BY cwlt.wDate ,
                                cwlt.wCompNo
                     )
            SELECT  wl.wDate ,
                    wl.wCompNo ,
                    CAST(wl.wWinLossADay AS NUMERIC(18, 6)) AS wWinLossADay ,
                    CAST(wl.wWinLossBDay AS NUMERIC(18, 6)) AS wWinLossBDay
            INTO    #sDailyPartII_Cur
            FROM    cteDailyDtl wl;            
	

        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
	            )
                SELECT  'GRP_WL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wWinLossADay
                FROM    #sDailyPartII
                UNION ALL
                SELECT  'GRP_WL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wWinLossBDay
                FROM    #sDailyPartII
                UNION ALL
                SELECT  'GRP_WL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wWinLossADay
                FROM    #sDailyPartII_Cur
                UNION ALL
                SELECT  'GRP_WL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wWinLossBDay
                FROM    #sDailyPartII_Cur;


        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
	            )
                SELECT  'GRP_WL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'AB' ,
                        '' ,
                        SUM(wAmount)
                FROM    #sRtn
                WHERE   wType = 'GRP_WL'
                        AND wCode IN ( 'A', 'B' )
                GROUP BY wCompNo ,
                        wDate;

-- Rolling 

        SELECT  rd.wCompNo ,
                rd.wDate ,
                SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip
                         ELSE 0
                    END) / @sBase AS wRollingAPlayHKD ,
                SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip
                         ELSE 0
                    END) / @sBase AS wRollingBPlayHKD
        INTO    #sRolling
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = rd.wCompNo
                                                      AND mc.wCurrCode = rd.wCurrCode
                INNER JOIN #sSettlePeriodRolling sp ON sp.wCompNo = rd.wCompNo
                                                       AND rd.wDate >= sp.wStartDate
                                                       AND rd.wDate <= @sEndDate
        WHERE   rr.wRollRatio <> 0
                AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
        GROUP BY rd.wCompNo ,
                rd.wDate;



        /*SELECT  r.wCompNo ,
                r.wDate ,
                SUM(( r.wRollingAPlayHKD )) / @sBase AS wRollingAPlayHKD ,
                SUM(( r.wRollingBPlayHKD )) / @sBase AS wRollingBPlayHKD
        INTO    #sRolling
        FROM    dbo.mAgentBalRollingDay r WITH ( NOLOCK )
                INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = r.wCompNo
        WHERE   r.wYearMth = @pYearMth
                AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
                AND r.wDate <= @sEndDate
        GROUP BY r.wCompNo ,
                r.wDate;*/
	
        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'ROLL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wRollingAPlayHKD
                FROM    #sRolling
                UNION ALL
                SELECT  'ROLL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wRollingBPlayHKD
                FROM    #sRolling;


        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
	            )
                SELECT  'ROLL' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'AB' ,
                        '' ,
                        SUM(wAmount)
                FROM    #sRtn
                WHERE   wType = 'ROLL'
                        AND wCode IN ( 'A', 'B' )
                GROUP BY wCompNo ,
                        wDate;

-- Rolling Current

        SELECT  rd.wCompNo ,
                rd.wDate ,
                SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip
                         ELSE 0
                    END) / @sBase AS wRollingAPlayHKD ,
                SUM(CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip
                         ELSE 0
                    END) / @sBase AS wRollingBPlayHKD
        INTO    #sRolling_Cur
        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = rd.wCompNo
                                                      AND mc.wCurrCode = rd.wCurrCode
        WHERE   rr.wRollRatio <> 0
                AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
                AND rd.wDate = @sCurDate
        GROUP BY rd.wCompNo ,
                rd.wDate;


        /*SELECT  r.wCompNo ,
                r.wDate ,
                SUM(( r.wRollingAPlayHKD )) / @sBase AS wRollingAPlayHKD ,
                SUM(( r.wRollingBPlayHKD )) / @sBase AS wRollingBPlayHKD
        INTO    #sRolling_Cur
        FROM    dbo.mAgentBalRollingDay r WITH ( NOLOCK )
                INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = r.wCompNo
        WHERE   r.wYearMth = @pYearMth
                AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
                AND r.wDate = @sCurDate
        GROUP BY r.wCompNo ,
                r.wDate;*/
	
        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'ROLL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'A' ,
                        '' ,
                        wRollingAPlayHKD
                FROM    #sRolling_Cur
                UNION ALL
                SELECT  'ROLL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'B' ,
                        '' ,
                        wRollingBPlayHKD
                FROM    #sRolling_Cur;


        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
	            )
                SELECT  'ROLL_CUR' ,
                        wCompNo ,
                        '' ,
                        wDate ,
                        'AB' ,
                        '' ,
                        SUM(wAmount)
                FROM    #sRtn
                WHERE   wType = 'ROLL_CUR'
                        AND wCode IN ( 'A', 'B' )
                GROUP BY wCompNo ,
                        wDate;

-------------------------------------------------------------------------------


-- 本月 到訪人次 By Date
        WITH    cteAllRoll
                  AS ( SELECT   rd.wAgentCodeIn ,
                                rd.wCompNo ,
                                rd.wDate
                       FROM     eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = rd.wCompNo
                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                                     )
                                )
                                AND rr.wRollRatio <> 0
                                AND rd.wDate >= CONVERT(DATE, @pYearMth + '01', 112)
                                AND rd.wDate < CONVERT(DATE, FORMAT(@sNextMonth, 'yyyyMM') + '01', 112)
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
            INSERT  INTO #sRtn
                    ( wType ,
                      wCompNo ,
                      wName ,
                      wDate ,
                      wCode ,
                      wToCode ,
                      wAmount
	                )
                    SELECT  'CHECKIN_CURRENTMTH' ,
                            0 ,
                            '' ,
                            wDate ,
                            '' ,
                            '' ,
                            COUNT(*) AS wCnt
                    FROM    cteRollSum s
                    GROUP BY wDate
                    ORDER BY s.wDate;

	--上月 到訪人次 By Date
        WITH    cteAllRoll
                  AS ( SELECT   rd.wAgentCodeIn ,
                        -- CASE WHEN rd.wCageCodeIn = 3600000002 THEN 37
                        --     WHEN rd.wCageCodeIn = 3400000002 THEN 39
                        --     ELSE rd.wCompNo
                        --END AS wCompNo ,
                                rd.wCompNo ,
                                rd.wDate
                       FROM     eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
                                INNER JOIN #sSettlePeriod s ON s.wCompNo = rd.wCompNo
                       WHERE    ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' ) )
                                  OR ( mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                                       AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )
                                     )
                                )
                                AND rr.wRollRatio <> 0
                                AND rd.wDate >= CONVERT(DATE, FORMAT(@sLastMonth, 'yyyyMM') + '01', 112)
                                AND rd.wDate < CONVERT(DATE, @pYearMth + '01', 112)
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
            INSERT  INTO #sRtn
                    ( wType ,
                      wCompNo ,
                      wName ,
                      wDate ,
                      wCode ,
                      wToCode ,
                      wAmount
	                )
                    SELECT  'CHECKIN_LASTMTH' ,
                            0 ,
                            '' ,
                            wDate ,
                            '' ,
                            '' ,
                            COUNT(*) AS wCnt
                    FROM    cteRollSum s
                    GROUP BY wDate
                    ORDER BY s.wDate;
------------------------------------------------------------------------
-- Ratio Table

        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'WL_RATIO' ,
                        CAST(ra.wCode AS INT) ,
                        mc.wCName ,
                        NULL ,
                        dbo.fnFillZero(mc.wSortSeq, 10) ,
                        '' ,
                        ra.wRatio
                FROM    #sRatio ra
                        INNER JOIN dbo.mCompany mc ON mc.wCompNo = ra.wCode;

-------------------------------------------------------------------------
        INSERT  INTO #sRtn
                ( wType ,
                  wCompNo ,
                  wName ,
                  wDate ,
                  wCode ,
                  wToCode ,
                  wAmount
                )
                SELECT  'PERIOD_STARTDATE' AS wType ,
                        0 AS wCompNo ,
                        '' ,
                        @sStartDate AS wDate ,
                        '' ,
                        '' ,
                        0 AS wAmount
                UNION ALL
                SELECT  'PERIOD_ENDDATE' AS wType ,
                        0 AS wCompNo ,
                        '' ,
                        @sEndDate AS wDate ,
                        '' ,
                        '' ,
                        0 AS wAmount;

-- Return 
        SELECT  *
        FROM    #sRtn
        ORDER BY wType;


        IF OBJECT_ID('tempdb..#sRatio') IS NOT NULL
            DROP TABLE #sRatio;
        IF OBJECT_ID('tempdb..#sCompanyLstWithRate') IS NOT NULL
            DROP TABLE #sCompanyLstWithRate;
        IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
            DROP TABLE #sSettlePeriod;	   
        IF OBJECT_ID('tempdb..#sRptDtlList') IS NOT NULL
            DROP TABLE #sRptDtlList;
        IF OBJECT_ID('tempdb..#sRptDtlList_Cur') IS NOT NULL
            DROP TABLE #sRptDtlList_Cur;
        IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
            DROP TABLE #sRtn;
        IF OBJECT_ID('tempdb..#sDailyPartI') IS NOT NULL
            DROP TABLE #sDailyPartI;	
        IF OBJECT_ID('tempdb..#sDailyPartII') IS NOT NULL
            DROP TABLE #sDailyPartII;
        IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
            DROP TABLE #sRolling;
        IF OBJECT_ID('tempdb..#sDailyPartI_Cur') IS NOT NULL
            DROP TABLE #sDailyPartI_Cur;	
        IF OBJECT_ID('tempdb..#sDailyPartII_Cur') IS NOT NULL
            DROP TABLE #sDailyPartII_Cur;
        IF OBJECT_ID('tempdb..#sRolling_Cur') IS NOT NULL
            DROP TABLE #sRolling_Cur;
        IF OBJECT_ID('tempdb..#sSettlePeriodRolling') IS NOT NULL
            DROP TABLE #sSettlePeriodRolling;							
    END;
	
GO
