SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
exec [spq].[GetRptMDWinLossInfoV2] '1000049270' , 'N'
*/
CREATE PROCEDURE [spq].[GetRptMDV5WinLossInfo]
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
		AgentCodeIn VARCHAR(14),
		AgentCode_Old VARCHAR(50),
		CName NVARCHAR(50),
		NickName NVARCHAR(50),
		Lang1 NVARCHAR(50),
		Province NVARCHAR(50),
		AgentType VARCHAR(50),
		AgentIdentity VARCHAR(50),
		AgentLevel VARCHAR(10),
		TeamFollow VARCHAR(50),
		CreateDate DATE,
		BirthDate DATE,
		Age	INT,
		PlaceOfIssue Nvarchar(30),
		BAmount DECIMAL(18,4),
		Credit_SUM DECIMAL(18,4),
		CapitalAmt DECIMAL(18,4),
		MthInterestAmt DECIMAL(18,4),
		FreezeAmt DECIMAL(18,4),
		IOUPenalty DECIMAL(18,4),
		Outstanding_SUM DECIMAL(18,4),
		Outstanding_M DECIMAL(18,4),
		Outstanding_F DECIMAL(18,4),
		Outstanding_Y DECIMAL(18,4),
		Outstanding_SUM_N DECIMAL(18,4),
		Outstanding_M_N DECIMAL(18,4),
		Outstanding_F_N DECIMAL(18,4),
		Outstanding_Y_N DECIMAL(18,4),
		Outstanding_SUM_OD DECIMAL(18,4),
		Outstanding_M_OD DECIMAL(18,4),
		Outstanding_F_OD DECIMAL(18,4),
		Outstanding_Y_OD DECIMAL(18,4),
		ULOutstanding_SUM DECIMAL(18,4),
		ULOutstanding_M DECIMAL(18,4),
		ULOutstanding_F DECIMAL(18,4),
		ULOutstanding_Y DECIMAL(18,4),
		ULOutstanding_SUM_N DECIMAL(18,4),
		ULOutstanding_M_N DECIMAL(18,4),
		ULOutstanding_F_N DECIMAL(18,4),
		ULOutstanding_Y_N DECIMAL(18,4),
		ULOutstanding_SUM_OD DECIMAL(18,4),
		ULOutstanding_M_OD DECIMAL(18,4),
		ULOutstanding_F_OD DECIMAL(18,4),
		ULOutstanding_Y_OD DECIMAL(18,4),
		BackDate DATE,
		Solution VARCHAR(1000),
		UplvlAgentCode_Display	NVARCHAR(30),
		UplvlAgentCName	NVARCHAR(30),
		UplvlAgentNickName NVARCHAR(30),
		UplvlAgentLevel INT,
		UplvlAgentIdentity NVARCHAR(30),
		MDBossCodeIn VARCHAR(14),
		MDBossName VARCHAR(50),
		MDBossNickName VARCHAR(50),
		MDBossBirthDate DATETIME2(7),
		MDBossAge INT,
		MDBossProvince VARCHAR(50),
		UplvlMDBossCName NVARCHAR(30),
		UplvlMDBossNickName NVARCHAR(30),
		IOUContractNo NVARCHAR(50),
		Sex CHAR(1),
		MDBossSex CHAR(1),
		MaxDayPassed		   INT,
		MaxDayPassed_F		   INT,
		MaxDayPassed_Y		   INT,
		MaxDayPassed_AgentOnly INT,
		MaxDayPassed_DownOnly  INT,
		MaxDayPassed_All	   INT,
		Introducer_Old             NVARCHAR(20),
        Introducer_CName           NVARCHAR(30),
        Introducer_NickName        NVARCHAR(40),
        Introducer_MDBOSSCName     NVARCHAR(30),
        Introducer_MDBOSSNickName  NVARCHAR(40),
        Introducer_Identity        VARCHAR(20),
        Introducer2_Old            NVARCHAR(20),
        Introducer2_CName          NVARCHAR(30),
        Introducer2_NickName       NVARCHAR(40),
        Introducer2_MDBOSSCName    NVARCHAR(30),
        Introducer2_MDBOSSNickName NVARCHAR(40),
        Introducer2_Identity       VARCHAR(20),
		AgentExperience			VARCHAR(15),
		CreditDate      date,
		LoyaltyRating varchar(10),
		FundSourceRemark nvarchar(4000),
		LastContactBy nvarchar(30),
		LastContactDatetime DATETIME2(7),
		ContactType  VARCHAR(6),
		ShareDate date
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

	　　wIOUPenalty_CH			   NUMERIC(18,4),
	　　wTTLIOUPenalty_CH		   NUMERIC(18,4),
	　　wIOUPenalty_CH_ExpiryDate  DATE,
        wDnLvlAgentCodeIn          VARCHAR(14)
	);
	/*

	CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	(
		AgentCodeIn VARCHAR(14)
		,AgentCode NVARCHAR(40)
		,AgentCode_Display NVARCHAR(60)
		,CName NVARCHAR(60)
		,AgentLevel INT
		,IsDirectCreditAcc CHAR(1)
		
		,UpLvlAgentCodeIn VARCHAR(14)
		,UpLvlAgentCode_Display NVARCHAR(60)
		,UpLvlCName NVARCHAR(60)

		,URemark VARCHAR(20)

		,CreditAmt NUMERIC(18,4)
		,CapitalAmt NUMERIC(18,4)
		,MthInterestAmt NUMERIC(18,4)	
		,CreditCapitalAmt NUMERIC(18,4)
		,CashLoanAmt NUMERIC(18,4)
		,MasterCasinoCreditAmt NUMERIC(18,4)
		,EXPCreditAmt NUMERIC(18,4)
		,TTLEXPCreditAmt NUMERIC(18,4)
		,CreditAmtYellow NUMERIC(18,4)
		,CreditAmtForeign NUMERIC(18,4)

		,FreezeAmt NUMERIC(18,4)
		,TTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,IOUFreezeAmt NUMERIC(18,4)
		,IOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,TTLIOUFreezeAmt NUMERIC(18,4)
		,TTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,Outstanding_CAP NUMERIC(18,4)
		,Outstanding_MTH NUMERIC(18,4)
		,Outstanding_MASTER NUMERIC(18,4)
		,Outstanding_CREDIT NUMERIC(18,4)
		,Outstanding_IOU NUMERIC(18,4)
		,Outstanding_CIO NUMERIC(18,4)
		,Outstanding_CH NUMERIC(18,4)
		,Outstanding_Y NUMERIC(18,4)
		,Outstanding_Y_loan NUMERIC(18,4)
		,Outstanding_Y_Store NUMERIC(18,4)
		,Outstanding_Y_NSettle NUMERIC(18,4)
		,Outstanding_F NUMERIC(18,4)
		,Outstanding_F_loan NUMERIC(18,4)
		,Outstanding_F_Store NUMERIC(18,4)
		,Outstanding_F_NSettle NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,Outstanding_CAP_N NUMERIC(18,4)
		,Outstanding_MTH_N NUMERIC(18,4)
		,Outstanding_MASTER_N NUMERIC(18,4)
		,Outstanding_CREDIT_N NUMERIC(18,4)
		,Outstanding_IOU_N NUMERIC(18,4)
		,Outstanding_CIO_N NUMERIC(18,4)
		,Outstanding_CH_N NUMERIC(18,4)
		,Outstanding_Y_N NUMERIC(18,4)
		,Outstanding_Y_N_loan NUMERIC(18,4)
		,Outstanding_F_N NUMERIC(18,4)
		,Outstanding_F_N_loan NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,Outstanding_CAP_OD NUMERIC(18,4)
		,Outstanding_MTH_OD NUMERIC(18,4)
		,Outstanding_MASTER_OD NUMERIC(18,4)
		,Outstanding_CREDIT_OD NUMERIC(18,4)
		,Outstanding_IOU_OD NUMERIC(18,4)
		,Outstanding_CIO_OD NUMERIC(18,4)
		,Outstanding_CH_OD NUMERIC(18,4)
		,Outstanding_Y_OD NUMERIC(18,4)
		,Outstanding_Y_OD_loan NUMERIC(18,4)
		,Outstanding_F_OD NUMERIC(18,4)
		,Outstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,TTLOutstanding_CAP NUMERIC(18,4)
		,TTLOutstanding_MTH NUMERIC(18,4)
		,TTLOutstanding_MASTER NUMERIC(18,4)
		,TTLOutstanding_CREDIT NUMERIC(18,4)
		,TTLOutstanding_IOU NUMERIC(18,4)
		,TTLOutstanding_CIO NUMERIC(18,4)
		,TTLOutstanding_CH NUMERIC(18,4)
		,TTLOutstanding_Y NUMERIC(18,4)
		,TTLOutstanding_Y_loan NUMERIC(18,4)
		,TTLOutstanding_Y_Store NUMERIC(18,4)
		,TTLOutstanding_Y_NSettle NUMERIC(18,4)
		,TTLOutstanding_F NUMERIC(18,4)
		,TTLOutstanding_F_loan NUMERIC(18,4)
		,TTLOutstanding_F_Store NUMERIC(18,4)
		,TTLOutstanding_F_NSettle NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,TTLOutstanding_CAP_N NUMERIC(18,4)
		,TTLOutstanding_MTH_N NUMERIC(18,4)
		,TTLOutstanding_MASTER_N NUMERIC(18,4)
		,TTLOutstanding_CREDIT_N NUMERIC(18,4)
		,TTLOutstanding_IOU_N NUMERIC(18,4)
		,TTLOutstanding_CIO_N NUMERIC(18,4)
		,TTLOutstanding_CH_N NUMERIC(18,4)
		,TTLOutstanding_Y_N NUMERIC(18,4)
		,TTLOutstanding_Y_N_loan NUMERIC(18,4)
		,TTLOutstanding_F_N NUMERIC(18,4)
		,TTLOutstanding_F_N_loan NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,TTLOutstanding_CAP_OD NUMERIC(18,4)
		,TTLOutstanding_MTH_OD NUMERIC(18,4)
		,TTLOutstanding_MASTER_OD NUMERIC(18,4)
		,TTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,TTLOutstanding_IOU_OD NUMERIC(18,4)
		,TTLOutstanding_CIO_OD NUMERIC(18,4)
		,TTLOutstanding_CH_OD NUMERIC(18,4)
		,TTLOutstanding_Y_OD NUMERIC(18,4)
		,TTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,TTLOutstanding_F_OD NUMERIC(18,4)
		,TTLOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,RealOutstanding_CAP NUMERIC(18,4)
		,RealOutstanding_MTH NUMERIC(18,4)
		,RealOutstanding_MASTER NUMERIC(18,4)
		,RealOutstanding_CREDIT NUMERIC(18,4)
		,RealOutstanding_IOU NUMERIC(18,4)
		,RealOutstanding_CIO NUMERIC(18,4)
		,RealOutstanding_CH NUMERIC(18,4)
		,RealOutstanding_Y NUMERIC(18,4)
		,RealOutstanding_F NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,RealOutstanding_CAP_N NUMERIC(18,4)
		,RealOutstanding_MTH_N NUMERIC(18,4)
		,RealOutstanding_MASTER_N NUMERIC(18,4)
		,RealOutstanding_CREDIT_N NUMERIC(18,4)
		,RealOutstanding_IOU_N NUMERIC(18,4)
		,RealOutstanding_CIO_N NUMERIC(18,4)
		,RealOutstanding_CH_N NUMERIC(18,4)
		,RealOutstanding_Y_N NUMERIC(18,4)
		,RealOutstanding_F_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,RealOutstanding_CAP_OD NUMERIC(18,4)
		,RealOutstanding_MTH_OD NUMERIC(18,4)
		,RealOutstanding_MASTER_OD NUMERIC(18,4)
		,RealOutstanding_CREDIT_OD NUMERIC(18,4)
		,RealOutstanding_IOU_OD NUMERIC(18,4)
		,RealOutstanding_CIO_OD NUMERIC(18,4)
		,RealOutstanding_CH_OD NUMERIC(18,4)
		,RealOutstanding_Y_OD NUMERIC(18,4)
		,RealOutstanding_F_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,IOUPenalty NUMERIC(18,4)
		,IOUPenalty_Y NUMERIC(18,4)
		,IOUPenalty_F NUMERIC(18,4)

		,TTLIOUPenalty NUMERIC(18,4)
		,TTLIOUPenalty_Y NUMERIC(18,4)
		,TTLIOUPenalty_F NUMERIC(18,4)
		-------
		,DnAgentLevel NVARCHAR(50)
	)*/
		
	CREATE INDEX ResultData_idx ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (wAgentCodeIn ASC,wAgentLevel ASC)

	--CREATE TABLE #tmpAgentType(
	--	AgentCodeIn varchar(14),
	--	AgentCount int,
	--	GamblersCount int,
	--	AgentCapital numeric(22,4),
	--	GamblersCapital numeric(22,4),
	--	AgentType varchar(15)
	--)
----------------------------------------------------------------------------------------------------------------------------
	DECLARE @BAmount DECIMAL(18,4)
	DECLARE @BackDate DATE
	DECLARE @Solution NVARCHAR(1000)
	DECLARE @AgentType VARCHAR(15)
	DECLARE @AgentIdentity VARCHAR(20)
	DECLARE @TeamFollow NVARCHAR(50)
	DECLARE @IOUPenalty DECIMAL(18,4)	
	DECLARE @Outstanding_M DECIMAL(18,4)
	DECLARE @Outstanding_F DECIMAL(18,4)
	DECLARE @Outstanding_Y DECIMAL(18,4)
	DECLARE @Outstanding_M_N DECIMAL(18,4)
	DECLARE @Outstanding_F_N DECIMAL(18,4)
	DECLARE @Outstanding_Y_N DECIMAL(18,4)
	DECLARE @Outstanding_M_OD DECIMAL(18,4)
	DECLARE @Outstanding_F_OD DECIMAL(18,4)
	DECLARE @Outstanding_Y_OD DECIMAL(18,4)
	DECLARE @TTLOutstanding_M DECIMAL(18,4)
	DECLARE @TTLOutstanding_F DECIMAL(18,4)
	DECLARE @TTLOutstanding_Y DECIMAL(18,4)
	DECLARE @TTLOutstanding_M_N DECIMAL(18,4)
	DECLARE @TTLOutstanding_F_N DECIMAL(18,4)
	DECLARE @TTLOutstanding_Y_N DECIMAL(18,4)
	DECLARE @TTLOutstanding_M_OD DECIMAL(18,4)
	DECLARE @TTLOutstanding_F_OD DECIMAL(18,4)
	DECLARE @TTLOutstanding_Y_OD DECIMAL(18,4)
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sUpLvlAgentCodeIn VARCHAR(14)
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	SET @sYearMth = CONVERT(VARCHAR(6), dbo.fnUTC8Now(), 112);

	--Get Current Rate
	SELECT wCurr AS CurrCode, wToCurr AS ToCurrCode, wFxRate, 'D' AS RateType 
	INTO #sCurrRate 
	FROM RollsMary.dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	--Get amount from [spq].[GetAgentSummaryCredit_UpLvl_V3]
	INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
	EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn,'A','A','HKD'

	--Get Agent Type
	--INSERT INTO #tmpAgentType
	--EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn,'','',0

	--SELECT @AgentType = wAgentType FROM #tmpAgentType


	--OP#14586 加入AGENT Type Detail
	SELECT
		@AgentType = wAgentType,
		@AgentIdentity = wAgentIdentity
	FROM
		RollsMary.dbo.fnGetAgentIdentity(@pAgentCodeIn);

		
		

		
	SELECT TOP 1 @TeamFollow = T.wName +' | '+ U.wCName
	FROM RollsMary.dbo.mAgentFollow AF
	INNER JOIN RollsMary.dbo.mAgentFollowDtl AFD
	ON AF.RowID = AFD.wAgentFollowRid
	AND AFD.wYearMth = ''
	INNER JOIN RollsMary.dbo.mTeam T
	ON T.RowID = AF.wTeamRid
	AND T.wYearMth = ''
	INNER JOIN RollsMary.dbo.mUsr U
	ON U.RowID = AFD.wUsrRid
	LEFT JOIN RollsMary.dbo.mDepartment AS md 
	ON AF.wDeptRid = md.RowID
	WHERE AF.wYearMth = '' AND AF.wStatus = 'A' AND AF.wAgentCodeIn = @pAgentCodeIn AND AFD.wIsMainInCharge = 'Y' AND md.wCode = 'DEVELOP'

	--Get 存卡Amount	
	SELECT @BAmount = SUM(AB.wStoreCashChip * ISNULL(CR.wFxRate, 1))
	FROM RollsMary.dbo.mAgentBal AB
	LEFT JOIN #sCurrRate CR
	ON AB.wCurrCode = CR.CurrCode AND CR.ToCurrCode = 'HKD'
	WHERE AB.wAgentCodeIn = @pAgentCodeIn
	
	--Get 已簽M, 已簽海外, 已簽營運 & 已簽M, 已簽海外, 已簽營運 (未過期)
	--IF @pShowSubLevel = 'N' Begin
	SELECT 
		--個人
		@Outstanding_M = wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO,
		@Outstanding_F = wOutstanding_F,
		@Outstanding_Y = wOutstanding_Y,
	    @Outstanding_M_N =  wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N + wOutstanding_IOU_N + wOutstanding_CIO_N,
		@Outstanding_F_N = wOutstanding_F_N,
		@Outstanding_Y_N = wOutstanding_Y_N,
		@Outstanding_M_OD = wOutstanding_CAP_OD + wOutstanding_MTH_OD + wOutstanding_MASTER_OD + wOutstanding_CREDIT_OD + wOutstanding_IOU_OD + wOutstanding_CIO_OD,
		@Outstanding_F_OD = wOutstanding_F_OD,
		@Outstanding_Y_OD = wOutstanding_Y_OD,

		--連下線
		@TTLOutstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
		@TTLOutstanding_F = wTTLOutstanding_F,
		@TTLOutstanding_Y = wTTLOutstanding_Y,
		@TTLOutstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
		@TTLOutstanding_F_N = wTTLOutstanding_F_N,
		@TTLOutstanding_Y_N = wTTLOutstanding_Y_N,
		@TTLOutstanding_M_OD = wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD + wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD,
		@TTLOutstanding_F_OD = wTTLOutstanding_F_OD,
		@TTLOutstanding_Y_OD = wTTLOutstanding_Y_OD
	FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END Else BEGIN
		--SELECT @Outstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
		--	   @Outstanding_F = wTTLOutstanding_F,
		--	   @Outstanding_Y = wTTLOutstanding_Y,
		--	   @Outstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
		--	   @Outstanding_F_N = wTTLOutstanding_F_N,
		--	   @Outstanding_Y_N = wTTLOutstanding_Y_N
		--FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END
	--Get 還款方案
	;WITH cteAllCreditControlContact AS (
		SELECT eccc.RowID, eccc.wAgentCodeIn, eccc.wDate, eccc.wSolution FROM RollsMary.dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT vccc.RowID, vccc.wAgentCodeIn, vccc.wDate, vccc.wSolution FROM RollsMary.arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT top 1 @BackDate = cteAllCreditControlContact.wDate, @Solution = cteAllCreditControlContact.wSolution from cteAllCreditControlContact
	WHERE cteAllCreditControlContact.wAgentCodeIn = @pAgentCodeIn
	ORDER BY cteAllCreditControlContact.wDate DESC;

	--Get 罰息
	WITH cteAllIOUPenalty AS 
     (
		SELECT eip.wCurPenaltyHKD, eip.wTotSettleAmtHKD, eip.wCompNo, eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent, eip.wStatus, eip.wAgentCodeIn FROM RollsMary.dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT wCurPenaltyHKD, wTotSettleAmtHKD, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
     )
	SELECT @IOUPenalty = sum(isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0))
	FROM cteAllIOUPenalty ip
	INNER JOIN RollsMary.dbo.mCompany mc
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
			END AS AgentLevel
		FROM RollsMary.dbo.mAgentLevel mal
		WHERE mal.wAgentCodeIn = @pAgentCodeIn
		AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
		AND mal.wEffectYearMth <= @sYearMth
		AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)
	)
	SELECT @sUpLvlAgentCodeIn = mal.wLvlAgentCodeIn FROM RollsMary.dbo.mAgentLevel mal
	INNER JOIN cteAgentLevel cal
		ON cal.wAgentCodeIn = mal.wAgentCodeIn
		AND cal.AgentLevel = mal.wAgentLevel
	WHERE
		mal.wEffectYearMth <= @sYearMth
		AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth);


    -- Agent level list
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn
    INTO #sLvAgentLst
    FROM RollsMary.dbo.mAgentLevel mal WITH (NOLOCK)
    INNER JOIN RollsMary.dbo.mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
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
			   DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) AS DayPassed,
			   mai.wMType AS IOUType
		FROM #sLvAgentLst AS tala
			INNER JOIN RollsMary.dbo.mAgentIOU AS mai WITH (NOLOCK) ON mai.wAgentCodeIn = tala.wAgentCodeIn
		WHERE mai.wMType IN ('IOU', 'Y', 'F')
    )
    SELECT
	   MAX(IIF(d.IOUType NOT IN ('Y', 'F'), d.DayPassed, 0)) AS MaxDayPassed,
	   MAX(IIF(d.IOUType = 'F', d.DayPassed, 0)) AS MaxDayPassed_F,
	   MAX(IIF(d.IOUType = 'Y', d.DayPassed, 0)) AS MaxDayPassed_Y,
	   MAX(IIF(d.wAgentCodeIn = @pAgentCodeIn, d.DayPassed, 0)) AS MaxDayPassed_AgentOnly,
	   MAX(IIF(d.wAgentCodeIn <> @pAgentCodeIn, d.DayPassed, 0)) AS MaxDayPassed_DownOnly,
	   MAX(d.DayPassed) AS MaxDayPassed_All
    INTO #sIOUDayPassed
    FROM cteIOUData AS d
    WHERE d.DayPassed > 0;

	;WITH cteAgentMD AS (
		SELECT TOP 1 eam.RowID 
		FROM dbo.AgentMD eam
		WHERE eam.AgentCodeIn = @pAgentCodeIn AND eam.RecStatus = 'C'
		ORDER BY eam.CurDateTime DESC
	)
	SELECT eam.AgentCodeIn, eam.AgentExperience
	INTO #sAgentMD
	FROM cteAgentMD cam
	INNER JOIN dbo.AgentMDInfo eam ON eam.RefRID = cam.RowID;

	DECLARE @ShareDate DATE

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt 
		FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt  
		FROM RollsMary.arch.vwCreditTran AS vct WITH (nolock) WHERE wAgentCodeIn = @pAgentCodeIn
	)
	SELECT * INTO #sAllCreditTran
	FROM cteAllCreditTran WITH (nolock)
	--------------------------------------------------------------------	
    SELECT 
		TOP 1
        @ShareDate = MAX(ec.wShareDate)--,
		--@sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM #sAllCreditTran ec
    WHERE 
		wStatus = 'O'
	GROUP BY ec.wAgentCodeIn,
		ec.wCreditExpiryDate

	--Final Result
	;WITH cteCreditDate AS (
		 SELECT  ect.wAgentCodeIn,ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS CreditDate
		 FROM RollsMary.dbo.eCreditTran AS ect
		 INNER JOIN RollsMary.dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		 LEFT JOIN RollsMary.dbo.eCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = ect.RowID
		 WHERE ect.wAgentCodeIn=@pAgentCodeIn
	),cteMaxCreditDate AS (
		SELECT wAgentCodeIn,MIN(cteCreditDate.CreditDate) AS CreditDate FROM cteCreditDate  GROUP BY cteCreditDate.wAgentCodeIn
	), cteLastContact AS (
		SELECT TOP 1 ert.wAgentCodeIn,
					mu.wCName AS  wLastContactBy,
					CASE WHEN emd.wFollowDt IS NOT NULL THEN emd.wFollowDt ELSE emd.wOnSiteContactDt END AS LastContactDatetime,
					CASE WHEN emd.wFollowDt IS NOT NULL THEN 'Follow' ELSE 'Onsite' END AS ContactType
		FROM  RollsMary.dbo.eRollTran ert 
		LEFT JOIN  RollsMary.dbo.eMDContactNotes emd ON emd.wRollTranNo=ert.RowID
		LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=	CASE WHEN emd.wFollowDt IS NOT NULL THEN emd.wFollowBy ELSE emd.wOnSiteContactBy END 
		WHERE  (emd.wFollowDt IS NOT NULL OR emd.wOnSiteContactDt IS NOT NULL)
		AND ert.wAgentCodeIn=@pAgentCodeIn
		ORDER BY emd.wUpdDt DESC	
	 ),
	 cteAgentMD AS(	
		SELECT TOP 1 eamd.AgentCodeIn,eamdi.LoyaltyRating,eamdi.FundSourceRemark FROM dbo.AgentMD eamd
		INNER JOIN dbo.AgentMDInfo eamdi ON eamdi.RefRID=eamd.RowID WHERE RecStatus='C' AND eamd.AgentCodeIn=@pAgentCodeIn ORDER BY CurDateTime desc	 
	 ) 
	SELECT AG.wAgentCodeIn AS AgentCodeIn, AG.wAgentCode_Old AS AgentCode_Old, AG.wCName AS CName, AG.wNickName AS NickName, ml.Title AS Lang1, AG.wSex AS Sex,
		--ISNULL(LU.wTitle, '') AS Province,
		ISNULL(cy.wCName, '') + (CASE WHEN (AG.wNationality = 'CHN') THEN ISNULL(province.wCName, '') + ISNULL(province.wCSuffix, '') + ISNULL(city.wCName, '') + ISNULL(city.wCSuffix, '') + ISNULL(county.wCName, '') + ISNULL(county.wCSuffix, '') ELSE '' END) AS Province, 
		ISNULL(cy2.wCName,'') AS PlaceOfIssue,
		ISNULL(@AgentType,'') AS AgentType, ISNULL(@AgentIdentity,'') AS AgentIdentity, AG.wAccountType AS AgentLevel, isnull(@TeamFollow , '')AS TeamFollow, AG.wCreateDate, AG.wBirthDate, convert(int,DATEDIFF(d, AG.wBirthDate, getdate())/365.25) AS Age,
		@BAmount AS BAmount,
		(AC.wCapitalAmt + AC.wMthInterestAmt + AC.wCreditAmt + AC.wCreditCapitalAmt + AC.wMasterCasinoCreditAmt) AS Credit_SUM, 
		AC.wCapitalAmt, AC.wMthInterestAmt, 
		Case When @pShowSubLevel = 'Y' THEN AC.wTTLFreezeAmt ELSE AC.wFreezeAmt END AS FreezeAmt, 
		@IOUPenalty AS IOUPenalty, 
		ISNULL(@Outstanding_M, 0) + ISNULL(@Outstanding_F, 0) + ISNULL(@Outstanding_Y, 0) AS Outstanding_SUM,
		ISNULL(@Outstanding_M, 0)  AS Outstanding_M, 
		ISNULL(@Outstanding_F, 0) AS Outstanding_F, 
		ISNULL(@Outstanding_Y, 0) AS Outstanding_Y, 
		ISNULL(@Outstanding_M_N, 0) + ISNULL(@Outstanding_F_N, 0) + ISNULL(@Outstanding_Y_N, 0) AS Outstanding_SUM_N,
		ISNULL(@Outstanding_M_N, 0) AS Outstanding_M_N, 
		ISNULL(@Outstanding_F_N, 0) AS Outstanding_F_N, 
		ISNULL(@Outstanding_Y_N, 0) AS Outstanding_Y_N, 
		ISNULL(@Outstanding_M_OD, 0) + ISNULL(@Outstanding_F_OD, 0) + ISNULL(@Outstanding_Y_OD, 0) AS Outstanding_SUM_OD,
		ISNULL(@Outstanding_M_OD, 0)  AS Outstanding_M_OD, 
		ISNULL(@Outstanding_F_OD, 0) AS Outstanding_F_OD, 
		ISNULL(@Outstanding_Y_OD, 0) AS Outstanding_Y_OD, 
		--連下線 - 個人 = 下線
		ISNULL(@TTLOutstanding_M, 0) + ISNULL(@TTLOutstanding_F, 0) + ISNULL(@TTLOutstanding_Y, 0) - ISNULL(@Outstanding_M, 0) - ISNULL(@Outstanding_F, 0) - ISNULL(@Outstanding_Y, 0) AS ULOutstanding_SUM,
		ISNULL(@TTLOutstanding_M, 0) - ISNULL(@Outstanding_M, 0)  AS ULOutstanding_M, 
		ISNULL(@TTLOutstanding_F, 0) - ISNULL(@Outstanding_F, 0) AS ULOutstanding_F, 
		ISNULL(@TTLOutstanding_Y, 0) - ISNULL(@Outstanding_Y, 0)  AS ULOutstanding_Y, 
		ISNULL(@TTLOutstanding_M_N, 0) + ISNULL(@TTLOutstanding_F_N, 0) + ISNULL(@TTLOutstanding_Y_N, 0) - ISNULL(@Outstanding_M_N, 0) + ISNULL(@Outstanding_F_N, 0) + ISNULL(@Outstanding_Y_N, 0) AS ULOutstanding_SUM_N,
		ISNULL(@TTLOutstanding_M_N, 0) - ISNULL(@Outstanding_M_N, 0) AS ULOutstanding_M_N, 
		ISNULL(@TTLOutstanding_F_N, 0) - ISNULL(@Outstanding_F_N, 0) AS ULOutstanding_F_N, 
		ISNULL(@TTLOutstanding_Y_N, 0) - ISNULL(@Outstanding_Y_N, 0) AS ULOutstanding_Y_N,
		ISNULL(@TTLOutstanding_M_OD, 0) + ISNULL(@TTLOutstanding_F_OD, 0) + ISNULL(@TTLOutstanding_Y_OD, 0) - ISNULL(@Outstanding_M_OD, 0) - ISNULL(@Outstanding_F_OD, 0) - ISNULL(@Outstanding_Y_OD, 0) AS ULOutstanding_SUM_OD,
		ISNULL(@TTLOutstanding_M_OD, 0) - ISNULL(@Outstanding_M_OD, 0)  AS ULOutstanding_M_OD, 
		ISNULL(@TTLOutstanding_F_OD, 0) - ISNULL(@Outstanding_F_OD, 0) AS ULOutstanding_F_OD, 
		ISNULL(@TTLOutstanding_Y_OD, 0) - ISNULL(@Outstanding_Y_OD, 0)  AS ULOutstanding_Y_OD,  
		@BackDate AS BackDate, 
		@Solution AS Solution,
		ma.wAgentCode_Display AS UplvlAgentCode_Display,
		ma.wCName AS UplvlAgentCName,
		ma.wNickName AS UplvlAgentNickName,
		ma.wAgentLevel AS UplvlAgentLevel,
		(SELECT ai.wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(ma.wAgentCodeIn) ai) AS UplvlAgentIdentity,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wAgentCodeIn ELSE '' END) AS MDBossCodeIn,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wCName ELSE '' END) AS MDBossName,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wNickName ELSE '' END) AS MDBossNickName,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wBirthDate ELSE '' END) AS MDBossBirthDate,
		convert(int,DATEDIFF(d, ma2.wBirthDate, getdate())/365.25) AS MDBossAge,
		ISNULL(mdcy.wCName, '') + (CASE WHEN (ma2.wNationality = 'CHN') THEN ISNULL(mdprovince.wCName, '') + ISNULL(mdprovince.wCSuffix, '') + ISNULL(mdcity.wCName, '') + ISNULL(mdcity.wCSuffix, '') + ISNULL(mdcounty.wCName, '') + ISNULL(mdcounty.wCSuffix, '') ELSE '' END) AS MDBossProvince, 
		ma3.wCName AS UplvlMDBossCName,
		ma3.wNickName AS UplvlMDBossNickName,
		ma2.wSex AS MDBossSex,
		AG.wIOUContractNo,
		ISNULL(sidp.MaxDayPassed, 0) AS MaxDayPassed,
		ISNULL(sidp.MaxDayPassed_F, 0) AS MaxDayPassed_F,
		ISNULL(sidp.MaxDayPassed_Y, 0) AS MaxDayPassed_Y,
		ISNULL(sidp.MaxDayPassed_AgentOnly, 0) AS MaxDayPassed_AgentOnly,
		ISNULL(sidp.MaxDayPassed_DownOnly, 0) AS MaxDayPassed_DownOnly,
		ISNULL(sidp.MaxDayPassed_All, 0) AS MaxDayPassed_All,
		ISNULL(itd.wAgentCode_Old, '') AS Introducer_Old,
		ISNULL(itd.wCName, '') AS Introducer_CName,
		ISNULL(itd.wNickName, '') AS Introducer_NickName,		
		ISNULL(itd_mdboss.wCName, '') AS Introducer_MDBOSSCName,
		ISNULL(itd_mdboss.wNickName, '') AS Introducer_MDBOSSNickName,
		IIF(ISNULL(ag.wIntroducerCodeIn, '') = '', '', (SELECT idid.wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(ag.wIntroducerCodeIn) AS idid)) AS Introducer_Identity,
		ISNULL(itd2.wAgentCode_Old, '') AS Introducer2_Old,
		ISNULL(itd2.wCName, '') AS Introducer2_CName,
		ISNULL(itd2.wNickName, '') AS Introducer2_NickName,		
		ISNULL(itd2_mdboss.wCName, '') AS Introducer2_MDBOSSCName,
		ISNULL(itd2_mdboss.wNickName, '') AS Introducer2_MDBOSSNickName,
		IIF(ISNULL(ag.wIntroducerCodeIn2, '') = '', '', (SELECT idid2.wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(ag.wIntroducerCodeIn2) AS idid2)) AS Introducer2_Identity,
		sam.AgentExperience,
		cteCD.CreditDate AS wCreditDate,
		cteamd.LoyaltyRating AS wLoyaltyRating,
		cteamd.FundSourceRemark AS wFundSourceRemark,
		ctelc.wLastContactBy,
		ctelc.LastContactDatetime AS wLastContactDatetime,
		ctelc.ContactType AS wContactType,
		@ShareDate AS ShareDate
	FROM RollsMary.dbo.mAgent AG
	LEFT JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wUpLvlAgentCodeIn = AG.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH' AND ma2.wStatus = 'A'
	LEFT JOIN RollsMary.dbo.mAgentExt ae
		ON ae.wAgentCodeIn = AG.wAgentCodeIn 
	LEFT JOIN RollsMary.dbo.mCountry cy
		ON cy.wCountryCode = AG.wNationality
	LEFT JOIN RollsMary.dbo.mCountry cy2
		ON cy2.wCountryCode = ae.wPlaceOfIssue
	LEFT JOIN #sAgentMD sam
		ON AG.wAgentCodeIn = sam.AgentCodeIn
	INNER JOIN #GetAgentSummaryCredit_UpLvl_V3_ResultData AC
		ON AG.wAgentCodeIn = AC.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCountryDtl province
		ON ae.wProvinceCode = province.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl city
		ON ae.wCityCode = city.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl county
		ON ae.wCountyCode = county.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mAgent ma --uplvlAgent
		ON ma.wAgentCodeIn = @sUpLvlAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent ma3
		ON ma3.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma3.wAuthIdentity = 'MDBOSS' AND ma3.wType = 'AUTH' AND ma3.wStatus = 'A'
	LEFT JOIN RollsMary.dbo.mAgentExt mdae
		ON mdae.wAgentCodeIn = ma2.wAgentCodeIn 
	LEFT JOIN RollsMary.dbo.mCountry mdcy
		ON mdcy.wCountryCode = ma2.wNationality
	LEFT JOIN RollsMary.dbo.mCountryDtl mdprovince
		ON mdae.wProvinceCode = mdprovince.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl mdcity
		ON mdae.wCityCode = mdcity.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl mdcounty
		ON mdae.wCountyCode = mdcounty.wCountryDtlCode
     LEFT JOIN #sIOUDayPassed AS sidp 	 	
	 ON 1 = 1
	 LEFT JOIN LookUpItem ml 
	 ON ml.RecCode = AG.wLang1 AND ml.RecType ='ACCT_SPOKEN'
	 LEFT JOIN RollsMary.dbo.mAgent AS itd ON itd.wAgentCodeIn = ag.wIntroducerCodeIn
	 LEFT JOIN RollsMary.dbo.mAgent itd_mdboss
		ON itd_mdboss.wUpLvlAgentCodeIn = itd.wAgentCodeIn AND itd_mdboss.wAuthIdentity = 'MDBOSS' AND itd_mdboss.wType = 'AUTH' AND itd_mdboss.wStatus = 'A'
	 LEFT JOIN RollsMary.dbo.mAgent AS itd2 ON itd2.wAgentCodeIn = ag.wIntroducerCodeIn2
	 LEFT JOIN RollsMary.dbo.mAgent itd2_mdboss
		ON itd2_mdboss.wUpLvlAgentCodeIn = itd2.wAgentCodeIn AND itd2_mdboss.wAuthIdentity = 'MDBOSS' AND itd2_mdboss.wType = 'AUTH' AND itd2_mdboss.wStatus = 'A'
	LEFT JOIN cteMaxCreditDate cteCD ON ag.wAgentCodeIn=cteCD.wAgentCodeIn
	LEFT JOIN  cteAgentMD AS cteamd ON cteamd.AgentCodeIn=ag.wAgentCodeIn
	LEFT JOIN cteLastContact ctelc ON ctelc.wAgentCodeIn=ag.wAgentCodein	
	WHERE AG.wAgentCodeIn = @pAgentCodeIn
	
	
	

	--Drop Table
	IF object_id('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate
	IF object_id('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
			DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--IF object_id('tempdb..#tmpAgentType') IS NOT NULL
	--		DROP TABLE #tmpAgentType
    IF object_id('tempdb..#sLvAgentLst') IS NOT NULL
			DROP TABLE #sLvAgentLst
	IF object_id('tempdb..#sIOUDayPassed') IS NOT NULL
		DROP TABLE #sIOUDayPassed;
	IF OBJECT_ID('tempdb..#sAgentMD') IS NOT NULL
		DROP TABLE #sAgentMD;
END

















GO
