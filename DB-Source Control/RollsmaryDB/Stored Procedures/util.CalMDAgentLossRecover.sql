SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CalMDAgentLossRecover] (
    @pAgentCodeIn AS VARCHAR(14),
    @pCurDate AS	 DATE
)
AS
--DECLARE
--	@pAgentCodeIn AS VARCHAR(14) = '',
--	@pCurDate AS	 DATE = GETDATE();
BEGIN
    SET NOCOUNT ON;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    WITH cteAllRollTranDtl AS
    (
	   SELECT
		  mabrd.wAgentCodeIn,
		  mabrd.wDate,
		  (mabrd.wRollingAPlay + mabrd.wRollingBPlay + mabrd.wForeignTran) AS wRolling,
		  mabrd.wYearMth
	   FROM dbo.mAgentBalRollingDay AS mabrd WITH (NOLOCK)
	   WHERE (mabrd.wRollingAPlay + mabrd.wRollingBPlay + mabrd.wForeignTran) > 0
	   UNION ALL
	   SELECT
		  eotds.wAgentCodeIn,
		  eotds.wDate,
		  eotds.wRolling,
		  SUBSTRING(eotds.wPeriodCodeIn, 4, 6) AS wYearMth
	   FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
	   WHERE eotds.wStatusOperate NOT IN ('4', '9')
		    AND eotds.wRolling > 0
    )
    SELECT
	   d.RN,
	   d.wAgentCodeIn,
	   d.wDate
    INTO #sAllRolling
    FROM
    (   SELECT
		  0 AS RN,
		  ma.wAgentCodeIn,
		  IIF(ISNULL(malr.wLastRollDate, '1900-01-01') = '1900-01-01', IIF(CAST(ma.wCreateDate AS DATE) > @pCurDate, @pCurDate, CAST(ma.wCreateDate AS DATE)), malr.wLastRollDate) AS wDate
	   FROM dbo.mAgent AS ma WITH (NOLOCK)
	   LEFT JOIN dbo.mAgentLossRecover AS malr ON malr.wAgentCodeIn = ma.wAgentCodeIn
	   WHERE (   ma.wAgentCodeIn = ISNULL(@pAgentCodeIn, '')
			   OR ISNULL(@pAgentCodeIn, '') = ''
		    )
	   UNION
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY mal.wLvlAgentCodeIn ORDER BY ertd.wDate) AS RN,
		  mal.wLvlAgentCodeIn AS wAgentCodeIn,
		  ertd.wDate
	   FROM cteAllRollTranDtl AS ertd
	   INNER JOIN dbo.mAgentLevel AS mal ON (   mal.wAgentCodeIn = ertd.wAgentCodeIn
									    AND mal.wEffectYearMth <= ertd.wYearMth
									    AND (	  mal.wExpireYearMth IS NULL
											  OR mal.wExpireYearMth = ''
											  OR mal.wExpireYearMth >= ertd.wYearMth
										   )
									    AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
									)
									OR (	  mal.wAgentCodeIn = ertd.wAgentCodeIn
										  AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
										  AND (	mal.wExpireYearMth IS NULL
												OR mal.wExpireYearMth = ''
												OR mal.wExpireYearMth >= ertd.wYearMth
									    )
									   )
	   LEFT JOIN dbo.mAgentLossRecover AS malr2 ON malr2.wAgentCodeIn = mal.wLvlAgentCodeIn
	   WHERE ertd.wRolling > 0
		    AND (	  mal.wLvlAgentCodeIn = ISNULL(@pAgentCodeIn, '')
				  OR ISNULL(@pAgentCodeIn, '') = ''
			   )
		    AND (ertd.wDate
		    BETWEEN ISNULL(malr2.wLastRollDate, '1900-01-01') AND @pCurDate
			   )
	   GROUP BY ertd.wDate,
			  mal.wLvlAgentCodeIn
    ) AS d;

    --INSERT INTO #sAllRolling SELECT COUNT(1), sar.wAgentCodeIn, @sNow FROM #sAllRolling AS sar GROUP BY sar.wAgentCodeIn;

    WITH cteData AS
    (
	   SELECT sar.RN, sar.wAgentCodeIn, sar.wDate, 0 AS wDayDiff FROM #sAllRolling AS sar WHERE RN = 0
	   UNION ALL
	   SELECT
		  sar.RN,
		  d.wAgentCodeIn,
		  sar.wDate,
		  DATEDIFF(DAY, d.wDate, sar.wDate) AS wDayDiff
	   FROM #sAllRolling AS sar
	   INNER JOIN cteData AS d ON d.RN + 1 = sar.RN
							AND d.wAgentCodeIn = sar.wAgentCodeIn
    )
    SELECT d.* INTO #sAllDayDiff FROM cteData AS d
    OPTION (MAXRECURSION 0);

    --SELECT * FROM #sAllDayDiff AS sadd WHERE sadd.wAgentCodeIn = @pAgentCodeIn ORDER BY sadd.wAgentCodeIn, sadd.RN;

    SELECT
	   sadd.wAgentCodeIn,
	   COUNT(IIF(sadd.wDayDiff > 90 AND sadd.wDayDiff <= 180, 1, NULL)) AS w90DaysLost,
	   COUNT(IIF(sadd.wDayDiff > 180, 1, NULL)) AS w180DaysLost,
	   COUNT(IIF(sadd.wDayDiff > 90, 1, NULL))/* - IIF(ISNULL(DATEDIFF(DAY, MAX(sadd.wDate), @pCurDate), 0) > 90, 1, 0)*/ AS wRecovery,
	   STUFF((SELECT ',' + CONCAT(CAST(sadd2.wDate AS VARCHAR(50)), '|', CAST(sadd2.wDayDiff AS VARCHAR(10))) FROM #sAllDayDiff AS sadd2 WHERE sadd2.wDayDiff > 90 AND sadd2.wAgentCodeIn = sadd.wAgentCodeIn FOR XML PATH('')),1,1, '') AS wRecoveryDateStr,
	   MAX(sadd.wDate) AS wLastRollDate,
	   ISNULL(DATEDIFF(DAY, MAX(sadd.wDate), @pCurDate), 0) AS wDaysPassAfterLastRoll
    INTO #sTmpResult
    FROM #sAllDayDiff AS sadd
    INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = sadd.wAgentCodeIn
    LEFT JOIN dbo.mAgentCredit AS mac WITH (NOLOCK) ON mac.wAgentCodeIn = @pAgentCodeIn
											AND mac.wDate = sadd.wDate
    LEFT JOIN dbo.mAgentIdentity AS mai ON mai.wAgentCodeIn = sadd.wAgentCodeIn AND mai.wType = 'BOSS_SPECIAL' AND mai.wValue = 'Y'
    WHERE ISNULL(mac.wCapitalAmt, 0) = 0
		AND ISNULL(mac.wCreditAmt, 0) = 0
		AND ISNULL(mac.wCreditCapitalAmt, 0) = 0
		AND ISNULL(mac.wMasterCasinoCreditAmt, 0) = 0
		AND mai.RowID IS NULL
		AND mae.wStopM = 'N'
		AND mae.wCreditBlackList = 'N'
    GROUP BY sadd.wAgentCodeIn;

    --SELECT * FROM #sTmpResult AS strr WHERE strr.wRecoveryDateStr IS NOT NULL ORDER BY strr.wAgentCodeIn;

    UPDATE
	   malr
    SET
	   malr.w90DaysLost = malr.w90DaysLost + sadd.w90DaysLost,	  /*(CASE
	                                           										  WHEN malr.wDaysPassAfterLastRoll <= 90
	                                           											  AND sadd.wDaysPassAfterLastRoll > 90
	                                           											  AND sadd.wDaysPassAfterLastRoll <= 180 THEN 1
	                                           										  WHEN malr.wDaysPassAfterLastRoll <= 180
	                                           											  AND sadd.wDaysPassAfterLastRoll > 180 THEN -1
	                                           										  ELSE 0
	                                           									  END
	                                           									 )*/
	   malr.w180DaysLost = malr.w180DaysLost + sadd.w180DaysLost, /*IIF(malr.wDaysPassAfterLastRoll <= 180 AND sadd.wDaysPassAfterLastRoll > 180, 1, 0)*/
	   malr.wLastRollDate = sadd.wLastRollDate,
	   malr.wDaysPassAfterLastRoll = sadd.wDaysPassAfterLastRoll,
	   malr.wRecovery = malr.w90DaysLost + sadd.w90DaysLost + malr.w180DaysLost + sadd.w180DaysLost
					/*- IIF(sadd.wDaysPassAfterLastRoll <= 90 AND (malr.w90DaysLost + sadd.w90DaysLost + malr.w180DaysLost + sadd.w180DaysLost) > 0, 0, 1)*/,
	   malr.wUpdDt = @sNow
    FROM dbo.mAgentLossRecover AS malr
    INNER JOIN #sTmpResult AS sadd ON sadd.wAgentCodeIn = malr.wAgentCodeIn
    WHERE 1 = 1;

    INSERT INTO dbo.mAgentLossRecover (   wAgentCodeIn,
								   w90DaysLost,
								   w180DaysLost,
								   wRecovery,
								   wLastRollDate,
								   wDaysPassAfterLastRoll,
								   wUpdDt
							    )
    SELECT
	   sadd.wAgentCodeIn,
	   sadd.w90DaysLost,					  /* + IIF(sadd.wDaysPassAfterLastRoll > 90 AND sadd.wDaysPassAfterLastRoll <= 180, 1, 0)*/
	   sadd.w180DaysLost,					  /* + IIF(sadd.wDaysPassAfterLastRoll > 180, 1, 0)*/
	   IIF(sadd.wRecovery < 0, 0, sadd.wRecovery), /* + IIF(sadd.wDaysPassAfterLastRoll > 90, 1, 0)*/
	   sadd.wLastRollDate,
	   sadd.wDaysPassAfterLastRoll,
	   @sNow
    FROM #sTmpResult AS sadd
    LEFT JOIN dbo.mAgentLossRecover AS malr ON malr.wAgentCodeIn = sadd.wAgentCodeIn
    WHERE malr.wAgentCodeIn IS NULL;

	INSERT INTO dbo.mAgentLossRecoverDtl
	(
	    wAgentCodeIn,
	    wRecoveryDate,
		wDaysLost,
		wUpdDt
	)
	SELECT str.wAgentCodeIn,
           SUBSTRING(ss.value, 0, 11) AS wRecoveryDate,
		   SUBSTRING(ss.value, 12, 10) AS wDaysLost,
		   @sNow
	FROM #sTmpResult AS str
	CROSS APPLY STRING_SPLIT(str.wRecoveryDateStr, ',') AS ss
	ORDER BY ss.value, str.wAgentCodeIn;

    --SELECT * FROM dbo.mAgentLossRecover AS malr;

    IF OBJECT_ID('tempdb..#sAllRolling') IS NOT NULL
	   DROP TABLE #sAllRolling;
    IF OBJECT_ID('tempdb..#sAllDayDiff') IS NOT NULL
	   DROP TABLE #sAllDayDiff;
    IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
	   DROP TABLE #sTmpResult;
END;




GO
