SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentGamingProducts] (
    /*
		SUN CRM 1.7 GetAgentGamingProducts

		EXEC [apiGet].[SUNCRM_GetAgentGamingProducts] '1000010180'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    --For dbml
    
	--DECLARE @sTemp TABLE(
	--	wLocation varchar(30),
	--	wHasLocation char(1),
	--	wHasCNY char(1),
	--	wHasAPlay char(1),
	--	wHasBPlay char(1),
	--	wHasOperate char(1),
	--	wHasTelb char(1)
		
	--)
	--SELECT * FROM @sTemp
	--RETURN;
	

    DECLARE
	   @sYear			  VARCHAR(4),
	   @sMonth		  VARCHAR(2),
	   @sStartYearMonth	  VARCHAR(6),
	   @sCurrentYearMonth VARCHAR(6),
	   @sLastYearMonth	  VARCHAR(6),
	   @sNow			  DATETIME2 = dbo.fnUTC8Now(),
	   @sLastMth		  DATETIME2 = DATEADD(MONTH, -1, dbo.fnUTC8Now());

	DECLARE @sAgentType VARCHAR(15)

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
    /*************Year Month for Agent*************/

	SELECT @sAgentType = IIF(ma.wAgentType IN ('AGENT','GAMBLERS'), ma.wAgentType, 'GAMBLERS')
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn 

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
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND 
	      (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @pAgentCodeIn));
		  

    WITH cteForeign AS
    (
	   SELECT
		  eftd.wCompNo,
		  SUM(CASE WHEN eftd.RowID IS NOT NULL THEN 1 ELSE 0 END) AS wHasForeign,
		  SUM(CASE WHEN mfgs.wCurrCode = 'CNY' AND eftd.RowID IS NOT NULL THEN 1 ELSE 0 END) AS wHasCNYForeign
	   FROM dbo.eForeignTranDtl AS eftd
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
	   INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK) ON eftd.wGameSite = mfgs.wGameSiteCode
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = eftd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   WHERE eftd.wStatusForeign NOT IN ('4', '9')
	   GROUP BY eftd.wCompNo
    ),
	    cteOperate AS
    (
	   SELECT
		  eot.wCompNo,
		  SUM(CASE WHEN eot.RowID IS NOT NULL THEN 1 ELSE 0 END) AS wHasOperate
	   FROM opt.eOPTranDtlSection AS eot
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eot.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = eot.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   WHERE eot.wStatusPlace = 2 AND eot.wStatusOperate = 11
	   GROUP BY eot.wCompNo
    ),
	   cteAgentBalRolling AS
    (
	   SELECT mabrd.wAgentCodeIn, 
	   mabrd.wYearMth, 
	   mabrd.wCompNo,
	   mabrd.wCurrCode, 
	   mabrd.wRollingAPlay, 
	   mabrd.wRollingBPlay, 
	   mabrd.wTelAPlay, 
	   mabrd.wTelBPlay
	   FROM dbo.mAgentBalRollingMonth AS mabrd
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrd.wAgentCodeIn AND mabrd.wYearMth = v.wYearMonth
    )
    SELECT
	   (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation,
	   SUM(CASE WHEN mabrd.wCurrCode = 'CNY' THEN 1 ELSE 0 END) AS wHasCNY,
	   SUM(CASE WHEN mabrd.wRollingAPlay <> 0 THEN 1 ELSE 0 END) AS wHasAPlay,
	   SUM(CASE WHEN mabrd.wRollingBPlay <> 0 THEN 1 ELSE 0 END) AS wHasBPlay,
	   SUM(CASE WHEN (mabrd.wTelAPlay + mabrd.wTelBPlay) <> 0 THEN 1 ELSE 0 END) AS wHasTelb,
	   ISNULL(MAX(cf.wHasForeign), 0) AS wHasForeign,
	   ISNULL(MAX(cf.wHasCNYForeign), 0) AS wHasCNYForeign,
	   ISNULL(MAX(co.wHasOperate), 0) AS wHasOperate
    INTO #sSummaryLst
    FROM cteAgentBalRolling AS mabrd    
    INNER JOIN dbo.mCompany mc ON mabrd.wCompNo = mc.wCompNo
    LEFT JOIN cteForeign cf ON cf.wCompNo = mc.wCompNo
    LEFT JOIN cteOperate co ON co.wCompNo = mc.wCompNo
    --WHERE mabrd.wAgentCodeIn = @pAgentCodeIn
    GROUP BY (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END);

    --SELECT * FROM #sSummaryLst AS ssl; RETURN

    IF EXISTS (SELECT 1 FROM #sSummaryLst AS ssl WHERE wHasForeign > 0)
    BEGIN
	   INSERT INTO #sSummaryLst
	   SELECT
		  'FOREIGN' AS wLocation,
		  ISNULL(SUM(wHasCNYForeign), 0) AS wHasCNY,
		  ISNULL(SUM(wHasForeign), 0) AS wHasAPlay,
		  0 AS wHasBPlay,
		  0 AS wHasTelb,
		  ISNULL(SUM(wHasForeign), 0) AS wHasForeign,
		  ISNULL(SUM(wHasCNYForeign), 0) AS wHasCNYForeign,
		  0 AS wHasOperate
	   FROM #sSummaryLst sl
	   WHERE wHasForeign > 0;
    END


    --SELECT * FROM #sSummaryLst

    ;
    WITH cteLocationLst AS
    (
	   SELECT DISTINCT (CASE WHEN mc.wLocation = 'philippines' THEN 'manila' ELSE mc.wLocation END) AS wLocation FROM dbo.mCompany mc WHERE mc.wStatus = 'A' --AND mc.wLocation <> 'philippines'
	   UNION
	   SELECT 'FOREIGN'
    )
    SELECT
	   ll.wLocation,
	   CASE WHEN sl.wLocation IS NOT NULL THEN 'Y' ELSE 'N' END AS wHasLocation,
	   CASE WHEN sl.wHasCNY > 0 THEN 'Y' ELSE 'N' END AS wHasCNY,
	   CASE WHEN sl.wHasAPlay > 0 THEN 'Y' ELSE 'N' END AS wHasAPlay,
	   CASE WHEN sl.wHasBPlay > 0 THEN 'Y' ELSE 'N' END AS wHasBPlay,
	   CASE WHEN sl.wHasOperate > 0 THEN 'Y' ELSE 'N' END AS wHasOperate,
	   CASE WHEN sl.wHasTelb > 0 THEN 'Y' ELSE 'N' END AS wHasTelb
    --,CASE WHEN (SELECT SUM(wHasCNY) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasCNY
    --,CASE WHEN (SELECT SUM(wHasAPlay) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasAplay
    --,CASE WHEN (SELECT SUM(wHasBPlay) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasBPlay
    --,CASE WHEN (SELECT SUM(wHasOperate) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasOperate
    --,CASE WHEN (SELECT SUM(wHasForeign) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasForeign
    --,CASE WHEN (SELECT SUM(wHasTelb) FROM #sSummaryLst) > 0 THEN 'Y' ELSE 'N' END AS wHasTelb
    FROM cteLocationLst ll
    LEFT JOIN #sSummaryLst sl ON ll.wLocation = sl.wLocation;



    IF OBJECT_ID('tempdb..#sSummaryLst') IS NOT NULL
	   DROP TABLE #sSummaryLst;


END;
GO
