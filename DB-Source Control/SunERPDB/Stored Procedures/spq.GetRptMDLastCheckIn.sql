SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDLastCheckIn]
(
	@pAgentCodeIn VARCHAR(14) = ''
)
AS
BEGIN
	/*
	exec [spq].[GetRptMDLastCheckIn] '1000010180'

	ref: [apiGet].[SUNCRM_GetAgentLastActivity]
	*/

	SET NOCOUNT ON;

	--Declare @result table (
	--	wLastCheckinDt	DATETIME2(7),
	--	wCurrCode	varchar(3),
	--	wRollingKey	numeric(22,4),
	--	wWinLoss	numeric(22,4),
	--	wHasComp INT
	--)
	--select * from @result return;

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

	CREATE TABLE #Result
    (
        -- wAgentCodeIn VARCHAR(14),
        -- wLastTranDt DATETIME2(7),
        -- wLastTranAction_Title NVARCHAR(10),
        -- wLastTranAction_TextColor VARCHAR(20),
        -- wLastTranAction_BGColor VARCHAR(20),
        wLastCheckinDt DATETIME2(7),
        -- wLastCheckinDays INT,
        wLastCheckinAmtHKD NUMERIC(18, 4),
        -- wLastCheckinWinLossHKD NUMERIC(18, 4),
        -- wLastCheckinRollingHKD NUMERIC(18, 4),
        -- wCRMCompTimes INT,
        -- wCRMCompAmtHKD NUMERIC(18, 4),
        -- wDWTimesLastYear INT,
        -- wCheckinTimesLastYear INT,
        -- wCheckinTimesAll INT,
        -- wRollingHKDLastYear NUMERIC(22, 4),
        -- wRollingHKDAll NUMERIC(22, 4),
        wWinLossHKDLastYear NUMERIC(22, 4),
        wWinLossHKDAll NUMERIC(22, 4),
		wCurrCode VARCHAR(3)
    );

    CREATE TABLE #sYearMonth
    (
        wYearMonth VARCHAR(6)
    );
    CREATE CLUSTERED INDEX idx_YearMonth ON #sYearMonth (wYearMonth);

    DECLARE
        -- @sLastTranDt DATETIME2(7),
        -- @sLastTranAction_Title NVARCHAR(10),
        -- @sLastTranAction_TextColor VARCHAR(20),
        -- @sLastTranAction_BGColor VARCHAR(20),
        @sLastCheckinDt DATETIME2(7),
        -- @sLastCheckinDays INT,
        @sLastCheckinAmtHKD NUMERIC(18, 4),
        -- @sLastCheckinWinLossHKD NUMERIC(18, 4),
        -- @sLastCheckinRollingHKD NUMERIC(18, 4),
        -- @sCRMCompTimes INT,
        -- @sCRMCompAmtHKD NUMERIC(18, 4),
        @sDWTimesLastYear INT,
        -- @sCheckinTimesLastYear INT,
        @sCheckinTimesAll INT,
        -- @sRollingHKDLastYear NUMERIC(22, 4),
        @sRollingHKDAll NUMERIC(22, 4),
        @sWinLossHKDLastYear NUMERIC(22, 4),
        @sWinLossHKDAll NUMERIC(22, 4),
        @sCurrCode VARCHAR(3);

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
        WHERE ett.wAgentCodeIn = @sAgentCodeIn)


        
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
    WHERE rt.wAgentCodeIn = @sAgentCodeIn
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
    WHERE art.wAgentCodeIn = @sAgentCodeIn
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
     WHERE ert.wAgentCodeIn = @sAgentCodeIn
     UNION
     SELECT MAX(ect.wCurDateTime) AS wDate,
            N'存/取款' AS wTitle,
            '#FFFFFF' AS wText,
            '#e5b855' AS wBG
     FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
     WHERE ect.wAgentCodeIn = @sAgentCodeIn
           AND ect.wIsInternal = 'N'
     UNION
     SELECT MAX(eet.wCurDateTime) AS wDate,
            N'消費' AS wTitle,
            '#FFFFFF' AS wText,
            '#e565a3' AS wBG
     FROM RollsMary.dbo.eExpTran AS eet WITH (NOLOCK)
     WHERE eet.wExpGroup IN ( 'CRM', 'RCRM' )
           AND eet.wAgentCodeIn = @sAgentCodeIn
     UNION
     SELECT MAX(eit.wCurDateTime) AS wDate,
            N'出M' AS wTitle,
            '#FFFFFF' AS wText,
            '#50c1c9' AS wBG
     FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
     WHERE eit.wTranType IN ( 'IO', 'CIO', 'SO','PO' )
           AND eit.wAgentCodeIn = @sAgentCodeIn
     UNION
     SELECT MAX(esit.wCurDateTime) AS wDate,
            N'出M' AS wTitle,
            '#FFFFFF' AS wText,
            '#50c1c9' AS wBG
     FROM RollsMary.dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
     WHERE esit.wTranType IN ( 'SO', 'IO', 'CIO', 'TSO', 'CWO' )
           AND esit.wAgentCodeIn = @sAgentCodeIn);




    -- SELECT @sLastTranDt = slt.wLastTranDt,
    --        @sLastTranAction_Title = slt.wLastTranAction_Title,
    --        @sLastTranAction_TextColor = slt.wLastTranAction_TextColor,
    --        @sLastTranAction_BGColor = slt.wLastTranAction_BGColor
    -- FROM #sLastTran AS slt
    -- WHERE slt.wLastTranDt =
    -- (
    --     SELECT MAX(stdt.wLastTranDt) AS mdt FROM #sLastTran AS stdt
    -- );



    SELECT *
    INTO #sCurrCodeLst
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    SELECT @sLastCheckinDt = MAX(pt.CheckInDT),
        --    @sLastCheckinDays = DATEDIFF(DAY, ecwlt.wRealStartTime, dbo.fnUTC8Now()),
           @sLastCheckinAmtHKD = ert.wRollingKey * ccl.wFxRate,
        --    @sLastCheckinWinLossHKD = ISNULL(SUM(ecwlt.wWinLoss) * ccl.wFxRate, 0),
        --    @sLastCheckinRollingHKD = ert.wRolling * ccl.wFxRate,
		   @sCurrCode = ert.wCurrCode
    FROM #sAllRollTran AS ert WITH (NOLOCK)
        INNER JOIN PitTran AS pt WITH (NOLOCK)
            ON pt.RollTranNo = ert.wTranNo
		--LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
        INNER JOIN #sLastTran
            ON wLastTranAction_Title = N'入場'
               AND wLastTranDt = PT.CheckInDT
        INNER JOIN #sCurrCodeLst ccl
            ON ccl.wCurrCode = ert.wCurrCode
    GROUP BY pt.CheckInDT,
             ert.wRollingKey,
             --ptr.WinLoss,
             ccl.wFxRate,
             ert.wRolling,
			 ert.wCurrCode;



    -- SELECT @sDWTimesLastYear = COUNT(*)
    -- FROM dbo.eChipTran AS ect
    --     INNER JOIN dbo.mSettlePeriod AS msp
    --         ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
    -- WHERE ect.wIsInternal = 'N'
    --       AND ect.wAgentCodeIn = @sAgentCodeIn
    --       AND ect.wDate >= @sLastYear;



    -- SELECT @sCheckinTimesLastYear = SUM(   CASE
    --                                            WHEN ert.wDate >= @sLastYear THEN
    --                                                1
    --                                            ELSE
    --                                                0
    --                                        END
    --                                    ),
    --        @sCheckinTimesAll = COUNT(DISTINCT ert.wTranNo)
    -- FROM #sAllRollTran AS ert WITH (NOLOCK)
    --     INNER JOIN dbo.mSettlePeriod AS msp
    --         ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
    -- WHERE ert.wAgentCodeIn = @sAgentCodeIn;



    -- SELECT @sRollingHKDLastYear = SUM(   CASE
    --                                          WHEN sym.wYearMonth IS NULL THEN
    --                                              0
    --                                          ELSE
    --                                              mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD
    --                                      END
    --                                  ),
    --        @sRollingHKDAll = SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD)
    -- FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
    --     INNER JOIN dbo.mAgentLevel mal
    --         ON mal.wAgentCodeIn = mabrd.wAgentCodeIn
    --     LEFT JOIN #sYearMonth sym
    --         ON sym.wYearMonth = mabrd.wYearMth
    -- WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn
    --       AND mabrd.wYearMth >= mal.wEffectYearMth
    --       AND
    --       (
    --           mabrd.wYearMth <= mal.wExpireYearMth
    --           OR mal.wExpireYearMth = ''
    --       );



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
    WHERE mabrd.wAgentCodeIn = @sAgentCodeIn;



    SET @sWinLossHKDLastYear
        = @sWinLossHKDLastYear
          + ISNULL(
            (
                SELECT SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
                FROM RollsMary.opt.eOPTranDtlSection rd
                WHERE rd.wAgentCodeIn = @sAgentCodeIn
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
                WHERE rd.wAgentCodeIn = @sAgentCodeIn
            ),
            0
                  );



    -- SELECT TOP 1
    --     @sCRMCompAmtHKD
    --         = ISNULL(SUM(   CASE
    --                             WHEN g.wRefTableName = 'eStockSales' THEN
    --                                 ISNULL(g.wCost, 0) * ccl.wFxRate * (CASE
    --                                                                         WHEN g.wOriActionType = 'COMPLETE' THEN
    --                                                                             1
    --                                                                         WHEN g.wOriActionType = 'RF' THEN
    --                                                                             -1
    --                                                                         ELSE
    --                                                                             0
    --                                                                     END
    --                                                                    )
    --                             ELSE
    --                                 ISNULL(g.wAmount, 0) * ccl.wFxRate
    --                         END
    --                     ),
    --                  0
    --                 ),
    --     @sCRMCompTimes = ISNULL(SUM(   CASE
    --                                        WHEN g.wOriActionType = 'COMPLETE'
    --                                             OR g.wOriActionType = 'C' THEN
    --                                            1
    --                                        WHEN g.wOriActionType = 'RF'
    --                                             OR g.wOriActionType = 'REFUND' THEN
    --                                            -1
    --                                        ELSE
    --                                            0
    --                                    END
    --                                ),
    --                             0
    --                            )
    -- FROM CRM.dbo.eGift g
    --     INNER JOIN #sCurrCodeLst ccl
    --         ON ccl.wCurrCode = g.wCurrCode
    -- WHERE g.wReqAgentCodeIn = @sAgentCodeIn
    --       --AND wDate > '2017-01-01' -- 180126 17:53 Terry 要開戶至今
    --       AND g.wIsReceived = 'Y'
    --       AND g.wStatus = 'A';



    INSERT INTO #Result
    (
        -- wAgentCodeIn,
        -- wLastTranDt,
        -- wLastTranAction_Title,
        -- wLastTranAction_TextColor,
        -- wLastTranAction_BGColor,
        wLastCheckinDt,
        -- wLastCheckinDays,
        wLastCheckinAmtHKD,
        -- wLastCheckinWinLossHKD,
        -- wLastCheckinRollingHKD,
        -- wCRMCompTimes,
        -- wCRMCompAmtHKD,
        -- wDWTimesLastYear,
        -- wCheckinTimesLastYear,
        -- wCheckinTimesAll,
        -- wRollingHKDLastYear,
        -- wRollingHKDAll,
        wWinLossHKDLastYear,
        wWinLossHKDAll,
		wCurrCode
    )
    SELECT
        --    @sAgentCodeIn AS wAgentCodeIn,
        --    @sLastTranDt AS wLastTranDt,
        --    @sLastTranAction_Title AS wLastTranAction_Title,
        --    @sLastTranAction_TextColor AS wLastTranAction_TextColor,
        --    @sLastTranAction_BGColor AS wLastTranAction_BGColor,
           @sLastCheckinDt AS wLastCheckinDt,
        --    @sLastCheckinDays AS wLastCheckinDays,
           @sLastCheckinAmtHKD AS wLastCheckinAmtHKD,
        --    @sLastCheckinWinLossHKD AS wLastCheckinWinLossHKD,
        --    @sLastCheckinRollingHKD AS wLastCheckinRollingHKD,
        --    @sCRMCompTimes AS wCRMCompTimes,
        --    @sCRMCompAmtHKD AS wCRMCompAmtHKD,
        --    @sDWTimesLastYear AS wDWTimesLastYear,
        --    @sCheckinTimesLastYear AS wCheckinTimesLastYear,
        --    @sCheckinTimesAll AS wCheckinTimesAll,
        --    @sRollingHKDLastYear AS wRollingHKDLastYear,
        --    @sRollingHKDAll AS wRollingHKDAll,
           @sWinLossHKDLastYear AS wWinLossHKDLastYear,
           @sWinLossHKDAll AS wWinLossHKDAll,
		   @sCurrCode AS wCurrCode;



    SELECT
        r.wLastCheckinDt AS wLastCheckinDt,
        r.wCurrCode AS wCurrCode,
        r.wLastCheckinAmtHKD AS wRollingKey,
        r.wWinLossHKDAll AS wWinLoss,
        ( CASE WHEN EXISTS (
                SELECT TOP 1 g.RowID AS RowID
                FROM CRM.dbo.eGift g
                WHERE g.wReasonCd='ENTRY_GIFT' AND g.wReqAgentCodeIn = @sAgentCodeIn
            ) THEN 1 ELSE 0 END
            ) AS wHasComp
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


		
END




GO
