SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCredit] (
    /*
		SUN CRM 1.5 GetAgentCredit

		exec [apiGet].[SUNCRM_GetAgentCredit] '4000029818'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    --For dbml
	--DECLARE @sTemp TABLE(
	--	wAgentCodeIn				VARCHAR,
	--	wIsHighDeposit				VARCHAR,
	--	wCommCondition				VARCHAR,
	--	wTtlRealOutStanding			NUMERIC(18,4),
	--	wTtlRealOutStanding_OD		NUMERIC(18,4),
	--	wTtlRealOutStanding_N		NUMERIC(18,4),
	--	wCreditCapitalAmt			NUMERIC(18,4)
	--)
	--SELECT * FROM @sTemp
	--RETURN;

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE
	   @sTtlRealOutStanding	  DECIMAL(18, 4) = 0,
	   @sTtlRealOutStanding_OD DECIMAL(18, 4) = 0,
	   @sTtlRealOutStanding_N  DECIMAL(18, 4) = 0,
	   @sTmpValue			  DECIMAL(12, 6) = 0,
	   @sIsHighDeposit		  CHAR(1)		  = 'N';

	DECLARE @sCommissionConditionType VARCHAR(20) = 'AGENT'

    --SELECT @sIsHighDeposit = CASE WHEN (ISNULL(SUM(mab.wStoreCashChip), 0) + ISNULL(SUM(mab.wMthInterestAmt), 0)) >= 10000000 THEN 'Y' ELSE 'N' END
    --FROM dbo.mAgentBal AS mab
    --WHERE mab.wAgentCodeIn = @pAgentCodeIn;

	--WARNING! ERRORS ENCOUNTERED DURING SQL PARSING!
	DECLARE @sCurrList TABLE (
		[wCurr] VARCHAR(3),
		[wCName] NVARCHAR(20),
		[wEName] VARCHAR(20),
		[wFxRate] DECIMAL(12, 6),
		[wFxRateDivide] DECIMAL(12, 6),
		[wToCurr] VARCHAR(3)
		)

	INSERT INTO @sCurrList
	SELECT * FROM dbo.fnGetCurrList('', 'HKD', '', '', '')

	-- 股東條件
	IF (
		SELECT SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt)
		FROM dbo.mAgentBal mab
		WHERE mab.wAgentCodeIn = @pAgentCodeIn
	) > 0
	BEGIN
		SET @sCommissionConditionType = 'SHARE'
	END

	-- 大額
	;WITH cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn,
			wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
			wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
		FROM mAgentBal ab WITH (NOLOCK)
		LEFT JOIN @sCurrList AS cp
			ON ab.wCurrCode = cp.wCurr
		INNER JOIN (
			SELECT wAgentCodeIn,
				wUpLvlAgentCodeIn
			FROM mAgent
			WHERE wAgentCodeIn = @pAgentCodeIn
			) AS aFil
			ON ab.wAgentCodeIn = aFil.wAgentCodeIn
				OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		GROUP BY ab.wAgentCodeIn
		)
	SELECT @sIsHighDeposit = CASE WHEN (ISNULL(abUpLv.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0)) >= 10000000 THEN 'Y' ELSE 'N' END
	FROM dbo.mAgent ma
	LEFT JOIN cteAgentBal ab
		ON ab.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteAgentBal abUpLv
		ON abUpLv.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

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
	   wPokerCreditAmt			NUMERIC(18, 4) NOT NULL,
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
	   wOutstanding_MASTER_N	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CREDIT_N	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_IOU_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CIO_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_CH_N		NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_N			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_Y_N_loan	NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_N			NUMERIC(18, 4) NOT NULL,
	   wOutstanding_F_N_loan	NUMERIC(18, 4) NOT NULL,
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
	   wTTLOutstanding_POKER		NUMERIC(18, 4) NOT NULL,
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
	   wTTLOutstanding_POKER_N		NUMERIC(18, 4) NOT NULL,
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
	   wTTLOutstanding_POKER_OD		NUMERIC(18, 4) NOT NULL,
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
	   wRealOutstanding_POKER		NUMERIC(18, 4) NOT NULL,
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
	   wRealOutstanding_POKER_N		NUMERIC(18, 4) NOT NULL,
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
	   wRealOutstanding_POKER_OD		NUMERIC(18, 4) NOT NULL,
	   --------------------------------------------------------------------

	   --罰息
	   wIOUPenalty				NUMERIC(18, 4) NOT NULL,
	   wIOUPenalty_Y			NUMERIC(18, 4) NOT NULL,
	   wIOUPenalty_F			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty_Y			NUMERIC(18, 4) NOT NULL,
	   wTTLIOUPenalty_F			NUMERIC(18, 4) NOT NULL,

	　 wIOUPenalty_CH			NUMERIC(18,4),
	　 wTTLIOUPenalty_CH			NUMERIC(18,4),
	　 wIOUPenalty_CH_ExpiryDate DATE,
	   wDnLvlAgentCodeIn		VARCHAR(14)
    );

    INSERT INTO @ResultData EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn, 'N', 'A','HKD';

    SELECT
	   @sTtlRealOutStanding
	   = (
	  -- wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_Y
		 --+ wRealOutstanding_F
		 wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow + wPokerCreditAmt
		),
	   @sTtlRealOutStanding_OD
		  = (wRealOutstanding_CAP_OD + wRealOutstanding_MTH_OD + wRealOutstanding_MASTER_OD + wRealOutstanding_CREDIT_OD + wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD + wOutstanding_CH_OD
			+ wRealOutstanding_Y_OD + wRealOutstanding_F_OD + wRealOutstanding_POKER_OD
		    ),
	   @sTtlRealOutStanding_N
		  = (wRealOutstanding_CAP_N + wRealOutstanding_MTH_N + wRealOutstanding_MASTER_N + wRealOutstanding_CREDIT_N + wRealOutstanding_IOU_N + wRealOutstanding_CIO_N + wOutstanding_CH_N
			+ wRealOutstanding_Y_N + wRealOutstanding_F_N + wRealOutstanding_POKER_N
		    )
    FROM @ResultData;

	DECLARE @wCreditCapitalAmt NUMERIC(18,4)
	SELECT @wCreditCapitalAmt = SUM(wCreditCapitalAmt) FROM eCreditTranPreset ectp WHERE ectp.wAgentCodeIn = @pAgentCodeIn AND ectp.wStatus = 'A'

    SELECT
	   @pAgentCodeIn AS wAgentCodeIn,
	   @sIsHighDeposit AS wIsHighDeposit,
	   @sCommissionConditionType AS wCommCondition,
	   @sTtlRealOutStanding AS wTtlRealOutStanding,
	   @sTtlRealOutStanding_OD AS wTtlRealOutStanding_OD,
	   @sTtlRealOutStanding_N AS wTtlRealOutStanding_N,
	   @wCreditCapitalAmt AS wCreditCapitalAmt;
END;



GO
