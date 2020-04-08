SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [util].[CaculateAgentImportantLevel]
    @pRollingXML    XML,
    @pResultXML     XML OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        -- 華哥戶口 ( AA1 )
        ----------------------------------------------------
        DECLARE @pAgentCodeIn_AA1 VARCHAR(14);
        SET @pAgentCodeIn_AA1 = (SELECT TOP(1) wAgentCodeIn FROM RollsMary.dbo.mAgent WITH(NOLOCK) WHERE wAgentCode_Old = 'AA1' AND wType = 'AGENT');

        -- 轉碼月份
        ----------------------------------------------------
        DECLARE @vYearMonth TABLE ( wYearMonth VARCHAR(6) PRIMARY KEY );

        INSERT INTO @vYearMonth ( wYearMonth )
        SELECT wYearMonth = FORMAT(tmp.wYearMonth, 'yyyyMM') 
        FROM (
            SELECT  wYearMonth   = @sNow
            UNION
            SELECT  wYearMonth   = DATEADD(MONTH, -1, @sNow)
            UNION
            SELECT  wYearMonth   = DATEADD(MONTH, -2, @sNow)
        ) tmp;

        -- 轉碼數
        ----------------------------------------------------
        CREATE TABLE #vRollingWinLoss (
            wAgentCodeIn    VARCHAR(14),
            wYearMonth      VARCHAR(6),
            wRollingHKD     NUMERIC(18, 4),
            wWinLossRatio   NUMERIC(18, 4)
            PRIMARY KEY (wAgentCodeIn, wYearMonth)
        );

        ;WITH cteRollingWinLoss AS ( -- 戶口轉碼
            SELECT  wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',  'VARCHAR(14)'),
                    wYearMonth      = T.tmp.value('@wYearMonth',    'VARCHAR(6)'),
                    wRollingHKD     = T.tmp.value('@wRollingHKD',   'NUMERIC(18, 4)'),
                    wWinLossRatio   = T.tmp.value('@wWinLossRatio', 'NUMERIC(18, 4)')
            FROM @pRollingXML.nodes('DataSet/Record/Group/Rolling') T(tmp)
        ), cteAgent AS ( -- 轉碼戶口
            SELECT  wAgentCodeIn 
            FROM cteRollingWinLoss 
            GROUP BY wAgentCodeIn
        ), cteRollingMonth AS ( -- 戶口轉碼月份
            SELECT  a.wAgentCodeIn,
                    ym.wYearMonth
            FROM cteAgent a
            CROSS JOIN @vYearMonth ym
        )

        INSERT INTO #vRollingWinLoss (
            wAgentCodeIn,
            wYearMonth,
            wRollingHKD,
            wWinLossRatio
        )
        SELECT  rm.wAgentCodeIn,
                rm.wYearMonth,
                ISNULL(rw.wRollingHKD, 0),
                ISNULL(rw.wWinLossRatio, 0)
        FROM cteRollingMonth rm
        LEFT JOIN cteRollingWinLoss rw ON rw.wAgentCodeIn = rm.wAgentCodeIn AND rw.wYearMonth = rm.wYearMonth
        WHERE rm.wAgentCodeIn IS NOT NULL;

        -- Result Temp Table
        ----------------------------------------------------
        CREATE TABLE #vAgentImportantLevel_Result (
            wAgentCodeIn        VARCHAR(14) PRIMARY KEY,
            wAccountType        VARCHAR(10),
            wImportantLevel     INT
        );

        INSERT INTO #vAgentImportantLevel_Result (
            wAgentCodeIn,
            wAccountType
        )
        SELECT  ma.wAgentCodeIn,
                wAccountType = IIF((ma.wAccountType IS NULL OR ma.wAccountType = '' OR ma.wAccountType = 'N01') AND DATEDIFF(DAY, ma.wCreateDate, @sNow) < 15, 'N00' , ISNULL(ma.wAccountType, '') ) -- 新開戶(N00)
        FROM #vRollingWinLoss tmp
        INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tmp.wAgentCodeIn
        GROUP BY ma.wAgentCodeIn, ma.wAccountType, ma.wCreateDate;

        --股東欠M天數(加上月份, 因爲初始數據時, 上個月要用上月最後一天)
        ----------------------------------------------------
        --CREATE TABLE #vAgentIOU (
        --    wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
        --    wDayPassed      INT DEFAULT(0)
        --);

        --INSERT INTO #vAgentIOU (
        --    wAgentCodeIn,
        --    wDayPassed
        --)
        --SELECT  r.wAgentCodeIn,
        --        wDayPassed = MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)
        --FROM RollsMary.dbo.mAgentIOU iou WITH(NOLOCK)
        --INNER JOIN #vAgentImportantLevel_Result r ON r.wAgentCodeIn = iou.wAgentCodeIn
        --WHERE iou.wOutstanding - iou.wFreezeAmt > 0
        --GROUP BY r.wAgentCodeIn;

        -- 戶口重視程度
        ----------------------------------------------------
        -- 1. AA1(華哥)、尊皇-非凡股東、尊盈-至尊、尊悅-王者、尊皇-股東且每個月轉碼超過1億/3個月其中1個月轉碼超過5億
        ;WITH cteMillionRolling_100 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 100000000 -- 超過1億
            GROUP BY wAgentCodeIn
        ), cteMillionRolling_500 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 500000000 -- 超過5億
            GROUP BY wAgentCodeIn
        )

        UPDATE r 
        SET wImportantLevel = 1 
        FROM #vAgentImportantLevel_Result r
        LEFT JOIN cteMillionRolling_100 mr_100 ON mr_100.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN cteMillionRolling_500 mr_500 ON mr_500.wAgentCodeIn = r.wAgentCodeIn
        WHERE r.wImportantLevel IS NULL
            AND ( r.wAgentCodeIn = @pAgentCodeIn_AA1  -- AA1(華哥)
               OR r.wAccountType = 'S02'  -- 尊皇-非凡股東
               OR r.wAccountType = 'A04'  -- 尊盈-至尊
               OR r.wAccountType = 'G06'  -- 尊悅-王者
               OR ( r.wAccountType = 'S01' AND mr_100.wCount >= 3 ) -- 尊皇-股東且每個月轉碼超過１億
               OR ( r.wAccountType = 'S01' AND mr_500.wCount >= 1 ) -- 尊皇-股東且3個月其中1個月轉碼超過5億
            );

        -- 2. 尊皇-股東、尊悅-星級、尊悅-星級Plus、尊盈-卓越且每個月轉碼都超過5仟萬/3個月其中1個月轉碼超過2億
        ;WITH cteMillionRolling_50 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 50000000 -- 超過5仟萬
            GROUP BY wAgentCodeIn
        ),cteMillionRolling_200 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 200000000 -- 超過2億
            GROUP BY wAgentCodeIn
        )

        UPDATE r 
        SET wImportantLevel = 2 
        FROM #vAgentImportantLevel_Result r
        LEFT JOIN cteMillionRolling_50 mr_50 ON mr_50.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN cteMillionRolling_200 mr_200 ON mr_200.wAgentCodeIn = r.wAgentCodeIn
        WHERE r.wImportantLevel IS NULL
            AND ( r.wAccountType = 'S01'    -- 尊皇-股東
               OR r.wAccountType = 'G04'    -- 尊悅-星級
               OR r.wAccountType = 'G05'    -- 尊悅-星級Plus
               OR ( r.wAccountType = 'A03' AND mr_50.wCount >= 3 )  -- 尊盈-卓越且每個月轉碼都超過5仟萬
               OR ( r.wAccountType = 'A03' AND mr_200.wCount >= 1 ) -- 尊盈-卓越且3個月其中1個月轉碼超過2億
            );

        -- 3. 尊盈-卓越，尊悅-明星Plus，尊盈-金太陽且每個月轉碼都超過2仟萬/3個月其中1個月轉碼超過1億
        ;WITH cteMillionRolling_20 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 20000000 -- 超過2仟萬
            GROUP BY wAgentCodeIn
        ),cteMillionRolling_100 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 100000000 -- 超過1億
            GROUP BY wAgentCodeIn
        )

        UPDATE r 
        SET wImportantLevel = 3 
        FROM #vAgentImportantLevel_Result r
        LEFT JOIN cteMillionRolling_20 mr_20 ON mr_20.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN cteMillionRolling_100 mr_100 ON mr_100.wAgentCodeIn = r.wAgentCodeIn
        WHERE r.wImportantLevel IS NULL
            AND ( r.wAccountType = 'A03'    -- 尊盈-卓越
               OR r.wAccountType = 'G03'    -- 尊悅-明星Plus
               OR ( r.wAccountType = 'A02' AND mr_20.wCount >= 3 ) -- 尊盈-金太陽且每個月轉碼都超過2仟萬
               OR ( r.wAccountType = 'A02' AND mr_100.wCount >= 1) -- 尊盈-金太陽且3個月其中1個月轉碼超過1億
            );

        -- 4.新開戶、尊盈-金太陽，尊悅-明星，尊盈-太陽且每個月轉碼都2000以下/3個月其中1個月轉碼超過5000
        ;WITH cteMillionRolling_20 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 0  -- 2仟萬以下
            GROUP BY wAgentCodeIn
        ),cteMillionRolling_50 AS (
            SELECT  wAgentCodeIn,
                    wCount = COUNT(1)
            FROM #vRollingWinLoss
            WHERE wRollingHKD >= 50000000 -- 超過5仟萬
            GROUP BY wAgentCodeIn
        )

        UPDATE r 
        SET wImportantLevel = 4
        FROM #vAgentImportantLevel_Result r
        LEFT JOIN cteMillionRolling_20 mr_20 ON mr_20.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN cteMillionRolling_50 mr_50 ON mr_50.wAgentCodeIn = r.wAgentCodeIn
        WHERE r.wImportantLevel IS NULL
            AND ( r.wAccountType = 'N00'    -- 新開戶
               OR r.wAccountType = 'A02'    -- 尊盈-金太陽
               OR r.wAccountType = 'G02'    -- 尊悅-明星
               OR ( r.wAccountType = 'A01' AND mr_20.wCount >= 3 )  -- 尊盈-太陽且每個月轉碼都2000以下
               OR ( r.wAccountType = 'A01' AND mr_50.wCount > 1 )   -- 尊盈-太陽且3個月其中1個月轉碼超過5000
            );

        -- 5.尊盈-太陽，尊悅-新星
        UPDATE r 
        SET wImportantLevel = 5
        FROM #vAgentImportantLevel_Result r
        WHERE r.wImportantLevel IS NULL
            AND ( r.wAccountType = 'A01'    -- 尊盈-太陽
               OR r.wAccountType = 'G01'    -- 尊悅-新星
            );

        -- 6.尊華-尊華會
        UPDATE r 
        SET wImportantLevel = 6
        FROM #vAgentImportantLevel_Result r
        WHERE r.wImportantLevel IS NULL
            AND ( 
                r.wAccountType = 'N01'    -- 尊華-尊華會
            );
        ----------------------------------------------------

        SET @pResultXML = (
            SELECT  wAgentCodeIn,
                    wAccountType,
                    wImportantLevel,
                    wImportantColor = CASE wImportantLevel WHEN 1 THEN '#D10820'
                                                           WHEN 2 THEN '#F5A623'
                                                           WHEN 3 THEN '#7367BA'
                                                           WHEN 4 THEN '#B2B2B2'
                                                           WHEN 5 THEN '#5C5A6A'
                                                           WHEN 6 THEN '#C2DEFF'
                                                           ELSE NULL END
            FROM #vAgentImportantLevel_Result
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        --IF OBJECT_ID('tempdb..#vAgentIOU') IS NOT NULL
        --    DROP TABLE #vAgentIOU;

        IF OBJECT_ID('tempdb..#vRollingWinLoss') IS NOT NULL
            DROP TABLE #vRollingWinLoss;

        IF OBJECT_ID('tempdb..#vAgentImportantLevel_Result') IS NOT NULL
            DROP TABLE #vAgentImportantLevel_Result;
    END
GO
