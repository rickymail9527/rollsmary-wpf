SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPerformance_Offline] (
    /*
		SUN CRM 1.4 GetAgentPerformance
		-- 2017-12-01 Luis話計單1
		EXEC [apiGet].[SUNCRM_GetAgentPerformance] '1000010180'
	*/
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    --For dbml
    /*
		DECLARE @sTemp TABLE(
			wAgentCodeIn varchar(14),
			wAgentTypeAP varchar(15),
			wHighestRollgHKD decimal(18,4),
			wAvgRollingHKD decimal(18,4),
			wCreditRollingRatio decimal(18,4),
			wActivePeriodInDays int,
			wWinLossRatio decimal(18,4),
			wWinLossRatioLastMth decimal(18,4),
			wIsHighDepositCredit char(1),
			wIsSeniorAc char(1),
			wIsSPappCredit char(1),
			wWinLossHKD decimal(25,4),
			wWinLossHKDYear decimal(18,4)
		
		)
		SELECT * FROM @sTemp
		RETURN;
		--*/

    -- CurrLst
    SELECT
	   wCurrCode,
	   wCName,
	   wEName,
	   wFxRate,
	   wFxRateDivide,
	   wFxRate_Mth,
	   wFxRateDivide_Mth,
	   wToCurrCode,
	   wCurrCodeAvailable
    INTO #sCurrLst
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '');

	------------------------------------------------------------------
	--Get SettlePeriod
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT * INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

    ------------------------------------------------------------------

    DECLARE
	   @sYear				VARCHAR(4),
	   @sMonth				VARCHAR(2),
	   @sStartYearMonth		VARCHAR(6),
	   @sCurrentYearMonth	VARCHAR(6),
	   @sNow				DATETIME2 = dbo.fnUTC8Now(),
	   @sLastYear			Date;
	
	IF ((SELECT COUNT(1) FROM RollsMary_Offline.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0) > 0)
		BEGIN
			SELECT @sNow = wDate FROM RollsMary_Offline.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
		END
	ELSE
		BEGIN
			SELECT @sNow = wDate FROM RollsMary.dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
		END	

    DECLARE
	   @sIsHighDepositCredit CHAR(1)	  = 'N',
	   @sIsSeniorAc		CHAR(1)	  = 'N',
	   @sIsSPappCredit		CHAR(1)	  = 'N',
	   @sAgentTypeAP		VARCHAR(10) = '',
	   @sActivePeriodInDays	INT		  = 0;

    ;WITH cteAgentDeposit AS
    (
	   SELECT
		  ma.wAgentCodeIn,
		  SUM((ISNULL(mab.wStoreCashChip, 0) + ISNULL(mab.wMthInterestAmt, 0)) * cu.wFxRate) AS wDeposit
	   FROM RollsMary.dbo.mAgent ma
	   LEFT JOIN RollsMary.dbo.mAgentBal mab ON ma.wAgentCodeIn = mab.wAgentCodeIn
	   INNER JOIN #sCurrLst cu ON mab.wCurrCode = cu.wCurrCode
							AND cu.wToCurrCode = 'HKD'
	   WHERE ma.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY ma.wAgentCodeIn
    ),
		cteIsSpecialAcct AS
    (
	   SELECT COUNT(1) AS wCnt
	   FROM RollsMary.dbo.mAgentIdentity AS mai
	   LEFT JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = mai.wDeptRid
	   WHERE mai.wAgentCodeIn = @pAgentCodeIn
		    AND mai.wType = 'SPECIAL_ACCT'
		    AND mai.wValue = 'Y'
		    AND md.wCode = 'DEVELOP'
    )
    SELECT
	   @sIsHighDepositCredit = CASE WHEN ma.wIsDirectCreditAcc = 'Y' AND (ISNULL(ad.wDeposit, 0)) >= 10000000 THEN 'Y' ELSE 'N' END,
	   @sIsSeniorAc = CASE WHEN DATEDIFF(MONTH, ma.wCreateDate, @sNow) >= 30 THEN 'Y' ELSE 'N' END,
	   @sIsSPappCredit = CASE WHEN sa.wCnt > 0 THEN 'Y' ELSE 'N' END,
	   @sAgentTypeAP = ma.wAgentType
    FROM RollsMary.dbo.mAgent AS ma
    --INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteIsSpecialAcct AS sa ON 1 = 1
    LEFT JOIN cteAgentDeposit AS ad ON ma.wAgentCodeIn = ad.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;


    DECLARE @sMthCount INT = CASE WHEN @sAgentTypeAP = 'GAMBLERS' THEN 12 ELSE 6 END;
    DECLARE @sLastMth VARCHAR(6) = FORMAT(DATEADD(MONTH, -1, @sNow), 'yyyyMM');
	
    DECLARE
	   @sYearMth		VARCHAR(6)	= FORMAT(DATEADD(MONTH, @sMthCount * -1, @sNow), 'yyyyMM'),
	   @sTtlOutStanding DECIMAL(18, 4) = 0,
	   @sTmpValue		DECIMAL(12, 6) = 0;


    CREATE TABLE #sYearMonth (wYearMonth VARCHAR(6));
    CREATE CLUSTERED INDEX idx_YearMonth
    ON #sYearMonth (wYearMonth);
    --唱M---------------------------------------------

    DECLARE @ResultData TABLE (
	   wAgentCodeIn			VARCHAR(14),
	   wAgentCode				NVARCHAR(40),
	   wAgentCode_Display		NVARCHAR(60),
	   wCName					NVARCHAR(60),
	   wAgentLevel				INT,
	   wIsDirectCreditAcc		CHAR(1),
	   wUpLvlAgentCodeIn		VARCHAR(14),
	   wUpLvlAgentCode_Display	NVARCHAR(60),
	   wUpLvlCName				NVARCHAR(60),
	   wURemark				VARCHAR(20),
	   wCreditAmt				NUMERIC(18, 4) NOT NULL,
	   wCapitalAmt				NUMERIC(18, 4) NOT NULL,
	   wMthInterestAmt			NUMERIC(18, 4) NOT NULL,
	   wCreditCapitalAmt		NUMERIC(18, 4) NOT NULL,
	   wCashLoanAmt			NUMERIC(18, 4) NOT NULL,
	   wMasterCasinoCreditAmt	NUMERIC(18, 4) NOT NULL,
	   wEXPCreditAmt			NUMERIC(18, 4) NOT NULL,
	   wTTLEXPCreditAmt			NUMERIC(18, 4) NOT NULL,
	   wCreditAmtYellow			NUMERIC(18, 4) NOT NULL,
	   wCreditAmtForeign		NUMERIC(18, 4) NOT NULL,
	   wPokerCreditAmt		NUMERIC(18, 4) NOT NULL,
	   wFreezeAmt				NUMERIC(18, 4) NOT NULL,
	   wTTLFreezeAmt			NUMERIC(18, 4) NOT NULL,
	   --凍M(自己)
	   wIOUFreezeAmt			NUMERIC(18, 4) NOT NULL,
	   wIOUFreezeAmt_OD			NUMERIC(18, 4) NOT NULL,
	   --凍M(下線)
	   wTTLIOUFreezeAmt			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUFreezeAmt_OD		NUMERIC(18, 4) NOT NULL,
	   --個人 未扣凍M 借貸
	   wOutstanding_CAP			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MTH			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MASTER		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CREDIT		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_IOU			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CIO			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CH			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_loan		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_Store		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_NSettle	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_loan		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_Store		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_NSettle	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_POKER		NUMERIC(18, 4) NOT NULL,
	   --個人 未扣凍M 借貸 -- 未過期
	   wOutstanding_CAP_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MTH_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MASTER_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CREDIT_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_IOU_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CIO_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CH_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_N			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_N_loan		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_N			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_N_loan		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_POKER_N		NUMERIC(18, 4) NOT NULL,
	   --個人 未扣凍M 借貸 -- 已過期
	   wOutstanding_CAP_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MTH_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_MASTER_OD	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CREDIT_OD	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_IOU_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CIO_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CH_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_OD_loan	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_OD		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_OD_loan	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_POKER_OD	NUMERIC(18, 4) NOT NULL,
	   --------------------------------------------	--------------------------

	   --連下線 總 借貸
	   wTTLOutstanding_CAP		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MTH		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MASTER	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CREDIT	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_IOU		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CIO		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CH		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_Store	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_NSettle	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_Store	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_NSettle	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_POKER	NUMERIC(18, 4) NOT NULL,
	   --連下線 總 借貸 -- 未過期
	   wTTLOutstanding_CAP_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MTH_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MASTER_N	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CREDIT_N	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_IOU_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CIO_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CH_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_N_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_N		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_N_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_POKER_N	NUMERIC(18, 4) NOT NULL,
	   --連下線 總 借貸 -- 已過期
	   wTTLOutstanding_CAP_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MTH_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_MASTER_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CREDIT_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_IOU_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CIO_OD	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_CH_OD		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_OD		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_Y_OD_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_OD		NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_F_OD_loan	NUMERIC(18, 4) NOT NULL,
	   wTTLOutstanding_POKER_OD	NUMERIC(18, 4) NOT NULL,
	   ----------------------------------------------------------------------

	   --連下線 已扣凍M 借貸
	   wRealOutstanding_CAP		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MTH		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MASTER	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CREDIT	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_IOU		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CIO		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CH		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_Y		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_F		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_POKER	NUMERIC(18, 4) NOT NULL,
	   --連下線 已扣凍M 借貸 -- 未過期
	   wRealOutstanding_CAP_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MTH_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MASTER_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CREDIT_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_IOU_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CIO_N	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CH_N		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_Y_N		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_F_N		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_POKER_N	NUMERIC(18, 4) NOT NULL,
	   --連下線 已扣凍M 借貸 -- 已過期
	   wRealOutstanding_CAP_OD	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MTH_OD	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_MASTER_OD NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CREDIT_OD NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_IOU_OD	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CIO_OD	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_CH_OD	NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_Y_OD		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_F_OD		NUMERIC(18, 4) NOT NULL,
	   wRealOutstanding_POKER_OD	NUMERIC(18, 4) NOT NULL,
	   --------------------------------------------------------------------

	   --罰息
	   wIOUPenalty				NUMERIC(18, 4) NOT NULL,
	   wIOUPenalty_Y			NUMERIC(18, 4) NOT NULL,
	   wIOUPenalty_F			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty_Y			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty_F			NUMERIC(18, 4) NOT NULL,
	   wDnLvlAgentCodeIn		VARCHAR(14)
    );

    INSERT INTO @ResultData EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn, 'N', 'A','HKD';

	

    SELECT
	   @sTtlOutStanding
	   = (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_Y
		 + wRealOutstanding_F + wRealOutstanding_POKER
		)
	
    FROM @ResultData;

    ---------------------------------------------

	SET @sLastYear = CAST(DATEADD(MONTH, -11, RollsMary.dbo.fnUTC8Now()) AS DATE);

    /*************Year Month for Agent*************/
    SELECT
	   @sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
	   @sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2)
    FROM RollsMary.dbo.mAgent AS ma
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SET @sStartYearMonth = CONCAT(@sYear, @sMonth);

    SELECT @sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2));

	INSERT INTO #sYearMonth
	SELECT (msp.wYear + msp.wMonth)
	FROM #sAllSettlePeriod AS msp
	WHERE msp.wCompNo = 95
		AND msp.wEndDate >= @sLastYear
    /*************Year Month for Agent*************/


    CREATE TABLE #sTmpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wShareLevel	    INT,
	   wYearMonth	    VARCHAR(6)
    );
    CREATE CLUSTERED INDEX idx_TmpLevelList
    ON #sTmpLevelList
    (
	   wAgentCodeIn,
	   wYearMonth
    );

    INSERT INTO #sTmpLevelList
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   sym.wYearMonth
    FROM RollsMary.dbo.mAgentLevel AS mal
    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (	 mal.wEffectYearMth <= sym.wYearMonth
								 AND (   mal.wExpireYearMth = ''
									    OR mal.wExpireYearMth >= sym.wYearMonth
							   )
							  )
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn;

    --SELECT * FROM #sTmpLevelList AS stll

    -- Operate
    SELECT
	   v.wYearMonth,
	   SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD,
	   SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
    INTO #sOperate
    FROM
	   --dbo.eOperateTranDtl rd
	   RollsMary.opt.eOPTranDtlSection rd --20170615 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
    INNER JOIN #sAllSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn
							AND (msp.wYear + msp.wMonth) = v.wYearMonth
    WHERE rd.wStatusPlace = '2'
		AND rd.wStatusOperate = '11'
    GROUP BY v.wLvlAgentCodeIn,
		   v.wYearMonth;

    --SELECT * FROM #sOperate AS so ORDER BY wYearMonth DESC;

    -- RollingMth
    SELECT
	   v.wYearMonth,
	   SUM(ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD,0)) AS wRollingHKD
    INTO #sRollingMth
    FROM RollsMary.dbo.mAgentBalRollingMonth mabrm
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = mabrm.wAgentCodeIn
							AND mabrm.wYearMth = v.wYearMonth
    GROUP BY v.wLvlAgentCodeIn,
		   v.wYearMonth;

    --SELECT * FROM #sRollingMth AS srm ORDER BY wYearMonth DESC;

    -- TtlRolling = Rolling + Operate
    SELECT
	   ISNULL(cr.wRollingHKD, 0) + ISNULL(co.wRollingHKD, 0) AS wRollingHKD,
	   ISNULL(cr.wYearMonth, co.wYearMonth) AS wYearMonth
    INTO #sTtlRollingMth
    FROM #sRollingMth cr
    FULL JOIN #sOperate co ON co.wYearMonth = cr.wYearMonth
    WHERE co.wYearMonth > @sYearMth
		OR cr.wYearMonth > @sYearMth;

    --SELECT * FROM #sTtlRollingMth AS strm ORDER BY wYearMonth DESC;

    -- WinLoss Ratio
    DECLARE
	   @sWinLossRatio		 NUMERIC(18, 4) = 0,
	   @sWinLossRatio_LastMth NUMERIC(18, 4) = 0;
	
	Declare
	@sWinLossHKD_Year decimal(18, 4) = 0,
	@sWinLossHKD decimal(25, 4)= 0;
	--Current Year
	SELECT  @sWinLossHKD_Year =
	    SUM(WinLossYearResult.wWinLossHKD)
    FROM
    (   SELECT
			SUM(ISNULL(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD, 0)) AS wWinLossHKD
		FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd 
		WHERE 
			mabrd.wAgentCodeIn = @pAgentCodeIn
			AND mabrd.wDate >= @sLastYear
		UNION
		SELECT
			SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
		FROM RollsMary.opt.eOPTranDtlSection rd
		WHERE 
			rd.wAgentCodeIn = @pAgentCodeIn
			AND rd.wDate >= @sLastYear
    ) AS WinLossYearResult;
	--All
	SELECT @sWinLossHKD = 
	   SUM(WinLossResult.wWinLossHKD)
    FROM
    (   SELECT
			SUM(ISNULL(mabrd.wWinLossAPlayHKD, 0) + ISNULL(mabrd.wWinLossBPlayHKD,0)) AS wWinLossHKD
		FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd 
		WHERE 
			mabrd.wAgentCodeIn = @pAgentCodeIn
		UNION
		SELECT
			SUM((rd.wCustFxRate / rd.wCustFxRateDiv) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD
		FROM RollsMary.opt.eOPTranDtlSection rd
		WHERE 
			rd.wAgentCodeIn = @pAgentCodeIn
    ) AS WinLossResult;

    SELECT
	   --SUM(r.wRollingHKD) AS wRollingHKD,
	   --SUM(r.wRollingHKD_LastMth) AS wRollingHKD_LastMth,
	   --@wWinLossHKD = SUM(r.wWinLossHKD),
	   --SUM(r.wWinLossHKD_LastMth) AS wWinLossHKD_LastMth,
	   @sWinLossRatio = CASE WHEN ISNULL(SUM(r.wRollingHKD), 0) <> 0 THEN ISNULL(SUM(r.wWinLossHKD), 0) / SUM(r.wRollingHKD)ELSE 0 END * 100,
	   @sWinLossRatio_LastMth = CASE WHEN ISNULL(SUM(r.wRollingHKD_LastMth), 0) <> 0 THEN ISNULL(SUM(r.wWinLossHKD_LastMth), 0) / SUM(r.wRollingHKD_LastMth)ELSE 0 END * 100
    FROM
    (   SELECT
		  SUM(ISNULL(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD, 0)) AS wRollingHKD,
		  SUM((CASE WHEN v.wYearMonth = @sCurrentYearMonth OR v.wYearMonth = @sLastMth THEN ISNULL(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD, 0)ELSE 0 END)) AS wRollingHKD_LastMth,
		  SUM(ISNULL(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD, 0)) AS wWinLossHKD,
		  SUM((CASE WHEN v.wYearMonth = @sCurrentYearMonth OR v.wYearMonth = @sLastMth THEN ISNULL(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD, 0)ELSE 0 END)) AS wWinLossHKD_LastMth
	   FROM #sTmpLevelList v
	   INNER JOIN RollsMary.dbo.mAgentBalRollingDay AS mabrd ON v.wAgentCodeIn = mabrd.wAgentCodeIn
								    AND mabrd.wYearMth = v.wYearMonth
	   GROUP BY v.wLvlAgentCodeIn
	   UNION
	   SELECT
		  SUM(co.wRollingHKD) AS wRollingHKD,
		  SUM(CASE WHEN co.wYearMonth = @sCurrentYearMonth OR co.wYearMonth = @sLastMth THEN co.wRollingHKD ELSE 0 END) AS wRollingHKD_LastMth,
		  SUM(co.wWinLossHKD) AS wWinLossHKD,
		  SUM(CASE WHEN co.wYearMonth = @sCurrentYearMonth OR co.wYearMonth = @sLastMth THEN co.wWinLossHKD ELSE 0 END) AS wWinLossHKD_LastMth
	   FROM #sOperate co
    ) AS r;

    WITH cteAgentInOutPeriod AS
    (
	   SELECT
		  maiop.wAgentCodeIn,
		  ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
		  ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
		  ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
		  ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
	   FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
	   WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A'
	   GROUP BY maiop.wAgentCodeIn
    )
    SELECT @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END
    FROM cteAgentInOutPeriod iop;

    --SELECT * FROM #sRollingMth AS srm ORDER BY srm.wYearMonth DESC;
    --SELECT * FROM #sOperate AS so ORDER BY so.wYearMonth DESC;

    SELECT
	   @pAgentCodeIn AS wAgentCodeIn,
	   @sAgentTypeAP AS wAgentTypeAP,
	   ISNULL(MAX(cr.wRollingHKD), 0) AS wHighestRollgHKD,
	   ISNULL(SUM(cr.wRollingHKD) / @sMthCount, 0) AS wAvgRollingHKD,
	   CASE WHEN ISNULL(@sTtlOutStanding, 0) = 0 THEN 0 ELSE ISNULL(((SUM(cr.wRollingHKD) / @sMthCount) / @sTtlOutStanding) * 100, 0)END AS wCreditRollingRatio,
	   @sActivePeriodInDays AS wActivePeriodInDays,
	   @sWinLossRatio AS wWinLossRatio,
	   @sWinLossRatio_LastMth AS wWinLossRatioLastMth,
	   @sIsHighDepositCredit AS wIsHighDepositCredit,
	   @sIsSeniorAc AS wIsSeniorAc,
	   @sIsSPappCredit AS wIsSPappCredit,
	   @sWinLossHKD as wWinLossHKD,
	   @sWinLossHKD_Year as wWinLossHKDYear
    FROM #sTtlRollingMth cr;

    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	   DROP TABLE #sTmpLevelList;
    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;
    IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
	   DROP TABLE #sCurrLst;
    IF OBJECT_ID('tempdb..#sOperate') IS NOT NULL
	   DROP TABLE #sOperate;
    IF OBJECT_ID('tempdb..#sRollingMth') IS NOT NULL
	   DROP TABLE #sRollingMth;
    IF OBJECT_ID('tempdb..#sTtlRollingMth') IS NOT NULL
	   DROP TABLE #sTtlRollingMth;
	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod
END;




GO
