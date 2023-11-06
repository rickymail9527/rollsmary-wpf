SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDV4CreditSummary]
(
 @pAgentCodeIn AS VARCHAR(14),
 @pShowSubLevel VARCHAR(1)='Y'
)
AS
--DECLARE  @pAgentCodeIn AS VARCHAR(14) = '9500027493',
-- @pShowSubLevel VARCHAR(1)='Y'


--EXEC spq.GetRptMDV4CreditSummary @pAgentCodeIn = '1000069506' -- varchar(14)
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '1000031235',@pShowSubLevel  VARCHAR(1)='N';
BEGIN

    SET NOCOUNT ON;
	
  --  DECLARE @sRtn TABLE
  --  (
  --      wOutstanding_CAP_N        NUMERIC(18, 4),
  --      wOutstanding_MTH_N        NUMERIC(18, 4),
  --      wOutstanding_MASTER_N     NUMERIC(18, 4),
  --      wOutstanding_CREDIT_N     NUMERIC(18, 4),
  --      wOutstanding_CIO_N        NUMERIC(18, 4),
  --      wOutstanding_CH_N         NUMERIC(18, 4),
  --      wOutstanding_Y_N          NUMERIC(18, 4),
  --      wOutstanding_F_N          NUMERIC(18, 4),
		--wOutstanding_P_N          NUMERIC(18, 4),
  --      wSumOutstanding_N         NUMERIC(18, 4),
  --      wOutstanding_CAP_OD       NUMERIC(18, 4),
  --      wOutstanding_MTH_OD       NUMERIC(18, 4),
  --      wOutstanding_MASTER_OD    NUMERIC(18, 4),
  --      wOutstanding_CREDIT_OD    NUMERIC(18, 4),
  --      wOutstanding_CIO_OD       NUMERIC(18, 4),
  --      wOutstanding_CH_OD        NUMERIC(18, 4),
  --      wOutstanding_Y_OD         NUMERIC(18, 4),
  --      wOutstanding_F_OD         NUMERIC(18, 4),
		--wOutstanding_P_OD         NUMERIC(18, 4),
  --      wSumOutstanding_OD        NUMERIC(18, 4),
  --      wTTLOutstanding_CAP_N     NUMERIC(18, 4),
  --      wTTLOutstanding_MTH_N     NUMERIC(18, 4),
  --      wTTLOutstanding_MASTER_N  NUMERIC(18, 4),
  --      wTTLOutstanding_CREDIT_N  NUMERIC(18, 4),
  --      wTTLOutstanding_CIO_N     NUMERIC(18, 4),
  --      wTTLOutstanding_CH_N      NUMERIC(18, 4),
  --      wTTLOutstanding_Y_N       NUMERIC(18, 4),
  --      wTTLOutstanding_F_N       NUMERIC(18, 4),
		--wTTLOutstanding_P_N       NUMERIC(18, 4),
  --      wSumTTLOutstanding_N      NUMERIC(18, 4),
  --      wTTLOutstanding_CAP_OD    NUMERIC(18, 4),
  --      wTTLOutstanding_MTH_OD    NUMERIC(18, 4),
  --      wTTLOutstanding_MASTER_OD NUMERIC(18, 4),
  --      wTTLOutstanding_CREDIT_OD NUMERIC(18, 4),
  --      wTTLOutstanding_CIO_OD    NUMERIC(18, 4),
  --      wTTLOutstanding_CH_OD     NUMERIC(18, 4),
  --      wTTLOutstanding_Y_OD      NUMERIC(18, 4),
  --      wTTLOutstanding_F_OD      NUMERIC(18, 4),
		--wTTLOutstanding_P_OD      NUMERIC(18, 4),
  --      wSumTTLOutstanding_OD     NUMERIC(18, 4),
  --      wMaxDayPassed_CAP         INT,
  --      wMaxDayPassed_MTH         INT,
  --      wMaxDayPassed_MASTER      INT,
  --      wMaxDayPassed_CREDIT      INT,
  --      wMaxDayPassed_CIO         INT,
  --      wMaxDayPassed_CH          INT,
  --      wMaxDayPassed_Y           INT,
  --      wMaxDayPassed_F           INT,
		--wMaxDayPassed_P           INT,
  --      wMaxDayPassed             INT,
		--wCreditAmt				  NUMERIC(18, 4),	
	 --   wCreditCapitalAmt		  NUMERIC(18, 4),	
	 --   wCapitalAmt				  NUMERIC(18, 4),
	 --   wMthInterestAmt			  NUMERIC(18, 4),
		--wForeignCapitalAmt		  NUMERIC(18, 4),	
		--wMasterCasinoCreditAmt	  NUMERIC(18, 4),	
		--wCashLoanAmt			  NUMERIC(18, 4),	
		--wCreditAmtForeign		  NUMERIC(18, 4),	
		--wCreditAmtYellow		  NUMERIC(18, 4),
		--wPokerCreditAmt			  NUMERIC(18, 4),
		--wCreditPresetAmt		  NUMERIC(18, 4),
		--wFreezeAmt                NUMERIC(18,4),				
		--wTTLFreezeAmt             NUMERIC(18,4),
		--wURemark                  VARCHAR(20),
		--wOverdueAmt				  NUMERIC(18, 4)	
  --  );
  --  SELECT *
  --  FROM @sRtn AS sr;
  --  RETURN;
     

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sYearMth VARCHAR(6);
		
    SET @sYearMth = CONVERT(VARCHAR(6), dbo.fnUTC8Now(), 112);
	SET @pShowSubLevel = 'Y'

    CREATE TABLE #sRtn
    (
		wAgentCodeIn			  VARCHAR(14),
        wOutstanding_CAP_N        NUMERIC(18, 4),
        wOutstanding_MTH_N        NUMERIC(18, 4),
        wOutstanding_MASTER_N     NUMERIC(18, 4),
        wOutstanding_CREDIT_N     NUMERIC(18, 4),
        wOutstanding_CIO_N        NUMERIC(18, 4),
        wOutstanding_CH_N         NUMERIC(18, 4),
        wOutstanding_Y_N          NUMERIC(18, 4),
        wOutstanding_F_N          NUMERIC(18, 4),
		wOutstanding_P_N          NUMERIC(18, 4),
        wSumOutstanding_N         NUMERIC(18, 4),
        wOutstanding_CAP_OD       NUMERIC(18, 4),
        wOutstanding_MTH_OD       NUMERIC(18, 4),
        wOutstanding_MASTER_OD    NUMERIC(18, 4),
        wOutstanding_CREDIT_OD    NUMERIC(18, 4),
        wOutstanding_CIO_OD       NUMERIC(18, 4),
        wOutstanding_CH_OD        NUMERIC(18, 4),
        wOutstanding_Y_OD         NUMERIC(18, 4),
        wOutstanding_F_OD         NUMERIC(18, 4),
		wOutstanding_P_OD         NUMERIC(18, 4),
        wSumOutstanding_OD        NUMERIC(18, 4),
        wTTLOutstanding_CAP_N     NUMERIC(18, 4),
        wTTLOutstanding_MTH_N     NUMERIC(18, 4),
        wTTLOutstanding_MASTER_N  NUMERIC(18, 4),
        wTTLOutstanding_CREDIT_N  NUMERIC(18, 4),
        wTTLOutstanding_CIO_N     NUMERIC(18, 4),
        wTTLOutstanding_CH_N      NUMERIC(18, 4),
        wTTLOutstanding_Y_N       NUMERIC(18, 4),
        wTTLOutstanding_F_N       NUMERIC(18, 4),
		wTTLOutstanding_P_N       NUMERIC(18, 4),
        wSumTTLOutstanding_N      NUMERIC(18, 4),
        wTTLOutstanding_CAP_OD    NUMERIC(18, 4),
        wTTLOutstanding_MTH_OD    NUMERIC(18, 4),
        wTTLOutstanding_MASTER_OD NUMERIC(18, 4),
        wTTLOutstanding_CREDIT_OD NUMERIC(18, 4),
        wTTLOutstanding_CIO_OD    NUMERIC(18, 4),
        wTTLOutstanding_CH_OD     NUMERIC(18, 4),
        wTTLOutstanding_Y_OD      NUMERIC(18, 4),
        wTTLOutstanding_F_OD      NUMERIC(18, 4),
		wTTLOutstanding_P_OD      NUMERIC(18, 4),
        wSumTTLOutstanding_OD     NUMERIC(18, 4),
        wMaxDayPassed_CAP         INT,
        wMaxDayPassed_MTH         INT,
        wMaxDayPassed_MASTER      INT,
        wMaxDayPassed_CREDIT      INT,
        wMaxDayPassed_CIO         INT,
        wMaxDayPassed_CH          INT,
        wMaxDayPassed_Y           INT,
        wMaxDayPassed_F           INT,
		wMaxDayPassed_P           INT,
        wMaxDayPassed             INT,
		wCreditAmt				  NUMERIC(18, 4),	
	    wCreditCapitalAmt		  NUMERIC(18, 4),	
	    wCapitalAmt				  NUMERIC(18, 4),
	    wMthInterestAmt			  NUMERIC(18, 4),
		wForeignCapitalAmt		  NUMERIC(18, 4),	
		wMasterCasinoCreditAmt	  NUMERIC(18, 4),	
		wCashLoanAmt			  NUMERIC(18, 4),	
		wCreditAmtForeign		  NUMERIC(18, 4),	
		wCreditAmtYellow		  NUMERIC(18, 4),
		wPokerCreditAmt			  NUMERIC(18, 4),
		wCreditPresetAmt		  NUMERIC(18, 4),
		wFreezeAmt                NUMERIC(18,4),				
		wTTLFreezeAmt             NUMERIC(18,4),
		wURemark                  VARCHAR(20),
		wOverdueAmt				  NUMERIC(18,4)	
    );
	CREATE TABLE  #GetAgentSummaryCredit_UpLvl_V3_ResultData 
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)
	
		,wCreditAmt NUMERIC(18,4)					NOT NULL
		,wCapitalAmt NUMERIC(18,4)					NOT NULL
		,wMthInterestAmt NUMERIC(18,4)				NOT NULL
		,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
		,wCashLoanAmt NUMERIC(18,4)					NOT NULL
		,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
		,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
		,wCreditAmtForeign NUMERIC(18,4)			NOT NULL
		,wPokerCreditAmt NUMERIC(18,4)				NOT NULL

		,wFreezeAmt NUMERIC(18,4)					NOT NULL
		,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
		,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
		,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
		,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
		,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
		,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
		,wOutstanding_CH NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_F NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_N NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	--------------------------------------------	--------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_POKER_OD NUMERIC(18,4)	NOT NULL

	--------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)					NOT NULL
		,wIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wIOUPenalty_F NUMERIC(18,4)				NOT NULL
													
		,wTTLIOUPenalty NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_F NUMERIC(18,4)				NOT NULL

	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)

	)
	
	/*
    CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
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
        wCreditAmt                 NUMERIC(18, 4),
        wCapitalAmt                NUMERIC(18, 4),
        wMthInterestAmt            NUMERIC(18, 4),
        wCreditCapitalAmt          NUMERIC(18, 4),
        wCashLoanAmt               NUMERIC(18, 4),
        wMasterCasinoCreditAmt     NUMERIC(18, 4),
        wEXPCreditAmt              NUMERIC(18, 4),
        wTTLEXPCreditAmt           NUMERIC(18, 4),
        wCreditAmtYellow           NUMERIC(18, 4),
        wCreditAmtForeign          NUMERIC(18, 4),
        wFreezeAmt                 NUMERIC(18, 4),
        wTTLFreezeAmt              NUMERIC(18, 4),
        --凍M(自己)
        wIOUFreezeAmt              NUMERIC(18, 4),
        wIOUFreezeAmt_OD           NUMERIC(18, 4),
        --凍M(下線)
        wTTLIOUFreezeAmt           NUMERIC(18, 4),
        wTTLIOUFreezeAmt_OD        NUMERIC(18, 4),
        --個人 未扣凍M 借貸
        wOutstanding_CAP           NUMERIC(18, 4),
        wOutstanding_MTH           NUMERIC(18, 4),
        wOutstanding_MASTER        NUMERIC(18, 4),
        wOutstanding_CREDIT        NUMERIC(18, 4),
        wOutstanding_IOU           NUMERIC(18, 4),
        wOutstanding_CIO           NUMERIC(18, 4),
        wOutstanding_CH            NUMERIC(18, 4),
        wOutstanding_Y             NUMERIC(18, 4),
        wOutstanding_Y_loan        NUMERIC(18, 4),
        wOutstanding_Y_Store       NUMERIC(18, 4),
        wOutstanding_Y_NSettle     NUMERIC(18, 4),
        wOutstanding_F             NUMERIC(18, 4),
        wOutstanding_F_loan        NUMERIC(18, 4),
        wOutstanding_F_Store       NUMERIC(18, 4),
        wOutstanding_F_NSettle     NUMERIC(18, 4),
        --個人 未扣凍M 借貸 -- 未過期
        wOutstanding_CAP_N         NUMERIC(18, 4),
        wOutstanding_MTH_N         NUMERIC(18, 4),
        wOutstanding_MASTER_N      NUMERIC(18, 4),
        wOutstanding_CREDIT_N      NUMERIC(18, 4),
        wOutstanding_IOU_N         NUMERIC(18, 4),
        wOutstanding_CIO_N         NUMERIC(18, 4),
        wOutstanding_CH_N          NUMERIC(18, 4),
        wOutstanding_Y_N           NUMERIC(18, 4),
        wOutstanding_Y_N_loan      NUMERIC(18, 4),
        wOutstanding_F_N           NUMERIC(18, 4),
        wOutstanding_F_N_loan      NUMERIC(18, 4),
        --個人 未扣凍M 借貸 -- 已過期
        wOutstanding_CAP_OD        NUMERIC(18, 4),
        wOutstanding_MTH_OD        NUMERIC(18, 4),
        wOutstanding_MASTER_OD     NUMERIC(18, 4),
        wOutstanding_CREDIT_OD     NUMERIC(18, 4),
        wOutstanding_IOU_OD        NUMERIC(18, 4),
        wOutstanding_CIO_OD        NUMERIC(18, 4),
        wOutstanding_CH_OD         NUMERIC(18, 4),
        wOutstanding_Y_OD          NUMERIC(18, 4),
        wOutstanding_Y_OD_loan     NUMERIC(18, 4),
        wOutstanding_F_OD          NUMERIC(18, 4),
        wOutstanding_F_OD_loan     NUMERIC(18, 4),
        ----------------------------------------------------------------------

        --連下線 總 借貸
        wTTLOutstanding_CAP        NUMERIC(18, 4),
        wTTLOutstanding_MTH        NUMERIC(18, 4),
        wTTLOutstanding_MASTER     NUMERIC(18, 4),
        wTTLOutstanding_CREDIT     NUMERIC(18, 4),
        wTTLOutstanding_IOU        NUMERIC(18, 4),
        wTTLOutstanding_CIO        NUMERIC(18, 4),
        wTTLOutstanding_CH         NUMERIC(18, 4),
        wTTLOutstanding_Y          NUMERIC(18, 4),
        wTTLOutstanding_Y_loan     NUMERIC(18, 4),
        wTTLOutstanding_Y_Store    NUMERIC(18, 4),
        wTTLOutstanding_Y_NSettle  NUMERIC(18, 4),
        wTTLOutstanding_F          NUMERIC(18, 4),
        wTTLOutstanding_F_loan     NUMERIC(18, 4),
        wTTLOutstanding_F_Store    NUMERIC(18, 4),
        wTTLOutstanding_F_NSettle  NUMERIC(18, 4),
        --連下線 總 借貸 -- 未過期
        wTTLOutstanding_CAP_N      NUMERIC(18, 4),
        wTTLOutstanding_MTH_N      NUMERIC(18, 4),
        wTTLOutstanding_MASTER_N   NUMERIC(18, 4),
        wTTLOutstanding_CREDIT_N   NUMERIC(18, 4),
        wTTLOutstanding_IOU_N      NUMERIC(18, 4),
        wTTLOutstanding_CIO_N      NUMERIC(18, 4),
        wTTLOutstanding_CH_N       NUMERIC(18, 4),
        wTTLOutstanding_Y_N        NUMERIC(18, 4),
        wTTLOutstanding_Y_N_loan   NUMERIC(18, 4),
        wTTLOutstanding_F_N        NUMERIC(18, 4),
        wTTLOutstanding_F_N_loan   NUMERIC(18, 4),
        --連下線 總 借貸 -- 已過期
        wTTLOutstanding_CAP_OD     NUMERIC(18, 4),
        wTTLOutstanding_MTH_OD     NUMERIC(18, 4),
        wTTLOutstanding_MASTER_OD  NUMERIC(18, 4),
        wTTLOutstanding_CREDIT_OD  NUMERIC(18, 4),
        wTTLOutstanding_IOU_OD     NUMERIC(18, 4),
        wTTLOutstanding_CIO_OD     NUMERIC(18, 4),
        wTTLOutstanding_CH_OD      NUMERIC(18, 4),
        wTTLOutstanding_Y_OD       NUMERIC(18, 4),
        wTTLOutstanding_Y_OD_loan  NUMERIC(18, 4),
        wTTLOutstanding_F_OD       NUMERIC(18, 4),
        wTTLOutstanding_F_OD_loan  NUMERIC(18, 4),
        ----------------------------------------------------------------------

        --連下線 已扣凍M 借貸
        wRealOutstanding_CAP       NUMERIC(18, 4),
        wRealOutstanding_MTH       NUMERIC(18, 4),
        wRealOutstanding_MASTER    NUMERIC(18, 4),
        wRealOutstanding_CREDIT    NUMERIC(18, 4),
        wRealOutstanding_IOU       NUMERIC(18, 4),
        wRealOutstanding_CIO       NUMERIC(18, 4),
        wRealOutstanding_CH        NUMERIC(18, 4),
        wRealOutstanding_Y         NUMERIC(18, 4),
        wRealOutstanding_F         NUMERIC(18, 4),
        --連下線 已扣凍M 借貸 -- 未過期
        wRealOutstanding_CAP_N     NUMERIC(18, 4),
        wRealOutstanding_MTH_N     NUMERIC(18, 4),
        wRealOutstanding_MASTER_N  NUMERIC(18, 4),
        wRealOutstanding_CREDIT_N  NUMERIC(18, 4),
        wRealOutstanding_IOU_N     NUMERIC(18, 4),
        wRealOutstanding_CIO_N     NUMERIC(18, 4),
        wRealOutstanding_CH_N      NUMERIC(18, 4),
        wRealOutstanding_Y_N       NUMERIC(18, 4),
        wRealOutstanding_F_N       NUMERIC(18, 4),
        --連下線 已扣凍M 借貸 -- 已過期
        wRealOutstanding_CAP_OD    NUMERIC(18, 4),
        wRealOutstanding_MTH_OD    NUMERIC(18, 4),
        wRealOutstanding_MASTER_OD NUMERIC(18, 4),
        wRealOutstanding_CREDIT_OD NUMERIC(18, 4),
        wRealOutstanding_IOU_OD    NUMERIC(18, 4),
        wRealOutstanding_CIO_OD    NUMERIC(18, 4),
        wRealOutstanding_CH_OD     NUMERIC(18, 4),
        wRealOutstanding_Y_OD      NUMERIC(18, 4),
        wRealOutstanding_F_OD      NUMERIC(18, 4),
        ----------------------------------------------------------------------

        --罰息
        wIOUPenalty                NUMERIC(18, 4),
        wIOUPenalty_Y              NUMERIC(18, 4),
        wIOUPenalty_F              NUMERIC(18, 4),
        wTTLIOUPenalty             NUMERIC(18, 4),
        wTTLIOUPenalty_Y           NUMERIC(18, 4),
        wTTLIOUPenalty_F           NUMERIC(18, 4),
        -------
        wDnAgentLevel              NVARCHAR(50)
    );
	*/
    CREATE INDEX ResultData_idx
    ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (
                                                      wAgentCodeIn ASC,
                                                      wAgentLevel ASC
                                                  );

    INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
    EXEC spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn, 'A', 'A', 'HKD';

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', '', '', '')

    --SELECT *
    --FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;

	CREATE TABLE #tmpAgentLvl_ASCV2(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wIsDirectCreditAcc CHAR(1)	
		,wAgentCode Nvarchar(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName	nvarchar(60),
		PRIMARY KEY (wAgentCodeIn, wAgentLevel)
	)
	CREATE NONCLUSTERED INDEX tmpAgentLvl_idx2 ON #tmpAgentLvl_ASCV2 (wUpLvlAgentCodeIn ASC)

	DECLARE @sUpAgentCodeIn VARCHAR(14), @sTopAgentLevel VARCHAR(14), @pIsUpAgent CHAR(1) = 'A'

	SELECT TOP 1 @sUpAgentCodeIn = wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = @sTopAgentLevel AND wExpireYearMth = ''

	INSERT INTO #tmpAgentLvl_ASCV2
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn, ISNULL(ag.wIsDirectCreditAcc,'N'),ag.wAgentCode,ag.wAgentCode_Display,ag.wCName
	FROM dbo.mAgentLevel lv WITH (NOLOCK)
	INNER JOIN dbo.mAgent ag WITH (NOLOCK)
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = CASE WHEN @pIsUpAgent = 'Y' THEN @sUpAgentCodeIn ELSE @pAgentCodeIn END
	AND lv.wExpireYearMth = ''

    SELECT mal.wAgentCodeIn,
           @pAgentCodeIn AS wLvlAgentCodeIn
    INTO #sLvAgentLst
    FROM #tmpAgentLvl_ASCV2 mal WHERE mal.wIsDirectCreditAcc = 'N' OR (mal.wAgentCodeIn = @pAgentCodeIn)

  
     ;WITH cteCapitalTranFreezeDtl AS (
		SELECT --tala.wLvlAgentCodeIn,
			   ectfd.wIOUAgentCodeIn,
			   ectfd.wIOURefNo,
			   SUM(ISNULL(ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD,0) ) wFreezeAmtHKD,
			   SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) ) wFreezeAmt
		FROM eCapitalTranFreezeDtl ectfd
		--INNER JOIN #sLvAgentLst AS tala  ON ectfd.wAgentCodeIn = tala.wAgentCodeIn		
		 GROUP BY  /*tala.wLvlAgentCodeIn,ectfd.wAgentCodeIn,*/ectfd.wIOUAgentCodeIn,ectfd.wIOURefNo

	 ), cteIOUData AS
    (
        SELECT DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - mai.wCreditDay + 1 AS wDayPassed,
               mai.wMType,
               IIF(mai.wTranType = 'SO' AND mai.wRollSource = '', 'CAPITAL', mai.wRollSource) AS wRollSource,
               mai.wTranType
        FROM dbo.mAgentIOU AS mai WITH (NOLOCK)
        INNER JOIN #sLvAgentLst AS tala  ON mai.wAgentCodeIn = tala.wAgentCodeIn		
		left JOIN  cteCapitalTranFreezeDtl AS ectfd ON ectfd.wIOUAgentCodeIn = mai.wAgentCodeIn /*AND  ectfd.wLvlAgentCodeIn = @pAgentCodeIn*/ AND  ectfd.wIOURefNo=mai.wRefNo AND mai.wOutstanding=ectfd.wFreezeAmt
        WHERE mai.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND mai.wOutstandingHKD > 0 AND mai.wOverdue = 'Y'
		AND (tala.wAgentCodeIn=@pAgentCodeIn OR @pShowSubLevel='Y' ) 
		AND (ectfd.wIOURefNo IS NULL  )
    )
    SELECT 
			--IIF(d.wMType = 'IOU',
   --            CASE d.wRollSource
   --                WHEN 'CAPITAL_M' THEN 'CAPITAL'
   --                WHEN 'MTHINT_M' THEN 'MTHINT'
   --                WHEN 'CIOU' THEN 'CIO'
   --                WHEN 'IOU' THEN 'CIO'
   --                WHEN '' THEN 'CIO'
			--	   WHEN 'POKER' THEN 'P'
   --                ELSE d.wRollSource
   --            END,
   --            d.wMType) AS wType,
			(CASE WHEN ISNULL(wRollSource,'') = '' THEN 
				(CASE 
					WHEN wTranType = 'SO' THEN 'CAPITAL'
					WHEN wTranType = 'IO' THEN 'IOU'
					WHEN wTranType = 'CIO' THEN 'CIO'
					WHEN wTranType = 'PO' THEN 'POKER'
				END)
			   WHEN wMType = 'IOU' THEN 
				(CASE wRollSource
                   WHEN 'CAPITAL_M' THEN 'CAPITAL'
                   WHEN 'MTHINT_M' THEN 'MTHINT'
                   WHEN 'CIOU' THEN 'CIO'
                   WHEN 'IOU' THEN 'CIO'
                   WHEN '' THEN 'CIO'
				   WHEN 'POKER' THEN 'P'
                   ELSE wRollSource
               END) ELSE wMType END) AS wType,
           MAX(d.wDayPassed) AS wMaxDayPassed
    INTO #sIOUDayPassed
    FROM cteIOUData AS d
    WHERE d.wDayPassed > 0
    GROUP BY (CASE WHEN ISNULL(wRollSource,'') = '' THEN 
				(CASE 
					WHEN wTranType = 'SO' THEN 'CAPITAL'
					WHEN wTranType = 'IO' THEN 'IOU'
					WHEN wTranType = 'CIO' THEN 'CIO'
					WHEN wTranType = 'PO' THEN 'POKER'
				END)
			   WHEN wMType = 'IOU' THEN 
				(CASE wRollSource
                   WHEN 'CAPITAL_M' THEN 'CAPITAL'
                   WHEN 'MTHINT_M' THEN 'MTHINT'
                   WHEN 'CIOU' THEN 'CIO'
                   WHEN 'IOU' THEN 'CIO'
                   WHEN '' THEN 'CIO'
				   WHEN 'POKER' THEN 'P'
                   ELSE wRollSource
               END) ELSE wMType END);


				
				 
    ;WITH cteMaxDayPassed AS
    (
        SELECT MAX(IIF(sidp.wType = 'CAPITAL', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_CAP,
               MAX(IIF(sidp.wType = 'MTHINT', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_MTH,
               MAX(IIF(sidp.wType = 'MASTER', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_MASTER,
               MAX(IIF(sidp.wType = 'CREDIT', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_CREDIT,
               MAX(IIF(sidp.wType = 'CIO', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_CIO,
               MAX(IIF(sidp.wType = 'CH', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_CH,
               MAX(IIF(sidp.wType = 'Y', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_Y,
               MAX(IIF(sidp.wType = 'F', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_F,
			   MAX(IIF(sidp.wType = 'P', sidp.wMaxDayPassed, 0)) AS wMaxDayPassed_P,
               MAX(sidp.wMaxDayPassed) AS wMaxDayPassed
        FROM #sIOUDayPassed AS sidp
    )
    INSERT INTO #sRtn
    (
		wAgentCodeIn,
        wOutstanding_CAP_N,
        wOutstanding_MTH_N,
        wOutstanding_MASTER_N,
        wOutstanding_CREDIT_N,
        wOutstanding_CIO_N,
        wOutstanding_CH_N,
		wOutstanding_P_N,
        wOutstanding_Y_N,
        wOutstanding_F_N,
        wSumOutstanding_N,
        wOutstanding_CAP_OD,
        wOutstanding_MTH_OD,
        wOutstanding_MASTER_OD,
        wOutstanding_CREDIT_OD,
        wOutstanding_CIO_OD,
        wOutstanding_CH_OD,
		wOutstanding_P_OD,
        wOutstanding_Y_OD,
        wOutstanding_F_OD,
        wSumOutstanding_OD,
        wTTLOutstanding_CAP_N,
        wTTLOutstanding_MTH_N,
        wTTLOutstanding_MASTER_N,
        wTTLOutstanding_CREDIT_N,
        wTTLOutstanding_CIO_N,
        wTTLOutstanding_CH_N,
		wTTLOutstanding_P_N,
        wTTLOutstanding_Y_N,
        wTTLOutstanding_F_N,
        wSumTTLOutstanding_N,
        wTTLOutstanding_CAP_OD,
        wTTLOutstanding_MTH_OD,
        wTTLOutstanding_MASTER_OD,
        wTTLOutstanding_CREDIT_OD,
        wTTLOutstanding_CIO_OD,
        wTTLOutstanding_CH_OD,
		wTTLOutstanding_P_OD,
        wTTLOutstanding_Y_OD,
        wTTLOutstanding_F_OD,
        wSumTTLOutstanding_OD,
        wMaxDayPassed_CAP,
        wMaxDayPassed_MTH,
        wMaxDayPassed_MASTER,
        wMaxDayPassed_CREDIT,
        wMaxDayPassed_CIO,
        wMaxDayPassed_CH,
		wMaxDayPassed_P,
        wMaxDayPassed_Y,
        wMaxDayPassed_F,
        wMaxDayPassed,
		wFreezeAmt,              			
		wTTLFreezeAmt,          
		wURemark,
		wOverdueAmt
    )
    SELECT 
		   @pAgentCodeIn,
		   gasculvrd.wOutstanding_CAP_N,
           gasculvrd.wOutstanding_MTH_N,
           gasculvrd.wOutstanding_MASTER_N,
           gasculvrd.wOutstanding_CREDIT_N,
           gasculvrd.wOutstanding_IOU_N + gasculvrd.wOutstanding_CIO_N,
           gasculvrd.wOutstanding_CH_N,
		   gasculvrd.wOutstanding_POKER_N,
           gasculvrd.wOutstanding_Y_N,
           gasculvrd.wOutstanding_F_N,
           gasculvrd.wOutstanding_CAP_N + gasculvrd.wOutstanding_MTH_N + gasculvrd.wOutstanding_MASTER_N + gasculvrd.wOutstanding_CREDIT_N
           + gasculvrd.wOutstanding_IOU_N + gasculvrd.wOutstanding_CIO_N + gasculvrd.wOutstanding_CH_N + gasculvrd.wOutstanding_Y_N
           + gasculvrd.wOutstanding_F_N + gasculvrd.wOutstanding_POKER_N,
           gasculvrd.wOutstanding_CAP_OD,
           gasculvrd.wOutstanding_MTH_OD,
           gasculvrd.wOutstanding_MASTER_OD,
           gasculvrd.wOutstanding_CREDIT_OD,
           gasculvrd.wOutstanding_IOU_OD + gasculvrd.wOutstanding_CIO_OD,
           gasculvrd.wOutstanding_CH_OD,
		   gasculvrd.wOutstanding_POKER_OD,
           gasculvrd.wOutstanding_Y_OD,
           gasculvrd.wOutstanding_F_OD,
           gasculvrd.wOutstanding_CAP_OD + gasculvrd.wOutstanding_MTH_OD + gasculvrd.wOutstanding_MASTER_OD + gasculvrd.wOutstanding_CREDIT_OD
           + gasculvrd.wOutstanding_IOU_OD + gasculvrd.wOutstanding_CIO_OD + gasculvrd.wOutstanding_CH_OD + gasculvrd.wOutstanding_Y_OD
           + gasculvrd.wOutstanding_F_OD + gasculvrd.wOutstanding_POKER_OD,
           gasculvrd.wTTLOutstanding_CAP_N,
           gasculvrd.wTTLOutstanding_MTH_N,
           gasculvrd.wTTLOutstanding_MASTER_N,
           gasculvrd.wTTLOutstanding_CREDIT_N,
           gasculvrd.wTTLOutstanding_IOU_N + gasculvrd.wTTLOutstanding_CIO_N,
           gasculvrd.wTTLOutstanding_CH_N,
		   gasculvrd.wTTLOutstanding_POKER_N,
           gasculvrd.wTTLOutstanding_Y_N,
           gasculvrd.wTTLOutstanding_F_N,
           gasculvrd.wTTLOutstanding_CAP_N + gasculvrd.wTTLOutstanding_MTH_N + gasculvrd.wTTLOutstanding_MASTER_N + gasculvrd.wTTLOutstanding_CREDIT_N
           + gasculvrd.wTTLOutstanding_IOU_N + gasculvrd.wTTLOutstanding_CIO_N + gasculvrd.wTTLOutstanding_CH_N + gasculvrd.wTTLOutstanding_Y_N
           + gasculvrd.wTTLOutstanding_F_N + gasculvrd.wTTLOutstanding_POKER_N,
           gasculvrd.wTTLOutstanding_CAP_OD,
           gasculvrd.wTTLOutstanding_MTH_OD,
           gasculvrd.wTTLOutstanding_MASTER_OD,
           gasculvrd.wTTLOutstanding_CREDIT_OD,
           gasculvrd.wTTLOutstanding_IOU_OD + gasculvrd.wTTLOutstanding_CIO_OD,
           gasculvrd.wTTLOutstanding_CH_OD,
		   gasculvrd.wTTLOutstanding_POKER_OD,
           gasculvrd.wTTLOutstanding_Y_OD,
           gasculvrd.wTTLOutstanding_F_OD,
           gasculvrd.wTTLOutstanding_CAP_OD + gasculvrd.wTTLOutstanding_MTH_OD + gasculvrd.wTTLOutstanding_MASTER_OD + gasculvrd.wTTLOutstanding_CREDIT_OD
           + gasculvrd.wTTLOutstanding_IOU_OD + gasculvrd.wTTLOutstanding_CIO_OD + gasculvrd.wTTLOutstanding_CH_OD + gasculvrd.wTTLOutstanding_Y_OD
           + gasculvrd.wTTLOutstanding_F_OD + gasculvrd.wTTLOutstanding_POKER_OD,
           ISNULL(sidp.wMaxDayPassed_CAP,0),
           ISNULL(sidp.wMaxDayPassed_MTH,0),
           ISNULL(sidp.wMaxDayPassed_MASTER,0),
           ISNULL(sidp.wMaxDayPassed_CREDIT,0),
           ISNULL(sidp.wMaxDayPassed_CIO,0),
           ISNULL(sidp.wMaxDayPassed_CH,0),
		   ISNULL(sidp.wMaxDayPassed_P,0),
           ISNULL(sidp.wMaxDayPassed_Y,0),
           ISNULL(sidp.wMaxDayPassed_F,0),
           ISNULL(sidp.wMaxDayPassed,0),
		   gasculvrd.wFreezeAmt,              			
		   gasculvrd.wTTLIOUFreezeAmt,          
		   gasculvrd.wURemark,
		   gasculvrd.wRealOutstanding_CAP_OD + gasculvrd.wRealOutstanding_MTH_OD + gasculvrd.wRealOutstanding_MASTER_OD + gasculvrd.wRealOutstanding_CREDIT_OD
		   + gasculvrd.wRealOutstanding_IOU_OD + gasculvrd.wRealOutstanding_CIO_OD + gasculvrd.wRealOutstanding_CH_OD + gasculvrd.wRealOutstanding_Y_OD
		   + gasculvrd.wRealOutstanding_F_OD + gasculvrd.wRealOutstanding_POKER_OD
    FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd,
         cteMaxDayPassed AS sidp;


---Update 2018-12-11
		;WITH cteAmt AS(
		SELECT 		SUM(wCreditAmt * currList.wFxRate) AS wCreditAmt,
					SUM(wCreditCapitalAmt * currList.wFxRate)-SUM(wCreditPresetAmt * currList.wFxRate) AS wCreditCapitalAmt,
					SUM(wCapitalAmt * currList.wFxRate) AS wCapitalAmt,		
					SUM(wMthInterestAmt * currList.wFxRate) AS wMthInterestAmt,						
					SUM(wForeignCapitalAmt * currList.wFxRate) AS wForeignCapitalAmt,		
					SUM(wMasterCasinoCreditAmt * currList.wFxRate) AS wMasterCasinoCreditAmt,		
					SUM(wCashLoanAmt * currList.wFxRate) AS wCashLoanAmt,	
					SUM(wCreditAmtForeign * currList.wFxRate) AS wCreditAmtForeign,	
					SUM(wCreditAmtYellow * currList.wFxRate) AS wCreditAmtYellow,
					SUM(ect.wPokerCreditAmt * currList.wFxRate) AS wPokerCreditAmt,
					SUM(wCreditPresetAmt * currList.wFxRate) AS wCreditPresetAmt					
				FROM dbo.eCreditTran ect
		INNER JOIN dbo.fnGetCurrList_All('', 'HKD', '','') currList ON ect.wCurrCode=currList.wCurrCode
		WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus='O'	
		)
		UPDATE #sRtn SET	   wForeignCapitalAmt=cteAmt.wForeignCapitalAmt,
							   wCapitalAmt=cteAmt.wCapitalAmt,
							   wMthInterestAmt=cteAmt.wMthInterestAmt,
							   wMasterCasinoCreditAmt=cteAmt.wMasterCasinoCreditAmt,
							   wCreditAmt=cteAmt.wCreditAmt,
							   wCreditCapitalAmt=cteAmt.wCreditCapitalAmt,
							   wCreditPresetAmt=cteAmt.wCreditPresetAmt,
							   wCashLoanAmt=cteAmt.wCashLoanAmt,
							   wCreditAmtForeign=cteAmt.wCreditAmtForeign,
							   wCreditAmtYellow=cteAmt.wCreditAmtYellow,
							   wPokerCreditAmt = cteAmt.wPokerCreditAmt
		 FROM cteAmt,#sRtn
		

		--SELECT * FROM #sLvAgentLst

	--	;WITH cteMAgentIOUWithType AS (
	--          SELECT wAgentCodeIn,wFreezeAmtHKD,wRefNo,wRollSource,wOverdue,wOutstandingHKD,IIF(wMType = 'IOU',
 --                  CASE wRollSource
 --                  WHEN 'CAPITAL_M' THEN 'CAPITAL'
 --                  WHEN 'MTHINT_M' THEN 'MTHINT'
 --                  WHEN 'CIOU' THEN 'CIO'
 --                  WHEN 'IOU' THEN 'CIO'
 --                  WHEN '' THEN 'CIO'
	--			   WHEN 'POKER' THEN 'P'
 --                  ELSE wRollSource
 --              END,
 --              wMType) AS wType,
	--		   wRateType,
	--		   wCurrCode,
	--		   wFxRate,
	--		   wSourceCurrCode,
	--		   wSourceFxRate
	--		  FROM dbo.mAgentIOU 
	--)
	--	SELECT ectfd.*
	--	FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   --INNER JOIN cteMAgentIOUWithType miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo --AND ectfd.wAgentCodeIn = @pAgentCodeIn
	   --INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   --INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   --INNER JOIN #sLvAgentLst AS tala ON miou.wAgentCodeIn = tala.wAgentCodeIn --AND ectfd.wAgentCodeIn = tala.wAgentCodeIn
	   --INNER JOIN #sLvAgentLst AS tala2 ON ectfd.wAgentCodeIn = tala2.wAgentCodeIn
    --    WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y' --AND ectfd.wEndDate = ''
		--GROUP BY tala.wLvlAgentCodeIn 

		--SELECT * FROM #sRtn

      ;WITH cteMAgentIOUWithType AS (
	          SELECT wAgentCodeIn,wFreezeAmtHKD,wRefNo,wRollSource,wOverdue,wOutstandingHKD,
			  --IIF(wMType = 'IOU',
     --              CASE wRollSource
     --              WHEN 'CAPITAL_M' THEN 'CAPITAL'
     --              WHEN 'MTHINT_M' THEN 'MTHINT'
     --              WHEN 'CIOU' THEN 'CIO'
     --              WHEN 'IOU' THEN 'CIO'
     --              WHEN '' THEN 'CIO'
				 --  WHEN 'POKER' THEN 'P'
     --              ELSE wRollSource
     --          END,
     --          wMType) AS wType,
			   (CASE WHEN ISNULL(wRollSource,'') = '' THEN 
				(CASE 
					WHEN wTranType = 'SO' THEN 'CAPITAL'
					WHEN wTranType = 'IO' THEN 'IOU'
					WHEN wTranType = 'CIO' THEN 'CIO'
					WHEN wTranType = 'PO' THEN 'POKER'
				END)
			   WHEN wMType = 'IOU' THEN 
				(CASE wRollSource
                   WHEN 'CAPITAL_M' THEN 'CAPITAL'
                   WHEN 'MTHINT_M' THEN 'MTHINT'
                   WHEN 'CIOU' THEN 'CIO'
                   WHEN 'IOU' THEN 'CIO'
                   WHEN '' THEN 'CIO'
				   WHEN 'POKER' THEN 'P'
                   ELSE wRollSource
               END) ELSE wMType END) AS wType,
			   wRateType,
			   wCurrCode,
			   wFxRate,
			   wSourceCurrCode,
			   wSourceFxRate
			  FROM dbo.mAgentIOU 
	),	
	  cteAgentFreezeDataByType AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CAPITAL',1,0)) AS wFreezeAmtHKD_CAPITAL,
	          SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MTHINT',1,0))  AS wFreezeAmtHKD_MTHINT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MASTER',1,0))  AS wFreezeAmtHKD_MASTER,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CREDIT',1,0))  AS wFreezeAmtHKD_CREDIT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CIO',1,0))     AS wFreezeAmtHKD_CIO,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CH',1,0)) AS wFreezeAmtHKD_CH,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'Y',1,0)) AS wFreezeAmtHKD_Y,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'F',1,0)) AS wFreezeAmtHKD_F,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'P',1,0)) AS wFreezeAmtHKD_P,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD,
			  ectfd.wIOUAgentCodeIn AS wAgentCodeIn 
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN cteMAgentIOUWithType miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE  /*ectfd.wAgentCodeIn = @pAgentCodeIn AND */ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
	   GROUP BY ectfd.wIOUAgentCodeIn
	),
	  ctelvlAgentFreezeDataByType AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CAPITAL',1,0)) AS wTTLFreezeAmtHKD_CAPITAL,
	          SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MTHINT',1,0))  AS wTTLFreezeAmtHKD_MTHINT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MASTER',1,0))  AS wTTLFreezeAmtHKD_MASTER,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CREDIT',1,0))  AS wTTLFreezeAmtHKD_CREDIT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CIO',1,0))     AS wTTLFreezeAmtHKD_CIO,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CH',1,0)) AS wTTLFreezeAmtHKD_CH,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'Y',1,0)) AS wTTLFreezeAmtHKD_Y,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'F',1,0)) AS wTTLFreezeAmtHKD_F,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'P',1,0)) AS wTTLFreezeAmtHKD_P,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD,
			  tala.wLvlAgentCodeIn  AS wAgentCodeIn  
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN cteMAgentIOUWithType miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo --AND ectfd.wAgentCodeIn = @pAgentCodeIn
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   INNER JOIN #sLvAgentLst AS tala ON miou.wAgentCodeIn = tala.wAgentCodeIn --AND ectfd.wAgentCodeIn=tala.wAgentCodeIn
	   --INNER JOIN #sLvAgentLst AS tala2 ON ectfd.wAgentCodeIn = tala2.wAgentCodeIn
        WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
		GROUP BY tala.wLvlAgentCodeIn 
	   ),	
	  cteAgentFreezeDataByType_N AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CAPITAL',1,0)) AS wFreezeAmtHKD_CAPITAL,
	          SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MTHINT',1,0))  AS wFreezeAmtHKD_MTHINT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MASTER',1,0))  AS wFreezeAmtHKD_MASTER,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CREDIT',1,0))  AS wFreezeAmtHKD_CREDIT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CIO',1,0))     AS wFreezeAmtHKD_CIO,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CH',1,0)) AS wFreezeAmtHKD_CH,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'Y',1,0)) AS wFreezeAmtHKD_Y,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'F',1,0)) AS wFreezeAmtHKD_F,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'P',1,0)) AS wFreezeAmtHKD_P,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD,
			  ectfd.wIOUAgentCodeIn AS wAgentCodeIn 
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN cteMAgentIOUWithType miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE /*ectfd.wAgentCodeIn = @pAgentCodeIn AND */ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
	   GROUP BY ectfd.wIOUAgentCodeIn
	),
	  ctelvlAgentFreezeDataByType_N AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CAPITAL',1,0)) AS wTTLFreezeAmtHKD_CAPITAL,
	          SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MTHINT',1,0))  AS wTTLFreezeAmtHKD_MTHINT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'MASTER',1,0))  AS wTTLFreezeAmtHKD_MASTER,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CREDIT',1,0))  AS wTTLFreezeAmtHKD_CREDIT,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CIO',1,0))     AS wTTLFreezeAmtHKD_CIO,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'CH',1,0)) AS wTTLFreezeAmtHKD_CH,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'Y',1,0)) AS wTTLFreezeAmtHKD_Y,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'F',1,0)) AS wTTLFreezeAmtHKD_F,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate)) * IIF(miou.wType = 'P',1,0)) AS wTTLFreezeAmtHKD_P,
			  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD,
			   tala.wLvlAgentCodeIn  AS wAgentCodeIn  
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN cteMAgentIOUWithType miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo --AND ectfd.wAgentCodeIn = @pAgentCodeIn
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   INNER JOIN #sLvAgentLst AS tala
        ON miou.wAgentCodeIn = tala.wAgentCodeIn 
		--INNER JOIN #sLvAgentLst AS tala2 ON ectfd.wAgentCodeIn = tala2.wAgentCodeIn
        WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE', 'TIMELY' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
		GROUP BY  tala.wLvlAgentCodeIn  
	   )
	    UPDATE rtn SET
		rtn.wOutstanding_CAP_OD = rtn.wOutstanding_CAP_OD - ISNULL(c1.wFreezeAmtHKD_CAPITAL,0),
        rtn.wOutstanding_MTH_OD = rtn.wOutstanding_MTH_OD - ISNULL(c1.wFreezeAmtHKD_MTHINT,0),
		rtn.wOutstanding_MASTER_OD =rtn.wOutstanding_MASTER_OD - ISNULL(c1.wFreezeAmtHKD_MASTER,0),
        rtn.wOutstanding_CREDIT_OD = rtn.wOutstanding_CREDIT_OD - ISNULL(c1.wFreezeAmtHKD_CREDIT,0),
        rtn.wOutstanding_CIO_OD =rtn.wOutstanding_CIO_OD - ISNULL(c1.wFreezeAmtHKD_CIO,0),
        rtn.wOutstanding_CH_OD =rtn.wOutstanding_CH_OD - ISNULL(c1.wFreezeAmtHKD_CH,0),
		rtn.wOutstanding_P_OD =rtn.wOutstanding_P_OD - ISNULL(c1.wFreezeAmtHKD_P,0),
        rtn.wOutstanding_Y_OD =rtn.wOutstanding_Y_OD - ISNULL(c1.wFreezeAmtHKD_Y,0),
        rtn.wOutstanding_F_OD =rtn.wOutstanding_F_OD - ISNULL(c1.wFreezeAmtHKD_F,0),
        rtn.wSumOutstanding_OD =rtn.wSumOutstanding_OD - ISNULL(c1.wSumFreezeAmtHKD,0),
		rtn.wTTLOutstanding_CAP_OD = rtn.wTTLOutstanding_CAP_OD - ISNULL(c2.wTTLFreezeAmtHKD_CAPITAL,0),
        rtn.wTTLOutstanding_MTH_OD = rtn.wTTLOutstanding_MTH_OD - ISNULL(c2.wTTLFreezeAmtHKD_MTHINT,0),
        rtn.wTTLOutstanding_MASTER_OD = rtn.wTTLOutstanding_MASTER_OD - ISNULL(c2.wTTLFreezeAmtHKD_MASTER,0),
        rtn.wTTLOutstanding_CREDIT_OD = rtn.wTTLOutstanding_CREDIT_OD - ISNULL(c2.wTTLFreezeAmtHKD_CREDIT,0),
        rtn.wTTLOutstanding_CIO_OD = rtn.wTTLOutstanding_CIO_OD - ISNULL(c2.wTTLFreezeAmtHKD_CIO,0),
        rtn.wTTLOutstanding_CH_OD = rtn.wTTLOutstanding_CH_OD - ISNULL(c2.wTTLFreezeAmtHKD_CH,0),
		rtn.wTTLOutstanding_P_OD = rtn.wTTLOutstanding_P_OD - ISNULL(c2.wTTLFreezeAmtHKD_P,0),
        rtn.wTTLOutstanding_Y_OD = rtn.wTTLOutstanding_Y_OD - ISNULL(c2.wTTLFreezeAmtHKD_Y,0),
        rtn.wTTLOutstanding_F_OD = rtn.wTTLOutstanding_F_OD - ISNULL(c2.wTTLFreezeAmtHKD_F,0),
        rtn.wSumTTLOutstanding_OD = rtn.wSumTTLOutstanding_OD - ISNULL(c2.wSumFreezeAmtHKD,0),
		
		rtn.wOutstanding_CAP_N = rtn.wOutstanding_CAP_N - ISNULL(c3.wFreezeAmtHKD_CAPITAL,0),
        rtn.wOutstanding_MTH_N = rtn.wOutstanding_MTH_N - ISNULL(c3.wFreezeAmtHKD_MTHINT,0),
		rtn.wOutstanding_MASTER_N =rtn.wOutstanding_MASTER_N - ISNULL(c3.wFreezeAmtHKD_MASTER,0),
        rtn.wOutstanding_CREDIT_N = rtn.wOutstanding_CREDIT_N - ISNULL(c3.wFreezeAmtHKD_CREDIT,0),
        rtn.wOutstanding_CIO_N =rtn.wOutstanding_CIO_N - ISNULL(c3.wFreezeAmtHKD_CIO,0),
        rtn.wOutstanding_CH_N =rtn.wOutstanding_CH_N - ISNULL(c3.wFreezeAmtHKD_CH,0),
		rtn.wOutstanding_P_N =rtn.wOutstanding_P_N - ISNULL(c3.wFreezeAmtHKD_P,0),
        rtn.wOutstanding_Y_N =rtn.wOutstanding_Y_N - ISNULL(c3.wFreezeAmtHKD_Y,0),
        rtn.wOutstanding_F_N =rtn.wOutstanding_F_N - ISNULL(c3.wFreezeAmtHKD_F,0),
        rtn.wSumOutstanding_N =rtn.wSumOutstanding_N - ISNULL(c3.wSumFreezeAmtHKD,0),
		rtn.wTTLOutstanding_CAP_N = rtn.wTTLOutstanding_CAP_N - ISNULL(c4.wTTLFreezeAmtHKD_CAPITAL,0),
        rtn.wTTLOutstanding_MTH_N = rtn.wTTLOutstanding_MTH_N - ISNULL(c4.wTTLFreezeAmtHKD_MTHINT,0),
        rtn.wTTLOutstanding_MASTER_N = rtn.wTTLOutstanding_MASTER_N - ISNULL(c4.wTTLFreezeAmtHKD_MASTER,0),
        rtn.wTTLOutstanding_CREDIT_N = rtn.wTTLOutstanding_CREDIT_N - ISNULL(c4.wTTLFreezeAmtHKD_CREDIT,0),
        rtn.wTTLOutstanding_CIO_N = rtn.wTTLOutstanding_CIO_N - ISNULL(c4.wTTLFreezeAmtHKD_CIO,0),
        rtn.wTTLOutstanding_CH_N = rtn.wTTLOutstanding_CH_N - ISNULL(c4.wTTLFreezeAmtHKD_CH,0),
		rtn.wTTLOutstanding_P_N = rtn.wTTLOutstanding_P_N - ISNULL(c4.wTTLFreezeAmtHKD_P,0),
        rtn.wTTLOutstanding_Y_N = rtn.wTTLOutstanding_Y_N - ISNULL(c4.wTTLFreezeAmtHKD_Y,0),
        rtn.wTTLOutstanding_F_N = rtn.wTTLOutstanding_F_N- ISNULL(c4.wTTLFreezeAmtHKD_F,0),
        rtn.wSumTTLOutstanding_N = rtn.wSumTTLOutstanding_N - ISNULL(c4.wSumFreezeAmtHKD,0)		
		FROM #sRtn rtn 
		LEFT JOIN cteAgentFreezeDataByType AS c1 ON c1.wAgentCodeIn = rtn.wAgentCodeIn
		LEFT JOIN ctelvlAgentFreezeDataByType c2 ON c2.wAgentCodeIn = rtn.wAgentCodeIn
		LEFT JOIN cteAgentFreezeDataByType_N AS c3 ON c1.wAgentCodeIn = rtn.wAgentCodeIn
		LEFT JOIN ctelvlAgentFreezeDataByType_N c4 ON c2.wAgentCodeIn = rtn.wAgentCodeIn





		--SELECT rtn.wOutstanding_CIO_OD,c1.wFreezeAmtHKD_CIO,rtn.wTTLOutstanding_CIO_OD , c2.wTTLFreezeAmtHKD_CIO  
		--FROM #sRtn rtn 
		--LEFT JOIN cteAgentFreezeDataByType AS c1 ON c1.wAgentCodeIn = rtn.wAgentCodeIn
		--LEFT JOIN ctelvlAgentFreezeDataByType c2 ON c2.wAgentCodeIn = rtn.wAgentCodeIn



    SELECT *
    FROM #sRtn AS sr;
	

    IF OBJECT_ID('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
        DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData;
    IF OBJECT_ID('tempdb..#sIOUDayPassed') IS NOT NULL
        DROP TABLE #sIOUDayPassed;
    IF OBJECT_ID('tempdb..#sLvAgentLst') IS NOT NULL
        DROP TABLE #sLvAgentLst;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;
END;









GO
