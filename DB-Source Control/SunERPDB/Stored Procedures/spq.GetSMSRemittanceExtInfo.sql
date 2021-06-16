SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSRemittanceExtInfo]
(@pAgentCodeIn AS VARCHAR(14))
AS
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '';
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRealOutstanding_Sum    NUMERIC(18, 4),
            @sRealOutstanding_OD_Sum NUMERIC(18, 4),
            @sNow                    DATETIME2(7) = dbo.fnUTC8Now();

    DECLARE @sRtn TABLE
    (
        UpLvlAgentCodeIn       VARCHAR(14),
        UpLvlAgentCode         NVARCHAR(20),
        UpLvlAgentCode_Old     NVARCHAR(20),
        UpLvlAgentCode_Display NVARCHAR(30),
        UpLvlAgentCName        NVARCHAR(50),
        UpLvlAgentEName        NVARCHAR(40),
        UpLvlAgentNickName     NVARCHAR(40),
        IOUAmtHKD              DECIMAL(38, 4),
        OverdueHKD             DECIMAL(38, 4),
        FreezeAmtHKD           DECIMAL(38, 4),
        DayPassed              INT,
        FollowUsrRID           BIGINT,
        FollowUsrId            VARCHAR(15),
        FollowUsrCName         NVARCHAR(30)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    SELECT wToCurr                AS wCurrCode,
           wCurr                  AS wToCurrCode,
           1 / ISNULL(wFxRate, 1) AS wFxRate,
           'D'                    AS wRateType
    INTO #sCurrRate
    FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sNow);


    --CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
    --(
    --    wAgentCodeIn               VARCHAR(14),
    --    wAgentCode                 NVARCHAR(40),
    --    wAgentCode_Display         NVARCHAR(60),
    --    wCName                     NVARCHAR(60),
    --    wAgentLevel                INT,
    --    wIsDirectCreditAcc         CHAR(1),
    --    wUpLvlAgentCodeIn          VARCHAR(14),
    --    wUpLvlAgentCode_Display    NVARCHAR(60),
    --    wUpLvlCName                NVARCHAR(60),
    --    wURemark                   VARCHAR(20),
    --    wCreditAmt                 NUMERIC(18, 4) NOT NULL,
    --    wCapitalAmt                NUMERIC(18, 4) NOT NULL,
    --    wMthInterestAmt            NUMERIC(18, 4) NOT NULL,
    --    wCreditCapitalAmt          NUMERIC(18, 4) NOT NULL,
    --    wCashLoanAmt               NUMERIC(18, 4) NOT NULL,
    --    wMasterCasinoCreditAmt     NUMERIC(18, 4) NOT NULL,
    --    wEXPCreditAmt              NUMERIC(18, 4) NOT NULL,
    --    wTTLEXPCreditAmt           NUMERIC(18, 4) NOT NULL,
    --    wCreditAmtYellow           NUMERIC(18, 4) NOT NULL,
    --    wCreditAmtForeign          NUMERIC(18, 4) NOT NULL,
    --    wPokerCreditAmt            NUMERIC(18, 4) NOT NULL,
    --    wFreezeAmt                 NUMERIC(18, 4) NOT NULL,
    --    wTTLFreezeAmt              NUMERIC(18, 4) NOT NULL,
    --    --凍M(自己)
    --    wIOUFreezeAmt              NUMERIC(18, 4) NOT NULL,
    --    wIOUFreezeAmt_OD           NUMERIC(18, 4) NOT NULL,
    --    --凍M(下線)
    --    wTTLIOUFreezeAmt           NUMERIC(18, 4) NOT NULL,
    --    wTTLIOUFreezeAmt_OD        NUMERIC(18, 4) NOT NULL,
    --    --個人 未扣凍M 借貸
    --    wOutstanding_CAP           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MTH           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MASTER        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CREDIT        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_IOU           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CIO           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CH            NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y             NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_loan        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_Store       NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_NSettle     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F             NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_loan        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_Store       NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_NSettle     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_POKER         NUMERIC(18, 4) NOT NULL,
    --    --個人 未扣凍M 借貸 -- 未過期
    --    wOutstanding_CAP_N         NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MTH_N         NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MASTER_N      NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CREDIT_N      NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_IOU_N         NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CIO_N         NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CH_N          NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_N           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_N_loan      NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_N           NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_N_loan      NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_POKER_N       NUMERIC(18, 4) NOT NULL,
    --    --個人 未扣凍M 借貸 -- 已過期
    --    wOutstanding_CAP_OD        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MTH_OD        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_MASTER_OD     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CREDIT_OD     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_IOU_OD        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CIO_OD        NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_CH_OD         NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_OD          NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_Y_OD_loan     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_OD          NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_F_OD_loan     NUMERIC(18, 4) NOT NULL,
    --    wOutstanding_POKER_OD      NUMERIC(18, 4) NOT NULL,
    --    --------------------------------------------	--------------------------

    --    --連下線 總 借貸
    --    wTTLOutstanding_CAP        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MTH        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MASTER     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CREDIT     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_IOU        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CIO        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CH         NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y          NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_loan     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_Store    NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_NSettle  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F          NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_loan     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_Store    NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_NSettle  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_POKER      NUMERIC(18, 4) NOT NULL,
    --    --連下線 總 借貸 -- 未過期
    --    wTTLOutstanding_CAP_N      NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MTH_N      NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MASTER_N   NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CREDIT_N   NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_IOU_N      NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CIO_N      NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CH_N       NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_N        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_N_loan   NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_N        NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_N_loan   NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_POKER_N    NUMERIC(18, 4) NOT NULL,
    --    --連下線 總 借貸 -- 已過期
    --    wTTLOutstanding_CAP_OD     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MTH_OD     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_MASTER_OD  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CREDIT_OD  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_IOU_OD     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CIO_OD     NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_CH_OD      NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_OD       NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_Y_OD_loan  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_OD       NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_F_OD_loan  NUMERIC(18, 4) NOT NULL,
    --    wTTLOutstanding_POKER_OD   NUMERIC(18, 4) NOT NULL,
    --    ----------------------------------------------------------------------

    --    --連下線 已扣凍M 借貸
    --    wRealOutstanding_CAP       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MTH       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MASTER    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CREDIT    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_IOU       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CIO       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CH        NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_Y         NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_F         NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_POKER     NUMERIC(18, 4) NOT NULL,
    --    --連下線 已扣凍M 借貸 -- 未過期
    --    wRealOutstanding_CAP_N     NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MTH_N     NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MASTER_N  NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CREDIT_N  NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_IOU_N     NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CIO_N     NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CH_N      NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_Y_N       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_F_N       NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_POKER_N   NUMERIC(18, 4) NOT NULL,
    --    --連下線 已扣凍M 借貸 -- 已過期
    --    wRealOutstanding_CAP_OD    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MTH_OD    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_MASTER_OD NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CREDIT_OD NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_IOU_OD    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CIO_OD    NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_CH_OD     NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_Y_OD      NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_F_OD      NUMERIC(18, 4) NOT NULL,
    --    wRealOutstanding_POKER_OD  NUMERIC(18, 4) NOT NULL,
    --    --------------------------------------------------------------------

    --    --罰息
    --    wIOUPenalty                NUMERIC(18, 4) NOT NULL,
    --    wIOUPenalty_Y              NUMERIC(18, 4) NOT NULL,
    --    wIOUPenalty_F              NUMERIC(18, 4) NOT NULL,
    --    wTTLIOUPenalty             NUMERIC(18, 4) NOT NULL,
    --    wTTLIOUPenalty_Y           NUMERIC(18, 4) NOT NULL,
    --    wTTLIOUPenalty_F           NUMERIC(18, 4) NOT NULL,
    --    wDnLvlAgentCodeIn          VARCHAR(14)
    --);

    --INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
    --EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn,
    --                                                  'A',
    --                                                  'A',
    --                                                  'HKD';

    --SELECT @sRealOutstanding_Sum
    --           = (gasculvrd.wRealOutstanding_CAP + gasculvrd.wRealOutstanding_MTH + gasculvrd.wRealOutstanding_MASTER + gasculvrd.wRealOutstanding_CREDIT + gasculvrd.wRealOutstanding_IOU
    --              + gasculvrd.wRealOutstanding_CIO + gasculvrd.wRealOutstanding_F + gasculvrd.wRealOutstanding_Y
    --             ),
    --       @sRealOutstanding_OD_Sum
    --           = (gasculvrd.wRealOutstanding_CAP_OD + gasculvrd.wRealOutstanding_MTH_OD + gasculvrd.wRealOutstanding_MASTER_OD + gasculvrd.wRealOutstanding_CREDIT_OD + gasculvrd.wRealOutstanding_IOU_OD
    --              + gasculvrd.wRealOutstanding_CIO_OD + gasculvrd.wRealOutstanding_F_OD + gasculvrd.wRealOutstanding_Y_OD + gasculvrd.wRealOutstanding_POKER_OD
    --             )
    --FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;


    WITH cteLvlAgent AS
    (
        SELECT ma.wAgentCodeIn,
               ma.wAgentCode,
               ma.wAgentCode_Old,
               ma.wAgentCode_Display,
               ma.wCName,
               ma.wEName,
               ma.wNickName
        FROM RollsMary.dbo.mAgent            AS ma
        INNER JOIN RollsMary.dbo.mAgentLevel AS mal
            ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
        INNER JOIN RollsMary.dbo.mAgent      AS ma2
            ON ma2.wAgentCodeIn = mal.wAgentCodeIn
        WHERE ISNULL(mal.wExpireYearMth, '') = ''
              AND FORMAT(GETDATE(), 'yyyyMM') >= ISNULL(mal.wEffectYearMth, '')
              AND mal.wAgentLevel = 3
              AND mal.wAgentCodeIn = @pAgentCodeIn
              AND ma2.wAgentLevel > 3 -- level 3 以上唔出
    ),
         cteAgentFollow AS
    (
        SELECT TOP 1
               mu.RowID  AS UsrRID,
               mu.wUsrId AS UsrId,
               mu.wCName AS UsrCName,
               af.AgentCodeIn
        FROM dbo.AgentFollow          AS af
        INNER JOIN dbo.AgentFollowDtl AS afd
            ON af.RowID = afd.AgentFollowRid
        INNER JOIN RollsMary.dbo.mUsr AS mu
            ON mu.RowID = afd.UsrRid
        WHERE af.YearMth = ''
              AND af.Status = 'A'
              AND afd.YearMth = ''
              AND afd.Status = 'A'
              AND af.AgentCodeIn = @pAgentCodeIn
    ),
         cteIOUList AS
    (
        SELECT ma.wAgentCodeIn,
               ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
               CASE
                   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
                   ELSE 0
               END                                                                                                             AS wOverdueHKD,
               (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS wFreezeAmtHKD,
               CASE
                   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
                   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
               END                                                                                                             AS wDayPassed
        FROM RollsMary.dbo.mAgent         AS ma
        LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
            ON miou.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN #sCurrRate              AS scr
            ON miou.wCurrCode = scr.wCurrCode
        WHERE (
                  miou.wCheckOutDateTime IS NOT NULL
                  OR miou.wAgentCodeIn IS NULL
              )
              AND miou.wMType <> 'CH'
              AND ma.wAgentCodeIn = @pAgentCodeIn
    ),
         cteIOUALL AS
    (
        SELECT cil.wAgentCodeIn,
               SUM(cil.wAmountHKD)    AS wAmountHKD,
               SUM(cil.wOverdueHKD)   AS wOverdueHKD,
               SUM(cil.wFreezeAmtHKD) AS wFreezeAmtHKD,
               MAX(cil.wDayPassed)    AS wDayPassed
        FROM cteIOUList AS cil
        GROUP BY cil.wAgentCodeIn
    )
    INSERT INTO @sRtn
    (
        UpLvlAgentCodeIn,
        UpLvlAgentCode,
        UpLvlAgentCode_Old,
        UpLvlAgentCode_Display,
        UpLvlAgentCName,
        UpLvlAgentEName,
        UpLvlAgentNickName,
        IOUAmtHKD,
        OverdueHKD,
        FreezeAmtHKD,
        DayPassed,
        FollowUsrRID,
        FollowUsrId,
        FollowUsrCName
    )
    SELECT ISNULL(lvla.wAgentCodeIn, '')       AS UpLvlAgentCodeIn,
           ISNULL(lvla.wAgentCode, '')         AS UpLvlAgentCode,
           ISNULL(lvla.wAgentCode_Old, '')     AS UpLvlAgentCode_Old,
           ISNULL(lvla.wAgentCode_Display, '') AS UpLvlAgentCode_Display,
           ISNULL(lvla.wCName, '')             AS UpLvlAgentCName,
           ISNULL(lvla.wEName, '')             AS UpLvlAgentEName,
           ISNULL(lvla.wNickName, '')          AS UpLvlAgentNickName,
           ISNULL(iou.wAmountHKD, 0)           AS IOUAmtHKD,
           ISNULL(iou.wOverdueHKD, 0)          AS OverdueHKD,
           ISNULL(iou.wFreezeAmtHKD, 0)        AS FreezeAmtHKD,
           ISNULL(iou.wDayPassed, 0)           AS DayPassed,
           ISNULL(af.UsrRID, 0),
           ISNULL(af.UsrId, ''),
           ISNULL(af.UsrCName, '')
    FROM RollsMary.dbo.mAgent AS ma
    LEFT JOIN cteLvlAgent     AS lvla
        ON 1 = 1
    LEFT JOIN cteIOUALL       AS iou
        ON 1 = 1
    LEFT JOIN cteAgentFollow  AS af
        ON 1 = 1
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SELECT *
    FROM @sRtn AS sr;

    --IF OBJECT_ID('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
    --    DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData;
    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;
END;

GO
