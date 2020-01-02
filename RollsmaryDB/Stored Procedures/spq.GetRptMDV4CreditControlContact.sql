SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CreditControlContact]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN

    SET NOCOUNT ON;

    /*
	DECLARE @sRtn TABLE
	(
		wAmountHKD         NUMERIC(22, 4),
		wOverdueHKD        NUMERIC(22, 4),
		wFreezeAmtHKD      NUMERIC(22, 4),
		wIOUPenaltyHKD     NUMERIC(22, 4),
		wDayPassed         INT,
		wCreditDate        DATE,
		wCreditExpiryDate  DATE,
		wLatestContactDT   DATETIME2(7),
		wStatus            VARCHAR(1),
		wCCCRid            BIGINT,
		wType              VARCHAR(10),
		wResponse          NVARCHAR(1000),
		wSolution          NVARCHAR(1000),
		wRemark            NVARCHAR(1000),
		wFollowDateTime    DATETIME2(7),
		wAppointmentDate   DATE,
		wSolutionExpDate   DATE,
		wAppointmentStatus VARCHAR(10),
		wResponseStatus    VARCHAR(15),
		wCannotContactDate DATETIME2(7),
		wAppointmentDay    INT,
		wLastNoticeDate    DATE
	);
	SELECT *
	FROM @sRtn AS sr;
	RETURN;
	--*/

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sCreditExpiryDay INT,
            @sCreditDate DATE,
            @sCreditExpiryDate DATE,
            @sLatestContactDT DATETIME2(7),
            @sStatus VARCHAR(1);

    CREATE TABLE #sRtn
    (
        wAmountHKD         NUMERIC(22, 4),
        wOverdueHKD        NUMERIC(22, 4),
        wFreezeAmtHKD      NUMERIC(22, 4),
        wIOUPenaltyHKD     NUMERIC(22, 4),
        wDayPassed         INT,
        wCreditDate        DATE,
        wCreditExpiryDate  DATE,
        wLatestContactDT   DATETIME2(7),
        wStatus            VARCHAR(1),
        wCCCRid            BIGINT,
        wType              VARCHAR(10),
        wResponse          NVARCHAR(1000),
        wSolution          NVARCHAR(1000),
        wRemark            NVARCHAR(1000),
        wFollowDateTime    DATETIME2(7),
        wAppointmentDate   DATE,
        wSolutionExpDate   DATE,
        wAppointmentStatus VARCHAR(10),
        wResponseStatus    VARCHAR(15),
        wCannotContactDate DATETIME2(7),
        wAppointmentDay    INT,
        wLastNoticeDate    DATE
    );

    CREATE TABLE #sAgentGrouping
    (
        wAgentCodeIn    VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn VARCHAR(14) NOT NULL UNIQUE (
                                                        wAgentCodeIn,
                                                        wLvlAgentCodeIn
                                                    )
    );
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping
    ON #sAgentGrouping (wAgentCodeIn);

    CREATE TABLE #sResult_Penalty
    (
        wAgentCodeIn   VARCHAR(14),
        wIOUPenalty    NUMERIC(18, 4),
        wIOUPenaltyHKD NUMERIC(18, 4) UNIQUE (wAgentCodeIn)
    );
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty
    ON #sResult_Penalty (wAgentCodeIn);

    CREATE TABLE #sCreditControlContact
    (
        RowID              BIGINT,
        wSeq               VARCHAR(26),
        wCompNo            INT,
        wCageCodeIn        VARCHAR(14),
        wCurDateTime       DATETIME2(7),
        wDate              DATE,
        wShift             CHAR(1),
        wPeriodCodeIn      VARCHAR(14),
        wAgentCodeIn       VARCHAR(14),
        wContactPersonRID  BIGINT,
        wRefNo             VARCHAR(15),
        wType              VARCHAR(10),
        wCallNo            VARCHAR(20),
        wLocation          NVARCHAR(50),
        wContactDate       DATETIME2(7),
        wIOURefNo          VARCHAR(8000),
        wResponse          NVARCHAR(1000),
        wSolution          NVARCHAR(1000),
        wRemark            NVARCHAR(1000),
        wFollowDateTime    DATETIME2(7),
        wAppointmentDate   DATE,
        wSolutionExpDate   DATE,
        wStatus            CHAR(1),
        wIOUOutstanding    DECIMAL(18, 4),
        wIOUOutstandingF   DECIMAL(18, 4),
        wIOUOutstandingY   DECIMAL(18, 4),
        wIOUOverdue        DECIMAL(18, 4),
        wPenalty           DECIMAL(18, 4),
        wUpdBy             BIGINT,
        wUpdDt             DATETIME2(7),
        wAppointmentStatus VARCHAR(10),
        wSolutionExtDay    INT,
        wResponseStatus    VARCHAR(15),
        wExpContactDate    DATE,
        wCannotContactDate DATETIME2(7),
        wAppointmentDay    INT,
        wIsNotice          CHAR(1),
        wIsSolution        CHAR(1),
        wIsFailSolution    CHAR(1),
        wIsCreditContract  CHAR(1),
        wIsCashCheckNotice CHAR(1),
        wIsCheckNotice     CHAR(1),
        wIsPromissoryNote  CHAR(1),
        wIsCheck           CHAR(1),
        wIOUOutstadningTTL DECIMAL(20, 4),
        wLastNoticeDate    DATE
    );

    INSERT INTO #sCreditControlContact
    EXEC spq.GetCreditControlContact_ByAgentCodeIn @pAgentCodeIn;

    SELECT @sCreditExpiryDay = CONVERT(INT, wValue)
    FROM dbo.mSysTable
    WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY';

    INSERT INTO #sAgentGrouping
    (
        wAgentCodeIn,
        wLvlAgentCodeIn
    )
    SELECT al.wAgentCodeIn,
           al.wAgentCodeIn
    FROM dbo.mAgentLevel AS al
    WHERE al.wExpireYearMth = ''
          AND
          (
              @pAgentCodeIn = ''
              OR al.wAgentCodeIn = @pAgentCodeIn
          )
    GROUP BY al.wAgentCodeIn
    ORDER BY al.wAgentCodeIn;

    --2018-05-21 OP#18507, 信貸監控V2匯率問題，Marker和Credit 都要用HKD兌其他貨幣的匯率
    --SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
    SELECT wToCurr AS wCurrCode,
           wCurr AS wToCurrCode,
           1 / ISNULL(wFxRate, 1) AS wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', @sNow);

    ;WITH cteAllIOUPenalty AS
    (
        SELECT eip.RowID,
               eip.wCurPenalty,
               eip.wTotSettleAmt,
               eip.wCurPenaltyHKD,
               eip.wTotSettleAmtHKD,
               eip.wAgentCodeIn,
               eip.wActionType,
               eip.wDisable_Current,
               eip.wDisable_Permanent,
               eip.wStatus
        FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
        UNION ALL
        SELECT vip.RowID,
               vip.wCurPenalty,
               vip.wTotSettleAmt,
               vip.wCurPenaltyHKD,
               vip.wTotSettleAmtHKD,
               vip.wAgentCodeIn,
               vip.wActionType,
               vip.wDisable_Current,
               vip.wDisable_Permanent,
               vip.wStatus
        FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
    ),
          cteAgentGrouping AS
    (     --此處過濾重複的股東單號

        SELECT DISTINCT
               fil.wAgentCodeIn,
               fil.wAgentCodeIn AS wLvlAgentCodeIn
        FROM #sAgentGrouping AS fil
    ),
          cteIOUPenaltyALL AS
    (
        SELECT fil.wLvlAgentCodeIn AS wAgentCodeIn,
               SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)) AS wIOUPenalty,
               SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) AS wIOUPenaltyHKD
        FROM cteAllIOUPenalty AS ip
        INNER JOIN cteAgentGrouping AS fil
            ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE ip.wActionType = ''
              AND ip.wDisable_Current != 1
              AND ip.wDisable_Permanent != 1
              AND ip.wStatus = 'O'
        GROUP BY fil.wLvlAgentCodeIn
    )
    INSERT INTO #sResult_Penalty
    (
        wAgentCodeIn,
        wIOUPenalty,
        wIOUPenaltyHKD
    )
    SELECT cteIOUPenaltyALL.wAgentCodeIn,
           SUM(cteIOUPenaltyALL.wIOUPenalty) AS wIOUPenalty,
           SUM(cteIOUPenaltyALL.wIOUPenaltyHKD) AS wIOUPenaltyHKD
    FROM cteIOUPenaltyALL
    GROUP BY cteIOUPenaltyALL.wAgentCodeIn
    ORDER BY cteIOUPenaltyALL.wAgentCodeIn;

    WITH cteAllCreditTran AS
    (
        SELECT ect.RowID,
               ect.wAgentCodeIn,
               ect.wShareDate,
               ect.wCreditExpiryDate,
               ect.wCurDateTime,
               ect.wStatus,
               ect.wCreateDate,
               ect.wUpdDt
        FROM dbo.eCreditTran AS ect WITH (NOLOCK)
        WHERE ect.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vct.RowID,
               vct.wAgentCodeIn,
               vct.wShareDate,
               vct.wCreditExpiryDate,
               vct.wCurDateTime,
               vct.wStatus,
               vct.wCreateDate,
               vct.wUpdDt
        FROM arch.vwCreditTran AS vct WITH (NOLOCK)
        WHERE vct.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT *
    INTO #sAllCreditTran
    FROM cteAllCreditTran WITH (NOLOCK);


    SELECT TOP 1
           @sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM #sAllCreditTran AS ec
    WHERE ec.wStatus = 'O'
    GROUP BY ec.wAgentCodeIn,
             ec.wCreditExpiryDate;


    SELECT TOP 1
           @sCreditDate = ec.wCreateDate
    FROM #sAllCreditTran AS ec
    ORDER BY ec.wUpdDt;

    WITH cteAllCreditControlContact AS
    (
        SELECT eccc.wContactDate,
               eccc.wFollowDateTime,
               eccc.wSeq
        FROM dbo.eCreditControlContact AS eccc WITH (NOLOCK)
        WHERE eccc.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vccc.wContactDate,
               vccc.wFollowDateTime,
               vccc.wSeq
        FROM arch.vwCreditControlContact AS vccc WITH (NOLOCK)
        WHERE vccc.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT TOP 1
           @sLatestContactDT = ccc.wContactDate,
           @sStatus = CASE WHEN DATEDIFF(DAY, @sNow, ccc.wFollowDateTime) > 0 THEN 'T' ELSE 'A' END
    FROM cteAllCreditControlContact AS ccc
    ORDER BY ccc.wSeq DESC;

    WITH cteAgentGrouping AS
    ( ---此處過濾重複的股東單號	
        SELECT DISTINCT
               fil.wAgentCodeIn,
               fil.wAgentCodeIn AS wLvlAgentCodeIn
        FROM #sAgentGrouping AS fil
    ),
         cteBadDebtAgent AS
    (
        SELECT DISTINCT
               wAgentCodeIn,
               wBadDebt
        FROM dbo.mAgentIOU
        WHERE wBadDebt = 'Y'
    ),
         cteIOUList AS
    (
        SELECT
            --wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
            fil.wAgentCodeIn AS wAgentCodeIn,
            ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
            CASE
                WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
                ELSE 0
            END AS wOverdueHKD,
            ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wFreezeAmtHKD,
            CASE
                WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
                ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
            END AS wDayPassed
        FROM dbo.mAgent AS ma
        LEFT JOIN dbo.mAgentIOU AS miou
            ON miou.wAgentCodeIn = ma.wAgentCodeIn
        INNER JOIN cteAgentGrouping AS fil
            ON ma.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN #sCurrRate AS scr
            ON miou.wCurrCode = scr.wCurrCode
        LEFT JOIN cteBadDebtAgent AS bd
            ON ma.wAgentCodeIn = bd.wAgentCodeIn
    ),
         cteIOUALL AS
    (
        SELECT cil.wAgentCodeIn,
               SUM(cil.wAmountHKD) AS wAmountHKD,
               SUM(cil.wOverdueHKD) AS wOverdueHKD,
               SUM(cil.wFreezeAmtHKD) AS wFreezeAmtHKD,
               MAX(cil.wDayPassed) AS wDayPassed
        FROM cteIOUList AS cil
        GROUP BY cil.wAgentCodeIn
    ),
         cteIOUResult AS
    (
        SELECT SUM(iou.wAmountHKD) AS wAmountHKD,
               SUM(iou.wOverdueHKD) AS wOverdueHKD,
               SUM(iou.wFreezeAmtHKD) AS wFreezeAmtHKD,
               MAX(ISNULL(srp.wIOUPenaltyHKD, 0)) AS wIOUPenaltyHKD,
               MAX(iou.wDayPassed) AS wDayPassed,
               @sCreditDate AS wCreditDate,
               @sCreditExpiryDate AS wCreditExpiryDate,
               @sLatestContactDT AS wLatestContactDT,
               @sStatus AS wStatus
        FROM cteIOUALL AS iou
        LEFT JOIN #sResult_Penalty AS srp
            ON srp.wAgentCodeIn = iou.wAgentCodeIn
        GROUP BY iou.wAgentCodeIn
    )
    INSERT INTO #sRtn
    SELECT ISNULL(cir.wAmountHKD,0) AS wAmountHKD,
           ISNULL(cir.wOverdueHKD,0) AS wOverdueHKD,
           ISNULL(cir.wFreezeAmtHKD,0) AS wFreezeAmtHKD,
           ISNULL(cir.wIOUPenaltyHKD,0) AS wIOUPenaltyHKD,
           ISNULL(cir.wDayPassed,0) AS wDayPassed,
           cir.wCreditDate,
           cir.wCreditExpiryDate,
           cir.wLatestContactDT,
           ISNULL(cir.wStatus,'') AS wStatus,
           sccc.RowID AS wCCCRid,
           sccc.wType,
           sccc.wResponse,
           sccc.wSolution,
           sccc.wRemark,
           sccc.wFollowDateTime,
           sccc.wAppointmentDate,
           sccc.wSolutionExpDate,
           sccc.wAppointmentStatus,
           sccc.wResponseStatus,
           sccc.wCannotContactDate,
           ISNULL(sccc.wAppointmentDay,0) AS wAppointmentDay,
           sccc.wLastNoticeDate
    FROM cteIOUResult AS cir,
         #sCreditControlContact AS sccc;

    SELECT *
    FROM #sRtn AS sr;

    IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
        DROP TABLE #sAgentGrouping;

    IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
        DROP TABLE #sAllCreditTran;

    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

    IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
        DROP TABLE #sResult_Penalty;

    IF OBJECT_ID('tempdb..#sCreditControlContact') IS NOT NULL
        DROP TABLE #sCreditControlContact;
END;

GO
