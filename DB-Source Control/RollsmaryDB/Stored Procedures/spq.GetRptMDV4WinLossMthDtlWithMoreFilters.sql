SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4WinLossMthDtlWithMoreFilters]
(
    /*
		版面: 客戶報表 V4
		Remark:
		Clone from spq.GetRptMDWinLossMthDtl
	*/
    @pAgentCodeIn  VARCHAR(14),
    @pShowSubLevel VARCHAR(1),
    @pLocation     VARCHAR(50) = '',
	@pShowTypes VARCHAR(20) = NULL,
	@pMinYearMthDate DATE = NULL,
	@pMaxYearMthDate DATE = NULL,
	@pAmountTypes VARCHAR(1000) = NULL
)
/*
 Test
 exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '4000029818', @pShowSubLevel = 'Y', @pLocation = ''
 exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'Y'
 exec [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn = '1000010180', @pShowSubLevel = 'N'
 select top 100 * from mAgentBalRollingMth where wAgentCodeIn = '1000010180' order by wYearMth desc
*/
 
AS
--DECLARE @pAgentCodeIn  VARCHAR(14) = '1000023664',
--    @pShowSubLevel VARCHAR(1) = 'Y',
--    @pLocation     VARCHAR(50) = ''
BEGIN
    SET NOCOUNT ON;

    --IF @@TRANCOUNT = 0
    --	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    --DECLARE @Result Table(
    --	wShowType nvarchar(1),
    --	wYearMth nvarchar(6),
    --	wValue	DECIMAL(18,4),
    --	wAmountType nvarchar(30)
    --)
    --SELECT * FROM @Result
	--RETURN
    -----------------------------------------------
    DECLARE @sCurYearMth VARCHAR(6),
            @sCount INT = 0,
            @sAgentLvl INT,
            @sGrpAgentLvl INT,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sShowTypes VARCHAR(20),
			@sAmountTypes VARCHAR(1000);

	DECLARE @sSelectedShowTypes TABLE(
		ShowType CHAR(1)
	)

	SET @sShowTypes = ISNULL(@pShowTypes, '')
	IF @sShowTypes <> ''
	BEGIN
	INSERT INTO
		@sSelectedShowTypes
	SELECT item FROM dbo.fnSplit(@sShowTypes,'|') WHERE item <> ''
	END

	DECLARE @sSelectedAmountTypes TABLE(
		AmountType VARCHAR(25)
	)

	SET @sAmountTypes = ISNULL(@pAmountTypes, '')
	IF @sAmountTypes <> ''
	BEGIN
	INSERT INTO
		@sSelectedAmountTypes
	SELECT item FROM dbo.fnSplit(@sAmountTypes,'|') WHERE item <> ''
	END

    --Get ShowType, YearMth
    -- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
    DECLARE @LastDate DATE;
	IF @pMaxYearMthDate IS NOT NULL
	BEGIN
		SET @LastDate = @pMaxYearMthDate
	END
	ELSE
	BEGIN
		SET @LastDate = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1);
	END
    DECLARE @StartDate DATE;
	IF @pMinYearMthDate IS NOT NULL
	BEGIN
		SET @StartDate = @pMinYearMthDate
	END
	ELSE
	BEGIN
		SELECT @StartDate = wCreateDate
		FROM dbo.mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn;
	END
    CREATE TABLE #tmpShowYear
    (
        wRowID   INT,
        wYearMth VARCHAR(6)
    );

    WITH cteDateRange AS
    (
        SELECT 0 AS RowID,
               @StartDate AS dt
        UNION ALL
        SELECT s.RowID + 1,
               DATEADD(MM, 1, s.dt)
        FROM cteDateRange AS s
        WHERE DATEADD(MM, 1, s.dt) <= @LastDate
    )
    INSERT INTO #tmpShowYear
    (
        wRowID,
        wYearMth
    )
    SELECT cteDateRange.RowID,
           CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(cteDateRange.dt)), 2) AS wYearMTH
    FROM cteDateRange
    OPTION (MAXRECURSION 0);

    --Get Company------------------------------------------------------
    CREATE TABLE #tmpCompNo
    (
        wCompNo INT
    );

    INSERT INTO #tmpCompNo
    SELECT mc.wCompNo
    FROM dbo.mCompany AS mc
    WHERE ISNULL(@pLocation, '') = ''
          OR mc.wLocation = @pLocation;

    --Get Currency Rate------------------------------------------------------
    CREATE TABLE #tmpCurrRate
    (
        wCurrCode       VARCHAR(3),
        wYearMth        VARCHAR(6),
        wFxRate         DECIMAL(18, 6),
        wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (
                        wCurrCode,
                        wYearMth
                    )
    );

    INSERT INTO #tmpCurrRate
    SELECT DF.wCurrCode,
           DF.wYearMth,
           CU.wFxRate,
           DF.DefaultFxRate
    FROM
    (
        SELECT DISTINCT
               SY.wYearMth,
               CP1.wCurrCode,
               CP1.wToCurrCode,
               ISNULL(CP1.wFxRate, 1) AS DefaultFxRate
        FROM dbo.mCurrencyPeriod AS CP1,
             #tmpShowYear AS SY
        WHERE CP1.wToCurrCode = 'HKD'
              AND CP1.wType = 'DEFAULT'
    ) AS DF
    LEFT JOIN
    (
        SELECT wYearMth,
               wCurrCode,
               wToCurrCode,
               wFxRate
        FROM dbo.mCurrencyPeriod
        WHERE wToCurrCode = 'HKD'
              AND wType = 'MONTH'
    ) AS CU
        ON DF.wYearMth = CU.wYearMth
           AND DF.wCurrCode = CU.wCurrCode;


    --Add the period range in temp table
    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wYearMth        VARCHAR(6),
        PRIMARY KEY (
                        wAgentCodeIn,
                        wLvlAgentCodeIn,
                        wYearMth
                    )
    );

    CREATE TABLE #FinalResult
    (
        wShowType   VARCHAR(1),
        wYearMth    VARCHAR(6),
        wValue      DECIMAL(18, 4),
        wAmountType VARCHAR(50)
    );

    CREATE TABLE #tmpRollTranMthHKD
    (
        wAgentCodeIn VARCHAR(14),
        wRollingHKD  NUMERIC(22, 4),
        wYearMth     VARCHAR(6),
        wType        VARCHAR(3)
    );

    CREATE TABLE #tmpEasyBetMthHKD
    (
        wAgentCodeIn VARCHAR(14),
        wRollingHKD  NUMERIC(22, 4),
        wYearMth     VARCHAR(6),
        wType        VARCHAR(3)
    );

    DECLARE @CountMth INT;
    SELECT @CountMth = COUNT(*)
    FROM #tmpShowYear;

    WHILE (@sCount <= @CountMth - 1)
    BEGIN
        SELECT @sCurYearMth = wYearMth
        FROM #tmpShowYear
        WHERE wRowID = @sCount;

        IF @pShowSubLevel = 'N'
        BEGIN
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            VALUES
            (@pAgentCodeIn, @pAgentCodeIn, @sCurYearMth);
        END;
        ELSE
        BEGIN
            ---------------------------------------------------
            --get 本戶連下線		
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            SELECT mal.wAgentCodeIn,
                   mal.wLvlAgentCodeIn,
                   @sCurYearMth
            FROM dbo.mAgentLevel AS mal
            WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = ''
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
                  AND mal.wLvlAgentCodeIn = @pAgentCodeIn
                  AND
                  (
                      @pShowSubLevel = 'Y'
                      OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn
                  )
            GROUP BY mal.wAgentCodeIn,
                     mal.wLvlAgentCodeIn;
        END;
        SET @sCount += 1;
    END;
    -----------------------------------------------------------
    --get 轉碼
    IF EXISTS (SELECT COUNT(*) FROM #sTmpGrpLevelList)
    BEGIN

        SELECT DISTINCT
               wAgentCodeIn
        INTO #sAgentlst
        FROM #sTmpGrpLevelList;
        --WITH cteRollTran AS
        --(
        --    SELECT ertd.wAgentCodeIn,
        --           ertd.wCompNo,
        --           ertd.wDate,
        --           ertd.wCurrCode,
        --           ertd.wTranNo,
        --           SUM(ertd.wRolling) AS wRolling,
        --           SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD,
        --           --SUM(ertdr.wRollRatio) AS wRolling,
        --           --SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD,
        --           MAX(ertd.wYear) + MAX(ertd.wMonth) AS wYearMth,
        --           (CASE WHEN ISNULL(ert.wShowType, '') IN ( '', 'BX' ) THEN 'A' ELSE 'B' END) AS wType
        --    --FROM dbo.eRollTranDtl ertd
        --    FROM dbo.eRollTranDtl AS ertd
        --    INNER JOIN #sAgentlst AS al
        --        ON ertd.wAgentCodeIn = al.wAgentCodeIn
        --    --INNER JOIN dbo.eRollTranDtlRatio ertdr
        --    --	ON ertdr.wReferRID = ertd.RowID
        --    INNER JOIN dbo.eRollTran AS ert
        --        ON ert.wTranNo = ertd.wTranNo
        --    WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
        --          AND ISNULL(ert.wShowType, '') NOT IN ( 'E', 'BE' )
        --    GROUP BY ertd.wTranNo,
        --             ertd.wAgentCodeIn,
        --             ertd.wCompNo,
        --             ertd.wDate,
        --             ertd.wCurrCode,
        --             ert.wShowType
        --)
        --INSERT INTO #tmpRollTranMthHKD
        --(
        --    wAgentCodeIn,
        --    wRollingHKD,
        --    wYearMth,
        --    wType
        --)
        --SELECT crt.wAgentCodeIn,
        --       SUM(crt.wRollingHKD) AS wRollingHKD,
        --       crt.wYearMth,
        --       crt.wType
        --FROM #sTmpGrpLevelList AS GLL
        --INNER JOIN cteRollTran AS crt
        --    ON GLL.wAgentCodeIn = crt.wAgentCodeIn
        --       AND GLL.wYearMth = crt.wYearMth
        --GROUP BY crt.wAgentCodeIn,
        --         crt.wYearMth,
        --         crt.wType;

   --     WITH cteMonthRate AS
   --     (
   --         --SELECT wYearMth
   --         --	,wCurrCode
   --         --	,wToCurrCode
   --         --	,wFxRate
   --         --FROM dbo.mCurrencyPeriod
   --         --WHERE wToCurrCode = 'HKD'
   --         --	AND wType = 'MONTH'
   --         SELECT CU.wYearMth,
   --                DF.wCurrCode,
   --                DF.wToCurrCode,
   --                CU.wFxRate,
   --                DF.DefaultFxRate
   --         FROM
   --         (
   --             SELECT DISTINCT
   --                    CP1.wCurrCode,
   --                    CP1.wToCurrCode,
   --                    ISNULL(CP1.wFxRate, 1) AS DefaultFxRate
   --             FROM dbo.mCurrencyPeriod AS CP1
   --             WHERE CP1.wToCurrCode = 'HKD'
   --                   AND CP1.wType = 'DEFAULT'
   --         ) AS DF
   --         LEFT JOIN
   --         (
   --             SELECT wYearMth,
   --                    wCurrCode,
   --                    wToCurrCode,
   --                    wFxRate
   --             FROM dbo.mCurrencyPeriod
   --             WHERE wToCurrCode = 'HKD'
   --                   AND wType = 'MONTH'
   --         ) AS CU
   --             ON DF.wCurrCode = CU.wCurrCode
   --     ),
   --          --EasyBet
   --          cteEasyBetData AS
   --     (
   --         SELECT ett.wAgentCodeIn,
   --                ettieb.wCompNo,
   --                ettieb.wDate,
   --                ett.wCurrCode,
   --                SUM(ettieb.wCapital) AS wCapital,
   --                SUM(ettieb.wRolling) AS wRolling,
   --                SUM(ettieb.wRolling * ISNULL(cmr.wFxRate, 1)) AS wRollingHKD,
   --                ettieb.wYearMth,
   --                ett.wRatio,
   --                (CASE WHEN ett.wRatio > 0 THEN 'B' ELSE 'A' END) AS wType
   --         FROM dbo.eTelebetTranInfo_EasyBet AS ettieb
   --         INNER JOIN dbo.eTelebetTran AS ett
   --             ON ettieb.wSessionID = ett.wSessionID
   --         LEFT JOIN cteMonthRate AS cmr
   --             ON ettieb.wYearMth = cmr.wYearMth
   --                AND cmr.wCurrCode = ett.wCurrCode
   --         WHERE ettieb.wType = 'DAY_END_SETTLE'
   --         GROUP BY ett.wAgentCodeIn,
   --                  ettieb.wCompNo,
   --                  ettieb.wDate,
   --                  ett.wCurrCode,
   --                  ettieb.wYearMth,
   --                  ett.wRatio
			--UNION ALL
			--	SELECT tt.AgentCodeIn,
			--		   tds.CompNo,
			--		   tds.PitDate,
			--		   tt.CurrCode,
			--		   SUM(tds.FundIn),
			--		   SUM(tds.Rolling),
			--		   SUM(tds.Rolling * ISNULL(cmr.wFxRate, 1))     AS wRollingHKD,
			--		   tds.PitYear + tds.PitMonth,
			--		   tt.Ratio,
			--		   (CASE WHEN tt.Ratio > 0 THEN 'B' ELSE 'A' END) AS wType
			--	FROM SUNERP.vipRpt.vwTelebetTranDailySnapshot AS tds
			--	INNER JOIN SUNERP.vipRpt.vwTelebetTran        AS tt
			--		ON tt.AdmissionID = tds.AdmissionID
			--	LEFT JOIN cteMonthRate                        AS cmr
			--		ON tds.PitYear + tds.PitMonth = cmr.wYearMth
			--		   AND cmr.wCurrCode = tt.CurrCode
			--	GROUP BY tt.AgentCodeIn,
   --                      tds.CompNo,
   --                      tds.PitDate,
   --                      tt.CurrCode,
   --                      tt.Ratio,
			--			 tds.PitYear + tds.PitMonth
   --     )
   --     INSERT INTO #tmpEasyBetMthHKD
   --     (
   --         wAgentCodeIn,
   --         wRollingHKD,
   --         wYearMth,
   --         wType
   --     )
        --SELECT cebd.wAgentCodeIn,
        --       SUM(cebd.wRollingHKD) AS wRollingHKD,
        --       cebd.wYearMth,
        --       cebd.wType
        --FROM #sTmpGrpLevelList AS GLL
        --INNER JOIN cteEasyBetData AS cebd
        --    ON GLL.wAgentCodeIn = cebd.wAgentCodeIn
        --       AND GLL.wYearMth = cebd.wYearMth
        --GROUP BY cebd.wAgentCodeIn,
        --         cebd.wYearMth,
        --         cebd.wType;
		IF (@sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'A')) AND (@sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Rolling'))
		BEGIN
			INSERT INTO #FinalResult
			(
				wShowType,
				wYearMth,
				wValue,
				wAmountType
			)
			SELECT 'A',
				   mabrm.wYearMth,
				   SUM(mabrm.wRollingAPlayHKD_WithoutInstant),
				   'Rolling'
			FROM dbo.mAgentBalRollingMonth AS mabrm
			INNER JOIN #sTmpGrpLevelList AS GLL
				ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
				   AND mabrm.wYearMth = GLL.wYearMth
			INNER JOIN #tmpCompNo AS tcn
				ON tcn.wCompNo = mabrm.wCompNo
			GROUP BY mabrm.wYearMth;
		END
        --FROM #sTmpGrpLevelList AS GLL
        --LEFT JOIN #tmpRollTranMthHKD AS rt
        --    ON GLL.wAgentCodeIn = rt.wAgentCodeIn
        --       AND GLL.wYearMth = rt.wYearMth
        --       AND rt.wType = 'A'
        --LEFT JOIN #tmpEasyBetMthHKD AS ebd
        --    ON GLL.wAgentCodeIn = ebd.wAgentCodeIn
        --       AND GLL.wYearMth = ebd.wYearMth
        --       AND ebd.wType = 'A'
        --GROUP BY GLL.wYearMth;
        --Insert A Rolling
        --INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
        --SELECT 'A',
        --	mabrm.wYearMth,
        --	SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)),
        --	SUM(mabrm.wRollingAPlayHKD),SUM(mabrm.wRollingInstantSettledAPlayHKD *-1),SUM(mabrm.wRollingInstantSettledBPlayHKD *-1),
        --	'Rolling'
        --FROM dbo.mAgentBalRollingMonth mabrm
        --INNER JOIN #sTmpGrpLevelList GLL 
        --ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
        --INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
        ----WHERE (mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1)) <> 0
        --GROUP BY mabrm.wYearMth

		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'A')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Cash')
			BEGIN
				--Insert A Cash
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'A',
					   mabrm.wYearMth,
					   SUM(mabrm.wRollingAPlayTypeCHKD_WithoutInstant + mabrm.wRollingAPlayTypeMIHKD_WithoutInstant
						  ),
					   'Cash'
				FROM dbo.mAgentBalRollingMonth AS mabrm
				INNER JOIN #sTmpGrpLevelList AS GLL
					ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
					   AND mabrm.wYearMth = GLL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrm.wCompNo
				GROUP BY mabrm.wYearMth;
			END

			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Marker')
			BEGIN
				--Insert A Marker
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'A',
					   mabrm.wYearMth,
					   SUM(mabrm.wRollingAPlayTypeSHKD_WithoutInstant + mabrm.wRollingAPlayTypeIHKD_WithoutInstant + mabrm.wRollingAPlayTypeCIHKD_WithoutInstant),
					   'Marker'
				FROM dbo.mAgentBalRollingMonth AS mabrm
				INNER JOIN #sTmpGrpLevelList AS GLL
					ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
					   AND mabrm.wYearMth = GLL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrm.wCompNo
				GROUP BY mabrm.wYearMth;
			END

			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'RollingKey')
			BEGIN
				--Insert A RollingKey
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'A',
					pt.PitYear + pt.PitMonth AS wYearMth,
					SUM(ptc.Amt * IIF(ptc.RecType = 'CAPITAL', 1, 0) * cr.wFxRate) AS wCapitalAmt,
					'RollingKey' AS wAmountType
				FROM #sTmpGrpLevelList gll
				INNER JOIN sunerp.dbo.PitTran pt
				ON gll.wAgentCodeIn = pt.AgentCodeIn
				AND gll.wYearMth = pt.PitYear + pt.PitMonth
				INNER JOIN #tmpCompNo AS tcn
				ON pt.CompNo = tcn.wCompNo
				INNER JOIN SUNERP.dbo.PitTranCapital ptc
				ON pt.RowID = ptc.PitTranRID
				INNER JOIN #tmpCurrRate cr
				ON pt.CurrCode = pt.CurrCode
				AND gll.wYearMth = cr.wYearMth
				INNER JOIN dbo.eRollTran ert
				ON pt.RollTranNo = ert.wTranNo
				WHERE pt.RecStatus = 'T'
				AND ert.wShowType IN ('', 'BX', 'BEX', 'E')
				GROUP BY pt.PitYear + pt.PitMonth
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'B')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Rolling')
			BEGIN
				--Insert B Rolling
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'B',
					   mabrm.wYearMth,
					   SUM(mabrm.wRollingBPlayHKD_WithoutInstant),
					   'Rolling'
				FROM dbo.mAgentBalRollingMonth AS mabrm
				INNER JOIN #sTmpGrpLevelList AS GLL
					ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
					   AND mabrm.wYearMth = GLL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrm.wCompNo
				GROUP BY mabrm.wYearMth;
			END
			--FROM #sTmpGrpLevelList AS GLL
			--LEFT JOIN #tmpRollTranMthHKD AS rt
			--    ON GLL.wAgentCodeIn = rt.wAgentCodeIn
			--       AND GLL.wYearMth = rt.wYearMth
			--       AND rt.wType = 'B'
			--LEFT JOIN #tmpEasyBetMthHKD AS ebd
			--    ON GLL.wAgentCodeIn = ebd.wAgentCodeIn
			--       AND GLL.wYearMth = ebd.wYearMth
			--       AND ebd.wType = 'B'
			--GROUP BY GLL.wYearMth;

			--INSERT INTO #FinalResult (wShowType, wYearMth, wValue, wAmountType)
			--SELECT 'B', mabrm.wYearMth, SUM(mabrm.wRollingBPlayHKD), 'Rolling'
			--FROM dbo.mAgentBalRollingMonth mabrm
			--INNER JOIN #sTmpGrpLevelList GLL 
			--ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn AND mabrm.wYearMth = GLL.wYearMth
			--INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = mabrm.wCompNo
			--WHERE mabrm.wRollingBPlay <> 0
			--GROUP BY mabrm.wYearMth

			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Cash')
			BEGIN
				--Insert B Cash
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'B',
					   mabrm.wYearMth,
					   SUM(mabrm.wRollingBPlayTypeCHKD_WithoutInstant + mabrm.wRollingBPlayTypeMIHKD_WithoutInstant),
					   'Cash'
				FROM dbo.mAgentBalRollingMonth AS mabrm
				INNER JOIN #sTmpGrpLevelList AS GLL
					ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
					   AND mabrm.wYearMth = GLL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrm.wCompNo
				GROUP BY mabrm.wYearMth;
			END

			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Marker')
			BEGIN
				--Insert B Marker
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'B',
					   mabrm.wYearMth,
					   SUM(mabrm.wRollingBPlayTypeSHKD_WithoutInstant + mabrm.wRollingBPlayTypeIHKD_WithoutInstant + mabrm.wRollingBPlayTypeCIHKD_WithoutInstant),
					   'Marker'
				FROM dbo.mAgentBalRollingMonth AS mabrm
				INNER JOIN #sTmpGrpLevelList AS GLL
					ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
					   AND mabrm.wYearMth = GLL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrm.wCompNo
				GROUP BY mabrm.wYearMth;
			END

			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'RollingKey')
			BEGIN
				--Insert B RollingKey
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'B',
					pt.PitYear + pt.PitMonth AS wYearMth,
					SUM(ptc.Amt * IIF(ptc.RecType = 'CAPITAL', 1, 0) * cr.wFxRate) AS wCapitalAmt,
					'RollingKey' AS wAmountType
				FROM #sTmpGrpLevelList gll
				INNER JOIN sunerp.dbo.PitTran pt
				ON gll.wAgentCodeIn = pt.AgentCodeIn
				AND gll.wYearMth = pt.PitYear + pt.PitMonth
				INNER JOIN #tmpCompNo AS tcn
				ON pt.CompNo = tcn.wCompNo
				INNER JOIN SUNERP.dbo.PitTranCapital ptc
				ON pt.RowID = ptc.PitTranRID
				INNER JOIN #tmpCurrRate cr
				ON pt.CurrCode = pt.CurrCode
				AND gll.wYearMth = cr.wYearMth
				INNER JOIN dbo.eRollTran ert
				ON pt.RollTranNo = ert.wTranNo
				WHERE pt.RecStatus = 'T'
				AND ert.wShowType IN ('B', 'BG', 'BE')
				GROUP BY pt.PitYear + pt.PitMonth
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'Y')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Rolling')
			BEGIN
				--Insert Y Rolling
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'Y',
					   (msp.wYear + msp.wMonth) AS wYearMth,
					   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
					   'Rolling'
				--FROM eOperateTranDtl eotd
				FROM opt.eOPTranDtlSection AS eotd --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
				INNER JOIN dbo.mSettlePeriod AS msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON ULL.wAgentCodeIn = eotd.wIntroducer
					   AND (msp.wYear + msp.wMonth) = ULL.wYearMth
				LEFT JOIN #tmpCurrRate AS curr
					ON eotd.wCustCurrCode = curr.wCurrCode
					   AND curr.wYearMth = (msp.wYear + msp.wMonth)
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = eotd.wCompNo
				WHERE
					--eotd.wStatusOperate NOT IN ('4', '9')
					eotd.wStatusPlace = 2
					AND eotd.wStatusOperate = 11
					--AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
				GROUP BY (msp.wYear + msp.wMonth);
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'F')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'Rolling')
			BEGIN
				--Insert F Rolling
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'F',
					   mabrd.wYearMth AS wYearMth,
					   SUM(mabrd.wForeignTranHKD) AS wRollingHKD,
					   'Rolling'
				FROM dbo.mAgentBalRollingDay AS mabrd
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn
					   AND mabrd.wYearMth = ULL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrd.wCompNo
				--WHERE 
				--eotd.wStatusForeign NOT IN ('4', '9')
				----eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
				--AND eotd.wAgentCodeIn <> ''
				--AND eotd.wRolling <> 0
				GROUP BY mabrd.wYearMth;
			END
		END
        ----------------------------------------------------------
        --Get 輸贏
        --A WinLoss
        --INSERT INTO #FinalResult
        --SELECT 'A', SP.wYear + SP.wMonth AS YearMth, SUM(wCustWinLoss * isnull(CR.wFxRate, CR.wFxRate_Default)) as wCustWinLoss,
        --'WinLoss'
        --FROM eRollTran RT
        --INNER JOIN mSettlePeriod SP
        --ON RT.wPeriodCodeIn = SP.wPeriodCodeIn
        --INNER JOIN #sTmpGrpLevelList ULL
        --ON ULL.wAgentCodeIn = RT.wAgentCodeIn
        --LEFT JOIN #tmpCurrRate CR
        --ON CR.wCurrCode = RT.wCurrCode AND (SP.wYear + SP.wMonth) = CR.wYearMth
        --WHERE wCustWinLoss is not null AND wCustWinLoss <> 0
        --AND ISNULL(wShowType, '') ='' 
        --AND (SP.wYear + SP.wMonth) = @sCurYearMth
        --GROUP BY (SP.wYear + SP.wMonth)

        --SELECT ecwlt.wWinLoss
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'A')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'WinLoss')
			BEGIN
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'A',
					   mabrd.wYearMth AS YearMth,
					   SUM(mabrd.wWinLossAPlayHKD) AS wCustWinLoss,
					   'WinLoss'
				FROM dbo.mAgentBalRollingDay AS mabrd
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn
					   AND mabrd.wYearMth = ULL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrd.wCompNo
				--WHERE ISNULL(ert.wShowType, '') IN ('', 'BX')
				GROUP BY mabrd.wYearMth;
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'B')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'WinLoss')
			BEGIN
				--B WinLoss
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'B',
					   mabrd.wYearMth,
					   SUM(mabrd.wWinLossBPlayHKD),
					   'WinLoss'
				FROM dbo.mAgentBalRollingDay AS mabrd
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn
					   AND mabrd.wYearMth = ULL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrd.wCompNo
				--WHERE wStatus = '4'
				GROUP BY mabrd.wYearMth;
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'Y')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'WinLoss')
			BEGIN
				--Y WinLoss
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'Y',
					   (msp.wYear + msp.wMonth) AS wYearMth,
					   SUM(eotd.wWinLoss * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * (eotd.wMutiplyPercentage / 100)) AS wRollingHKD,
					   'WinLoss'
				--FROM eOperateTranDtl eotd
				FROM opt.eOPTranDtlSection AS eotd --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
				INNER JOIN dbo.mSettlePeriod AS msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON ULL.wAgentCodeIn = eotd.wIntroducer
					   AND (msp.wYear + msp.wMonth) = ULL.wYearMth
				LEFT JOIN #tmpCurrRate AS curr
					ON eotd.wCustCurrCode = curr.wCurrCode
					   AND curr.wYearMth = (msp.wYear + msp.wMonth)
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = eotd.wCompNo
				WHERE --eotd.wStatusOperate NOT IN ('4', '9')
					eotd.wStatusPlace = 2
					AND eotd.wStatusOperate = 11
					AND eotd.wAgentCodeIn <> ''
				--AND eotd.wRolling <> 0
				GROUP BY (msp.wYear + msp.wMonth);
			END
		END
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'F')
		BEGIN
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'WinLoss')
			BEGIN
				--F WinLoss
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'F',
					   mabrd.wYearMth AS wYearMth,
					   SUM(mabrd.wWinLossForeignHKD) AS wRollingHKD,
					   'WinLoss'
				FROM dbo.mAgentBalRollingDay AS mabrd
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON mabrd.wAgentCodeIn = ULL.wAgentCodeIn
					   AND mabrd.wYearMth = ULL.wYearMth
				INNER JOIN #tmpCompNo AS tcn
					ON tcn.wCompNo = mabrd.wCompNo
				--WHERE eotd.wStatusForeign NOT IN ('4', '9')
				--	--eotd.wStatusPlace = 2 AND eotd.wStatusForeign = 11
				--	AND eotd.wAgentCodeIn <> ''
				--	--AND eotd.wRolling <> 0
				--	AND (msp.wYear + msp.wMonth) = @sCurYearMth
				GROUP BY mabrd.wYearMth
			END
		END
        -------------------------------------------------------------
		IF @sShowTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedShowTypes WHERE ShowType = 'I')
		BEGIN        
			-- Info(I) - Get Return M
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType IN ('ReturnM', 'ReturnW'))
			BEGIN
				;
				WITH cteAllIOUTran AS
				(
					SELECT eit.wAmountHKD,
						   eit.wPeriodCodeIn,
						   eit.wAgentCodeIn,
						   eit.wReturnType,
						   eit.wTranType
					FROM dbo.eIOUTran AS eit
					UNION ALL
					SELECT vit.wAmountHKD,
						   vit.wPeriodCodeIn,
						   vit.wAgentCodeIn,
						   vit.wReturnType,
						   vit.wTranType
					FROM arch.vwIOUTran AS vit
				),
					 cteAllSpecialIOUTran AS
				(
					SELECT esit.RowID,
						   esit.wAmountHKD,
						   esit.wPeriodCodeIn,
						   esit.wAgentCodeIn,
						   esit.wTranType,
						   esit.wReturnType
					FROM dbo.eSpecialIOUTran AS esit
					UNION ALL
					SELECT vsit.RowID,
						   vsit.wAmountHKD,
						   vsit.wPeriodCodeIn,
						   vsit.wAgentCodeIn,
						   vsit.wTranType,
						   vsit.wReturnType
					FROM arch.vwSpecialIOUTran AS vsit
				)
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'I',
					   u.wYearMth,
					   SUM(   CASE
								  WHEN u.wType = 'IOU'
									   OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD
								  ELSE 0
							  END
						  ),
					   (CASE WHEN u.wReturnType IN ('C','T') THEN 'ReturnM' ELSE 'ReturnW' END)
				FROM
				(
					SELECT 'IOU' AS wType,
						   (msp.wYear + msp.wMonth) AS wYearMth,
						   ISNULL(SUM(IOUT.wAmountHKD), 0) AS wAmountHKD,
						   IOUT.wReturnType
					FROM cteAllIOUTran AS IOUT
					INNER JOIN dbo.mSettlePeriod AS msp
						ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
					INNER JOIN #sTmpGrpLevelList AS ULL
						ON ULL.wAgentCodeIn = IOUT.wAgentCodeIn
						   AND (msp.wYear + msp.wMonth) = ULL.wYearMth
					WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
						(
							ISNULL(IOUT.wReturnType, '') = 'C'
							OR ISNULL(IOUT.wReturnType, '') = 'W'
						)
					AND IOUT.wTranType IN ( 'SR', 'IR', 'CIR' )
					AND
						(@sAmountTypes = ''
						OR (IOUT.wReturnType IN ('C','T') AND @sAmountTypes = 'ReturnM')
						OR (IOUT.wReturnType NOT IN ('C','T') AND @sAmountTypes = 'ReturnW')
					)
					GROUP BY (msp.wYear + msp.wMonth),
							 IOUT.wReturnType
					UNION
					SELECT 'SIOU' AS wType,
						   (msp.wYear + msp.wMonth) AS wYearMth,
						   ISNULL(SUM(SOUT.wAmountHKD), 0) AS wAmountHKD,
						   SOUT.wReturnType
					FROM cteAllSpecialIOUTran AS SOUT
					INNER JOIN dbo.mSettlePeriod AS msp
						ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
					INNER JOIN #sTmpGrpLevelList AS ULL
						ON ULL.wAgentCodeIn = SOUT.wAgentCodeIn
						   AND (msp.wYear + msp.wMonth) = ULL.wYearMth
					WHERE SOUT.wTranType IN ( 'SR', 'IR', 'CIR', 'TSR', 'CWR' )
						  AND
						  (
							  ISNULL(SOUT.wReturnType, '') = 'C'
							  OR ISNULL(SOUT.wReturnType, '') = 'W'
						  )
					GROUP BY (msp.wYear + msp.wMonth),
							 SOUT.wReturnType
				) AS u
				GROUP BY u.wYearMth,
						 u.wReturnType
				HAVING SUM(   CASE
								  WHEN u.wType = 'IOU'
									   OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD
								  ELSE 0
							  END
						  ) != 0
			END
			------------------------------------------------------------------
			-- Info(I) - Get accumulate winloss tran count
			--;WITH cteAllCustWinLossTran AS (
			--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			--	UNION ALL
			--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate, wBatchNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
			--),
			--cteAllPlaceShift AS (
			--	SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps
			--	UNION ALL
			--	SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps
			--)
			--INSERT INTO 
			--      	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
			--SELECT 'I',
			--	(msp.wYear + msp.wMonth) AS wYearMth,
			--	COUNT(1),
			--	'PlaceCnt'
			--FROM cteAllCustWinLossTran ecwlt
			--INNER JOIN dbo.eRollTran ert
			--	ON ecwlt.wRollTranNo = ert.wTranNo
			--INNER JOIN cteAllPlaceShift eps
			--	ON ecwlt.wCompNo = eps.wCompNo
			--		AND ecwlt.wCageCodeIn = eps.wCageCodeIn
			--		AND eps.wDate = ecwlt.wDate
			--INNER JOIN dbo.mSettlePeriod msp
			--	ON eps.wCompNo = msp.wCompNo
			--		AND eps.wCageCodeIn = msp.wCageCodeIn
			--		AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			--INNER JOIN #sTmpGrpLevelList ULL
			--	ON ULL.wAgentCodeIn = ert.wAgentCodeIn
			--		AND (msp.wYear + msp.wMonth) = ULL.wYearMth
			--WHERE (
			--		ecwlt.wBatchNo = ecwlt.RowID
			--		OR ecwlt.wBatchNo IS NULL
			--		)
			--GROUP BY msp.wYear + msp.wMonth

			--OP#15667 wPlaceCnt 需要以賬房出碼來count入場次數 2018-01-08
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'PlaceCnt')
			BEGIN
				;
				WITH cteRolllTranSource AS
				(
					SELECT RowID,
						   wTranNo,
						   wCompNo,
						   wCageCodeIn,
						   wPeriodCodeIn,
						   wAgentCodeIn
					FROM dbo.eRollTran WITH (NOLOCK)
					UNION ALL
					SELECT RowID,
						   wTranNo,
						   wCompNo,
						   wCageCodeIn,
						   wPeriodCodeIn,
						   wAgentCodeIn
					FROM arch.vwRollTran WITH (NOLOCK)
				),
					 cteRolllTran AS
				(
					SELECT ert.RowID,
						   ert.wAgentCodeIn,
						   (msp.wYear + msp.wMonth) AS wYearMth,
						   ert.wCompNo
					FROM cteRolllTranSource AS ert
					INNER JOIN dbo.mSettlePeriod AS msp
						ON ert.wPeriodCodeIn = msp.wPeriodCodeIn
				)
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'I',
					   ert.wYearMth,
					   COUNT(1),
					   'PlaceCnt'
				FROM cteRolllTran AS ert
				INNER JOIN #sTmpGrpLevelList AS ULL
					ON ULL.wAgentCodeIn = ert.wAgentCodeIn
					   AND ert.wYearMth = ULL.wYearMth
				INNER JOIN #tmpCompNo AS mc
					ON mc.wCompNo = ert.wCompNo
				GROUP BY ert.wYearMth
			END
			------------------------------------------------------------------
			-- Info(I) - Get each custwinloss max capital
			--;WITH cteAllCustWinLossRemark AS (
			--	SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
			--	UNION ALL
			--	SELECT RowID, wAmt, wCustWinLossTranRID, wInputType, wIsAddCapital, wAmtType FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
			--), cteAllCustWinLossTran AS (
			--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			--	UNION ALL
			--	SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wDate FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
			--), cteAllPlaceShift AS (
			--	SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps
			--	UNION ALL
			--	SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps
			--), cteWinLossCapList AS
			--(
			--	SELECT (msp.wYear + msp.wMonth) AS wYearMth, ecwlt.RowID, SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1) * 10000) AS wCapitalAmt
			--	FROM cteAllCustWinLossTran ecwlt
			--	INNER JOIN cteAllCustWinLossRemark ecwlr
			--		ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
			--		AND ecwlr.wInputType = ''
			--	INNER JOIN dbo.eRollTran ert
			--		ON ecwlt.wRollTranNo = ert.wTranNo
			--	INNER JOIN cteAllPlaceShift eps
			--		ON ecwlt.wCompNo = eps.wCompNo
			--			AND ecwlt.wCageCodeIn = eps.wCageCodeIn
			--			AND eps.wDate = ecwlt.wDate
			--	INNER JOIN dbo.mSettlePeriod msp
			--		ON eps.wCompNo = msp.wCompNo
			--			AND eps.wCageCodeIn = msp.wCageCodeIn
			--			AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			--	INNER JOIN #sTmpGrpLevelList ULL
			--		ON ULL.wAgentCodeIn = ert.wAgentCodeIn
			--			AND (msp.wYear + msp.wMonth) = ULL.wYearMth
			--	LEFT JOIN #tmpCurrRate curr
			--		ON ert.wCurrCode = curr.wCurrCode
			--			AND curr.wYearMth = (msp.wYear + msp.wMonth)
			--	INNER JOIN #tmpCompNo tcn ON tcn.wCompNo = ert.wCompNo
			--	WHERE (
			--			(
			--				ecwlr.wIsAddCapital = 'Y'
			--				AND ecwlr.wAmtType IN ('M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD')
			--				)
			--			OR (
			--				(msp.wYear + msp.wMonth) <= '201511'
			--				AND ecwlr.wAmtType NOT IN ('CH', 'WKC', 'WKM')
			--				)
			--			)
			--	GROUP BY (msp.wYear + msp.wMonth), ecwlt.RowID
			--)
			--INSERT INTO 
			--      	#FinalResult (wShowType, wYearMth, wValue, wAmountType)
			--SELECT  'I',
			--	(cwlcl.wYearMth) AS wYearMth,
			--	MAX(cwlcl.wCapitalAmt),
			--	'MaxCustCapital'
			--FROM cteWinLossCapList cwlcl
			--GROUP BY cwlcl.wYearMth
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'MaxCustCapital')
			BEGIN
				;WITH cteAllCustWinLossTran AS
				(
					SELECT pt.RowID,
						   ULL.wAgentCodeIn,
						   pt.CompNo AS wCompNo,
						   pt.CageCodeIn AS wCageCodeIn,
						   pt.PitDate AS wDate,
						   pt.PitYear + pt.PitMonth AS wYearMth,
						   ert.wCurrCode
					FROM
					(SELECT DISTINCT wAgentCodeIn FROM #sTmpGrpLevelList) AS ULL
					INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK)
						ON ULL.wAgentCodeIn = ert.wAgentCodeIn
					INNER JOIN SUNERP.dbo.PitTran AS pt WITH (NOLOCK)
						ON ert.wTranNo = pt.RollTranNo
					INNER JOIN #tmpCompNo AS tcn
						ON tcn.wCompNo = ert.wCompNo
					--INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
					--    ON pt.CompNo = msp.wCompNo
					--       AND msp.wCageCodeIn = pt.CageCodeIn
					--       AND pt.PitDate
					--       BETWEEN msp.wStartDate AND msp.wEndDate
				 /*    UNION ALL
					SELECT vcwlt.RowID,
						   ULL.wAgentCodeIn,
						   vcwlt.wCompNo,
						   vcwlt.wCageCodeIn,
						   vcwlt.wDate,
						   msp.wYear + msp.wMonth AS wYearMth,
						   ert.wCurrCode
					FROM
					(SELECT DISTINCT wAgentCodeIn FROM #sTmpGrpLevelList) AS ULL
					INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK)
						ON ULL.wAgentCodeIn = ert.wAgentCodeIn
					INNER JOIN arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
						ON ert.wTranNo = vcwlt.wRollTranNo
					INNER JOIN #tmpCompNo AS tcn
						ON tcn.wCompNo = ert.wCompNo
					INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
						ON vcwlt.wCompNo = msp.wCompNo
						   AND msp.wCageCodeIn = vcwlt.wCageCodeIn
						   AND vcwlt.wDate
						   BETWEEN msp.wStartDate AND msp.wEndDate */
				),
					 cteAllCustWinLossRemark AS
				(
					SELECT ptc.RowID,
						   ptc.Amt AS wAmt,
						   ptc.PitTranRID AS wCustWinLossTranRID,
						   '' AS wInputType,
						   ptc.IsAddCapital AS wIsAddCapital,
						   ptc.AmtType AS wAmtType
					FROM sunerp.dbo.PitTranCapital  AS ptc WITH (NOLOCK)
					INNER JOIN cteAllCustWinLossTran AS ecwlt
						ON   ptc.PitTranRID  = ecwlt.RowID
					WHERE ptc.RecStatus='A' AND 
						   (
							  (
								  (
									   ptc.IsAddCapital = 'Y'
									  AND ptc.AmtType IN ( 'M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD' )
								  )
								  OR
								  (
									  (ecwlt.wYearMth) <= '201511'
									  AND ptc.AmtType NOT IN ( 'CH', 'WKC', 'WKM' ) 
								  )
							  )
						   ) 
				   /*   UNION ALL
					SELECT vct.RowID,
						   vct.wAmt,
						   vct.wCustWinLossTranRID,
						   vct.wInputType,
						   vct.wIsAddCapital,
						   vct.wAmtType
					FROM arch.vwCustWinLossRemark AS vct WITH (NOLOCK)
					INNER JOIN cteAllCustWinLossTran AS ecwlt
						ON vct.wCustWinLossTranRID = ecwlt.RowID
					WHERE vct.wInputType = ''
						  AND
						  (
							  (
								  vct.wIsAddCapital = 'Y'
								  AND vct.wAmtType IN ( 'M', 'MM', 'CMM', 'SM', 'C', 'CC', 'CA', 'CCRD' )
							  )
							  OR
							  (
								  (ecwlt.wYearMth) <= '201511'
								  AND vct.wAmtType NOT IN ( 'CH', 'WKC', 'WKM' )
							  )
						  )*/
				),
					 cteWinLossCapList AS
				(
					SELECT ecwlt.wYearMth,
						   ecwlt.RowID,
						   SUM(ecwlr.wAmt * ISNULL(curr.wFxRate, 1)) AS wCapitalAmt
					FROM cteAllCustWinLossTran AS ecwlt
					INNER JOIN cteAllCustWinLossRemark AS ecwlr
						ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
					INNER JOIN #sTmpGrpLevelList AS ULL
						ON ULL.wYearMth = ecwlt.wYearMth
						   AND ULL.wAgentCodeIn = ecwlt.wAgentCodeIn
					LEFT JOIN #tmpCurrRate AS curr
						ON ecwlt.wCurrCode = curr.wCurrCode
						   AND curr.wYearMth = ecwlt.wYearMth
					GROUP BY ecwlt.wYearMth,
							 ecwlt.RowID
				)
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'I',
					   (cwlcl.wYearMth) AS wYearMth,
					   MAX(cwlcl.wCapitalAmt),
					   'MaxCustCapital'
				FROM cteWinLossCapList AS cwlcl
				GROUP BY cwlcl.wYearMth;
			END
		------------------------------------------------------------------

		------------------------------------------------------------------
			IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'ExpireDue')
			BEGIN
			-- Info(I) - Expire due
				;
				WITH cteAllIOUTran AS
				(
					SELECT eit.wAgentCodeIn,
						   eit.wCreditDay,
						   eit.wCheckOutDateTime,
						   eit.wCurDateTime,
						   eit.wTranType,
						   eit.wStatus,
						   eit.wLastSettleDate
					FROM dbo.eIOUTran AS eit
					UNION ALL
					SELECT vit.wAgentCodeIn,
						   vit.wCreditDay,
						   vit.wCheckOutDateTime,
						   vit.wCurDateTime,
						   vit.wTranType,
						   vit.wStatus,
						   vit.wLastSettleDate
					FROM arch.vwIOUTran AS vit
				),
					 cteAllSpecialIOUTran AS
				(
					SELECT esit.wAgentCodeIn,
						   esit.wCreditDay,
						   esit.wCheckOutDateTime,
						   esit.wCurDateTime,
						   esit.wTranType,
						   esit.wStatus,
						   esit.wLastSettleDate
					FROM dbo.eSpecialIOUTran AS esit
					UNION ALL
					SELECT vsit.wAgentCodeIn,
						   vsit.wCreditDay,
						   vsit.wCheckOutDateTime,
						   vsit.wCurDateTime,
						   vsit.wTranType,
						   vsit.wStatus,
						   vsit.wLastSettleDate
					FROM arch.vwSpecialIOUTran AS vsit
				),
					 cteTmpResult AS
				(
					SELECT msp.wYear + msp.wMonth AS wExpYearMth,
						   COUNT(1) AS wCnt
					FROM cteAllIOUTran AS iou
					INNER JOIN dbo.mSettlePeriod AS msp
						ON DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
						   BETWEEN msp.wStartDateTime AND msp.wEndDateTime
						   AND msp.wCompNo = 95
					INNER JOIN #sTmpGrpLevelList AS AL
						ON iou.wAgentCodeIn = AL.wAgentCodeIn
						   AND AL.wYearMth = msp.wYear + msp.wMonth
					--AND AL.wLvlAgentCodeIn = @pAgentCodeIn
					WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO' )
						  AND IIF(iou.wStatus = 'C',
								  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), ISNULL(iou.wLastSettleDate, @sNow)) - ISNULL(iou.wCreditDay, 0) + 1),
								  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)) > 0
					GROUP BY msp.wYear + msp.wMonth
					UNION ALL
					SELECT msp.wYear + msp.wMonth AS wExpYearMth,
						   COUNT(1) AS wCnt
					FROM cteAllSpecialIOUTran AS iou
					INNER JOIN dbo.mSettlePeriod AS msp
						ON DATEADD(DAY, iou.wCreditDay, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
						   BETWEEN msp.wStartDateTime AND msp.wEndDateTime
						   AND msp.wCompNo = 95
					INNER JOIN #sTmpGrpLevelList AS AL
						ON iou.wAgentCodeIn = AL.wAgentCodeIn
						   AND AL.wYearMth = msp.wYear + msp.wMonth
					--AND AL.wLvlAgentCodeIn = @pAgentCodeIn
					WHERE iou.wTranType IN ( 'SO', 'IO', 'CIO' )
						  AND IIF(iou.wStatus = 'C',
								  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), ISNULL(iou.wLastSettleDate, @sNow)) - ISNULL(iou.wCreditDay, 0) + 1),
								  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)) > 0
					GROUP BY msp.wYear + msp.wMonth
				)
				INSERT INTO #FinalResult
				(
					wShowType,
					wYearMth,
					wValue,
					wAmountType
				)
				SELECT 'I',
					   SY.wYearMth,
					   SUM(ctr.wCnt) AS wOverdueCount,
					   'ExpireDue'
				FROM cteTmpResult AS ctr
				INNER JOIN #tmpShowYear AS SY
					ON SY.wYearMth = ctr.wExpYearMth
				GROUP BY SY.wYearMth;
			END
		END
		---------------------------------------------------------------------
	END
    --UPDATE #FinalResult SET wValue = wValue * -1 WHERE wAmountType = 'WinLoss';

    SELECT wShowType,
           wYearMth,
           wValue,
           wAmountType
    FROM #FinalResult
    ORDER BY wAmountType,
             wYearMth;

    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
        DROP TABLE #tmpShowYear;

    IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;

    IF OBJECT_ID('tempdb..#sTmpUpLevelList') IS NOT NULL
        DROP TABLE #sTmpUpLevelList;

    IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
        DROP TABLE #FinalResult;

    IF OBJECT_ID('tempdb..#tmpRollTranMthHKD') IS NOT NULL
        DROP TABLE #tmpRollTranMthHKD;

    IF OBJECT_ID('tempdb..#tmpEasyBetMthHKD') IS NOT NULL
        DROP TABLE #tmpEasyBetMthHKD;

    IF OBJECT_ID('tempdb..#sAgentlst') IS NOT NULL
        DROP TABLE #sAgentlst;

    IF OBJECT_ID('tempdb..#tmpCompNo') IS NOT NULL
        DROP TABLE #tmpCompNo;
END;




















GO
