SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SUNCRM_GetAgentWinLossDtl] (
    /*
		SUN CRM 1.7 GetAgentGamingProducts

		exec apiGet.SUNCRM_GetAgentWinLossDtl '1000010180'
	*/
    @pAgentCodeIn AS NVARCHAR(14)
)
AS
BEGIN

    DECLARE @Result TABLE (
	   wLocation			VARCHAR(20),
	   wCurrCode			VARCHAR(3),  -- ALL = CONVERT to HKD | CNY
	   wType				VARCHAR(10), -- A | B | Y | T
	   wWinLossRatio		DECIMAL(18, 6),
	   wWinLossRatio_LastMth DECIMAL(18, 6)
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
	   @sLastMth		  DATETIME2 = DATEADD(MONTH, -1, dbo.fnUTC8Now());

    CREATE TABLE #sYearMonth (wYearMonth VARCHAR(6));

    /*************Year Month for Agent*************/
    SELECT
	   @sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
	   @sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2)
    FROM dbo.mAgent AS ma
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SET @sStartYearMonth = CONCAT(@sYear, @sMonth);

    SELECT
	   @sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2)),
	   @sLastYearMonth = CONCAT(LEFT(CAST(@sLastMth AS VARCHAR(10)), 4), SUBSTRING(CAST(@sLastMth AS VARCHAR(10)), 6, 2));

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
    SELECT (msp.wYear + msp.wMonth)
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95 AND (msp.wYear + msp.wMonth) >= @sStartYearMonth;

    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   0 AS mAgentLevel,
	   sym.wYearMonth
    INTO #sTmpLevelList
    FROM dbo.mAgentLevel AS mal
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (mal.wEffectYearMth <= sym.wYearMonth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= sym.wYearMonth))
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn;

    WITH cteMonthRate AS
    (
	   SELECT
		  wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate
	   FROM mCurrencyPeriod
	   WHERE (wToCurrCode = 'HKD' AND wType = 'MONTH') OR (wToCurrCode = 'HKD' AND wType = 'DEFAULT')
    ),
	    cteDefaultRate AS
    (
	   SELECT
		  sym.wYearMonth AS wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate AS wFxRate_Default
	   FROM mCurrencyPeriod,
		   #sYearMonth AS sym
	   WHERE (wToCurrCode = 'HKD' AND wType = 'DEFAULT')
    )
    SELECT
	   cdr.wYearMth,
	   cdr.wCurrCode,
	   cdr.wToCurrCode,
	   cmr.wFxRate,
	   cdr.wFxRate_Default
    INTO #sCurrFxRate
    FROM cteDefaultRate cdr
    LEFT JOIN cteMonthRate cmr ON cdr.wCurrCode = cmr.wCurrCode AND cdr.wYearMth = cmr.wYearMth;


    WITH cteCustWinLoss AS
    (
	   /******************************************A Winloss*************************************************/
	   SELECT
		  (ISNULL(SUM(mabrd.wWinLossAPlayHKD), 0)) AS wWinLossHKD,
		  (ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wWinLossAPlay ELSE 0 END), 0)) AS wWinLossCNY,
		  'A' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   --FROM eCustWinLossTran ecwlt
	   FROM dbo.mAgentBalRollingDay mabrd
	   INNER JOIN dbo.ePlaceShift eps ON mabrd.wCompNo = eps.wCompNo AND mabrd.wCageCodeIn = eps.wCageCodeIn AND eps.wDate = mabrd.wDate
	   INNER JOIN dbo.mSettlePeriod msp ON eps.wCompNo = msp.wCompNo AND eps.wCageCodeIn = msp.wCageCodeIn AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON mabrd.wCompNo = mc.wCompNo
	   --LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = mabrd.wCurrCode AND scfr.wYearMth = v.wYearMonth
	   --WHERE ISNULL(wShowType, '') IN ('', 'BX')
	   --AND ecwlt.wStatus = 'C'
	   GROUP BY v.wYearMonth,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION
	   /******************************************B WinLoss*************************************************/
	   SELECT
		  (ISNULL(SUM(mabrd.wWinLossBPlayHKD), 0)) AS wWinLossHKD,
		  (ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wWinLossBPlay ELSE 0 END), 0)) AS wWinLossCNY,
		  'B' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM dbo.mAgentBalRollingDay mabrd
	   INNER JOIN dbo.mSettlePeriod msp ON (msp.wYear + msp.wMonth) = mabrd.wYearMth AND msp.wCageCodeIn = mabrd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON mabrd.wCompNo = mc.wCompNo
	   --LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = mabrd.wCurrCode AND scfr.wYearMth = v.wYearMonth
	   --WHERE ecwlt.wStatus = '4'
	   GROUP BY v.wYearMonth,
			  --ecwlt.wTelbSessionID,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION
	   /******************************************Operate WinLoss*************************************************/
	   SELECT
		  (ISNULL(SUM(ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)), 0)) AS wWinLossHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCustCurrCode = 'CNY' THEN rd.wWinLoss ELSE 0 END), 0)) AS wWinLossCNY,
		  'Y' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM dbo.eOperateTranDtl rd
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode AND scfr.wYearMth = v.wYearMonth
	   WHERE rd.wStatusPlace = 2 AND rd.wStatusOperate = 11
	   --AND rd.wRolling <> 0
	   GROUP BY v.wYearMonth,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION
	   /******************************************Foreign WinLoss*************************************************/
	   SELECT
		  --( ISNULL(SUM(ISNULL(scfr.wFxRate, scfr.wFxRate_Default) * rd.wWinLoss), 0) ) AS wWinLossHKD,
		  ISNULL(SUM(wWinLossForeignHKD), 0) AS wWinLossHKD,
		  (ISNULL(SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN mabrd.wWinLossForeign ELSE 0 END), 0)) AS wWinLossCNY,
		  'A' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  'Foreign' AS wLocation --mc.wLocation
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN dbo.mSettlePeriod msp ON (msp.wYear + msp.wMonth) = mabrd.wYearMth AND msp.wCageCodeIn = mabrd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON mabrd.wCompNo = mc.wCompNo
	   --LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode AND scfr.wYearMth = v.wYearMonth
	   --WHERE
		  --rd.wStatusPlace = 2
		 -- rd.wStatusForeign NOT IN ('4', '9')
	   --AND rd.wRolling <> 0
	   GROUP BY v.wYearMonth
    --mc.wLocation
    )
    SELECT * INTO #sCustWinLoss FROM cteCustWinLoss;

    WITH cteRolling AS
    (
	   /*******************************************A Rolling*************************************************/

	   SELECT
		  ISNULL(SUM(rd.wRollingAPlayHKD), 0) AS wRollingHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingAPlay ELSE 0 END), 0)) AS wRollingCNY,
		  'A' AS wShowType,
		  rd.wYearMth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM mAgentBalRollingDay rd
	   INNER JOIN dbo.mSettlePeriod AS msp ON (msp.wYear + msp.wMonth) = rd.wYearMth AND msp.wCageCodeIn = rd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   GROUP BY rd.wYearMth,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION

	   /*******************************************B Rolling*************************************************/

	   SELECT
		  ISNULL(SUM(rd.wRollingBPlayHKD), 0) AS wRollingHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wRollingBPlay ELSE 0 END), 0)) AS wRollingCNY,
		  'B' AS wShowType,
		  rd.wYearMth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM mAgentBalRollingDay rd
	   INNER JOIN dbo.mSettlePeriod AS msp ON (msp.wYear + msp.wMonth) = rd.wYearMth AND msp.wCageCodeIn = rd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCurrCode AND scfr.wYearMth = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   GROUP BY rd.wYearMth,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION

	   /******************************************Operate Rolling*************************************************/
	   SELECT
		  ISNULL(SUM(rd.wRolling * ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * (rd.wMutiplyPercentage / 100)), 0) AS wRollingHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCustCurrCode = 'CNY' THEN rd.wRolling ELSE 0 END), 0)) AS wRollingCNY,
		  'Y' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM dbo.eOperateTranDtl rd
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn 
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode AND scfr.wYearMth = v.wYearMonth
	   WHERE rd.wStatusPlace = 2 AND rd.wStatusOperate = 11
	   GROUP BY v.wYearMonth,
			  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	   UNION


	   /*****************************************Foregin Rolling***************************************************/
	   SELECT
		  ISNULL(SUM(rd.wForeignTranHKD), 0) AS wRollingHKD,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN rd.wForeignTran ELSE 0 END), 0)) AS wRollingCNY,
		  'A' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  'Foreign' AS wLocation --mc.wLocation
	   FROM dbo.mAgentBalRollingDay AS rd
	   INNER JOIN dbo.mSettlePeriod AS msp ON (msp.wYear + msp.wMonth) = rd.wYearMth AND msp.wCageCodeIn = rd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   GROUP BY v.wYearMonth

    --mc.wLocation
    )
    SELECT * INTO #sRolling FROM cteRolling;

	Select 'nRolling',* from #sRolling

    SELECT
	   SUM(ISNULL(#sRolling.wRollingHKD, 0)) AS wRollingHKD,
	   SUM(CASE WHEN #sRolling.wYearMonth = @sCurrentYearMonth OR #sRolling.wYearMonth = @sLastYearMonth THEN ISNULL(#sRolling.wRollingHKD, 0)ELSE 0 END) AS wRollingHKD_LastMth,
	   SUM(ISNULL(#sRolling.wRollingCNY, 0)) AS wRollingCNY,
	   SUM(CASE WHEN #sRolling.wYearMonth = @sCurrentYearMonth OR #sRolling.wYearMonth = @sLastYearMonth THEN ISNULL(#sRolling.wRollingCNY, 0)ELSE 0 END) AS wRollingCNY_LastMth,
	   SUM(ISNULL(#sCustWinLoss.wWinLossHKD, 0)) AS wWinLossHKD,
	   SUM(CASE WHEN #sCustWinLoss.wYearMonth = @sCurrentYearMonth OR #sCustWinLoss.wYearMonth = @sLastYearMonth THEN ISNULL(#sCustWinLoss.wWinLossHKD, 0)ELSE 0 END) AS wWinLossHKD_LastMth,
	   SUM(ISNULL(#sCustWinLoss.wWinLossCNY, 0)) AS wWinLossCNY,
	   SUM(CASE WHEN #sCustWinLoss.wYearMonth = @sCurrentYearMonth OR #sCustWinLoss.wYearMonth = @sLastYearMonth THEN ISNULL(#sCustWinLoss.wWinLossCNY, 0)ELSE 0 END) AS wWinLossCNY_LastMth,
	   ISNULL(#sRolling.wShowType, #sCustWinLoss.wShowType) AS wShowType,
	   --ISNULL(#sRolling.wIsTel, #sCustWinLoss.wIsTel) AS wIsTel,
	   --ISNULL(#sRolling.wYearMonth, #sCustWinLoss.wYearMonth) AS wYearMonth,
	   ISNULL(#sRolling.wLocation, #sCustWinLoss.wLocation) AS wLocation
    INTO #sTemp
    FROM #sRolling
    FULL JOIN #sCustWinLoss ON #sCustWinLoss.wLocation = #sRolling.wLocation
						 AND #sCustWinLoss.wShowType = #sRolling.wShowType
						 AND #sCustWinLoss.wYearMonth = #sRolling.wYearMonth
    GROUP BY ISNULL(#sRolling.wShowType, #sCustWinLoss.wShowType),
		   ISNULL(#sRolling.wLocation, #sCustWinLoss.wLocation);
	
	WITH cteTel AS
	(
	   SELECT
		  ISNULL(SUM(rd.wTelAPlayHKD + rd.wTelBPlayHKD), 0) AS wRollingHKD,
		  SUM(CASE WHEN rd.wYearMth = @sCurrentYearMonth OR rd.wYearMth = @sLastYearMonth THEN ISNULL((rd.wTelAPlayHKD + rd.wTelBPlayHKD), 0)ELSE 0 END) AS wRollingHKD_LastMth,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelAPlay + rd.wTelBPlay) ELSE 0 END), 0)) AS wRollingCNY,
		  SUM(CASE WHEN rd.wYearMth = @sCurrentYearMonth OR rd.wYearMth = @sLastYearMonth THEN ISNULL((CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wTelAPlay + rd.wTelBPlay) ELSE 0 END), 0)ELSE 0 END) AS wRollingCNY_LastMth,
		  ISNULL(SUM(rd.wWinLossAPlayHKD + rd.wWinLossBPlayHKD), 0) AS wWinLossHKD,
		  SUM(CASE WHEN rd.wYearMth = @sCurrentYearMonth OR rd.wYearMth = @sLastYearMonth THEN ISNULL((rd.wWinLossAPlayHKD + rd.wWinLossBPlayHKD), 0)ELSE 0 END) AS wWinLossHKD_LastMth,
		  (ISNULL(SUM(CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wWinLossAPlay + rd.wWinLossBPlay) ELSE 0 END), 0)) AS wWinLossCNY,
		  SUM(CASE WHEN rd.wYearMth = @sCurrentYearMonth OR rd.wYearMth = @sLastYearMonth THEN ISNULL((CASE WHEN rd.wCurrCode = 'CNY' THEN (rd.wWinLossAPlay + rd.wWinLossBPlay) ELSE 0 END), 0)ELSE 0 END) AS wWinLossCNY_LastMth,
		  'T' AS wShowType,
		  (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation
	   FROM dbo.mAgentBalRollingDay rd
	   INNER JOIN dbo.mSettlePeriod AS msp ON (msp.wYear + msp.wMonth) = rd.wYearMth AND msp.wCageCodeIn = rd.wCageCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCurrCode AND scfr.wYearMth = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   GROUP BY v.wYearMonth,
				(CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END)
	)
    INSERT INTO #sTemp
    SELECT
	   t.wRollingHKD,
	   t.wRollingHKD_LastMth,
	   t.wRollingCNY,
	   t.wRollingCNY_LastMth,
	   t.wWinLossHKD,
	   t.wWinLossHKD_LastMth,
	   t.wWinLossCNY,
	   t.wWinLossCNY_LastMth,
	   t.wShowType,
	   t.wLocation
    FROM cteTel t;


    SELECT 'new',* FROM #sTemp AS st;


    WITH cteLocationLst AS
    (
	   SELECT 'ALL' AS wLocation
	   UNION
	   SELECT DISTINCT mc.wLocation FROM dbo.mCompany mc WHERE mc.wStatus = 'A' AND mc.wLocation <> 'philippines'
	   UNION
	   SELECT 'Foreign'
    ),
	    cteCurrCode AS
    (
	   SELECT 'ALL' AS wCurrCode
	   UNION
	   SELECT 'CNY'
    ),
	    cteType AS
    (
	   SELECT 'A' AS wType
	   UNION
	   SELECT 'B'
	   UNION
	   SELECT 'Y'
	   UNION
	   SELECT 'T'
    )
    INSERT INTO @Result
    SELECT
	   ll.wLocation,
	   cc.wCurrCode,
	   ct.wType,
	   0 AS wWinLossRatio,
	   0 AS wWinLossRatio_LastMth
    FROM cteLocationLst ll
    JOIN cteCurrCode cc ON 1 = 1
    JOIN cteType ct ON 1 = 1;

    UPDATE @Result
    SET
	   wWinLossRatio = CASE WHEN ISNULL(st.wRollingHKD, 0) <> 0 THEN (st.wWinLossHKD / st.wRollingHKD) * 100 ELSE 0 END,
	   wWinLossRatio_LastMth = CASE WHEN ISNULL(st.wRollingHKD_LastMth, 0) <> 0 THEN (st.wWinLossHKD_LastMth / st.wRollingHKD_LastMth) * 100 ELSE 0 END
    FROM @Result
    INNER JOIN #sTemp AS st ON st.wLocation = [@Result].wLocation AND wShowType = wType
    WHERE wCurrCode = 'ALL';

    UPDATE @Result
    SET
	   wWinLossRatio = CASE WHEN ISNULL(st.wRollingCNY, 0) <> 0 THEN (st.wWinLossCNY / st.wRollingCNY) * 100 ELSE 0 END,
	   wWinLossRatio_LastMth = CASE WHEN ISNULL(st.wRollingCNY_LastMth, 0) <> 0 THEN (st.wWinLossCNY_LastMth / st.wRollingCNY_LastMth) * 100 ELSE 0 END
    FROM @Result
    INNER JOIN #sTemp AS st ON st.wLocation = [@Result].wLocation AND wShowType = wType
    WHERE wCurrCode = 'CNY';

    WITH cteALLLocation AS
    (
	   SELECT
		  SUM(st.wRollingHKD) AS wRolling,
		  SUM(st.wRollingHKD_LastMth) AS wRolling_LastMth,
		  SUM(st.wWinLossHKD) AS wWinLoss,
		  SUM(st.wWinLossHKD_LastMth) AS wWinLoss_LastMth,
		  'ALL' AS wCurrCode,
		  st.wShowType
	   FROM #sTemp AS st
	   GROUP BY st.wShowType
	   UNION
	   SELECT
		  SUM(st.wRollingCNY) AS wRolling,
		  SUM(st.wRollingCNY_LastMth) AS wRolling_LastMth,
		  SUM(st.wWinLossCNY) AS wWinLoss,
		  SUM(st.wWinLossCNY_LastMth) AS wWinLoss_LastMth,
		  'CNY' AS wCurrCode,
		  st.wShowType
	   FROM #sTemp AS st
	   GROUP BY st.wShowType
    )
    UPDATE @Result
    SET
	   wWinLossRatio = CASE WHEN ISNULL(st.wRolling, 0) <> 0 THEN (st.wWinLoss / st.wRolling) * 100 ELSE 0 END,
	   wWinLossRatio_LastMth = CASE WHEN ISNULL(st.wRolling_LastMth, 0) <> 0 THEN (st.wWinLoss_LastMth / st.wRolling_LastMth) * 100 ELSE 0 END
    FROM @Result
    INNER JOIN cteALLLocation AS st ON 'ALL' = [@Result].wLocation AND wShowType = wType AND st.wCurrCode = [@Result].wCurrCode;

    SELECT * FROM @Result;

    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	   DROP TABLE #sTmpLevelList;
    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;
    IF OBJECT_ID('tempdb..#sCurrFxRate') IS NOT NULL
	   DROP TABLE #sCurrFxRate;
    IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
	   DROP TABLE #sTemp;
    IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
	   DROP TABLE #sRolling;
    IF OBJECT_ID('tempdb..#sCustWinLoss') IS NOT NULL
	   DROP TABLE #sCustWinLoss;

END;

GO
