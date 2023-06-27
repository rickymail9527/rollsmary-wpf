SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentLastActivity]
(
    /*
		SUN CRM 1.9 GetAgentLastActivity

		exec [apiGet].[SUNCRM_GetAgentLastActivity] '1000010180'

		--2019-12-03 OP#34857 API : /apisuncrm/V1/GetAgentGiftSummary, Header的數要和Detail一致
	*/
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    

	--declare @Result TABLE  (
	--   wAgentCodeIn		    VARCHAR(14),
	--   wLastTranDt			    DATETIME2(7),
	--   wLastTranAction_Title	    NVARCHAR(10),
	--   wLastTranAction_TextColor VARCHAR(20),
	--   wLastTranAction_BGColor   VARCHAR(20),
	--   wLastCheckinDt		    DATETIME2(7),
	--   wLastCheckinDays		    INT,
	--   wLastCheckinAmtHKD	    NUMERIC(18, 4),
	--   wLastCheckinWinLossHKD    NUMERIC(18, 4),
	--   wLastCheckinRollingHKD    NUMERIC(18, 4),
	--   wCRMCompTimes		    INT,
	--   wCRMCompAmtHKD		    NUMERIC(18, 4),
	--   wDWTimesLastYear		    INT,
	--   wCheckinTimesLastYear	    INT,
	--   wCheckinTimesAll		    INT,
	--   wRollingHKDLastYear	    NUMERIC(22, 4),
	--   wRollingHKDAll		    NUMERIC(22, 4),
	--   wWinLossHKDLastYear	    NUMERIC(22, 4),
	--   wWinLossHKDAll		    NUMERIC(22, 4)
 --   );
	
	--   select * from @Result  return;


    CREATE TABLE #Result
    (
        wAgentCodeIn VARCHAR(14),
        wLastTranDt DATETIME2(7),
        wLastTranAction_Title NVARCHAR(10),
        wLastTranAction_TextColor VARCHAR(20),
        wLastTranAction_BGColor VARCHAR(20),
        wLastCheckinDt DATETIME2(7),
        wLastCheckinDays INT,
        wLastCheckinAmtHKD NUMERIC(18, 4),
        wLastCheckinWinLossHKD NUMERIC(18, 4),
        wLastCheckinRollingHKD NUMERIC(18, 4),
        wCRMCompTimes INT,
        wCRMCompAmtHKD NUMERIC(18, 4),
        wDWTimesLastYear INT,
        wCheckinTimesLastYear INT,
        wCheckinTimesAll INT,
        wRollingHKDLastYear NUMERIC(22, 4),
        wRollingHKDAll NUMERIC(22, 4),
        wWinLossHKDLastYear NUMERIC(22, 4),
        wWinLossHKDAll NUMERIC(22, 4)
    );

    CREATE TABLE #sYearMonth
    (
        wYearMonth VARCHAR(6)
    );
    CREATE CLUSTERED INDEX idx_YearMonth ON #sYearMonth (wYearMonth);


    DECLARE @sLastTranDt DATETIME2(7),
            @sLastTranAction_Title NVARCHAR(10),
            @sLastTranAction_TextColor VARCHAR(20),
            @sLastTranAction_BGColor VARCHAR(20),
            @sLastCheckinDt DATETIME2(7),
            @sLastCheckinDays INT,
            @sLastCheckinAmtHKD NUMERIC(18, 4),
            @sLastCheckinWinLossHKD NUMERIC(18, 4),
            @sLastCheckinRollingHKD NUMERIC(18, 4),
            @sCRMCompTimes INT,
            @sCRMCompAmtHKD NUMERIC(18, 4),
            @sDWTimesLastYear INT,
            @sCheckinTimesLastYear INT,
            @sCheckinTimesAll INT,
            @sRollingHKDLastYear NUMERIC(22, 4),
            @sRollingHKDAll NUMERIC(22, 4),
            @sWinLossHKDLastYear NUMERIC(22, 4),
            @sWinLossHKDAll NUMERIC(22, 4);

    DECLARE @sCurMth DATE = dbo.fnUTC8Now();
    DECLARE @sLastYear DATE = CAST(DATEADD(MONTH, -11, @sCurMth) AS DATE);


    INSERT INTO #sYearMonth
    SELECT (msp.wYear + msp.wMonth)
    FROM RollsMary.dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95
          AND msp.wEndDate >= @sLastYear
          AND msp.wStartDate <= @sCurMth;
    WITH cteEasyBetSessionID
    AS (SELECT ett.wSessionID
        FROM RollsMary.dbo.eTelebetTran ett WITH (NOLOCK)
        WHERE ett.wAgentCodeIn = @pAgentCodeIn)
    SELECT RowID,
           wAgentCodeIn,
           wInDateTime,
           wTranNo,
           wRollingKey,
           wRolling,
           wDate,
           wCurrCode,
           wPeriodCodeIn
    INTO #sAllRollTran
    FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
        LEFT JOIN cteEasyBetSessionID cebs
            ON cebs.wSessionID = rt.wTelbSessionID
    WHERE rt.wAgentCodeIn = @pAgentCodeIn
          AND cebs.wSessionID IS NULL
    UNION ALL
    SELECT RowID,
           wAgentCodeIn,
           wInDateTime,
           wTranNo,
           wRollingKey,
           wRolling,
           wDate,
           wCurrCode,
           wPeriodCodeIn
    FROM RollsMary.arch.vwRollTran art WITH (NOLOCK)
        LEFT JOIN cteEasyBetSessionID cebs
            ON cebs.wSessionID = art.wTelbSessionID
    WHERE art.wAgentCodeIn = @pAgentCodeIn
          AND cebs.wSessionID IS NULL;

    CREATE TABLE #sLastTran
    (
        wLastTranDt DATETIME2,
        wLastTranAction_Title NVARCHAR(10),
        wLastTranAction_TextColor VARCHAR(20),
        wLastTranAction_BGColor VARCHAR(20)
    );

    INSERT INTO #sLastTran
    (
        wLastTranDt,
        wLastTranAction_Title,
        wLastTranAction_TextColor,
        wLastTranAction_BGColor
    )
    (SELECT MAX(pt.CheckInDT) AS wDate,
            N'入場' AS wTitle,
            '#FFFFFF' AS wText,
            '#54b65c' AS wBG
     FROM #sAllRollTran AS ert WITH (NOLOCK)
         INNER JOIN PitTran pt
             ON pt.RollTranNo = ert.wTranNo
     WHERE ert.wAgentCodeIn = @pAgentCodeIn AND pt.RecStatus <>'D'
     UNION
     SELECT MAX(ect.wCurDateTime) AS wDate,
            N'存/取款' AS wTitle,
            '#FFFFFF' AS wText,
            '#e5b855' AS wBG
     FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
     WHERE ect.wAgentCodeIn = @pAgentCodeIn
           AND ect.wIsInternal = 'N'
     UNION
     SELECT MAX(eet.wCurDateTime) AS wDate,
            N'消費' AS wTitle,
            '#FFFFFF' AS wText,
            '#e565a3' AS wBG
     FROM RollsMary.dbo.eExpTran AS eet WITH (NOLOCK)
     WHERE eet.wExpGroup IN ( 'CRM', 'RCRM' )
           AND eet.wAgentCodeIn = @pAgentCodeIn
     UNION
     SELECT MAX(eit.wCurDateTime) AS wDate,
            N'出M' AS wTitle,
            '#FFFFFF' AS wText,
            '#50c1c9' AS wBG
     FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
     WHERE eit.wTranType IN ( 'IO', 'CIO', 'SO','PO' )
           AND eit.wAgentCodeIn = @pAgentCodeIn
     UNION
     SELECT MAX(esit.wCurDateTime) AS wDate,
            N'出M' AS wTitle,
            '#FFFFFF' AS wText,
            '#50c1c9' AS wBG
     FROM RollsMary.dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
     WHERE esit.wTranType IN ( 'SO', 'IO', 'CIO', 'TSO', 'CWO' )
           AND esit.wAgentCodeIn = @pAgentCodeIn);

    SELECT @sLastTranDt = slt.wLastTranDt,
           @sLastTranAction_Title = slt.wLastTranAction_Title,
           @sLastTranAction_TextColor = slt.wLastTranAction_TextColor,
           @sLastTranAction_BGColor = slt.wLastTranAction_BGColor
    FROM #sLastTran AS slt
    WHERE slt.wLastTranDt =
    (
        SELECT MAX(stdt.wLastTranDt) AS mdt FROM #sLastTran AS stdt
    );

    SELECT *
    INTO #sCurrCodeLst
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	;WITH ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus ='A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc1.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc1  ON ptc1.PitTranRID = pt.RowID
	    LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID		
		WHERE pt.RecStatus <> 'D'	
	)

    SELECT @sLastCheckinDt = MAX(pt.CheckInDT),
           @sLastCheckinDays = DATEDIFF(DAY, pt.CheckInDT, dbo.fnUTC8Now()),
           @sLastCheckinAmtHKD = ert.wRollingKey * ccl.wFxRate,
           @sLastCheckinWinLossHKD = ISNULL(SUM(ptsy.WinLoss) * ccl.wFxRate, 0),
           @sLastCheckinRollingHKD = ert.wRolling * ccl.wFxRate
    FROM #sAllRollTran AS ert WITH (NOLOCK)
        INNER JOIN PitTran AS pt WITH (NOLOCK)
            ON pt.RollTranNo = ert.wTranNo
		INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID  
        INNER JOIN #sLastTran
            ON wLastTranAction_Title = N'入場'
               AND wLastTranDt = pt.CheckInDT
        INNER JOIN #sCurrCodeLst ccl
            ON ccl.wCurrCode = ert.wCurrCode
		WHERE pt.RecStatus <> 'D'
    GROUP BY pt.CheckInDT,
             ert.wRollingKey,
             ptsy.WinLoss,
             ccl.wFxRate,
             ert.wRolling;

    SELECT @sDWTimesLastYear = COUNT(*)
    FROM RollsMary.dbo.eChipTran AS ect
        INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
            ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
    WHERE ect.wIsInternal = 'N'
          AND ect.wAgentCodeIn = @pAgentCodeIn
          AND ect.wDate >= @sLastYear;

    SELECT @sCheckinTimesLastYear = SUM(   CASE
                                               WHEN ert.wDate >= @sLastYear THEN
                                                   1
                                               ELSE
                                                   0
                                           END
                                       ),
           @sCheckinTimesAll = COUNT(DISTINCT ert.wTranNo)
    FROM #sAllRollTran AS ert WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
            ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
    WHERE ert.wAgentCodeIn = @pAgentCodeIn;

    SELECT @sRollingHKDLastYear = SUM(   CASE
                                             WHEN sym.wYearMonth IS NULL THEN
                                                 0
                                             ELSE
                                                 mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD
                                         END
                                     ),
           @sRollingHKDAll = SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD)
    FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mAgentLevel mal
            ON mal.wAgentCodeIn = mabrd.wAgentCodeIn
        LEFT JOIN #sYearMonth sym
            ON sym.wYearMonth = mabrd.wYearMth
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
          AND mabrd.wYearMth >= mal.wEffectYearMth
          AND
          (
              mabrd.wYearMth <= mal.wExpireYearMth
              OR mal.wExpireYearMth = ''
          );


    -- winloss
    SELECT @sWinLossHKDLastYear = SUM(   CASE
                                             WHEN sym.wYearMonth IS NULL THEN
                                                 0
                                             ELSE
                                                 mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD
                                         END
                                     ),
           @sWinLossHKDAll = SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD)
    FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd WITH (NOLOCK)
        LEFT JOIN #sYearMonth sym
            ON sym.wYearMonth = mabrd.wYearMth
    WHERE mabrd.wAgentCodeIn = @pAgentCodeIn;


    SET @sWinLossHKDLastYear
        = @sWinLossHKDLastYear
          + ISNULL(
            (
                SELECT SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
                FROM RollsMary.opt.eOPTranDtlSection rd
                WHERE rd.wAgentCodeIn = @pAgentCodeIn
                      AND rd.wDate >= @sLastYear
            ),
            0
                  );

    SET @sWinLossHKDAll
        = @sWinLossHKDAll
          + ISNULL(
            (
                SELECT SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
                FROM RollsMary.opt.eOPTranDtlSection rd
                WHERE rd.wAgentCodeIn = @pAgentCodeIn
            ),
            0
                  );

	--2019-12-03 OP#34857 API : /apisuncrm/V1/GetAgentGiftSummary, Header的數要和Detail一致
    SELECT TOP 1
        @sCRMCompAmtHKD = ISNULL(SUM(ISNULL(g.wAmount, 0) * ISNULL(ccl.wFxRate_Mth,1)),0),
        @sCRMCompTimes = ISNULL(SUM(   CASE
                                           WHEN g.wOriActionType IN ('', 'C', 'COMPLETE', 'EX', 'OPEN') THEN
                                               1
                                           WHEN g.wOriActionType IN ('REFUND', 'RF') THEN
                                               -1
                                           ELSE
                                               0
                                       END
                                   ),
                                0
                               )
    FROM CRM.dbo.eGift g
        LEFT JOIN #sCurrCodeLst ccl
            ON ccl.wCurrCode = g.wCurrCode
    WHERE g.wReqAgentCodeIn = @pAgentCodeIn
		  AND g.wType = '02'
          --AND wDate > '2017-01-01' -- 180126 17:53 Terry 要開戶至今
          --AND g.wIsReceived = 'Y'
          AND g.wStatus = 'A';

    INSERT INTO #Result
    (
        wAgentCodeIn,
        wLastTranDt,
        wLastTranAction_Title,
        wLastTranAction_TextColor,
        wLastTranAction_BGColor,
        wLastCheckinDt,
        wLastCheckinDays,
        wLastCheckinAmtHKD,
        wLastCheckinWinLossHKD,
        wLastCheckinRollingHKD,
        wCRMCompTimes,
        wCRMCompAmtHKD,
        wDWTimesLastYear,
        wCheckinTimesLastYear,
        wCheckinTimesAll,
        wRollingHKDLastYear,
        wRollingHKDAll,
        wWinLossHKDLastYear,
        wWinLossHKDAll
    )
    SELECT @pAgentCodeIn AS wAgentCodeIn,
           @sLastTranDt AS wLastTranDt,
           @sLastTranAction_Title AS wLastTranAction_Title,
           @sLastTranAction_TextColor AS wLastTranAction_TextColor,
           @sLastTranAction_BGColor AS wLastTranAction_BGColor,
           @sLastCheckinDt AS wLastCheckinDt,
           @sLastCheckinDays AS wLastCheckinDays,
           @sLastCheckinAmtHKD AS wLastCheckinAmtHKD,
           @sLastCheckinWinLossHKD * (-1) AS wLastCheckinWinLossHKD, --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
           @sLastCheckinRollingHKD AS wLastCheckinRollingHKD,
           @sCRMCompTimes AS wCRMCompTimes,
           @sCRMCompAmtHKD AS wCRMCompAmtHKD,
           @sDWTimesLastYear AS wDWTimesLastYear,
           @sCheckinTimesLastYear AS wCheckinTimesLastYear,
           @sCheckinTimesAll AS wCheckinTimesAll,
           @sRollingHKDLastYear AS wRollingHKDLastYear,
           @sRollingHKDAll AS wRollingHKDAll,
           @sWinLossHKDLastYear * (-1)  AS wWinLossHKDLastYear,
           @sWinLossHKDAll * (-1)  AS wWinLossHKDAll;

    SELECT *
    FROM #Result AS r;

    IF OBJECT_ID('tempdb..#sCurrCodeLst') IS NOT NULL
        DROP TABLE #sCurrCodeLst;

    IF OBJECT_ID('tempdb..#sLastTran') IS NOT NULL
        DROP TABLE #sLastTran;

    IF OBJECT_ID('tempdb..#Result') IS NOT NULL
        DROP TABLE #Result;

    IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
        DROP TABLE #sAllRollTran;

    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
        DROP TABLE #sYearMonth;

END;






GO
