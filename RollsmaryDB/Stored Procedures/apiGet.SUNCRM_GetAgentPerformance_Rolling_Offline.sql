SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPerformance_Rolling_Offline] (
    /*
		SUN CRM 1.4.1 GetAgentPerformance_Rolling

		EXEC [apiGet].[SUNCRM_GetAgentPerformance_Rolling] '1000010180', 'AGENT'
		EXEC [apiGet].[SUNCRM_GetAgentPerformance_Rolling] '1000010180', 'GAMBLERS'
	*/
    @pAgentCodeIn AS VARCHAR(14),
    @pAgentTypeAP AS VARCHAR(10) -- AGENT | GAMBLERS
)
AS
BEGIN
    --For dbml
    /*
		DECLARE @sTemp TABLE(
			wRank bigint,
			wYearMth varchar(6),
			wAgentCodeIn varchar(14),
			wRollingHKD decimal (18,4)
		
		)
		SELECT * FROM @sTemp
		RETURN;
	*/		


    DECLARE @sNow DATE ;

	IF ((SELECT COUNT(1) FROM RollsMary_Offline.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0) > 0)
		BEGIN
			SELECT @sNow = wDate FROM RollsMary_Offline.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
		END
	ELSE
		BEGIN
			SELECT @sNow = wDate FROM RollsMary.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
		END	

    DECLARE
	   @sCurrentYearMonth VARCHAR(6) = FORMAT(@sNow, 'yyyyMM'),
	   @pYearMth		  VARCHAR(6) = FORMAT(DATEADD(MONTH, CASE WHEN @pAgentTypeAP = 'AGENT' THEN -6 ELSE -12 END, @sNow), 'yyyyMM');
    DECLARE @sStartYearMth VARCHAR(6) = @pYearMth;

    CREATE TABLE #sYearMonth (wYearMth VARCHAR(6));

    WHILE @pYearMth != @sCurrentYearMonth
    BEGIN
	   SET @pYearMth = RollsMary.dbo.fnAddYearMth(@pYearMth, 1);

	   INSERT INTO #sYearMonth (wYearMth) VALUES (@pYearMth);
    END;

    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   0 AS mAgentLevel,
	   sym.wYearMth
    INTO #sTmpLevelList
    FROM RollsMary.dbo.mAgentLevel AS mal
    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (mal.wEffectYearMth <= sym.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= sym.wYearMth))
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn;

	------------------------------------------------------------------
	--Get SettlePeriod
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

    WITH cteRolling AS
    (
	   SELECT
		  mabrm.wAgentCodeIn,
		  mabrm.wYearMth,
		  SUM(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD) AS wRollingHKD
	   FROM RollsMary.dbo.mAgentBalRollingMonth mabrm
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrm.wAgentCodeIn AND mabrm.wYearMth = v.wYearMth
	   WHERE mabrm.wYearMth > @sStartYearMth
	   GROUP BY mabrm.wAgentCodeIn,
			  mabrm.wYearMth
    ),
	    cteOperate AS
    (
	   SELECT
		  v.wLvlAgentCodeIn,
		  v.wYearMth,
		  SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD
	   FROM
		  --dbo.eOperateTranDtl rd
		  RollsMary.opt.eOPTranDtlSection rd --20170615 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
	   INNER JOIN #sAllSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMth
	   WHERE rd.wStatusPlace = 2 AND rd.wStatusOperate = 11 AND v.wYearMth > @sStartYearMth
	   GROUP BY v.wLvlAgentCodeIn,
			  v.wYearMth
    )
    SELECT
	   ISNULL(cr.wYearMth, co.wYearMth) AS wYearMth,
	   ISNULL(cr.wRollingHKD, 0) + ISNULL(co.wRollingHKD, 0) AS wRollingHKD
    INTO #sTemp
    FROM cteRolling cr
    FULL JOIN cteOperate co ON co.wLvlAgentCodeIn = cr.wAgentCodeIn AND co.wYearMth = cr.wYearMth;

    SELECT
	   ROW_NUMBER() OVER (ORDER BY RST.wRollingHKD DESC) AS wRank,
	   RST.wYearMth,
       RST.wAgentCodeIn,
       RST.wRollingHKD
    FROM
    (   SELECT
		  sym.wYearMth,
		  @pAgentCodeIn AS wAgentCodeIn,
		  ISNULL(Rolling.wRollingHKD, 0) AS wRollingHKD
	   FROM #sYearMonth AS sym
	   LEFT JOIN
		   (	  SELECT
				 st.wYearMth,
				 SUM(st.wRollingHKD) AS wRollingHKD
			  FROM #sTemp AS st
			  GROUP BY st.wYearMth
		   --SELECT
		   -- mabrm.wAgentCodeIn,
		   -- mabrm.wYearMth,
		   -- SUM(mabrm.wRollingHKD) AS wRollingHKD
		   -- FROM dbo.mAgentBalRollingMth mabrm
		   -- INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrm.wAgentCodeIn AND mabrm.wYearMth = v.wYearMth
		   -- WHERE mabrm.wAgentCodeIn = @pAgentCodeIn AND mabrm.wYearMth > @sStartYearMth
		   -- GROUP BY mabrm.wAgentCodeIn,
		   --	 mabrm.wYearMth
		   --ORDER BY mabrm.wYearMth  desc



		   ) AS Rolling ON Rolling.wYearMth = sym.wYearMth
    ) AS RST
    ORDER BY wYearMth DESC;

	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod

END;

GO
