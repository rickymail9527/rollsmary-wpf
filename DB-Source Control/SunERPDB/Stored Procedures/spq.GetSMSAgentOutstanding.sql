SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentOutstanding]
(@pAgentCodeIn AS VARCHAR(14))
AS
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '';
BEGIN
    SET NOCOUNT ON;

  --  DECLARE @sRtn TABLE
  --  (
  --      AgentCodeIn            VARCHAR(14),
  --      RealOutstanding_Sum    NUMERIC(18, 4),
  --      RealOutstanding_OD_Sum NUMERIC(18, 4),
		--DayPassed              INT,
		--FreezeAmtHKD		   NUMERIC(18, 4)
  --  );
  --  SELECT *
  --  FROM @sRtn AS sr;
  --  RETURN;

    DECLARE @sGetAgentSummaryCredit_UpLvl_V3_ResultData TABLE
    (
        wAgentCodeIn               VARCHAR(14),
        wAgentCode                 NVARCHAR(40),
        wAgentCode_Display         NVARCHAR(60),
        wCName                     NVARCHAR(60),
        wAgentLevel                INT,
        wIsDirectCreditAcc         CHAR(1),
        wUpLvlAgentCodeIn          VARCHAR(14),
        wUpLvlAgentCode_Display    NVARCHAR(60),
        wUpLvlCName                NVARCHAR(60),
        wURemark                   VARCHAR(20),
        wCreditAmt                 NUMERIC(18, 4) NOT NULL,
        wCapitalAmt                NUMERIC(18, 4) NOT NULL,
        wMthInterestAmt            NUMERIC(18, 4) NOT NULL,
        wCreditCapitalAmt          NUMERIC(18, 4) NOT NULL,
        wCashLoanAmt               NUMERIC(18, 4) NOT NULL,
        wMasterCasinoCreditAmt     NUMERIC(18, 4) NOT NULL,
        wEXPCreditAmt              NUMERIC(18, 4) NOT NULL,
        wTTLEXPCreditAmt           NUMERIC(18, 4) NOT NULL,
        wCreditAmtYellow           NUMERIC(18, 4) NOT NULL,
        wCreditAmtForeign          NUMERIC(18, 4) NOT NULL,
        wPokerCreditAmt            NUMERIC(18, 4) NOT NULL,
        wFreezeAmt                 NUMERIC(18, 4) NOT NULL,
        wTTLFreezeAmt              NUMERIC(18, 4) NOT NULL,
        --凍M(自己)
        wIOUFreezeAmt              NUMERIC(18, 4) NOT NULL,
        wIOUFreezeAmt_OD           NUMERIC(18, 4) NOT NULL,
        --凍M(下線)
        wTTLIOUFreezeAmt           NUMERIC(18, 4) NOT NULL,
        wTTLIOUFreezeAmt_OD        NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸
        wOutstanding_CAP           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT        NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH            NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y             NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F             NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER         NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 未過期
        wOutstanding_CAP_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_N          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_N       NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 已過期
        wOutstanding_CAP_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_OD         NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_OD      NUMERIC(18, 4) NOT NULL,
        --------------------------------------------	--------------------------

        --連下線 總 借貸
        wTTLOutstanding_CAP        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH         NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER      NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 未過期
        wTTLOutstanding_CAP_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_N       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_N    NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 已過期
        wTTLOutstanding_CAP_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_OD      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_OD   NUMERIC(18, 4) NOT NULL,
        ----------------------------------------------------------------------

        --連下線 已扣凍M 借貸
        wRealOutstanding_CAP       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH        NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER     NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 未過期
        wRealOutstanding_CAP_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_N      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_N   NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 已過期
        wRealOutstanding_CAP_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_OD     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_OD  NUMERIC(18, 4) NOT NULL,
        --------------------------------------------------------------------

        --罰息
        wIOUPenalty                NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_Y              NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_F              NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty             NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_Y           NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_F           NUMERIC(18, 4) NOT NULL,

	　　wIOUPenalty_CH				NUMERIC(18,4),
	　　wTTLIOUPenalty_CH			NUMERIC(18,4),
	　　wIOUPenalty_CH_ExpiryDate DATE,
        wDnLvlAgentCodeIn          VARCHAR(14)
    );

    DECLARE @sRealOutstanding_Sum    NUMERIC(18, 4) = 0,
            @sRealOutstanding_OD_Sum NUMERIC(18, 4) = 0,
            @sDayPassed              INT            = 0,
            @sFreezeAmtHKD           NUMERIC(18, 4) = 0,
            @sNow                    DATETIME2      = dbo.fnUTC8Now();

	SELECT wToCurr                AS wCurrCode,
		   wCurr                  AS wToCurrCode,
		   1 / ISNULL(wFxRate, 1) AS wFxRate,
		   'D'                    AS wRateType
	INTO #sCurrRate
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sNow);

    -- 天期, 凍結
    BEGIN
		;WITH cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,				   
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS FreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS DayPassed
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
				  AND ma.wAgentCodeIn  = @pAgentCodeIn
		)
		, cteIOUALL AS
		(
			SELECT cil.wAgentCodeIn,
				   SUM(cil.FreezeAmtHKD) AS FreezeAmtHKD,
				   MAX(cil.DayPassed)    AS DayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT @sDayPassed    = cteIOUALL.DayPassed,
			   @sFreezeAmtHKD = cteIOUALL.FreezeAmtHKD
		FROM cteIOUALL;

  --      SELECT @sDayPassed    = MAX(   CASE
  --                                         WHEN miou.wMType IN ( 'Y', 'F' ) THEN
  --                                             DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
  --                                         ELSE
  --                                             DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
  --                                     END
  --                                 ),
  --             @sFreezeAmtHKD = SUM(ISNULL(miou.wFreezeAmt, 0) * ISNULL(   CASE
  --                                                                          WHEN miou.wRateType = 'D' THEN
  --                                                                              scr.wFxRate
  --                                                                          ELSE
  --                                                                              miou.wFxRate
  --                                                                      END,
  --                                                                      1
  --                                                                  )
  --                              )
  --      FROM RollsMary.dbo.mAgent         AS ma
  --      LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
  --          ON miou.wAgentCodeIn = ma.wAgentCodeIn
		--LEFT JOIN #sCurrRate              AS scr
		--		ON miou.wCurrCode = scr.wCurrCode
  --      WHERE (
  --                miou.wCheckOutDateTime IS NOT NULL
  --                OR miou.wAgentCodeIn IS NULL
  --            )
  --            AND miou.wMType <> 'CH'
  --            AND ma.wAgentCodeIn = @pAgentCodeIn;
    END;

    -- 欠M
    BEGIN
        INSERT INTO @sGetAgentSummaryCredit_UpLvl_V3_ResultData
        EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn,
                                                          'A',
                                                          'A',
                                                          'HKD';

        SELECT @sRealOutstanding_Sum
                   = (gasculvrd.wRealOutstanding_CAP + gasculvrd.wRealOutstanding_MTH + gasculvrd.wRealOutstanding_MASTER + gasculvrd.wRealOutstanding_CREDIT
                      + gasculvrd.wRealOutstanding_IOU + gasculvrd.wRealOutstanding_CIO + gasculvrd.wRealOutstanding_F + gasculvrd.wRealOutstanding_Y
                     ),
               @sRealOutstanding_OD_Sum
                   = (gasculvrd.wRealOutstanding_CAP_OD + gasculvrd.wRealOutstanding_MTH_OD + gasculvrd.wRealOutstanding_MASTER_OD
                      + gasculvrd.wRealOutstanding_CREDIT_OD + gasculvrd.wRealOutstanding_IOU_OD + gasculvrd.wRealOutstanding_CIO_OD
                      + gasculvrd.wRealOutstanding_F_OD + gasculvrd.wRealOutstanding_Y_OD + gasculvrd.wRealOutstanding_POKER_OD
                     )
        FROM @sGetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;
    END;

    SELECT @pAgentCodeIn            AS AgentCodeIn,
           @sRealOutstanding_Sum    AS RealOutstanding_Sum,
           @sRealOutstanding_OD_Sum AS RealOutstanding_OD_Sum,
           @sDayPassed              AS DayPassed,
		   @sFreezeAmtHKD			AS FreezeAmtHKD

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
END;

GO
