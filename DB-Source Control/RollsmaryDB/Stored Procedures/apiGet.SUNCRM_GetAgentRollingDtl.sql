SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentRollingDtl] (
    /*
		SUN CRM SUNCRM_GetAgentRollingDtl

		exec apiGet.SUNCRM_GetAgentRollingDtl '1000010180'
	*/
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Result TABLE (
	   wRollingAPlayHKD DECIMAL(18, 4),
	   wRollingAPlayCNY DECIMAL(18, 4),
	   wRollingBPlayHKD DECIMAL(18, 4),
	   wRollingBPlayCNY DECIMAL(18, 4),
	   wTelAPlayHKD	DECIMAL(18, 4),
	   wTelAPlayCNY	DECIMAL(18, 4),
	   wTelBPlayHKD	DECIMAL(18, 4),
	   wTelBPlayCNY	DECIMAL(18, 4),
	   wEasyBetSettledAPlayHKD	DECIMAL(18, 4),
	   wEasyBetSettledAPlayCNY	DECIMAL(18, 4),
	   wEasyBetSettledBPlayHKD	DECIMAL(18, 4),
	   wEasyBetSettledBPlayCNY	DECIMAL(18, 4),
	   wOperateAPlayHKD DECIMAL(18, 4),
	   wOperateAPlayCNY DECIMAL(18, 4),
	   wOperateBPlayHKD DECIMAL(18, 4),
	   wOperateBPlayCNY DECIMAL(18, 4),
	   wYearMth		VARCHAR(6),
	   wLocation		VARCHAR(50),
	   wHasRolling		CHAR(1),
	   wHasCNY		CHAR(1)
    );
    --Select * from @Result
    --Return

    DECLARE
	   @sYear			  VARCHAR(4),
	   @sMonth		  VARCHAR(2),
	   @sStartYearMonth	  VARCHAR(6),
	   @sCurrentYearMonth VARCHAR(6),
	   @sLastYearMonth	  VARCHAR(6),
	   @sNow			  DATETIME2 = dbo.fnUTC8Now(),
	  -- @sLastMth		  DATETIME2 = DATEADD(MONTH, -1, dbo.fnUTC8Now()),
	   @sLastMth		  DATETIME2 = DATEADD(MONTH, 0, dbo.fnUTC8Now()),
	   @sAgentType		   VARCHAR(10);
	   print(@sLastMth);
    CREATE TABLE #sYearMonth (wYearMonth VARCHAR(6));
    CREATE NONCLUSTERED INDEX sYearMonth_idx
    ON #sYearMonth (wYearMonth ASC);

    /*************Year Month for Agent*************/
    SELECT
	   @sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
	   @sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2),
	   @sAgentType = ISNULL(ma.wAgentType, '')
    FROM dbo.mAgent AS ma
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SET @sStartYearMonth = CONCAT(@sYear, @sMonth);

    SELECT
	   @sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2)),
	   @sLastYearMonth = CONCAT(LEFT(CAST(@sLastMth AS VARCHAR(10)), 4), SUBSTRING(CAST(@sLastMth AS VARCHAR(10)), 6, 2));

    PRINT @sCurrentYearMonth;

    --INSERT	INTO #sYearMonth
    --		( wYearMonth )
    --VALUES
    --		( @sStartYearMonth );
    --PRINT FORMAT(GETDATE(),'yyyyMMdd HH:mm:ss')
    --WHILE @sStartYearMonth != @sCurrentYearMonth
    --	BEGIN	
    --		SET @sStartYearMonth = dbo.fnAddYearMth(@sStartYearMonth, 1);
    --		INSERT	INTO #sYearMonth
    --				( wYearMonth )
    --		VALUES
    --				( @sStartYearMonth );
    --	END;
    --PRINT FORMAT(GETDATE(),'yyyyMMdd HH:mm:ss')
    /*************Year Month for Agent*************/
    INSERT INTO #sYearMonth
    SELECT DISTINCT
	   (msp.wYear + msp.wMonth)
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95
		AND (   msp.wYear > LEFT(@sStartYearMonth, 4)
			   OR (	msp.wYear = LEFT(@sStartYearMonth, 4)
					AND msp.wMonth >= RIGHT(@sStartYearMonth, 2)
			)
		    );

    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   0 AS mAgentLevel,
	   sym.wYearMonth
    INTO #sTmpLevelList
    FROM dbo.mAgentLevel AS mal
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (	 mal.wEffectYearMth <= sym.wYearMonth
								 AND (   mal.wExpireYearMth = ''
									    OR mal.wExpireYearMth >= sym.wYearMonth
							   )
							  )
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
		AND (   @sAgentType = 'AGENT'
			   OR (	@sAgentType <> 'AGENT'
					AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
			)
		    );

    --SELECT * FROM #sTmpLevelList AS stll;

    CREATE NONCLUSTERED INDEX sTmpLevelList_idx
    ON #sTmpLevelList
    (
	   wAgentCodeIn ASC,
	   wLvlAgentCodeIn ASC,
	   wYearMonth ASC
    );
    WITH cteMonthRate AS
    (
	   SELECT
		  wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate
	   FROM dbo.mCurrencyPeriod
	   WHERE (   wToCurrCode = 'HKD'
			   AND wType = 'MONTH'
		    )
		    OR (	 wToCurrCode = 'HKD'
				 AND wType = 'DEFAULT'
			  )
    ),
	    cteDefaultRate AS
    (
	   SELECT
		  sym.wYearMonth AS wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate AS wFxRate_Default
	   FROM dbo.mCurrencyPeriod,
		   #sYearMonth AS sym
	   WHERE (   wToCurrCode = 'HKD'
			   AND wType = 'DEFAULT'
		    )
    )
    SELECT
	   cdr.wYearMth,
	   cdr.wCurrCode,
	   cdr.wToCurrCode,
	   cmr.wFxRate,
	   cdr.wFxRate_Default
    INTO #sCurrFxRate
    FROM cteDefaultRate cdr
    LEFT JOIN cteMonthRate cmr ON cdr.wCurrCode = cmr.wCurrCode
						    AND cdr.wYearMth = cmr.wYearMth;

 CREATE NONCLUSTERED INDEX #sCurrFxRate_idx
    ON #sCurrFxRate
    (
	  wCurrCode ASC,	
	  wYearMth ASC
    );

    /*SELECT
	   rd.wAgentCodeIn,
	   rd.wYearMth,
	   rd.wCompNo,
	   rd.wCurrCode,
	   (rd.wRollingAPlayHKD - rd.wTelAPlayHKD - rd.wEasyBetSettledAPlayHKD) AS wRollingAPlayHKD,
	   (rd.wRollingAPlay - rd.wTelAPlay - rd.wEasyBetSettledAPlay) AS wRollingAPlay,
	   (rd.wRollingBPlayHKD - rd.wTelBPlayHKD - rd.wEasyBetSettledBPlayHKD) AS wRollingBPlayHKD,
	   (rd.wRollingBPlay - rd.wTelBPlay - rd.wEasyBetSettledBPlay) AS wRollingBPlay,
	   rd.wForeignTranHKD,
	   rd.wForeignTran,
	   rd.wTelAPlay,
	   rd.wTelBPlay,
	   rd.wTelAPlayHKD,
	   rd.wTelBPlayHKD,
	   rd.wEasyBetSettledAPlay,
	   rd.wEasyBetSettledAPlayHKD,
	   rd.wEasyBetSettledBPlay,
	   rd.wEasyBetSettledBPlayHKD
    INTO #tmpAgentBalRollingDay
    FROM dbo.mAgentBalRollingDay rd
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn
							AND rd.wYearMth = v.wYearMonth;*/

	 SELECT
	   rd.wAgentCodeIn,
	   rd.wYearMth,
	   rd.wCompNo,
	   rd.wCurrCode,
	   (rd.wRollingAPlayHKD_WithoutInstant - rd.wTelAPlayHKD_WithoutInstant - rd.wEasyBetSettledAPlayHKD_WithoutInstant) AS wRollingAPlayHKD,
	   (rd.wRollingAPlay_WithoutInstant - rd.wTelAPlay_WithoutInstant - rd.wEasyBetSettledAPlay_WithoutInstant) AS wRollingAPlay,
	   (rd.wRollingBPlayHKD_WithoutInstant - rd.wTelBPlayHKD_WithoutInstant - rd.wEasyBetSettledBPlayHKD_WithoutInstant) AS wRollingBPlayHKD,
	   (rd.wRollingBPlay_WithoutInstant - rd.wTelBPlay_WithoutInstant - rd.wEasyBetSettledBPlay_WithoutInstant) AS wRollingBPlay,
	   rd.wForeignTranHKD,
	   rd.wForeignTran,
	   rd.wTelAPlay_WithoutInstant AS wTelAPlay,
	   rd.wTelBPlay_WithoutInstant AS wTelBPlay,
	   rd.wTelAPlayHKD_WithoutInstant AS wTelAPlayHKD,
	   rd.wTelBPlayHKD_WithoutInstant AS wTelBPlayHKD,
	   rd.wEasyBetSettledAPlay_WithoutInstant AS wEasyBetSettledAPlay,
	   rd.wEasyBetSettledAPlayHKD_WithoutInstant AS wEasyBetSettledAPlayHKD,
	   rd.wEasyBetSettledBPlay_WithoutInstant AS wEasyBetSettledBPlay,
	   rd.wEasyBetSettledBPlayHKD_WithoutInstant AS wEasyBetSettledBPlayHKD
    INTO #tmpAgentBalRollingDay
    FROM dbo.mAgentBalRollingDay rd
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn
							AND rd.wYearMth = v.wYearMonth;

    CREATE NONCLUSTERED INDEX tmpAgentBalRollingDay_idx
    ON #tmpAgentBalRollingDay
    (
	   wAgentCodeIn ASC,
	   wYearMth ASC,	
	   wCompNo ASC,
	   wCurrCode ASC	  
    );

    --SELECT * FROM #tmpAgentBalRollingDay AS tabrd WHERE tabrd.wYearMth = '201707' AND tabrd.wCompNo = 51;

    SELECT
	   ISNULL(SUM(CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN rd.wRolling ELSE 0 END * ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * (rd.wMutiplyPercentage / 100)), 0) AS wRollingAPlayHKD,
	   (ISNULL(SUM(   CASE
					   WHEN rd.wCustCurrCode = 'CNY' THEN (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN rd.wRolling ELSE 0 END) * (rd.wMutiplyPercentage / 100)
					   ELSE 0
				   END
			    ), 0
			)
	   ) AS wRollingAPlayCNY,
	   ISNULL(SUM(CASE WHEN ISNULL(ert.wShowType, '') IN ('B', 'BG') THEN rd.wRolling ELSE 0 END * ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * (rd.wMutiplyPercentage / 100)), 0) AS wRollingBPlayHKD,
	   (ISNULL(SUM(   CASE
					   WHEN rd.wCustCurrCode = 'CNY' THEN (CASE WHEN ISNULL(ert.wShowType, '') IN ('B', 'BG') THEN rd.wRolling ELSE 0 END) * (rd.wMutiplyPercentage / 100)
					   ELSE 0
				   END
			    ), 0
			)
	   ) AS wRollingBPlayCNY,
	   v.wYearMonth AS wYearMonth,
	   (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
    INTO #tmpOperateTran
    FROM opt.eOPTranDtlSection AS rd
    INNER JOIN dbo.eRollTran AS ert ON ert.wRefNoOperate = rd.wRefNo
    INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn
							AND (msp.wYear + msp.wMonth) = v.wYearMonth
    INNER JOIN dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
    LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode
							   AND scfr.wYearMth = v.wYearMonth
    WHERE rd.wStatusPlace = 2
		AND rd.wStatusOperate = 11
    GROUP BY v.wYearMonth,
		   (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END);


 CREATE NONCLUSTERED INDEX #tmpOperateTran_idx
    ON #tmpOperateTran
    (
	  wYearMonth ASC,	
	  wLocation ASC
    );

    SELECT *
    INTO #sTempGroupedOpt
    FROM
    (   SELECT
		  ISNULL(SUM(tot.wRollingAPlayHKD), 0) AS wRollingAPlayHKD,
		  ISNULL(SUM(tot.wRollingAPlayCNY), 0) AS wRollingAPlayCNY,
		  ISNULL(SUM(tot.wRollingBPlayHKD), 0) AS wRollingBPlayHKD,
		  ISNULL(SUM(tot.wRollingBPlayCNY), 0) AS wRollingBPlayCNY,
		  '' AS wYearMth,
		  tot.wLocation
	   FROM #tmpOperateTran AS tot
	   GROUP BY tot.wLocation
	   UNION
	   SELECT
		  ISNULL(SUM(tot.wRollingAPlayHKD), 0) AS wRollingAPlayHKD,
		  ISNULL(SUM(tot.wRollingAPlayCNY), 0) AS wRollingAPlayCNY,
		  ISNULL(SUM(tot.wRollingBPlayHKD), 0) AS wRollingBPlayHKD,
		  ISNULL(SUM(tot.wRollingBPlayCNY), 0) AS wRollingBPlayCNY,
		  tot.wYearMonth AS wYearMth,
		  tot.wLocation
	   FROM #tmpOperateTran AS tot
	   WHERE tot.wYearMonth <= @sCurrentYearMonth  --@需求from terry 2018-01-22  lastSixMonthsProductDetail 是要計埋本月的  即係應該係 2018/01 ~ 2018/08, 而家show 左 2017/12 ~ 2017/07
	     AND tot.wYearMonth > dbo.fnAddYearMth(@sCurrentYearMonth, -6)
	  -- WHERE tot.wYearMonth < @sCurrentYearMonth
		--    AND tot.wYearMonth >= dbo.fnAddYearMth(@sCurrentYearMonth, -6)
	   GROUP BY tot.wLocation,
			  tot.wYearMonth
    ) AS opt;

    SELECT *
    INTO #sTemp
    FROM
    (   
	   /*****All*****/
	   SELECT
		  ISNULL(SUM(rd.wRollingAPlayHKD), 0) AS wRollingAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingAPlay ELSE 0 END), 0)) AS wRollingAPlayCNY,
		  ISNULL(SUM(rd.wRollingBPlayHKD), 0) AS wRollingBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingBPlay ELSE 0 END), 0)) AS wRollingBPlayCNY,
		  ISNULL(SUM(rd.wTelAPlayHKD), 0) AS wTelAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelAPlay) ELSE 0 END), 0)) AS wTelAPlayCNY,
		  ISNULL(SUM(rd.wTelBPlayHKD), 0) AS wTelBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelBPlay) ELSE 0 END), 0)) AS wTelBPlayCNY,
		  ISNULL(SUM(rd.wEasyBetSettledAPlayHKD), 0) AS wEasyBetSettledAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wEasyBetSettledAPlay) ELSE 0 END), 0)) AS wEasyBetSettledAPlayCNY,
		  ISNULL(SUM(rd.wEasyBetSettledBPlayHKD), 0) AS wEasyBetSettledBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wEasyBetSettledBPlay) ELSE 0 END), 0)) AS wEasyBetSettledBPlayCNY,
		  0 AS wOperateAPlayHKD,
		  0 AS wOperateAPlayCNY,
		  0 AS wOperateBPlayHKD,
		  0 AS wOperateBPlayCNY,
		  '' AS wYearMth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM #tmpAgentBalRollingDay rd
	   INNER JOIN dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
	   GROUP BY (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION
	   SELECT
		  ISNULL(SUM(rd.wForeignTranHKD), 0) AS wRollingAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wForeignTran ELSE 0 END), 0)) AS wRollingAPlayCNY,
		  0 AS wRollingBPlayHKD,
		  0 AS wRollingBPlayCNY,
		  0 AS wTelAPlayHKD,
		  0 AS wTelAPlayVNY,
		  0 AS wTelBPlayHKD,
		  0 AS wTelBPlayCNY,
		  0 AS wEasyBetSettledAPlayHKD,
		  0 AS wEasyBetSettledAPlayCNY,
		  0 AS wEasyBetSettledBPlayHKD,
		  0 AS wEasyBetSettledBPlayCNY,
		  0 AS wOperateAPlayHKD,
		  0 AS wOperateAPlayCNY,
		  0 AS wOperateBPlayHKD,
		  0 AS wOperateBPlayCNY,
		  '' AS wYearMth,
		  'foreign' AS wLocation
	   FROM #tmpAgentBalRollingDay rd
	   INNER JOIN dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
	   UNION
	   /*****Group By YearMth*****/
	   SELECT
		  ISNULL(SUM(rd.wRollingAPlayHKD), 0) AS wRollingAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingAPlay ELSE 0 END), 0)) AS wRollingAPlayCNY,
		  ISNULL(SUM(rd.wRollingBPlayHKD), 0) AS wRollingBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingBPlay ELSE 0 END), 0)) AS wRollingBPlayCNY,
		  ISNULL(SUM(rd.wTelAPlayHKD), 0) AS wTelAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelAPlay) ELSE 0 END), 0)) AS wTelAPlayCNY,
		  ISNULL(SUM(rd.wTelBPlayHKD), 0) AS wTelBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelBPlay) ELSE 0 END), 0)) AS wTelBPlayCNY,
		  ISNULL(SUM(rd.wEasyBetSettledAPlayHKD), 0) AS wEasyBetSettledAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wEasyBetSettledAPlay) ELSE 0 END), 0)) AS wEasyBetSettledAPlayCNY,
		  ISNULL(SUM(rd.wEasyBetSettledBPlayHKD), 0) AS wEasyBetSettledBPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wEasyBetSettledBPlay) ELSE 0 END), 0)) AS wEasyBetSettledBPlayCNY,
		  0 AS wOperateAPlayHKD,
		  0 AS wOperateAPlayCNY,
		  0 AS wOperateBPlayHKD,
		  0 AS wOperateBPlayCNY,
		  rd.wYearMth AS wYearMth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM #tmpAgentBalRollingDay rd
	   INNER JOIN dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
	   WHERE rd.wYearMth <= @sCurrentYearMonth  --@需求from terry 2018-01-22  lastSixMonthsProductDetail 是要計埋本月的  即係應該係 2018/01 ~ 2018/08, 而家show 左 2017/12 ~ 2017/07
		    AND rd.wYearMth > dbo.fnAddYearMth(@sCurrentYearMonth, -6)
	   GROUP BY (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END),
			  rd.wYearMth
	   UNION
	   SELECT
		  ISNULL(SUM(rd.wForeignTranHKD), 0) AS wRollingAPlayHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wForeignTran ELSE 0 END), 0)) AS wRollingAPlayCNY,
		  0 AS wRollingBPlayHKD,
		  0 AS wRollingBPlayCNY,
		  0 AS wTelAPlayHKD,
		  0 AS wTelAPlayCNY,
		  0 AS wTelBPlayHKD,
		  0 AS wTelBPlayCNY,
		  0 AS wEasyBetSettledAPlayHKD,
		  0 AS wEasyBetSettledAPlayCNY,
		  0 AS wEasyBetSettledBPlayHKD,
		  0 AS wEasyBetSettledBPlayCNY,
		  0 AS wOperateAPlayHKD,
		  0 AS wOperateAPlayCNY,
		  0 AS wOperateBPlayHKD,
		  0 AS wOperateBPlayCNY,
		  rd.wYearMth AS wYearMth,
		  'foreign' AS wLocation
	   FROM #tmpAgentBalRollingDay rd
	   INNER JOIN dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
	   WHERE rd.wYearMth <= @sCurrentYearMonth --@需求from terry 2018-01-22  lastSixMonthsProductDetail 是要計埋本月的  即係應該係 2018/01 ~ 2018/08, 而家show 左 2017/12 ~ 2017/07
		    AND rd.wYearMth > dbo.fnAddYearMth(@sCurrentYearMonth, -6)
	   GROUP BY rd.wYearMth
    ) AS d;

    --SELECT * FROM #sTemp AS st ORDER BY st.wYearMth, st.wLocation;    

    WITH cteLocationLst AS
    (
	   SELECT DISTINCT (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation FROM dbo.mCompany mc WHERE mc.wStatus = 'A' --AND mc.wLocation <> 'philippines'
	   UNION
	   SELECT 'FOREIGN'
    ),
	    cteLastSixMth AS
    (
	   SELECT '' AS wYearMth
	   UNION ALL
	   SELECT dbo.fnAddYearMth(@sCurrentYearMonth, -5) AS wYearMth
	   UNION ALL
	   SELECT dbo.fnAddYearMth(wYearMth, 1) AS wYearMth
	   FROM cteLastSixMth
	   WHERE dbo.fnAddYearMth(wYearMth, 1) <= @sCurrentYearMonth
    )
    INSERT INTO @Result (   wRollingAPlayHKD,
					   wRollingAPlayCNY,
					   wRollingBPlayHKD,
					   wRollingBPlayCNY,
					   wTelAPlayHKD,
					   wTelAPlayCNY,
					   wTelBPlayHKD,
					   wTelBPlayCNY,
					   wEasyBetSettledAPlayHKD,
					   wEasyBetSettledAPlayCNY,
					   wEasyBetSettledBPlayHKD,
					   wEasyBetSettledBPlayCNY,
					   wOperateAPlayHKD,
					   wOperateAPlayCNY,
					   wOperateBPlayHKD,
					   wOperateBPlayCNY,
					   wYearMth,
					   wLocation,
					   wHasRolling,
					   wHasCNY
				    )
    SELECT
	   ISNULL(st.wRollingAPlayHKD, 0),
	   ISNULL(st.wRollingAPlayCNY, 0),
	   ISNULL(st.wRollingBPlayHKD, 0),
	   ISNULL(st.wRollingBPlayCNY, 0),
	   ISNULL(st.wTelAPlayHKD, 0),
	   ISNULL(st.wTelAPlayCNY, 0),
	   ISNULL(st.wTelBPlayHKD, 0),
	   ISNULL(st.wTelBPlayCNY, 0),
	   ISNULL(st.wEasyBetSettledAPlayHKD, 0),
	   ISNULL(st.wEasyBetSettledAPlayCNY, 0),
	   ISNULL(st.wEasyBetSettledBPlayHKD, 0),
	   ISNULL(st.wEasyBetSettledBPlayCNY, 0),
	   ISNULL(opt.wRollingAPlayHKD, 0),
	   ISNULL(opt.wRollingAPlayCNY, 0),
	   ISNULL(opt.wRollingBPlayHKD, 0),
	   ISNULL(opt.wRollingBPlayCNY, 0),
	   cteLastSixMth.wYearMth,
	   cteLocationLst.wLocation,
	   'N',
	   'N'
    FROM cteLocationLst
    JOIN cteLastSixMth ON 1 = 1
    LEFT JOIN #sTemp AS st ON st.wLocation = cteLocationLst.wLocation
						AND st.wYearMth = cteLastSixMth.wYearMth
    LEFT JOIN #sTempGroupedOpt AS opt ON opt.wLocation = cteLocationLst.wLocation
								 AND opt.wYearMth = cteLastSixMth.wYearMth;

    UPDATE
	   r
    SET
	   r.wHasRolling = hr.wHasRolling,
	   r.wHasCNY = hr.wHasCNY
    FROM @Result AS r
    INNER JOIN
	    (
		   SELECT
			  CASE
				  WHEN (ISNULL(st.wRollingAPlayHKD, 0) + ISNULL(st.wRollingAPlayCNY, 0) + ISNULL(st.wRollingBPlayHKD, 0) + ISNULL(st.wRollingBPlayCNY, 0) + ISNULL(st.wTelAPlayHKD, 0)
					   + ISNULL(st.wTelAPlayCNY, 0) + ISNULL(st.wTelBPlayHKD, 0) + ISNULL(st.wTelBPlayCNY, 0) + ISNULL(st.wOperateAPlayHKD, 0) + ISNULL(st.wOperateAPlayCNY, 0)
					   + ISNULL(st.wEasyBetSettledAPlayHKD, 0) + ISNULL(st.wEasyBetSettledAPlayCNY, 0) + ISNULL(st.wEasyBetSettledBPlayHKD, 0) + ISNULL(st.wEasyBetSettledBPlayCNY, 0)
					   + ISNULL(st.wOperateBPlayHKD, 0) + ISNULL(st.wOperateBPlayCNY, 0)
					  ) <> 0 THEN 'Y'
				  ELSE 'N'
			  END AS wHasRolling,
			  CASE
				  WHEN (ISNULL(st.wRollingAPlayCNY, 0) + ISNULL(st.wRollingBPlayCNY, 0) + ISNULL(st.wTelAPlayCNY, 0) + ISNULL(st.wTelBPlayCNY, 0) + ISNULL(st.wOperateAPlayCNY, 0)
					   + ISNULL(st.wOperateBPlayCNY, 0) + ISNULL(st.wEasyBetSettledAPlayCNY, 0) + ISNULL(st.wEasyBetSettledBPlayCNY, 0)
					  ) <> 0 THEN 'Y'
				  ELSE 'N'
			  END AS wHasCNY,
			  st.wLocation
		   FROM @Result AS st
		   WHERE st.wYearMth = ''
	    ) AS hr ON hr.wLocation = r.wLocation;

    SELECT * FROM @Result ORDER BY wYearMth, wLocation;

    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	   DROP TABLE #sTmpLevelList;

    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;

    IF OBJECT_ID('tempdb..#sCurrFxRate') IS NOT NULL
	   DROP TABLE #sCurrFxRate;

    IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
	   DROP TABLE #sTemp;

    IF OBJECT_ID('tempdb..#sTempGroupedOpt') IS NOT NULL
	   DROP TABLE #sTempGroupedOpt;

    IF OBJECT_ID('tempdb..#tmpAgentBalRollingDay') IS NOT NULL
	   DROP TABLE #tmpAgentBalRollingDay;

    IF OBJECT_ID('tempdb..#tmpOperateTran') IS NOT NULL
	   DROP TABLE #tmpOperateTran;

END;





GO
