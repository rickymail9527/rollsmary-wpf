SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
exec [spq].[GetRptMDWinLossInfoV2] '1000049270' , 'N'
*/
CREATE PROCEDURE [test].[GetRptMDV5WinLossInfo_Alex]
(
	-- 客戶報表 V5
	/* 
		Remark:
		Clone from spq.GetRptMDWinLossInfoV4 
	*/
	@pAgentCodeIn varchar(14),
	@pShowSubLevel VARCHAR(1)	
)



AS
--DECLARE @pAgentCodeIn varchar(14) = '1000031235',
--	@pShowSubLevel VARCHAR(1) = 'N'
BEGIN
/*

	DECLARE @RESULT TABLE 
	(
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Old VARCHAR(50),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(50),
		wLang1 NVARCHAR(50),
		wProvince NVARCHAR(50),
		wAgentType VARCHAR(50),
		wAgentIdentity VARCHAR(50),
		wAgentLevel VARCHAR(10),
		wTeamFollow VARCHAR(50),
		wCreateDate DATE,
		wBirthDate DATE,
		wAge	INT,
		wPlaceOfIssue Nvarchar(30),
		wBAmount DECIMAL(18,4),
		wCredit_SUM DECIMAL(18,4),
		wCapitalAmt DECIMAL(18,4),
		wMthInterestAmt DECIMAL(18,4),
		wFreezeAmt DECIMAL(18,4),
		wIOUPenalty DECIMAL(18,4),
		wOutstanding_SUM DECIMAL(18,4),
		wOutstanding_M DECIMAL(18,4),
		wOutstanding_F DECIMAL(18,4),
		wOutstanding_Y DECIMAL(18,4),
		wOutstanding_SUM_N DECIMAL(18,4),
		wOutstanding_M_N DECIMAL(18,4),
		wOutstanding_F_N DECIMAL(18,4),
		wOutstanding_Y_N DECIMAL(18,4),
		wOutstanding_SUM_OD DECIMAL(18,4),
		wOutstanding_M_OD DECIMAL(18,4),
		wOutstanding_F_OD DECIMAL(18,4),
		wOutstanding_Y_OD DECIMAL(18,4),
		wULOutstanding_SUM DECIMAL(18,4),
		wULOutstanding_M DECIMAL(18,4),
		wULOutstanding_F DECIMAL(18,4),
		wULOutstanding_Y DECIMAL(18,4),
		wULOutstanding_SUM_N DECIMAL(18,4),
		wULOutstanding_M_N DECIMAL(18,4),
		wULOutstanding_F_N DECIMAL(18,4),
		wULOutstanding_Y_N DECIMAL(18,4),
		wULOutstanding_SUM_OD DECIMAL(18,4),
		wULOutstanding_M_OD DECIMAL(18,4),
		wULOutstanding_F_OD DECIMAL(18,4),
		wULOutstanding_Y_OD DECIMAL(18,4),
		wBackDate DATE,
		wSolution VARCHAR(1000),
		wUplvlAgentCode_Display	NVARCHAR(30),
		wUplvlAgentCName	NVARCHAR(30),
		wUplvlAgentNickName NVARCHAR(30),
		wUplvlAgentLevel INT,
		wUplvlAgentIdentity NVARCHAR(30),
		wMDBossCodeIn VARCHAR(14),
		wMDBossName VARCHAR(50),
		wMDBossNickName VARCHAR(50),
		wMDBossBirthDate DATETIME2(7),
		wMDBossAge INT,
		wMDBossProvince VARCHAR(50),
		wUplvlMDBossCName NVARCHAR(30),
		wUplvlMDBossNickName NVARCHAR(30),
		wIOUContractNo NVARCHAR(50),
		wSex CHAR(1),
		wMDBossSex CHAR(1),
		wMaxDayPassed		   INT,
		wMaxDayPassed_F		   INT,
		wMaxDayPassed_Y		   INT,
		wMaxDayPassed_AgentOnly INT,
		wMaxDayPassed_DownOnly  INT,
		wMaxDayPassed_All	   INT,
		wIntroducer_Old             NVARCHAR(20),
        wIntroducer_CName           NVARCHAR(30),
        wIntroducer_NickName        NVARCHAR(40),
        wIntroducer_MDBOSSCName     NVARCHAR(30),
        wIntroducer_MDBOSSNickName  NVARCHAR(40),
        wIntroducer_Identity        VARCHAR(20),
        wIntroducer2_Old            NVARCHAR(20),
        wIntroducer2_CName          NVARCHAR(30),
        wIntroducer2_NickName       NVARCHAR(40),
        wIntroducer2_MDBOSSCName    NVARCHAR(30),
        wIntroducer2_MDBOSSNickName NVARCHAR(40),
        wIntroducer2_Identity       VARCHAR(20),
		wAgentExperience			VARCHAR(15),
		wCreditDate      date,
		wLoyaltyRating varchar(10),
		wFundSourceRemark nvarchar(4000),
		wLastContactBy nvarchar(30),
		wLastContactDatetime DATETIME2(7),
		wContactType  VARCHAR(6),
		wShareDate date
	)
	Select * from @RESULT;
    RETURN;
*/

	SET NOCOUNT ON;

	CREATE TABLE  #GetAgentSummaryCredit_UpLvl_V3_ResultData 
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
		wPokerPropsUnlimit         CHAR(1),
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
		wPokerPropsCreditAmt       NUMERIC(18,4)  NOT NULL,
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
        wDnLvlAgentCodeIn          VARCHAR(14)
	)
	/*

	CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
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

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_MTH NUMERIC(18,4)
		,wOutstanding_MASTER NUMERIC(18,4)
		,wOutstanding_CREDIT NUMERIC(18,4)
		,wOutstanding_IOU NUMERIC(18,4)
		,wOutstanding_CIO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_MTH_N NUMERIC(18,4)
		,wOutstanding_MASTER_N NUMERIC(18,4)
		,wOutstanding_CREDIT_N NUMERIC(18,4)
		,wOutstanding_IOU_N NUMERIC(18,4)
		,wOutstanding_CIO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_MTH_OD NUMERIC(18,4)
		,wOutstanding_MASTER_OD NUMERIC(18,4)
		,wOutstanding_CREDIT_OD NUMERIC(18,4)
		,wOutstanding_IOU_OD NUMERIC(18,4)
		,wOutstanding_CIO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_MTH NUMERIC(18,4)
		,wTTLOutstanding_MASTER NUMERIC(18,4)
		,wTTLOutstanding_CREDIT NUMERIC(18,4)
		,wTTLOutstanding_IOU NUMERIC(18,4)
		,wTTLOutstanding_CIO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_MTH_N NUMERIC(18,4)
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)
		,wTTLOutstanding_IOU_N NUMERIC(18,4)
		,wTTLOutstanding_CIO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_MTH NUMERIC(18,4)
		,wRealOutstanding_MASTER NUMERIC(18,4)
		,wRealOutstanding_CREDIT NUMERIC(18,4)
		,wRealOutstanding_IOU NUMERIC(18,4)
		,wRealOutstanding_CIO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_MTH_N NUMERIC(18,4)
		,wRealOutstanding_MASTER_N NUMERIC(18,4)
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)
		,wRealOutstanding_IOU_N NUMERIC(18,4)
		,wRealOutstanding_CIO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_MTH_OD NUMERIC(18,4)
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)
		,wRealOutstanding_IOU_OD NUMERIC(18,4)
		,wRealOutstanding_CIO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)
		-------
		,wDnAgentLevel NVARCHAR(50)
	)
		*/
	CREATE INDEX ResultData_idx ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (wAgentCodeIn ASC,wAgentLevel ASC)

	CREATE TABLE #tmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)
----------------------------------------------------------------------------------------------------------------------------
	DECLARE @wBAmount DECIMAL(18,4)
	DECLARE @wBackDate DATE
	DECLARE @wSolution NVARCHAR(1000)
	DECLARE @wAgentType VARCHAR(15)
	DECLARE @wAgentIdentity VARCHAR(20)
	DECLARE @wAgentLevel VARCHAR(20)
	DECLARE @wTeamFollow NVARCHAR(50)
	DECLARE @wIOUPenalty DECIMAL(18,4)	
	DECLARE @wOutstanding_M DECIMAL(18,4)
	DECLARE @wOutstanding_F DECIMAL(18,4)
	DECLARE @wOutstanding_Y DECIMAL(18,4)
	DECLARE @wOutstanding_M_N DECIMAL(18,4)
	DECLARE @wOutstanding_F_N DECIMAL(18,4)
	DECLARE @wOutstanding_Y_N DECIMAL(18,4)
	DECLARE @wOutstanding_M_OD DECIMAL(18,4)
	DECLARE @wOutstanding_F_OD DECIMAL(18,4)
	DECLARE @wOutstanding_Y_OD DECIMAL(18,4)
	DECLARE @wTTLOutstanding_M DECIMAL(18,4)
	DECLARE @wTTLOutstanding_F DECIMAL(18,4)
	DECLARE @wTTLOutstanding_Y DECIMAL(18,4)
	DECLARE @wTTLOutstanding_M_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_F_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_Y_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_M_OD DECIMAL(18,4)
	DECLARE @wTTLOutstanding_F_OD DECIMAL(18,4)
	DECLARE @wTTLOutstanding_Y_OD DECIMAL(18,4)
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sUpLvlAgentCodeIn VARCHAR(14)
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	SET @sYearMth = CONVERT(VARCHAR(6), dbo.fnUTC8Now(), 112);

	--Get Current Rate
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType 
	INTO #sCurrRate 
	FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	--Get amount from [spq].[GetAgentSummaryCredit_UpLvl_V3]
	INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
	EXEC spq.GetAgentSummaryCredit_UpLvl_V3_Alex @pAgentCodeIn,'A','A','HKD'

	--Get Agent Type
	--INSERT INTO #tmpAgentType
	--EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn,'','',0

	--SELECT @wAgentType = wAgentType FROM #tmpAgentType


	--OP#14586 加入AGENT Type Detail
	SELECT
		@wAgentType = wAgentType,
		@wAgentIdentity = wAgentIdentity,
		@wAgentLevel = wAgentLevel
	FROM
		dbo.fnGetAgentIdentity(@pAgentCodeIn);

		
		

		
	SELECT TOP 1 @wTeamFollow = T.wName +' | '+ U.wCName
	FROM dbo.mAgentFollow AF
	INNER JOIN dbo.mAgentFollowDtl AFD
	ON AF.RowID = AFD.wAgentFollowRid
	AND AFD.wYearMth = ''
	INNER JOIN dbo.mTeam T
	ON T.RowID = AF.wTeamRid
	AND T.wYearMth = ''
	INNER JOIN dbo.mUsr U
	ON U.RowID = AFD.wUsrRid
	LEFT JOIN dbo.mDepartment AS md 
	ON AF.wDeptRid = md.RowID
	WHERE AF.wYearMth = '' AND AF.wStatus = 'A' AND AF.wAgentCodeIn = @pAgentCodeIn AND AFD.wIsMainInCharge = 'Y' AND md.wCode = 'DEVELOP'

	--Get 存卡Amount	
	SELECT @wBAmount = SUM(AB.wStoreCashChip * ISNULL(CR.wFxRate, 1))
	FROM dbo.mAgentBal AB
	LEFT JOIN #sCurrRate CR
	ON AB.wCurrCode = CR.wCurrCode AND CR.wToCurrCode = 'HKD'
	WHERE AB.wAgentCodeIn = @pAgentCodeIn
	
	--Get 已簽M, 已簽海外, 已簽營運 & 已簽M, 已簽海外, 已簽營運 (未過期)
	--IF @pShowSubLevel = 'N' Begin
	SELECT 
		--個人
		@wOutstanding_M = wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO,
		@wOutstanding_F = wOutstanding_F,
		@wOutstanding_Y = wOutstanding_Y,
	    @wOutstanding_M_N =  wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N + wOutstanding_IOU_N + wOutstanding_CIO_N,
		@wOutstanding_F_N = wOutstanding_F_N,
		@wOutstanding_Y_N = wOutstanding_Y_N,
		@wOutstanding_M_OD = wOutstanding_CAP_OD + wOutstanding_MTH_OD + wOutstanding_MASTER_OD + wOutstanding_CREDIT_OD + wOutstanding_IOU_OD + wOutstanding_CIO_OD,
		@wOutstanding_F_OD = wOutstanding_F_OD,
		@wOutstanding_Y_OD = wOutstanding_Y_OD,

		--連下線
		@wTTLOutstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
		@wTTLOutstanding_F = wTTLOutstanding_F,
		@wTTLOutstanding_Y = wTTLOutstanding_Y,
		@wTTLOutstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
		@wTTLOutstanding_F_N = wTTLOutstanding_F_N,
		@wTTLOutstanding_Y_N = wTTLOutstanding_Y_N,
		@wTTLOutstanding_M_OD = wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD + wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD,
		@wTTLOutstanding_F_OD = wTTLOutstanding_F_OD,
		@wTTLOutstanding_Y_OD = wTTLOutstanding_Y_OD
	FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END Else BEGIN
		--SELECT @wOutstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
		--	   @wOutstanding_F = wTTLOutstanding_F,
		--	   @wOutstanding_Y = wTTLOutstanding_Y,
		--	   @wOutstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
		--	   @wOutstanding_F_N = wTTLOutstanding_F_N,
		--	   @wOutstanding_Y_N = wTTLOutstanding_Y_N
		--FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END
	--Get 還款方案
	;WITH cteAllCreditControlContact AS (
		SELECT eccc.RowID, eccc.wAgentCodeIn, eccc.wDate, eccc.wSolution FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT vccc.RowID, vccc.wAgentCodeIn, vccc.wDate, vccc.wSolution FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT top 1 @wBackDate = cteAllCreditControlContact.wDate, @wSolution = cteAllCreditControlContact.wSolution from cteAllCreditControlContact
	WHERE cteAllCreditControlContact.wAgentCodeIn = @pAgentCodeIn
	ORDER BY cteAllCreditControlContact.wDate DESC;

	--Get 罰息
	WITH cteAllIOUPenalty AS 
     (
		SELECT eip.wCurPenaltyHKD, eip.wTotSettleAmtHKD, eip.wCompNo, eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent, eip.wStatus, eip.wAgentCodeIn FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT wCurPenaltyHKD, wTotSettleAmtHKD, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
     )
	SELECT @wIOUPenalty = sum(isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0))
	FROM cteAllIOUPenalty ip
	INNER JOIN dbo.mCompany mc
	ON ip.wCompNo = mc.wCompNo
	WHERE ip.wActionType = ''
	AND ip.wDisable_Current != 1
	AND ip.wDisable_Permanent != 1
	AND ip.wStatus = 'O'
	AND ip.wAgentCodeIn = @pAgentCodeIn

	-- Agent Level
	;WITH cteAgentLevel AS (
		SELECT 
			mal.wAgentCodeIn, 	
			CASE WHEN mal.wAgentLevel > 3 THEN 3 ELSE 
				CASE WHEN mal.wAgentLevel <> 1 THEN 
					mal.wAgentLevel - 1 
				ELSE 
					mal.wAgentLevel 
				END 
			END AS wAgentLevel
		FROM dbo.mAgentLevel mal
		WHERE mal.wAgentCodeIn = @pAgentCodeIn
		AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
		AND mal.wEffectYearMth <= @sYearMth
		AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)
	)
	SELECT @sUpLvlAgentCodeIn = mal.wLvlAgentCodeIn FROM dbo.mAgentLevel mal
	INNER JOIN cteAgentLevel cal
		ON cal.wAgentCodeIn = mal.wAgentCodeIn
		AND cal.wAgentLevel = mal.wAgentLevel
	WHERE
		mal.wEffectYearMth <= @sYearMth
		AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth);


    -- Agent level list
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn
    INTO #sLvAgentLst
    FROM dbo.mAgentLevel mal WITH (NOLOCK)
    INNER JOIN mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
    WHERE mal.wEffectYearMth <= @sYearMth
		AND (   mal.wExpireYearMth IS NULL
			   OR mal.wExpireYearMth = ''
			   OR mal.wExpireYearMth >= @sYearMth
		    )
		AND mal.wLvlAgentCodeIn = @pAgentCodeIn;

    --SELECT * FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;
		
    -- IOU Day Passed
    WITH cteIOUData AS
    (
		SELECT tala.wAgentCodeIn,
			   DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) AS wDayPassed,
			   mai.wMType AS wIOUType
		FROM #sLvAgentLst AS tala
			INNER JOIN dbo.mAgentIOU AS mai WITH (NOLOCK) ON mai.wAgentCodeIn = tala.wAgentCodeIn
		WHERE mai.wMType IN ('IOU', 'Y', 'F')
    )
    SELECT
	   MAX(IIF(d.wIOUType NOT IN ('Y', 'F'), d.wDayPassed, 0)) AS wMaxDayPassed,
	   MAX(IIF(d.wIOUType = 'F', d.wDayPassed, 0)) AS wMaxDayPassed_F,
	   MAX(IIF(d.wIOUType = 'Y', d.wDayPassed, 0)) AS wMaxDayPassed_Y,
	   MAX(IIF(d.wAgentCodeIn = @pAgentCodeIn, d.wDayPassed, 0)) AS wMaxDayPassed_AgentOnly,
	   MAX(IIF(d.wAgentCodeIn <> @pAgentCodeIn, d.wDayPassed, 0)) AS wMaxDayPassed_DownOnly,
	   MAX(d.wDayPassed) AS wMaxDayPassed_All
    INTO #sIOUDayPassed
    FROM cteIOUData AS d
    WHERE d.wDayPassed > 0;

	;WITH cteAgentMD AS (
		SELECT TOP 1 eam.RowID 
		FROM SUNERP.dbo.AgentMD eam
		WHERE eam.AgentCodeIn = @pAgentCodeIn AND eam.RecStatus = 'C'
		ORDER BY eam.CurDateTime DESC
	)
	SELECT eam.AgentCodeIn AS wAgentCodeIn, eam.AgentExperience AS wAgentExperience
	INTO #sAgentMD
	FROM cteAgentMD cam
	INNER JOIN SUNERP.dbo.AgentMDInfo eam ON eam.RefRID = cam.RowID;

	DECLARE @wShareDate DATE

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt 
		FROM dbo.eCreditTran AS ect WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt  
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
	)
	SELECT * INTO #sAllCreditTran
	FROM cteAllCreditTran WITH (nolock)
	--------------------------------------------------------------------	
    SELECT 
		TOP 1
        @wShareDate = MAX(ec.wShareDate)--,
		--@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM #sAllCreditTran ec
    WHERE 
		wStatus = 'O'
	GROUP BY ec.wAgentCodeIn,
		ec.wCreditExpiryDate

	--Final Result
	;WITH cteCreditDate AS (
		 SELECT  ect.wAgentCodeIn,ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS wCreditDate
		 FROM dbo.eCreditTran AS ect
		 INNER JOIN dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		 LEFT JOIN dbo.eCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = ect.RowID
		 WHERE ect.wAgentCodeIn=@pAgentCodeIn
	),cteMaxCreditDate AS (
		SELECT wAgentCodeIn,MIN(cteCreditDate.wCreditDate) AS wCreditDate FROM cteCreditDate  GROUP BY cteCreditDate.wAgentCodeIn
	), cteLastContact AS (
		SELECT TOP 1 ert.wAgentCodeIn,
					mu.wCName AS  wLastContactBy,
					CASE WHEN emd.wFollowDt IS NOT NULL THEN emd.wFollowDt ELSE emd.wOnSiteContactDt END AS wLastContactDatetime,
					CASE WHEN emd.wFollowDt IS NOT NULL THEN 'Follow' ELSE 'Onsite' END AS wContactType
		FROM  dbo.eRollTran ert 
		LEFT JOIN  dbo.eMDContactNotes emd ON emd.wRollTranNo=ert.RowID
		LEFT JOIN dbo.mUsr mu ON mu.RowID=	CASE WHEN emd.wFollowDt IS NOT NULL THEN emd.wFollowBy ELSE emd.wOnSiteContactBy END 
		WHERE  (emd.wFollowDt IS NOT NULL OR emd.wOnSiteContactDt IS NOT NULL)
		AND ert.wAgentCodeIn=@pAgentCodeIn
		ORDER BY emd.wUpdDt DESC	
	 ),
	 cteAgentMD AS(	
		SELECT TOP 1 eamd.wAgentCodeIn,eamdi.wLoyaltyRating,eamdi.wFundSourceRemark FROM dbo.eAgentMD eamd
		INNER JOIN dbo.eAgentMDInfo eamdi ON eamdi.wRefRID=eamd.RowID WHERE wStatus='C' AND eamd.wAgentCodeIn=@pAgentCodeIn ORDER BY wCurDateTime desc	 
	 ) 
	SELECT AG.wAgentCodeIn, AG.wAgentCode_Old, AG.wCName,  AG.wNickName, ml.wTitle AS wLang1, AG.wSex,
		--ISNULL(LU.wTitle, '') AS wProvince,
		ISNULL(cy.wCName, '') + (CASE WHEN (AG.wNationality = 'CHN') THEN ISNULL(province.wCName, '') + ISNULL(province.wCSuffix, '') + ISNULL(city.wCName, '') + ISNULL(city.wCSuffix, '') + ISNULL(county.wCName, '') + ISNULL(county.wCSuffix, '') ELSE '' END) AS wProvince, 
		ISNULL(cy2.wCName,'') AS wPlaceOfIssue,
		ISNULL(@wAgentType,'') AS wAgentType, ISNULL(@wAgentIdentity,'') AS wAgentIdentity, AG.wAccountType AS wAgentLevel, isnull(@wTeamFollow , '')AS wTeamFollow, AG.wCreateDate, AG.wBirthDate, convert(int,DATEDIFF(d, AG.wBirthDate, getdate())/365.25) AS wAge,
		@wBAmount AS wBAmount,
		(AC.wCapitalAmt + AC.wMthInterestAmt + AC.wCreditAmt + AC.wCreditCapitalAmt + AC.wMasterCasinoCreditAmt) AS wCredit_SUM, 
		AC.wCapitalAmt, AC.wMthInterestAmt, 
		Case When @pShowSubLevel = 'Y' THEN AC.wTTLFreezeAmt ELSE AC.wFreezeAmt END AS wFreezeAmt, 
		@wIOUPenalty AS wIOUPenalty, 
		ISNULL(@wOutstanding_M, 0) + ISNULL(@wOutstanding_F, 0) + ISNULL(@wOutstanding_Y, 0) AS wOutstanding_SUM,
		ISNULL(@wOutstanding_M, 0)  AS wOutstanding_M, 
		ISNULL(@wOutstanding_F, 0) AS wOutstanding_F, 
		ISNULL(@wOutstanding_Y, 0) AS wOutstanding_Y, 
		ISNULL(@wOutstanding_M_N, 0) + ISNULL(@wOutstanding_F_N, 0) + ISNULL(@wOutstanding_Y_N, 0) as wOutstanding_SUM_N,
		ISNULL(@wOutstanding_M_N, 0) AS wOutstanding_M_N, 
		ISNULL(@wOutstanding_F_N, 0) AS wOutstanding_F_N, 
		ISNULL(@wOutstanding_Y_N, 0) AS wOutstanding_Y_N, 
		ISNULL(@wOutstanding_M_OD, 0) + ISNULL(@wOutstanding_F_OD, 0) + ISNULL(@wOutstanding_Y_OD, 0) AS wOutstanding_SUM_OD,
		ISNULL(@wOutstanding_M_OD, 0)  AS wOutstanding_M_OD, 
		ISNULL(@wOutstanding_F_OD, 0) AS wOutstanding_F_OD, 
		ISNULL(@wOutstanding_Y_OD, 0) AS wOutstanding_Y_OD, 
		--連下線 - 個人 = 下線
		ISNULL(@wTTLOutstanding_M, 0) + ISNULL(@wTTLOutstanding_F, 0) + ISNULL(@wTTLOutstanding_Y, 0) - ISNULL(@wOutstanding_M, 0) - ISNULL(@wOutstanding_F, 0) - ISNULL(@wOutstanding_Y, 0) AS wULOutstanding_SUM,
		ISNULL(@wTTLOutstanding_M, 0) - ISNULL(@wOutstanding_M, 0)  AS wULOutstanding_M, 
		ISNULL(@wTTLOutstanding_F, 0) - ISNULL(@wOutstanding_F, 0) AS wULOutstanding_F, 
		ISNULL(@wTTLOutstanding_Y, 0) - ISNULL(@wOutstanding_Y, 0)  AS wULOutstanding_Y, 
		ISNULL(@wTTLOutstanding_M_N, 0) + ISNULL(@wTTLOutstanding_F_N, 0) + ISNULL(@wTTLOutstanding_Y_N, 0) - ISNULL(@wOutstanding_M_N, 0) + ISNULL(@wOutstanding_F_N, 0) + ISNULL(@wOutstanding_Y_N, 0) as wULOutstanding_SUM_N,
		ISNULL(@wTTLOutstanding_M_N, 0) - ISNULL(@wOutstanding_M_N, 0) AS wULOutstanding_M_N, 
		ISNULL(@wTTLOutstanding_F_N, 0) - ISNULL(@wOutstanding_F_N, 0) AS wULOutstanding_F_N, 
		ISNULL(@wTTLOutstanding_Y_N, 0) - ISNULL(@wOutstanding_Y_N, 0) AS wULOutstanding_Y_N,
		ISNULL(@wTTLOutstanding_M_OD, 0) + ISNULL(@wTTLOutstanding_F_OD, 0) + ISNULL(@wTTLOutstanding_Y_OD, 0) - ISNULL(@wOutstanding_M_OD, 0) - ISNULL(@wOutstanding_F_OD, 0) - ISNULL(@wOutstanding_Y_OD, 0) AS wULOutstanding_SUM_OD,
		ISNULL(@wTTLOutstanding_M_OD, 0) - ISNULL(@wOutstanding_M_OD, 0)  AS wULOutstanding_M_OD, 
		ISNULL(@wTTLOutstanding_F_OD, 0) - ISNULL(@wOutstanding_F_OD, 0) AS wULOutstanding_F_OD, 
		ISNULL(@wTTLOutstanding_Y_OD, 0) - ISNULL(@wOutstanding_Y_OD, 0)  AS wULOutstanding_Y_OD,  
		@wBackDate AS wBackDate, 
		@wSolution AS wSolution,
		ma.wAgentCode_Display AS wUplvlAgentCode_Display,
		ma.wCName AS wUplvlAgentCName,
		ma.wNickName As wUplvlAgentNickName,
		ma.wAgentLevel AS wUplvlAgentLevel,
		(SELECT ai.wAgentIdentity FROM dbo.fnGetAgentIdentity(ma.wAgentCodeIn) ai) as wUplvlAgentIdentity,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wAgentCodeIn ELSE '' END) AS wMDBossCodeIn,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wCName ELSE '' END) As wMDBossName,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wNickName ELSE '' END) As wMDBossNickName,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wBirthDate ELSE '' END) As wMDBossBirthDate,
		convert(int,DATEDIFF(d, ma2.wBirthDate, getdate())/365.25) As wMDBossAge,
		ISNULL(mdcy.wCName, '') + (CASE WHEN (ma2.wNationality = 'CHN') THEN ISNULL(mdprovince.wCName, '') + ISNULL(mdprovince.wCSuffix, '') + ISNULL(mdcity.wCName, '') + ISNULL(mdcity.wCSuffix, '') + ISNULL(mdcounty.wCName, '') + ISNULL(mdcounty.wCSuffix, '') ELSE '' END) AS wMDBossProvince, 
		ma3.wCName AS wUplvlMDBossCName,
		ma3.wNickName AS wUplvlMDBossNickName,
		ma2.wSex AS wMDBossSex,
		AG.wIOUContractNo,
		ISNULL(sidp.wMaxDayPassed, 0) AS wMaxDayPassed,
		ISNULL(sidp.wMaxDayPassed_F, 0) AS wMaxDayPassed_F,
		ISNULL(sidp.wMaxDayPassed_Y, 0) AS wMaxDayPassed_Y,
		ISNULL(sidp.wMaxDayPassed_AgentOnly, 0) AS wMaxDayPassed_AgentOnly,
		ISNULL(sidp.wMaxDayPassed_DownOnly, 0) AS wMaxDayPassed_DownOnly,
		ISNULL(sidp.wMaxDayPassed_All, 0) AS wMaxDayPassed_All,
		ISNULL(itd.wAgentCode_Old, '') AS wIntroducer_Old,
		ISNULL(itd.wCName, '') AS wIntroducer_CName,
		ISNULL(itd.wNickName, '') AS wIntroducer_NickName,		
		ISNULL(itd_mdboss.wCName, '') AS wIntroducer_MDBOSSCName,
		ISNULL(itd_mdboss.wNickName, '') AS wIntroducer_MDBOSSNickName,
		IIF(ISNULL(ag.wIntroducerCodeIn, '') = '', '', (SELECT idid.wAgentIdentity FROM dbo.fnGetAgentIdentity(ag.wIntroducerCodeIn) AS idid)) AS wIntroducer_Identity,
		ISNULL(itd2.wAgentCode_Old, '') AS wIntroducer2_Old,
		ISNULL(itd2.wCName, '') AS wIntroducer2_CName,
		ISNULL(itd2.wNickName, '') AS wIntroducer2_NickName,		
		ISNULL(itd2_mdboss.wCName, '') AS wIntroducer2_MDBOSSCName,
		ISNULL(itd2_mdboss.wNickName, '') AS wIntroducer2_MDBOSSNickName,
		IIF(ISNULL(ag.wIntroducerCodeIn2, '') = '', '', (SELECT idid2.wAgentIdentity FROM dbo.fnGetAgentIdentity(ag.wIntroducerCodeIn2) AS idid2)) AS wIntroducer2_Identity,
		sam.wAgentExperience,
		cteCD.wCreditDate,
		cteamd.wLoyaltyRating,
		cteamd.wFundSourceRemark,
		ctelc.wLastContactBy,
		ctelc.wLastContactDatetime,
		ctelc.wContactType,
		@wShareDate AS wShareDate
	FROM dbo.mAgent AG
	LEFT JOIN dbo.mAgent ma2
		ON ma2.wUpLvlAgentCodeIn = AG.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH' AND ma2.wStatus = 'A'
	LEFT JOIN dbo.mAgentExt ae
		ON ae.wAgentCodeIn = AG.wAgentCodeIn 
	LEFT JOIN dbo.mCountry cy
		ON cy.wCountryCode = AG.wNationality
	LEFT JOIN dbo.mCountry cy2
		ON cy2.wCountryCode = ae.wPlaceOfIssue
	LEFT JOIN #sAgentMD sam
		ON AG.wAgentCodeIn = sam.wAgentCodeIn
	INNER JOIN #GetAgentSummaryCredit_UpLvl_V3_ResultData AC
		ON AG.wAgentCodeIn = AC.wAgentCodeIn
	LEFT JOIN dbo.mCountryDtl province
		ON ae.wProvinceCode = province.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl city
		ON ae.wCityCode = city.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl county
		ON ae.wCountyCode = county.wCountryDtlCode
	LEFT JOIN dbo.mAgent ma --uplvlAgent
		ON ma.wAgentCodeIn = @sUpLvlAgentCodeIn
	LEFT JOIN dbo.mAgent ma3
		ON ma3.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma3.wAuthIdentity = 'MDBOSS' AND ma3.wType = 'AUTH' AND ma3.wStatus = 'A'
	LEFT JOIN dbo.mAgentExt mdae
		ON mdae.wAgentCodeIn = ma2.wAgentCodeIn 
	LEFT JOIN dbo.mCountry mdcy
		ON mdcy.wCountryCode = ma2.wNationality
	LEFT JOIN dbo.mCountryDtl mdprovince
		ON mdae.wProvinceCode = mdprovince.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl mdcity
		ON mdae.wCityCode = mdcity.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl mdcounty
		ON mdae.wCountyCode = mdcounty.wCountryDtlCode
     LEFT JOIN #sIOUDayPassed AS sidp 	 	
	 ON 1 = 1
	 LEFT JOIN mLookUp ml 
	 ON ml.wCode = AG.wLang1 AND ml.wType ='ACCT_SPOKEN'
	 LEFT JOIN dbo.mAgent AS itd ON itd.wAgentCodeIn = ag.wIntroducerCodeIn
	 LEFT JOIN dbo.mAgent itd_mdboss
		ON itd_mdboss.wUpLvlAgentCodeIn = itd.wAgentCodeIn AND itd_mdboss.wAuthIdentity = 'MDBOSS' AND itd_mdboss.wType = 'AUTH' AND itd_mdboss.wStatus = 'A'
	 LEFT JOIN dbo.mAgent AS itd2 ON itd2.wAgentCodeIn = ag.wIntroducerCodeIn2
	 LEFT JOIN dbo.mAgent itd2_mdboss
		ON itd2_mdboss.wUpLvlAgentCodeIn = itd2.wAgentCodeIn AND itd2_mdboss.wAuthIdentity = 'MDBOSS' AND itd2_mdboss.wType = 'AUTH' AND itd2_mdboss.wStatus = 'A'
	LEFT JOIN cteMaxCreditDate cteCD ON ag.wAgentCodeIn=cteCD.wAgentCodeIn
	LEFT JOIN  cteAgentMD AS cteamd ON cteamd.wAgentCodeIn=ag.wAgentCodeIn
	LEFT JOIN cteLastContact ctelc ON ctelc.wAgentCodeIn=ag.wAgentCodein	
	WHERE AG.wAgentCodeIn = @pAgentCodeIn
	
	
	

	--Drop Table
	IF object_id('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate
	IF object_id('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
			DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	IF object_id('tempdb..#tmpAgentType') IS NOT NULL
			DROP TABLE #tmpAgentType
    IF object_id('tempdb..#sLvAgentLst') IS NOT NULL
			DROP TABLE #sLvAgentLst
	IF object_id('tempdb..#sIOUDayPassed') IS NOT NULL
		DROP TABLE #sIOUDayPassed;
	IF OBJECT_ID('tempdb..#sAgentMD') IS NOT NULL
		DROP TABLE #sAgentMD;
END

















GO
