SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    下數禮遇功能
*/
CREATE PROCEDURE [spq].[GetSuggestCompAmount] (
    @pAgentCodeIn	    VARCHAR(14),
    @pYearMth		    VARCHAR(6),
    @pCompAmount	    NUMERIC(18, 4) OUTPUT,
    @pThisMthCompAmount NUMERIC(18, 4) OUTPUT -- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
)
AS
BEGIN
    SET NOCOUNT ON;
	--DECLARE @sResult TABLE (
	--	CompAmount	    NUMERIC(18, 4),
	--	ThisMthCompAmount NUMERIC(18, 4)
	--)
	--SELECT * FROM @sResult; RETURN;

    CREATE TABLE #sCommRate (
	   wYearMth	    VARCHAR(6),
	   wCompNo	    INT,
	   wCageCodeIn	    VARCHAR(14),
	   wRollTypeCode   VARCHAR(10),
	   wPlayType	    VARCHAR(5),
	   wChipCode	    VARCHAR(10),
	   wCurrCode	    VARCHAR(3),
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wCommRate	    DECIMAL(18, 6),
	   wDrinkRate	    DECIMAL(18, 6),
	   wIsRewards	    VARCHAR(1)
    );

    CREATE TABLE #sTmpCommRate (
	   wCompNo	    INT,
	   wCageCodeIn	    VARCHAR(14),
	   wRollTypeCode   VARCHAR(10),
	   wPlayType	    VARCHAR(5),
	   wChipCode	    VARCHAR(10),
	   wCurrCode	    VARCHAR(3),
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wCommRate	    DECIMAL(18, 6),
	   wDrinkRate	    DECIMAL(18, 6),
	   wIsRewards	    VARCHAR(1)
    );

    DECLARE
	   @sLoopStart	 INT = 1,
	   @sRecordCnt	 INT = 0,
	   @sTmpYearMth VARCHAR(6);

    SELECT msp.*
    INTO #sSettlePeriod
    FROM dbo.mAgent AS ma
    INNER JOIN dbo.mSettlePeriod AS msp ON msp.wStartDateTime
								   BETWEEN ma.wCreateDate AND dbo.fnUTC8Now()
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    --SELECT * FROM #sSettlePeriod AS ssp;

    -- Get All YearMth started from agent created
    SELECT
	   ROW_NUMBER() OVER (ORDER BY ssp.wYear, ssp.wMonth) AS RN,
	   ssp.wYear,
	   ssp.wMonth
    INTO #sAllYearMth
    FROM #sSettlePeriod AS ssp
    GROUP BY ssp.wYear,
		   ssp.wMonth;

    --SELECT * FROM #sAllYearMth AS saym;

    SELECT @sRecordCnt = COUNT(1)FROM #sAllYearMth AS saym;

    --SELECT @sRecordCnt;

    -- Get All CommRate
    WHILE (@sLoopStart < @sRecordCnt)
    BEGIN
	   TRUNCATE TABLE #sTmpCommRate;

	   SELECT @sTmpYearMth = saym.wYear + saym.wMonth FROM #sAllYearMth AS saym WHERE saym.RN = @sLoopStart;

	   INSERT INTO #sTmpCommRate EXEC spq.GetCommRate_Settlement 0, '', @sTmpYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'N';

	   INSERT INTO #sCommRate (	wYearMth,
							wCompNo,
							wCageCodeIn,
							wRollTypeCode,
							wPlayType,
							wChipCode,
							wCurrCode,
							wAgentCodeIn,
							wLvlAgentCodeIn,
							wCommRate,
							wDrinkRate,
							wIsRewards
						 )
	   SELECT
		  @sTmpYearMth,
		  stcr.wCompNo,
		  stcr.wCageCodeIn,
		  stcr.wRollTypeCode,
		  stcr.wPlayType,
		  stcr.wChipCode,
		  stcr.wCurrCode,
		  stcr.wAgentCodeIn,
		  stcr.wLvlAgentCodeIn,
		  stcr.wCommRate,
		  stcr.wDrinkRate,
		  stcr.wIsRewards
	   FROM #sTmpCommRate AS stcr
	   WHERE stcr.wRollTypeCode = 'C';

	   SET @sLoopStart += 1;
    END;

    --SELECT * FROM #sCommRate AS scr;

    -- Get Rolling, WinLoss from Month staging table
    SELECT
	   mabrm.wCompNo,
	   mabrm.wCageCodeIn,
	   mabrm.wYearMth,
	   mabrm.wCurrCode,
	   SUM(mabrm.wRollingAPlayHKD_WithoutInstant) AS wRollingAPlayHKD_WithoutInstant,
	   SUM(mabrm.wRollingAPlayTypeCHKD_WithoutInstant) AS wRollingAPlayTypeCHKD_WithoutInstant,
	   SUM(mabrm.wWinLossAPlayHKD) AS wWinLossAPlayHKD
    INTO #sAgentRollingBal
    FROM dbo.mAgentBalRollingMonth AS mabrm
    WHERE mabrm.wAgentCodeIn = @pAgentCodeIn
    GROUP BY mabrm.wCompNo,
		   mabrm.wCageCodeIn,
		   mabrm.wYearMth,
		   mabrm.wCurrCode;

    --SELECT * FROM #sAgentRollingBal AS sarb ORDER BY sarb.wYearMth, sarb.wCompNo, sarb.wCageCodeIn;

    -- Result
    WITH cteData AS
    (
	   SELECT
		  sarb.wCompNo,
		  sarb.wCageCodeIn,
		  sarb.wYearMth,
		  sarb.wCurrCode,
		  sarb.wRollingAPlayHKD_WithoutInstant,
		  sarb.wRollingAPlayTypeCHKD_WithoutInstant,
		  sarb.wWinLossAPlayHKD,
		  wCashRollComm = sarb.wRollingAPlayTypeCHKD_WithoutInstant * ISNULL(scr.wCommRate, 0) /*0.0105*/
	   FROM #sAgentRollingBal AS sarb
	   LEFT JOIN #sCommRate AS scr ON scr.wCompNo = sarb.wCompNo
							    AND scr.wCageCodeIn = sarb.wCageCodeIn
							    AND scr.wYearMth = sarb.wYearMth
							    AND scr.wCurrCode = sarb.wCurrCode
    ),
	    cteDataSum AS
    (
	   SELECT
		  SUM(d.wRollingAPlayHKD_WithoutInstant) AS wTtlRolling,
		  SUM(d.wRollingAPlayTypeCHKD_WithoutInstant) AS wTtlCashRolling,
		  SUM(d.wWinLossAPlayHKD) AS wTtlWinLoss,
		  SUM(d.wCashRollComm) AS wTtlCashRollComm,
		  SUM(IIF(wYearMth = @pYearMth, d.wRollingAPlayHKD_WithoutInstant, 0)) AS wCurRolling,
		  SUM(IIF(wYearMth = @pYearMth, d.wRollingAPlayTypeCHKD_WithoutInstant, 0)) AS wCurCashRolling,
		  SUM(IIF(wYearMth = @pYearMth, d.wWinLossAPlayHKD, 0)) AS wCurWinLoss,
		  SUM(IIF(wYearMth = @pYearMth, d.wCashRollComm, 0)) AS wCurCashRollComm
	   FROM cteData AS d
    ),
	    cteTmpResult AS
    (
	   SELECT
		  (IIF(ds.wTtlRolling = 0, 0, ds.wTtlCashRolling / ds.wTtlRolling) * ds.wTtlWinLoss - ds.wTtlCashRollComm) * 0.001 * -1 AS wTtlCompAmount,
		  ds.wTtlRolling,
		  ds.wTtlCashRolling,
		  ds.wTtlWinLoss,
		  IIF(ds.wTtlRolling = 0, 0, ds.wTtlCashRolling / ds.wTtlRolling) * ds.wTtlWinLoss AS wTtlCashWinLoss,
		  ds.wTtlCashRollComm,
		  (IIF(ds.wCurRolling = 0, 0, ds.wCurCashRolling / ds.wCurRolling) * ds.wCurWinLoss - ds.wCurCashRollComm) * 0.001 * -1 AS wCurMthCompAmount,
		  ds.wCurRolling,
		  ds.wCurCashRolling,
		  ds.wCurWinLoss,
		  IIF(ds.wCurRolling = 0, 0, ds.wCurCashRolling / ds.wCurRolling) * ds.wCurWinLoss AS wCurCashWinLoss,
		  ds.wCurCashRollComm
	   FROM cteDataSum AS ds
    )
    SELECT @pCompAmount = ctr.wTtlCompAmount, @pThisMthCompAmount = wCurMthCompAmount FROM cteTmpResult AS ctr;

    IF OBJECT_ID('tempdb..#sTmpCommRate') IS NOT NULL
	   DROP TABLE #sTmpCommRate;
    IF OBJECT_ID('tempdb..#sCommRate') IS NOT NULL
	   DROP TABLE #sCommRate;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sAllYearMth') IS NOT NULL
	   DROP TABLE #sAllYearMth;
    IF OBJECT_ID('tempdb..#sAgentRollingBal') IS NOT NULL
	   DROP TABLE #sAgentRollingBal;
END;







GO
