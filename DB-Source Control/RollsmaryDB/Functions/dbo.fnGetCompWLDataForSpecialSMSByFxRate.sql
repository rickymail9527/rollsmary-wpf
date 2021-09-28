SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCompWLDataForSpecialSMSByFxRate]
    (
      @pExcludeCompLst AS VARCHAR(MAX) ,
      @pDate AS DATE ,
      @pToCurrCode AS VARCHAR(3) = 'HKD' ,
      @pCurrCodeFilter AS VARCHAR(3) = '' ,
      @pRealRolling AS VARCHAR = 'N' ,
      @pAmtBase NUMERIC = 10000 ,
      @pLocation VARCHAR(100)
    )
RETURNS @sRtn TABLE
    (
      wCompCode NVARCHAR(50) NOT NULL , -- wCompNo for grouping by COMP / wCompName for grouping by COMPWLCOMP
      wCompCName NVARCHAR(50) NOT NULL ,
      wCurrCode VARCHAR(3) NOT NULL ,
      wADailyWL NUMERIC(18, 4) NOT NULL ,
      wBDailyWL NUMERIC(18, 4) NOT NULL ,
      wDailyWL NUMERIC(18, 4) NOT NULL ,
      wAMonthlyWL NUMERIC(18, 4) NOT NULL ,
      wBMonthlyWL NUMERIC(18, 4) NOT NULL ,
      wMonthlyWL NUMERIC(18, 4) NOT NULL ,
      wADailyRolling NUMERIC(18, 4) NOT NULL ,
      wBDailyRolling NUMERIC(18, 4) NOT NULL ,
      wDailyRolling NUMERIC(18, 4) NOT NULL ,
      wAMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wBMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wADailyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wBDailyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wDailyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wAMonthlyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wBMonthlyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wMonthlyCasinoWL NUMERIC(18, 4) NOT NULL ,
      wARealDailyRolling NUMERIC(18, 4) NOT NULL ,
      wBRealDailyRolling NUMERIC(18, 4) NOT NULL ,
      wRealDailyRolling NUMERIC(18, 4) NOT NULL ,
      wARealMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wBRealMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wRealMonthlyRolling NUMERIC(18, 4) NOT NULL ,
      wARealDailyWinLoss NUMERIC(18, 4) NOT NULL ,
      wBRealDailyWinLoss NUMERIC(18, 4) NOT NULL ,
      wRealDailyWinLoss NUMERIC(18, 4) NOT NULL ,
      wARealMonthlyWinLoss NUMERIC(18, 4) NOT NULL ,
      wBRealMonthlyWinLoss NUMERIC(18, 4) NOT NULL ,
      wRealMonthlyWinLoss NUMERIC(18, 4) NOT NULL 
     -- wSort INT NOT NULL
    )
AS
    BEGIN

        DECLARE @sTemp TABLE
            (
              wCompCName NVARCHAR(50) NOT NULL ,
              wCurrCode VARCHAR(3) NOT NULL ,
              wADailyWL NUMERIC(18, 4) ,
              wBDailyWL NUMERIC(18, 4) ,
              wDailyWL NUMERIC(18, 4) ,
              wAMonthlyWL NUMERIC(18, 4) ,
              wBMonthlyWL NUMERIC(18, 4) ,
              wMonthlyWL NUMERIC(18, 4) ,
              wADailyRolling NUMERIC(18, 4) ,
              wBDailyRolling NUMERIC(18, 4) ,
              wDailyRolling NUMERIC(18, 4) ,
              wAMonthlyRolling NUMERIC(18, 4) ,
              wBMonthlyRolling NUMERIC(18, 4) ,
              wMonthlyRolling NUMERIC(18, 4) ,
              wADailyCasinoWL NUMERIC(18, 4) ,
              wBDailyCasinoWL NUMERIC(18, 4) ,
              wDailyCasinoWL NUMERIC(18, 4) ,
              wAMonthlyCasinoWL NUMERIC(18, 4) ,
              wBMonthlyCasinoWL NUMERIC(18, 4) ,
              wMonthlyCasinoWL NUMERIC(18, 4) ,
              wLastDayMonthlyCasinoWL NUMERIC(18, 4)
            );

        DECLARE @sCompLst TABLE ( wCompNo INT );  

        DECLARE @sExcludeCompLst TABLE ( wCompNo INT ); 

        DECLARE @sLocationLst TABLE ( wLocation VARCHAR(30) );

        DECLARE @sCurrRate TABLE
            (
              wCurrCode VARCHAR(3) ,
              wToCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wRateType CHAR(1)
            );
/*
        DECLARE @sPresetCurrRate TABLE
            (
              wLocation VARCHAR(30) ,
              wCurrCode VARCHAR(3) ,
              wToCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wRateType CHAR(1)
            );
			*/
		/*
        INSERT  @sPresetCurrRate
                ( wLocation ,
                  wCurrCode ,
                  wToCurrCode ,
                  wFxRate
		        )
                SELECT  'macau' ,
                        'CNY' ,
                        'HKD' ,
                        1
                UNION ALL
                SELECT  'macau' ,
                        'HKD' ,
                        'HKD' ,
                        1
                UNION ALL
                SELECT  'korea' ,
                        'KRW' ,
                        'HKD' ,
                        0.01
                UNION ALL
                SELECT  'korea' ,
                        'CNY' ,
                        'HKD' ,
                        1
                UNION ALL
                SELECT  'australia' ,
                        'AUD' ,
                        'HKD' ,
                        7
                UNION ALL
                SELECT  'australia' ,
                        'CNY' ,
                        'HKD' ,
                        1
                UNION ALL
                SELECT  'vietnam' ,
                        'CNY' ,
                        'HKD' ,
                        1;
		*/
	    
        INSERT  INTO @sLocationLst
                ( wLocation )
                SELECT  @pLocation;		          

        IF @pLocation = 'philippines'
            BEGIN
                INSERT  INTO @sLocationLst
                        ( wLocation )
                        SELECT  'manila';		          
            END; 

        INSERT  INTO @sExcludeCompLst
                ( wCompNo
                )
                SELECT  CAST(item AS INT)
                FROM    dbo.fnSplit(@pExcludeCompLst, ',');

        INSERT  INTO @sCompLst
                ( wCompNo
                )
                SELECT  mc.wCompNo
                FROM    dbo.mCompany mc
                        INNER JOIN @sLocationLst loc ON loc.wLocation = mc.wLocation
                WHERE   mc.wStatus = 'A'
                        AND ( mc.wCompNo NOT IN ( SELECT    wCompNo
                                                  FROM      @sExcludeCompLst ) );

		
        DECLARE @sFirstDate DATETIME;
        DECLARE @sLastDate DATETIME;
        DECLARE @sLastDateOfMonth DATETIME;
        DECLARE @sSpecialCompNo NVARCHAR(100);

        SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0));
        SET @sLastDate = DATEADD(DAY, 1, @pDate);
        SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0));

        SELECT  @sSpecialCompNo = wValue
        FROM    dbo.mSysTable
        WHERE   wItemCode = 'ACCSUM_SPECIALDATE_COMP';

    --INSERT INTO @sCurrRate (	 wCurrCode,
    --		 wToCurrCode,
    --		 wFxRate,
    --		 wRateType
    --	  )
    --SELECT
    --wCurr AS wCurrCode,
    --wToCurr AS wToCurrCode,
    --wFxRate,
    --'D' AS wRateType
    --FROM dbo.fnGetCurrListByDate('', @pToCurrCode, dbo.fnUTC8Now());

        
        INSERT  INTO @sCurrRate
                ( wCurrCode ,
                  wToCurrCode ,
                  wFxRate ,
                  wRateType
					
                )
                SELECT  fgcla.wCurr ,
                        fgcla.wToCurr ,
                        fgcla.wFxRate ,
                        'M'
                FROM    dbo.fnGetCurrList('', @pToCurrCode, FORMAT(@pDate, 'yyyyMM'), '', '') AS fgcla;
        

		-- Hardcode 1:1 for CNY to HKD
       /*
	    UPDATE  c
        SET     c.wFxRate = 1
        FROM    @sCurrRate c
        WHERE   wCurrCode = 'CNY'
                AND wToCurrCode = 'HKD';
		*/

    /***************************************************Real Roll Tran***********************************************************/
        DECLARE @sRealRolling TABLE
            (
              wCompNo INT ,
              wADailyRolling DECIMAL(18, 4) ,
              wBDailyRolling DECIMAL(18, 4) ,
              wDailyRolling DECIMAL(18, 4) ,
              wAMonthlyRolling DECIMAL(18, 4) ,
              wBMonthlyRolling DECIMAL(18, 4) ,
              wMonthlyRolling DECIMAL(18, 4)
            );

        --DECLARE @sUseArch VARCHAR(1);
        --SELECT  @sUseArch = dbo.fnGetUseArch(@sFirstDate);

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sFirstDate;
		SELECT  @sUseArchRollTran = dbo.fnGetUseArchTable(@sTable, @sDateTime, @sUseArchRollTran);

        WITH    cteAllRollTran
                  AS ( SELECT   wShowType ,
                                wTranNo ,
                                wCurrCode
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                       UNION ALL
                       SELECT   wShowType ,
                                wTranNo ,
                                wCurrCode
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     ),
                cteAllRollTranDtl
                  AS ( SELECT   wCompNo ,
                                wDate ,
                                wRolling ,
                                wTranNo ,
                                wCurrCode
                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                       UNION ALL
                       SELECT   wCompNo ,
                                wDate ,
                                wRolling ,
                                wTranNo ,
                                wCurrCode
                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                     )
            INSERT  INTO @sRealRolling
                    SELECT  ertd.wCompNo ,
                            SUM(( CASE WHEN @pDate = ertd.wDate
                                            AND ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ) THEN ertd.wRolling
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyRolling ,
                            SUM(( CASE WHEN @pDate = ertd.wDate
                                            AND ISNULL(ert.wShowType, '') NOT IN ( '', 'BX', 'E' ) THEN ertd.wRolling
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyRolling ,
                            SUM(( CASE WHEN @pDate = ertd.wDate THEN ertd.wRolling
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyRolling ,
                            SUM(( CASE WHEN ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ) THEN ertd.wRolling
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyRolling ,
                            SUM(( CASE WHEN ISNULL(ert.wShowType, '') NOT IN ( '', 'BX', 'E' ) THEN ertd.wRolling
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyRolling ,
                            SUM(ertd.wRolling * ISNULL(scr.wFxRate, 1)) AS wMonthlyRolling
                    FROM    cteAllRollTranDtl AS ertd WITH ( NOLOCK )
                            INNER JOIN cteAllRollTran AS ert WITH ( NOLOCK ) ON ert.wTranNo = ertd.wTranNo
                            INNER JOIN @sCompLst AS scl ON scl.wCompNo = ertd.wCompNo
                            LEFT JOIN @sCurrRate AS scr ON scr.wCurrCode = ert.wCurrCode
                    WHERE   ertd.wDate >= @sFirstDate
                            AND ertd.wDate < @sLastDate
                            AND ( ISNULL(@pCurrCodeFilter, '') = ''
                                  OR ertd.wCurrCode = ISNULL(@pCurrCodeFilter, '')
                                )
                            AND ( ( ( CHARINDEX(CONVERT(VARCHAR(10), ertd.wCompNo), @sSpecialCompNo) > 0
                                      AND ertd.wDate < @sLastDateOfMonth
                                      AND @sLastDateOfMonth <> @pDate
                                    )
                                    OR ( @pDate = @sLastDateOfMonth )
                                  )
                                  OR ( CHARINDEX(CONVERT(VARCHAR(10), ertd.wCompNo), @sSpecialCompNo) = 0
                                       AND ertd.wDate > @sFirstDate
                                     )
                                )
    --AND @pRealRolling = 'Y'
                    GROUP BY ertd.wCompNo;
    /***************************************************Real Roll Tran***********************************************************/

    /***************************************************Real Win Loss***********************************************************/
        DECLARE @sRealWinLoss TABLE
            (
              wCompNo INT ,
              wADailyWinLoss DECIMAL(18, 4) ,
              wBDailyWinLoss DECIMAL(18, 4) ,
              wDailyWinLoss DECIMAL(18, 4) ,
              wAMonthlyWinLoss DECIMAL(18, 4) ,
              wBMonthlyWinLoss DECIMAL(18, 4) ,
              wMonthlyWinLoss DECIMAL(18, 4)
            );

        INSERT  INTO @sRealWinLoss
                ( wCompNo ,
                  wADailyWinLoss ,
                  wBDailyWinLoss ,
                  wDailyWinLoss ,
                  wAMonthlyWinLoss ,
                  wBMonthlyWinLoss ,
                  wMonthlyWinLoss
                )
                SELECT  mabrd.wCompNo ,
                        SUM(( CASE WHEN @pDate = mabrd.wDate THEN mabrd.wWinLossAPlay
                                   ELSE 0
                              END ) * ISNULL(scr.wFxRate, 1)) ,
                        SUM(( CASE WHEN @pDate = mabrd.wDate THEN mabrd.wWinLossBPlay
                                   ELSE 0
                              END ) * ISNULL(scr.wFxRate, 1)) ,
                        SUM(( CASE WHEN @pDate = mabrd.wDate THEN ( mabrd.wWinLossAPlay + mabrd.wWinLossBPlay )
                                   ELSE 0
                              END ) * ISNULL(scr.wFxRate, 1)) ,
                        SUM(mabrd.wWinLossAPlay * ISNULL(scr.wFxRate, 1)) ,
                        SUM(mabrd.wWinLossBPlay * ISNULL(scr.wFxRate, 1)) ,
                        SUM(( mabrd.wWinLossAPlay + mabrd.wWinLossBPlay ) * ISNULL(scr.wFxRate, 1))
                FROM    dbo.mAgentBalRollingDay AS mabrd
                        INNER JOIN @sCompLst AS scl ON scl.wCompNo = mabrd.wCompNo
                        LEFT JOIN @sCurrRate AS scr ON scr.wCurrCode = mabrd.wCurrCode
                WHERE   mabrd.wDate >= @sFirstDate
                        AND mabrd.wDate < @sLastDate
                        AND ( ISNULL(@pCurrCodeFilter, '') = ''
                              OR mabrd.wCurrCode = ISNULL(@pCurrCodeFilter, '')
                            )
                        AND ( ( ( CHARINDEX(CONVERT(VARCHAR(10), mabrd.wCompNo), @sSpecialCompNo) > 0
                                  AND mabrd.wDate < @sLastDateOfMonth
                                  AND @sLastDateOfMonth <> @pDate
                                )
                                OR ( @pDate = @sLastDateOfMonth )
                              )
                              OR ( CHARINDEX(CONVERT(VARCHAR(10), mabrd.wCompNo), @sSpecialCompNo) = 0
                                   AND mabrd.wDate > @sFirstDate
                                 )
                            )
                GROUP BY mabrd.wCompNo;
    /***************************************************Real Win Loss***********************************************************/

        WITH    cteCompWinLossTran
                  AS ( SELECT   cwlt.wCompNo ,
                                cwlt.wDate ,
                                cwlt.wCageCodeIn ,
                                cwltd.wCompName AS wCompWLCompCode ,
                                cwltd.wCurrCode ,
                                cwltd.wChipType ,
                                SUM(cwltd.wWinLossAmt) AS wWinLossAmt ,
                                SUM(cwltd.wBuyChipAmt) AS wBuyChipAmt ,
                                SUM(cwltd.wCasinoWinLossAmt) AS wCasinoWinLossAmt ,
                                ( CASE WHEN ( ( CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0
                                                AND cwlt.wDate < @sLastDateOfMonth
                                                AND @sLastDateOfMonth <> @pDate
                                              )
                                              OR ( @pDate = @sLastDateOfMonth )
                                            ) THEN 'Y'
                                       WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0
                                            AND cwlt.wDate > @sFirstDate THEN 'Y'
                                       ELSE 'N'
                                  END ) AS wIsDisplay
                       FROM     dbo.eCompWinLossTran cwlt
                                INNER JOIN dbo.eCompWinLossTranDtl cwltd ON cwlt.RowID = cwltd.wCompWLTranRowID
                                INNER JOIN @sCompLst AS scl ON scl.wCompNo = cwlt.wCompNo
                       WHERE    cwlt.wDate >= @sFirstDate
                                AND cwlt.wDate < @sLastDate
                                --AND cwlt.wDate = @pDate
                                AND ( ISNULL(@pCurrCodeFilter, '') = ''
                                      OR cwltd.wCurrCode = ISNULL(@pCurrCodeFilter, '')
                                    )
                       GROUP BY cwlt.wCompNo ,
                                cwlt.wDate ,
                                cwlt.wCageCodeIn ,
                                cwltd.wCompName ,
                                cwltd.wCurrCode ,
                                cwltd.wChipType
                     )
            INSERT  INTO @sTemp
                    ( wCompCName ,
                      wCurrCode ,
                      wADailyWL ,
                      wBDailyWL ,
                      wDailyWL ,
                      wAMonthlyWL ,
                      wBMonthlyWL ,
                      wMonthlyWL ,
                      wADailyRolling ,
                      wBDailyRolling ,
                      wDailyRolling ,
                      wAMonthlyRolling ,
                      wBMonthlyRolling ,
                      wMonthlyRolling ,
                      wADailyCasinoWL ,
                      wBDailyCasinoWL ,
                      wDailyCasinoWL ,
                      wAMonthlyCasinoWL ,
                      wBMonthlyCasinoWL ,
                      wMonthlyCasinoWL ,
                      wLastDayMonthlyCasinoWL
				    )
                    SELECT  mc.wCName AS wCompCName ,
                            @pToCurrCode AS wCurrCode ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'A' THEN ct.wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyWL ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'B' THEN ct.wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyWL ,
                            SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyWL ,
                            SUM(( CASE WHEN ct.wChipType = 'A'
                                            AND ct.wDate <= @pDate
                                            AND wWinLossAmt <> 0 THEN ct.wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyWL ,
                            SUM(( CASE WHEN ct.wChipType = 'B'
                                            AND ct.wDate <= @pDate
                                            AND wWinLossAmt <> 0 THEN ct.wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyWL ,
                            SUM(( CASE WHEN ct.wDate <= @pDate
                                            AND wWinLossAmt <> 0 THEN wWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyWL ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'A' THEN ct.wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyRolling ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'B' THEN ct.wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyRolling ,
                            SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyRolling ,
                            SUM(( CASE WHEN ct.wChipType = 'A'
                                            AND ct.wDate <= @pDate
                                            AND ct.wBuyChipAmt <> 0 THEN ct.wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyRolling ,
                            SUM(( CASE WHEN ct.wChipType = 'B'
                                            AND ct.wDate <= @pDate
                                            AND ct.wBuyChipAmt <> 0 THEN ct.wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyRolling ,
                            SUM(( CASE WHEN ct.wDate <= @pDate
                                            AND ct.wBuyChipAmt <> 0 THEN wBuyChipAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyRolling ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'A' THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyCasinoWL ,
                            SUM(( CASE WHEN @pDate = ct.wDate
                                            AND ct.wChipType = 'B' THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyCasinoWL ,
                            SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyCasinoWL ,
                            SUM(( CASE WHEN ct.wChipType = 'A'
                                            AND ct.wDate <= @pDate
                                            AND ct.wCasinoWinLossAmt <> 0 THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyCasinoWL ,
                            SUM(( CASE WHEN ct.wChipType = 'B'
                                            AND ct.wDate <= @pDate
                                            AND ct.wCasinoWinLossAmt <> 0 THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyCasinoWL ,
                            SUM(( CASE WHEN ct.wDate <= @pDate
                                            AND ct.wCasinoWinLossAmt <> 0 THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyCasinoWL ,
                            SUM(( CASE WHEN @pDate <> ct.wDate THEN ct.wCasinoWinLossAmt
                                       ELSE 0
                                  END ) * ISNULL(scr.wFxRate, 1)) AS wLastDayMonthlyCasinoWL
                    FROM    dbo.mCompany AS mc
                            LEFT JOIN cteCompWinLossTran ct ON mc.wCompNo = ct.wCompNo
                            LEFT JOIN @sCurrRate scr ON ct.wCurrCode = scr.wCurrCode
                            LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = ct.wCompWLCompCode
                                                            AND mlu.wType = 'ACCT_WL_COMP'
                    WHERE   ct.wIsDisplay = 'Y'
                    GROUP BY CAST(mc.wCompNo AS VARCHAR(2)) ,
                            mc.wCName;


　								
    -- Final Result       
        INSERT  INTO @sRtn
                SELECT  mc.wCompNo ,
                        mc.wCName ,
                        @pToCurrCode ,
                        ISNULL(sr.wADailyWL, 0) / @pAmtBase ,
                        ISNULL(sr.wBDailyWL, 0) / @pAmtBase ,
                        ISNULL(sr.wDailyWL, 0) / @pAmtBase ,
                        ISNULL(sr.wAMonthlyWL, 0) / @pAmtBase ,
                        ISNULL(sr.wBMonthlyWL, 0) / @pAmtBase ,
                        ISNULL(sr.wMonthlyWL, 0) / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wADailyRolling, 0)
                             ELSE ISNULL(srr.wADailyRolling, 0)
                        END / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wBDailyRolling, 0)
                             ELSE ISNULL(srr.wBDailyRolling, 0)
                        END / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wDailyRolling, 0)
                             ELSE ISNULL(srr.wDailyRolling, 0)
                        END / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wAMonthlyRolling, 0)
                             ELSE ISNULL(srr.wAMonthlyRolling, 0)
                        END / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wBMonthlyRolling, 0)
                             ELSE ISNULL(srr.wBMonthlyRolling, 0)
                        END / @pAmtBase ,
                        CASE WHEN @pRealRolling = 'N' THEN ISNULL(sr.wMonthlyRolling, 0)
                             ELSE ISNULL(srr.wMonthlyRolling, 0)
                        END / @pAmtBase ,
                        ISNULL(sr.wADailyCasinoWL, 0) / @pAmtBase ,
                        ISNULL(sr.wBDailyCasinoWL, 0) / @pAmtBase ,
                        ISNULL(sr.wDailyCasinoWL, 0) / @pAmtBase ,
                                --ROUND(ISNULL(sr.wMonthlyCasinoWL, 0) / @pAmtBase, 0, 1) - ROUND(ISNULL(sr.wLastDayMonthlyCasinoWL, 0) / @pAmtBase, 0, 1) ,
                        ISNULL(sr.wAMonthlyCasinoWL, 0) / @pAmtBase ,
                        ISNULL(sr.wBMonthlyCasinoWL, 0) / @pAmtBase ,
                        ISNULL(sr.wMonthlyCasinoWL, 0) / @pAmtBase ,
                        ISNULL(srr.wADailyRolling, 0) / @pAmtBase ,
                        ISNULL(srr.wBDailyRolling, 0) / @pAmtBase ,
                        ISNULL(srr.wDailyRolling, 0) / @pAmtBase ,
                        ISNULL(srr.wAMonthlyRolling, 0) / @pAmtBase ,
                        ISNULL(srr.wBMonthlyRolling, 0) / @pAmtBase ,
                        ISNULL(srr.wMonthlyRolling, 0) / @pAmtBase ,
                        ISNULL(srwl.wADailyWinLoss, 0) / @pAmtBase ,
                        ISNULL(srwl.wBDailyWinLoss, 0) / @pAmtBase ,
                        ISNULL(srwl.wDailyWinLoss, 0) / @pAmtBase ,
                        ISNULL(srwl.wAMonthlyWinLoss, 0) / @pAmtBase ,
                        ISNULL(srwl.wBMonthlyWinLoss, 0) / @pAmtBase ,
                        ISNULL(srwl.wMonthlyWinLoss, 0) / @pAmtBase 
                        --scl.wRowNum
                FROM    dbo.mCompany AS mc
                        INNER JOIN @sCompLst AS scl ON scl.wCompNo = mc.wCompNo
                        LEFT JOIN @sTemp AS sr ON sr.wCompCName = mc.wCName
                        LEFT JOIN @sRealRolling AS srr ON srr.wCompNo = mc.wCompNo
                        LEFT JOIN @sRealWinLoss AS srwl ON srwl.wCompNo = mc.wCompNo;
         

        RETURN;

    END;


GO
