SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetPit_Ryan]
    @pXML           XML,
    @pXMLCust       XML,
    @pXMLCapital    XML,
    @pXMLCustomer   XML,
    @pXMLPreference XML,
	@pXMLCustomerExt XML,
	@pXMLCustomerMemberClub XML, -- added on 04/02/2020
	@pIsBlackList   CHAR(1), 
	@pProgramCentreRID BIGINT = 0, -- added on 16/01/2020
	@pAuthBy        BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT           = 0 OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
BEGIN


--DECLARE
--    @pXML           XML =  N'<DataSet><Record RowID="0" CompNiso="54" CageCodeIn="5400000002" PitDate="2019-03-01T00:00:00Z" CheckInDT="2019-04-10T10:58:00Z" 
--CheckOutPitDate="0001-01-01T00:00:00Z" CheckOutDT="0001-01-01T00:00:00Z" AgentCodeIn="1000010180" PitAuthType="BOSS" AgentType="GAMBLERS" MDAgentType="" RollTranNo="8000020124" 
--RollTranSection="0" AgentStaffName="吳苦英" CurrCode="HKD" ChipCode="HKD" PlayType="LIVE" FxRate="1.000000" OperateType="" RouteUsrID="" Remark="" SMSRemark="" AdmissionID="11111" MacAddress="90CFBC56-BDB6-47DB" RecStatus="A" InputType="PITPAD" TableRID="1000020030" SeatType="STAND" OccupiedTable="N" OccupiedRoom="" SeatID="0" IsTableUp="N" TableUpAmt="20.000000" FollowBy="1000003973" TableAmt="100.000000" TmpTableAmt="200.000000" Rolling="100.000000" WinLoss="120.000000" IsCheckShiftSum="N" IsDuplicateCustCheck="N" IsNextShiftCheckIn="Y" IsNextShiftCheckOut="N" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z"></Record></DataSet>' ,
--    @pXMLCust       XML = N'<DataSet><Record RowID="0" PitTranRID="0" CustType="CUST" ReferRID="0" CustName="John Lau" NickName="John" CustRemark="This is a John&#39;s Remark" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" RecordState="I"></Record><Record RowID="0" PitTranRID="0" CustType="CUST" ReferRID="0" CustName="Joe Lau" NickName="Joe" CustRemark="This is a Joe&#39;s Remark" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" RecordState="I"></Record></DataSet>' ,
--    @pXMLCapital    XML =  N'<DataSet><Record RowID="0" PitTranRID="0" SeqNo="1" PitDate="2019-03-01T00:00:00Z" RecType="CAPITAL" LeaveAction="" Amt="100.000000" AmtType="C" IsAddCapital="Y" RecStatus="A" UUID="" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" VoidUUID="" VoidBy="0" VoidDT="2019-04-10T10:58:00Z" RecordState="I"></Record></DataSet>' ,
--    @pXMLCustomer   XML =  N'<DataSet></DataSet>' ,
--    @pXMLPreference XML =  N'<DataSet></DataSet>' ,
--	@pXMLCustomerExt XML = N'<DataSet></DataSet>' ,
--	@pIsBlackList   CHAR(1) = N'', 
--  @pProgramCentreRID BIGINT = 0,
--	@pAuthBy        BIGINT = 0,
--    @pMainCompNo    INT = 80,
--    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
--    @pErrCode       INT           = 0 ,
--    @pErrMsg        NVARCHAR(200) 


    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
         DECLARE
        @sBeginTranCount         INT           = 0,
        @sXML_Tran               XML,
        @sXML_Roll               XML,
        @sXML_SMS                XML,
        @sXML_Seat               XML,
        @sXML_Cust               XML,
        @sXML_Capital            XML,
        @sXML_Customer           XML,
        @sXML_CustomerID         XML,
        @sXML_CustomerRelate     XML,
        @sXML_CustomerMemberClub XML,
        @sXML_AgentMemberClub    XML,
        @sXML_AgentPreference    XML,
        @sXML_Agent              XML,
        @sXML_CustomerPreference XML,
        @sXML_SMSQue             XML,
		@sXML_TRSMSQue           XML,
        @sXML_TripSMSQue         XML,
        @sXML_MDTripSMSQue       XML,
		@sXML_CustomerExt        XML,
		@sXMLCustomerMemberClub XML, -- added on 04/02/2020
		-- added new setpit
		@sIsNewSetPitTran		 CHAR(1)	   = 'Y', -- added on 16/01/2020
        @sIsexec_Roll            CHAR(1)       = 'Y',
        @sIsexec_Seat            CHAR(1)       = 'Y',
        @sIsexec_Cust            CHAR(1)       = 'Y',
        @sIsexec_Capital         CHAR(1)       = 'Y',
        @sIsexec_Customer        CHAR(1)       = 'Y',
		@sIsexec_CustomerExt     CHAR(1)       = 'Y',
        @sIsexec_Member          CHAR(1)       = 'Y',
        @sIsexec_Preference      CHAR(1)       = 'Y',
        @sIsexec_Agent           CHAR(1)       = 'Y',
        @sLoopStart              INT           = 1,
        @sUUID                   VARCHAR(30),
        @sVOIDUUID               VARCHAR(30),
        @sUpdDT                  DATETIME2(7)  = dbo.fnUTC8Now(),
        @sNow                    DATETIME2(7)  = dbo.fnUTC8Now(),
        @sPitTranRID             BIGINT,
        @sCustomerRID            BIGINT,
        @sCompNo                 INT,
        @sCageCodeIn             VARCHAR(14),
        @sUpdBy                  BIGINT,
        @sWinloss                NUMERIC(18, 4),
		@sIsSendSMS				 CHAR(1) = 'Y',
        @sIsSetSMSQue            CHAR(1)       = 'N',
		@sIsSetTRSMSQue          CHAR(1)       = 'N',
        @sIsSetTripSMSQue        CHAR(1)       = 'N',
        @sIsSetMDTripSMSQue      CHAR(1)       = 'N',
        @sAgentCodeIn            VARCHAR(14)   = '',
		@sInputType				 VARCHAR(10)   = '',
        @sIsShiftSum             CHAR(1)       = 'N',
        @sIsCheckShiftSum        CHAR(1)       = 'N',
		@sOrgXMLStr				 NVARCHAR(MAX),
        @sLogXMLStr				 NVARCHAR(MAX),
		@sEnablePitLog			 CHAR(1) = 'N',
        @sJsonTripSMSQueRequest  NVARCHAR(4000),
        @sJsonSMSQueRequest      NVARCHAR(4000),
		@sJsonTRSMSQueRequest    NVARCHAR(4000),
		@sCheckInDT              DATETIME2(7),
		@sIsDuplicateCheck		 CHAR(1) = 'Y',
		@sIsPitTranNewRowID		 CHAR(1) = 'N',
		@sLatestTableAmt		 NUMERIC(18, 4),
		@sIsCustomerNewRowID	 CHAR(1) = 'N';



    DECLARE @vDataSet_SetPitTran TABLE
    (
        wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID           BIGINT,
        CompNo          INT,
        CageCodeIn      VARCHAR(14),
        PitDate         DATE,
        CheckInDT       DATETIME2(7),
		CheckOutPitDate	DATE,
        CheckOutDT      DATETIME2(7),
        AgentCodeIn     VARCHAR(14),
        PitAuthType     VARCHAR(10),
        AgentType       VARCHAR(15),
        MDAgentType     VARCHAR(15),
        RollTranNo      VARCHAR(14),
		RollTranSection INT,
        AgentStaffName  NVARCHAR(50),
        CurrCode        VARCHAR(3),
        ChipCode        VARCHAR(10),
        PlayType        VARCHAR(10),
        FxRate          NUMERIC(12, 6),
        OperateType     VARCHAR(5),
        RouteUsrID      VARCHAR(50),
        Remark          NVARCHAR(500),
        SMSRemark       NVARCHAR(500),
        AdmissionID     BIGINT,
        MacAddress      VARCHAR(100),
        RecStatus       CHAR(1),
        InputType       VARCHAR(10),
        TableRID        BIGINT,
        SeatType        VARCHAR(5),
        OccupiedTable   CHAR(1),
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
        SeatID          INT,
        IsTableUp       CHAR(1),
        TableUpAmt      NUMERIC(18, 4),
        FollowBy        BIGINT,
        TableAmt        NUMERIC(18, 4),
        TmpTableAmt     NUMERIC(18, 4),
        Rolling         NUMERIC(18, 4),
        WinLoss         NUMERIC(18, 4),
        IsCheckShiftSum CHAR(1),
		IsDuplicateCustCheck CHAR(1),
		IsSendSMS		CHAR(1),
		IsNextShiftCheckIn CHAR(1),
		IsNextShiftCheckOut CHAR(1),
		-- ProgramCentreRID BIGINT, --removed on 20/01/2020
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7)
    );

    DECLARE @vDataSet_SetPitTranCust TABLE
    (
        wRowNum     BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID       BIGINT,
        PitTranRID  BIGINT,
        CustType    VARCHAR(10),
        ReferRID    BIGINT,
        CustName    NVARCHAR(50),
        NickName    NVARCHAR(50),
		CustRemark	NVARCHAR(500),
        UpdBy       BIGINT,
        UpdDT       DATETIME2(7),
        RecordState CHAR(1)
    );

    DECLARE @vDataSet_SetPitTranCapital TABLE
    (
        wRowNum      BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID        BIGINT,
        PitTranRID   BIGINT,
        SeqNo        INT,
        PitDate      DATE,
        RecType      VARCHAR(10),
        LeaveAction  VARCHAR(10),
        Amt          NUMERIC(18, 4),
        AmtType      VARCHAR(10),
        IsAddCapital CHAR(1),
        RecStatus    CHAR(1),
        UUID         VARCHAR(30),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
        VoidUUID     VARCHAR(30),
        VoidBy       BIGINT,
        VoidDT       DATETIME2(7),
        RecordState  CHAR(1)
    );

    DECLARE @vDataSet_SetCustomer TABLE
    (
        wRowNum      BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID        BIGINT,
        CustomerRID  BIGINT,
        AgentCodeIn  VARCHAR(14),
        IDType       VARCHAR(10),
        IDNo         VARCHAR(30),
        CustName     NVARCHAR(50),
        NickName     NVARCHAR(50),
        IsOwner      CHAR(1),
        RecStatus    CHAR(1),
        --MemberCodeID VARCHAR(50), -- removed on 04/02/2020
        CustRemark   NVARCHAR(500),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
        RecordState  CHAR(1)
    );

	
    DECLARE @vDataSet_SetCustomerExt TABLE
    (
        RowID        BIGINT,
        ExtType		 VARCHAR(30),
        ExtValue     NVARCHAR(200),
        RecordState  CHAR(1)
    );

    DECLARE @vDataSet_SetPreference TABLE
    (
        wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID           BIGINT,
        RefRid          BIGINT,
        PreferenceCode  VARCHAR(50),
        PreferenceValue NVARCHAR(1000),
        RecStatus       CHAR(1),
        CrtBy           BIGINT,
        CrtDT           DATETIME2(7),
        IsAgent         CHAR(1),
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
        RecordState     VARCHAR(1)
    );

    DECLARE @vDataSet_SetAgent TABLE
    (
        wRowNum       BIGINT IDENTITY(1, 1) PRIMARY KEY,
        wAgentCodeIn  VARCHAR(14),
        wCName        NVARCHAR(50),
        wNickName     NVARCHAR(50),
        wIDType       VARCHAR(50),
        wIDNo         VARCHAR(50),
        wType         VARCHAR(50),
        wAuthIdentity VARCHAR(10)
    );

	-- added on 04/02/2020
	DECLARE @vDataSet_SetCustomerMemberClub TABLE 
	(
		MemberClubCode VARCHAR(30),
        MemberCodeID   VARCHAR(50),
		RecStatus       CHAR(1),
		UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
		RecordState     VARCHAR(1)
	);

	DECLARE @sOrgPitTranLog AS TABLE (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(2000),
		LeaveRemark   nvarchar(2000),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark		NVARCHAR(500),
		SMSRemark		NVARCHAR(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),
		CustNickName NVARCHAR(50), -- added on 11/02/2020
		CapitalAmt NUMERIC(18,4),  -- added on 18/02/2020
		ChangeSeatType CHAR(1)  -- added on 18/02/2020
		)

		DECLARE @sNewPitTranLog AS TABLE (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(2000),
		LeaveRemark   NVARCHAR(2000),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark		NVARCHAR(500),
		SMSRemark		NVARCHAR(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),
		CustNickName NVARCHAR(50), -- added on 11/02/2020 
		CapitalAmt NUMERIC(18,4),  -- added on 18/02/2020
		ChangeSeatType CHAR(1)  -- added on 18/02/2020
		)


    CREATE TABLE #sPitTran
    (
        RowID          BIGINT,
        CompNo         INT,
        CageCodeIn     VARCHAR(14),
        CrtTimestamp   DATETIME2(7),
        PitDate        DATE,
        CheckInDT      DATETIME2(7),
		CheckOutPitDate DATE,
        CheckOutDT     DATETIME2(7),
        AgentCodeIn    VARCHAR(14),
        PitAuthType    VARCHAR(10),
        AgentType      VARCHAR(15),
        MDAgentType    VARCHAR(15),
        RollTranNo     VARCHAR(14),
		RollTranSection INT,
        AgentStaffName NVARCHAR(50),
        CurrCode       VARCHAR(3),
        ChipCode       VARCHAR(10),
        PlayType       VARCHAR(10),
        FxRate         NUMERIC(12, 6),
        OperateType    VARCHAR(5),
        RouteUsrID     VARCHAR(50),
        Remark         NVARCHAR(500),
        SMSRemark      NVARCHAR(500),
        AdmissionID    BIGINT,
        RecStatus      CHAR(1),
		IsNextShiftCheckIn	CHAR(1),
		IsNextShiftCheckOut	CHAR(1),
		IsEnableContact	CHAR(1),
        UpdBy          BIGINT,
        UpdDT          DATETIME2(7),
		-- ProgramCentreRID BIGINT,   --removed on 20/01/2020
        RecordState    CHAR(1),
    );
    CREATE TABLE #sPitTranSMS
    (
        RowID         BIGINT,
        PitTranRID    BIGINT,
        CrtTimestamp  DATETIME2(7),
        InputType     VARCHAR(10),
        CheckInSMS    CHAR(1),
        CheckOutSMS   CHAR(1),
        EditSMS       CHAR(1),
        AddCapitalSMS CHAR(1),
        PotentialSMS  CHAR(1),
        FollowSMS     CHAR(1),
        RecStatus     CHAR(1),
        UUID          VARCHAR(30),
        MacAddress    VARCHAR(100),
        UpdBy         BIGINT,
        UpdDT         DATETIME2(7),
        RecordState   CHAR(1)
    );

    CREATE TABLE #sPitTranRoll
    (
        RowID        BIGINT,
        PitTranRID   BIGINT,
        PitDate      DATE,
        CrtTimestamp DATETIME2(7),
        Rolling      NUMERIC(18, 4),
        WinLoss      NUMERIC(18, 4),
        TableAmt     NUMERIC(18, 4),
        TmpTableAmt  NUMERIC(18, 4),
        UUID         VARCHAR(30),
        RecStatus    CHAR(1),
        IsShiftSum   CHAR(1),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
        RecordState  CHAR(1)
    );
    CREATE TABLE #sPitTranSeat
    (
        RowID         BIGINT,
        PitTranRID    BIGINT,
        CrtTimestamp  DATETIME2(7),
        TableRID      BIGINT,
        SeatType      VARCHAR(5),
        OccupiedTable CHAR(1),
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
        SeatID        INT,
        IsTableUp     CHAR(1),
        TableUpAmt    NUMERIC(18, 4),
        FollowBy      BIGINT,
        RecStatus     CHAR(1),
        UUID          VARCHAR(30),
        UpdBy         BIGINT,
        UpdDT         DATETIME2(7),
        RecordState   CHAR(1)
    );

    CREATE TABLE #sPitTranCust
    (
        RowID       BIGINT,
        PitTranRID  BIGINT,
        CustType    VARCHAR(10),
        ReferRID    BIGINT,
        CustName    NVARCHAR(50),
        NickName    NVARCHAR(50),
        CustRemark  NVARCHAR(500),
        UpdBy       BIGINT,
        UpdDT       DATETIME2(7),
        RecordState CHAR(1)
    );

    CREATE TABLE #sPitTranCapital
    (
        RowID        BIGINT,
        PitTranRID   BIGINT,
        SeqNo        INT,
        PitDate      DATE,
        CrtTimestamp DATETIME2(7),
        RecType      VARCHAR(10),
        LeaveAction  VARCHAR(10),
        Amt          NUMERIC(18, 4),
        AmtType      VARCHAR(10),
        IsAddCapital CHAR(1),
        RecStatus    CHAR(1),
        UUID         VARCHAR(30),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
        VoidUUID     VARCHAR(30),
        VoidBy       BIGINT,
        VoidDT       DATETIME2(7),
        RecordState  CHAR(1)
    );

    CREATE TABLE #sExistCustomer
    (
        ExistCust   CHAR(1),
        CustomerRID BIGINT
    );

    CREATE TABLE #sCustomer
    (
        RowID        BIGINT,
        CustomerID   VARCHAR(14),
        CustName     NVARCHAR(50),
        NickName     NVARCHAR(50),
        BirthDate    DATE,
        CrtTimestamp DATETIME2(7),
        Nationality  VARCHAR(3),
        PlaceOfBirth VARCHAR(3),
        Sex          CHAR(1),
        Lang         VARCHAR(3),
        SMSLang      VARCHAR(3),
        IsOwner      CHAR(1),
        Introducer   BIGINT,
        CustRemark   NVARCHAR(500),
        RecStatus    CHAR(1),
        UpdBy        BIGINT,
        UpdDt        DATETIME2(7),
        RecordState  CHAR(1)
    );

	CREATE TABLE #sCustomerExt
	(
		RowID BIGINT ,
		CustomerRID BIGINT ,
		ExtType VARCHAR(30) ,
		ExtValue NVARCHAR(200) ,
		UpdBy BIGINT ,
		UpdDT DATETIME2(7) ,
		RecordState CHAR(1)
	);

    CREATE TABLE #sCustomerID
    (
        RowID         BIGINT,
        CustomerRID   BIGINT,
        CrtTimestamp  DATETIME2(7),
        IDType        VARCHAR(10),
        IDNo          VARCHAR(30),
        IDNationality VARCHAR(3),
        IDName        NVARCHAR(50),
        RecStatus     CHAR(1),
        UpdBy         BIGINT,
        UpdDT         DATETIME2(7),
        RecordState   CHAR(1)
    );

    CREATE TABLE #sCustomerRelate --see whether record exist if status is active -->pop up error,
    (
        CustomerRID BIGINT,
        AgentCodeIn VARCHAR(14),
        RecStatus   CHAR(1),
        UpdBy       BIGINT,
        UpdDT       DATETIME2(7),
        RecordState CHAR(1)
    );

    CREATE TABLE #sCustomerMemberClub
    (
        CustomerRID    BIGINT,
        MemberClubCode VARCHAR(30),
        MemberCodeID   VARCHAR(50),
        RecStatus      CHAR(1),
        UpdBy          BIGINT,
        UpdDT          DATETIME2(7),
        RecordState    CHAR(1)
    );

    CREATE TABLE #sAgentPreference
    (
        RowID         BIGINT,
        wRefTable     VARCHAR(50),
        wRefRid       BIGINT,
        wPreferenceCd VARCHAR(50),
        wValue        NVARCHAR(1000),
        wStatus       CHAR(1),
        wCrtDt        DATETIME2,
        wCrtBy        BIGINT,
        wUpdDt        DATETIME2,
        wUpdBy        BIGINT,
        RecordState   VARCHAR(1)
    );

    CREATE TABLE #sCustomerPreference
    (
        RowID           BIGINT,
        CustomerRID     BIGINT,
        PreferenceCode  VARCHAR(50),
        PreferenceValue NVARCHAR(1000),
        RecStatus       CHAR(1),
        CrtBy           BIGINT,
        CrtDT           DATETIME2(7),
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
        RecordState     VARCHAR(1)
    );

    CREATE TABLE #sPitTranRollMax
    (
        PitTranRID BIGINT,
        UpdDT      DATETIME2(7)
    );

    CREATE TABLE #sAgentInsert
    (
        wAgentCodeIn  VARCHAR(14),
        wCName        NVARCHAR(50),
        wNickName     NVARCHAR(50),
        wIDType       VARCHAR(50),
        wIDNo         VARCHAR(50),
        wType         VARCHAR(50),
        wAuthIdentity VARCHAR(10)
    );

	CREATE TABLE #sDuplicateCustCheck
	(AgentCodeIn  VARCHAR(14),
	CustName     NVARCHAR(50),
	ExistCustSeatID		  NVARCHAR(5),
	ExistCustTableCName	 NVARCHAR(30),
	SeatID		  NVARCHAR(5),
	TableCName	 NVARCHAR(30),
	)


    --CREATE TABLE #sAgentDtls
    --(
    --    RowID                   BIGINT,
    --    wCompNo                 INT,
    --    wCageCodeIn             VARCHAR(14),
    --    wAgentCode              NVARCHAR(20),
    --    wGroupNo                NVARCHAR(15),
    --    wAgentNo                NVARCHAR(20),
    --    wAgentCode_Src          NVARCHAR(20),
    --    wAgentCode_Old          NVARCHAR(20),
    --    wShareGrp               NVARCHAR(10),
    --    wAgentCode_Display      NVARCHAR(30),
    --    wSubCode                NVARCHAR(5),
    --    wAgentCodeIn            VARCHAR(14),
    --    wCName                  NVARCHAR(50),
    --    wEName                  NVARCHAR(40),
    --    wNickName               NVARCHAR(40),
    --    wSex                    CHAR(1),
    --    wBirthDate              DATE,
    --    wAddress                NVARCHAR(200),
    --    wTel                    NVARCHAR(150),
    --    wTelSMS                 VARCHAR(200),
    --    wTelSMS_Roll            VARCHAR(200),
    --    wIDType                 VARCHAR(50),
    --    wOthersIDType           NVARCHAR(50),
    --    wIDNo                   VARCHAR(50),
    --    wIDExpireDate           DATE,
    --    wNationality            VARCHAR(3),
    --    wProvince               VARCHAR(50),
    --    wLang1                  VARCHAR(50),
    --    wLang2                  VARCHAR(50),
    --    wEmail                  NVARCHAR(50),
    --    wRemark                 NVARCHAR(500),
    --    wGroupRemark            NVARCHAR(2000),
    --    wWebPassword            VARCHAR(64),
    --    wAgentLevel             INT,
    --    wUpLvlAgentCodeIn       VARCHAR(14),
    --    wIntroducerCodeIn       VARCHAR(14),
    --    wIntroducerCodeIn2      VARCHAR(14),
    --    wIntroducerRemark       NVARCHAR(200),
    --    wAllLevelAgentCodeIn    VARCHAR(200),
    --    wMemberCardNo           VARCHAR(50),
    --    wAuComm                 CHAR(1),
    --    wAuStore                CHAR(1),
    --    wAuIOU                  CHAR(1),
    --    wAuRoom                 CHAR(1),
    --    wAuTicket               CHAR(1),
    --    wAuExp                  CHAR(1),
    --    wAuStoreBook            CHAR(1),
    --    wAuShopping             CHAR(1),
    --    wAuOther                CHAR(1),
    --    wAuOtherRemark          NVARCHAR(100),
    --    wRelateAgentCodeIn      VARCHAR(14),
    --    wAccountType            VARCHAR(10),
    --    wAccountType1           VARCHAR(10),
    --    wCreateDate             DATETIME2(7),
    --    wTerminateDate          DATETIME2(7),
    --    wLineGrp                NVARCHAR(10),
    --    wStatus                 CHAR(1),
    --    wCurAgentCodeIn         VARCHAR(14),
    --    wCurAgentCode           NVARCHAR(20),
    --    wType                   VARCHAR(50),
    --    wUpdBy                  BIGINT,
    --    wUpdDt                  DATETIME2(7),
    --    wTelSMS_IOU             VARCHAR(200),
    --    wStoreLock              CHAR(1),
    --    wStoreNegative          CHAR(1),
    --    wSort1                  NVARCHAR(20),
    --    wSort2                  NVARCHAR(20),
    --    wSort3                  NVARCHAR(20),
    --    wShareJoinDate          DATETIME2(7),
    --    wIsShareGrp             CHAR(1),
    --    wShareLevel             INT,
    --    wStoreAmt               NUMERIC(18, 4),
    --    wStoreNoInt             VARCHAR(1),
    --    wTelSMS_Exp             VARCHAR(200),
    --    wSmsSingleRoom          CHAR(1),
    --    wTelOther               NVARCHAR(200),
    --    wIntroducerStaff        NVARCHAR(50),
    --    wAcctType               VARCHAR(30),
    --    wAppliedBy              NVARCHAR(30),
    --    wTitle                  NVARCHAR(30),
    --    wTitleOther             NVARCHAR(30),
    --    wLastName               NVARCHAR(30),
    --    wFirstName              NVARCHAR(30),
    --    wPinyin                 NVARCHAR(30),
    --    wPhoneOthers            NVARCHAR(30),
    --    wPhoneSameAsSms         NVARCHAR(30),
    --    wSmsTested              VARCHAR(10),
    --    wWeibo                  NVARCHAR(30),
    --    wWeChat                 NVARCHAR(30),
    --    wQQ                     VARCHAR(30),
    --    wFacebook               NVARCHAR(30),
    --    wSMS_Remark             NVARCHAR(50),
    --    wWhatsapp               VARCHAR(50),
    --    wLine                   VARCHAR(50),
    --    wOtherSocialMedia       NVARCHAR(30),
    --    wPostalCode             VARCHAR(50),
    --    wStaffReferral          NVARCHAR(30),
    --    wSpokenLang             VARCHAR(50),
    --    wSpokenOther            NVARCHAR(50),
    --    wWrittenLang            VARCHAR(50),
    --    wContactMethod          VARCHAR(50),
    --    wHasNameCard            BIT,
    --    wCrtby                  BIGINT,
    --    wApprovedby             BIGINT,
    --    wCountry                NVARCHAR(50),
    --    wDtCrt                  DATETIME2(7),
    --    wPassptExpiry           DATE,
    --    wDtApproved             DATETIME2(7),
    --    wCanBeElite             CHAR(1),
    --    wIsInterestedInGoft     CHAR(1),
    --    wIsBindingMobileSunApps CHAR(1),
    --    wIsNameCardProvided     CHAR(1),
    --    wOverseasVIPExp         CHAR(1),
    --    wOverseasVIPExpDtl      NVARCHAR(50),
    --    wRelation               NVARCHAR(50),
    --    wRelativeName           NVARCHAR(30),
    --    wRelativeDepartment     NVARCHAR(50),
    --    wAgentType              VARCHAR(15),
    --    wLevelType              VARCHAR(50),
    --    wHoldStoreCashChip      NUMERIC(18, 4),
    --    wStoreNegativeAmt       DECIMAL,
    --    wExpTerminate           CHAR(1),
    --    wExpAutoTransfer        CHAR(1),
    --    wEliteMember            VARCHAR(15),
    --    wViewGrp                NVARCHAR(10)
    --);

	-- added on 16/01/2020
	CREATE TABLE #sProgramCentreDtl(
			RowID BIGINT,
			CrtTimestamp DATETIME2(7),
			ProgramCentreRID BIGINT,
			UUID VARCHAR(30),
			RefTable VARCHAR(50), -- added on 20/01/2020
			RefRID BIGINT,
			RefNo VARCHAR(50),
			RecType VARCHAR(20),
			TranType VARCHAR(5),
			CurrCode VARCHAR(3),
			Amount NUMERIC(18,4),
			RecStatus  CHAR(1),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			RecordState VARCHAR(1)
	);

    DECLARE @PitTranRowId TABLE
    (
        PitTranRowID BIGINT
    );

    DECLARE @CustomerRowId TABLE
    (
        RowID BIGINT
    );


	CREATE TABLE #sPitCapital
	(
		PitTranRID            BIGINT,
		CapitalAmt			  NUMERIC(18,4), -- added on 18/02/2020
		CapitalDisplay		  NVARCHAR(2000)
	);


	CREATE TABLE #sPitLeave
	(
		PitTranRID            BIGINT,
		LeaveDisplay			NVARCHAR(2000)
	);

		CREATE TABLE #sPitShiftSetPit
	(
		PitDate		DATE,
		StartDT		DATETIME2(7),
		EndDT		DATETIME2(7)
	);

		CREATE TABLE #sLatestPitTranRoll
	(
		TableAmt NUMERIC(18, 4),
		TmpTableAmt NUMERIC(18, 4),
		WinLoss NUMERIC(18, 4),
		Rolling NUMERIC(18, 4),
	)



    SET @sBeginTranCount = @@trancount;

    SELECT
        @pErrCode = 0,
        @pErrMsg = '';

	
    INSERT INTO @vDataSet_SetPitTran
    (
        RowID,
        CompNo,
        CageCodeIn,
        PitDate,
        CheckInDT,
		CheckOutPitDate,
        CheckOutDT,
        AgentCodeIn,
        PitAuthType,
        AgentType,
        MDAgentType,
        RollTranNo,
		RollTranSection,
        AgentStaffName,
        CurrCode,
        ChipCode,
        PlayType,
        FxRate,
        OperateType,
        RouteUsrID,
        Remark,
        SMSRemark,
        AdmissionID,
        MacAddress,
        RecStatus,
        InputType,
        TableRID,
        SeatType,
        OccupiedTable,
		OccupiedRoom,  -- added on 10/10/2019
        SeatID,
        IsTableUp,
        TableUpAmt,
        FollowBy,
        TableAmt,
        TmpTableAmt,
        Rolling,
        WinLoss,
        IsCheckShiftSum,
		IsDuplicateCustCheck,
		IsSendSMS,
		IsNextShiftCheckIn,
		IsNextShiftCheckOut,
		-- ProgramCentreRID,  --removed on 20/01/2020
        UpdBy,
        UpdDT
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        CompNo = T.tmp.value('@CompNo', 'INT'),
        CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
        PitDate = T.tmp.value('@PitDate', 'DATE'),
        CheckInDT = T.tmp.value('@CheckInDT', 'DATETIME2(7)'),
		CheckOutPitDate = T.tmp.value('@CheckOutPitDate', 'DATE'),
        CheckOutDT = T.tmp.value('@CheckOutDT', 'DATETIME2(7)'),
        AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
        PitAuthType = T.tmp.value('@PitAuthType', 'VARCHAR(10)'),
        AgentType = T.tmp.value('@AgentType', 'VARCHAR(15)'),
        MDAgentType = T.tmp.value('@MDAgentType', 'VARCHAR(15)'),
        RollTranNo = T.tmp.value('@RollTranNo', 'VARCHAR(14)'),
	    RollTranSection = T.tmp.value('@RollTranSection', 'INT'),
        AgentStaffName = T.tmp.value('@AgentStaffName', 'NVARCHAR(50)'),
        CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
        ChipCode = T.tmp.value('@ChipCode', 'VARCHAR(10)'),
        PlayType = T.tmp.value('@PlayType', 'VARCHAR(10)'),
        FxRate = T.tmp.value('@FxRate', 'NUMERIC(12, 6)'),
        OperateType = T.tmp.value('@OperateType', 'VARCHAR(5)'),
        RouteUsrID = T.tmp.value('@RouteUsrID', 'VARCHAR(50)'),
        Remark = T.tmp.value('@Remark', 'NVARCHAR(500)'),
        SMSRemark = T.tmp.value('@SMSRemark', 'NVARCHAR(500)'),
        AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'),
        MacAddress = T.tmp.value('@MacAddress', 'NVARCHAR(100)'),
        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
        InputType = T.tmp.value('@InputType', 'VARCHAR(10)'),
        TableRID = T.tmp.value('@TableRID', 'BIGINT'),
        SeatType = T.tmp.value('@SeatType', 'VARCHAR(6)'),
        OccupiedTable = T.tmp.value('@OccupiedTable', 'CHAR(1)'),
		OccupiedRoom = T.tmp.value('@OccupiedRoom', 'CHAR(1)'), -- added on 10/10/2019
        SeatID = T.tmp.value('@SeatID', 'INT'),
        IsTableUp = T.tmp.value('@IsTableUp', 'CHAR(1)'),
        TableUpAmt = T.tmp.value('@TableUpAmt', 'NUMERIC(18, 4)'),
        FollowBy = T.tmp.value('@FollowBy', 'BIGINT'),
        TableAmt = T.tmp.value('@TableAmt', 'NUMERIC(18, 4)'),
        TmpTableAmt = T.tmp.value('@TmpTableAmt', 'NUMERIC(18, 4)'),
        Rolling = T.tmp.value('@Rolling', 'NUMERIC(18, 4)'),
        WinLoss = T.tmp.value('@WinLoss', 'NUMERIC(18, 4)'),
        IsCheckShiftSum = T.tmp.value('@IsCheckShiftSum', 'CHAR(1)'),
		IsDuplicateCustCheck = T.tmp.value('@IsDuplicateCustCheck', 'CHAR(1)'),
		IsSendSMS = T.tmp.value('@IsSendSMS', 'CHAR(1)'),
		IsNextShiftCheckIn = T.tmp.value('@IsNextShiftCheckIn', 'CHAR(1)'),
		IsNextShiftCheckOut = T.tmp.value('@IsNextShiftCheckOut', 'CHAR(1)'),
		-- @pProgramCentreRID,  --removed on 20/01/2020
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;



    SELECT
        @sCompNo = CompNo,
        @sCageCodeIn = CageCodeIn,
        @sUpdBy = UpdBy,
        @sIsCheckShiftSum = IsCheckShiftSum,
		@sCheckInDT = CheckInDT,
		@sIsDuplicateCheck = ISNULL(IsDuplicateCustCheck, 'N'),
		@sIsSendSMS = ISNULL(IsSendSMS,'Y'),
		@sAgentCodeIn = AgentCodeIn,
		@sInputType = InputType,
		@sIsPitTranNewRowID = CASE WHEN RowID = 0 THEN 'Y' ELSE 'N' END
    FROM @vDataSet_SetPitTran;


    INSERT INTO @vDataSet_SetPitTranCust
    (
        RowID,
        PitTranRID,
        CustType,
        ReferRID,
        CustName,
        NickName,
		CustRemark,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        PitTranRID = T.tmp.value('@PitTranRID', 'BIGINT'),
        CustType = T.tmp.value('@CustType', 'VARCHAR(10)'),
        ReferRID = T.tmp.value('@ReferRID', 'BIGINT'),
        CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
        NickName = T.tmp.value('@NickName', 'NVARCHAR(50)'),
		CustRemark = T.tmp.value('@CustRemark', 'NVARCHAR(500)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCust.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

    --check if xml is empty
    SELECT
        @sIsexec_Cust = 'N'
    FROM @vDataSet_SetPitTranCust vdsptc
    HAVING
        COUNT(vdsptc.RowID) = 0;

    INSERT INTO @vDataSet_SetPitTranCapital
    (
        RowID,
        PitTranRID,
        SeqNo,
        PitDate,
        RecType,
        LeaveAction,
        Amt,
        AmtType,
        IsAddCapital,
        RecStatus,
        UUID,
        UpdBy,
        UpdDT,
        VoidUUID,
        VoidBy,
        VoidDT,
        RecordState
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        PitTranRID = T.tmp.value('@PitTranRID', 'BIGINT'),
        SeqNo = T.tmp.value('@SeqNo', 'INT'),
        PitDate = T.tmp.value('@PitDate', 'DATE'),
        RecType = T.tmp.value('@RecType', 'VARCHAR(10)'),
        LeaveAction = T.tmp.value('@LeaveAction', 'VARCHAR(10)'),
        Amt = T.tmp.value('@Amt', 'NUMERIC(18, 4)'),
        AmtType = T.tmp.value('@AmtType', 'VARCHAR(10)'),
        IsAddCapital = T.tmp.value('@IsAddCapital', 'CHAR(1)'),
        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
        UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        VoidUUID = T.tmp.value('@VoidUUID', 'VARCHAR(30)'),
        VoidBy = T.tmp.value('@VoidBy', 'BIGINT'),
        VoidDT = T.tmp.value('@VoidDT', 'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCapital.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
    --check if xml is empty
    SELECT
        @sIsexec_Capital = 'N'
    FROM @vDataSet_SetPitTranCapital vdsptc
    HAVING
        COUNT(vdsptc.RowID) = 0;

    --INSERT INTO @vDataSet_SetAgent
    --(
    --    wAgentCodeIn,
    --    wCName,
    --    wNickName,
    --    wIDType,
    --    wIDNo,
    --    wType,
    --    wAuthIdentity
    --)
    --SELECT
    --    wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
    --    wCName = T.tmp.value('@wCName', 'NVARCHAR(50)'),
    --    wNickName = T.tmp.value('@wNickName', 'NVARCHAR(50)'),
    --    wIDType = T.tmp.value('@wIDType', 'VARCHAR(50)'),
    --    wIDNo = T.tmp.value('@wIDNo', 'VARCHAR(50)'),
    --    wType = T.tmp.value('@wType', 'VARCHAR(50)'),
    --    wAuthIdentity = T.tmp.value('@wAuthIdentity', 'VARCHAR(10)')
    --FROM @pXMLAgent.nodes('/DataSet/Record') T(tmp)
    --WHERE
    --    T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)') IS NOT NULL;
    ----check if xml is empty
    --SELECT
    --    @sIsexec_Agent = 'N'
    --FROM @vDataSet_SetAgent vdssa
    --HAVING
    --    COUNT(vdssa.wAgentCodeIn) = 0;

    INSERT INTO @vDataSet_SetCustomer
    (
        RowID,
        CustomerRID,
        AgentCodeIn,
        IDType,
        IDNo,
        CustName,
        NickName,
        IsOwner,
        RecStatus,
        -- MemberCodeID, -- removed on 04/02/2020
        CustRemark,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
        AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
        IDType = T.tmp.value('@IDType', 'VARCHAR(10)'),
        IDNo = T.tmp.value('@IDNo', 'VARCHAR(30)'),
        CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
        NickName = T.tmp.value('@NickName', 'NVARCHAR(50)'),
        IsOwner = T.tmp.value('@IsOwner', 'CHAR(1)'),
        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
        -- MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'), -- removed on 04/02/2020
        CustRemark = T.tmp.value('@CustRemark', 'NVARCHAR(500)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCustomer.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
    --check if xml is empty
    SELECT
        @sIsexec_Customer = 'N'
    FROM @vDataSet_SetCustomer vdsptc
    HAVING
        COUNT(vdsptc.RowID) = 0;

	INSERT INTO @vDataSet_SetCustomerExt 
	( RowID ,
	  ExtType ,
	  ExtValue ,
	  RecordState 
	  )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        ExtType = T.tmp.value('@ExtType', 'VARCHAR(30)'),
        ExtValue = T.tmp.value('@ExtValue', 'NVARCHAR(200)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCustomerExt.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
    --check if xml is empty
    SELECT
        @sIsexec_CustomerExt = 'N'
    FROM @vDataSet_SetCustomerExt vdsce
    HAVING
        COUNT(vdsce.RowID) = 0;

	

	SELECT @sIsCustomerNewRowID = 'Y' FROM @vDataSet_SetCustomer vdsptc
	WHERE vdsptc.RowID = 0 AND @sIsexec_Customer = 'Y'


    INSERT INTO @vDataSet_SetPreference
    (
        RowID,
        RefRid,
        PreferenceCode,
        PreferenceValue,
        RecStatus,
        CrtBy,
        CrtDT,
        IsAgent,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        RefRid = T.tmp.value('@RefRid', 'BIGINT'),
        PreferenceCode = T.tmp.value('@PreferenceCode', 'VARCHAR(50)'),
        PreferenceValue = T.tmp.value('@PreferenceValue', 'NVARCHAR(1000)'),
        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
        CrtBy = T.tmp.value('@CrtBy', 'BIGINT'),
        CrtDT = T.tmp.value('@CrtDT', 'DATETIME2(7)'),
        IsAgent = T.tmp.value('@IsAgent', 'CHAR(1)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLPreference.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
    --check if xml is empty
    SELECT
        @sIsexec_Preference = 'N'
    FROM @vDataSet_SetPreference vdspf
    HAVING
        COUNT(vdspf.RowID) = 0;


	INSERT INTO @vDataSet_SetCustomerMemberClub
	(
	    MemberClubCode,
	    MemberCodeID,
		RecStatus,
		UpdBy,
        UpdDT,
		RecordState
	)
	SELECT
		MemberClubCode =  T.tmp.value('@MemberClubCode', 'VARCHAR(30)'),
		MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
	FROM @pXMLCustomerMemberClub.nodes('/DataSet/Record') T(tmp)
	WHERE
		T.tmp.value('@MemberClubCode', 'VARCHAR(30)') IS NOT NULL
		AND
		T.tmp.value('@MemberCodeID', 'VARCHAR(30)') IS NOT NULL;

	SELECT @sIsexec_Member = 'N'
	FROM @vDataSet_SetCustomerMemberClub vdsscmc
	HAVING 
		COUNT(vdsscmc.MemberCodeID) = 0 

    --IF @sIsCheckShiftSum = 'Y'
    --BEGIN
    --    SELECT
    --        @sIsShiftSum = ps.IsShiftSumPeriod,
    --        @sCurrPitDate = ps.PitDate
    --    FROM dbo.PitShift ps
    --    WHERE
    --        ps.EndDT = dbo.fnShiftCurrEndDT()
    --        AND ps.CompNo = @sCompNo
    --        AND ps.CageCodeIn = @sCageCodeIn;

    --    --update pitdate to pitdate + 1 if @sIsShiftSum = 'Y'   
    --    UPDATE @vDataSet_SetPitTran
    --    SET
    --        PitDate = DATEADD(DAY, 1, @sCurrPitDate)
    --    WHERE
    --        @sIsShiftSum = 'Y';

    --    UPDATE @vDataSet_SetPitTranCapital
    --    SET
    --        PitDate = DATEADD(DAY, 1, @sCurrPitDate)
    --    WHERE
    --        @sIsShiftSum = 'Y';
    --END;

    INSERT INTO #sExistCustomer
    (
        ExistCust,
        CustomerRID
    )
    SELECT
        'Y',
        c.RowID
    FROM @vDataSet_SetCustomer vdsptc
    INNER JOIN dbo.Customer c
        ON c.CustName = vdsptc.CustName
    INNER JOIN dbo.CustomerID cid
        ON cid.IDNo = vdsptc.IDNo
           AND cid.IDType = vdsptc.IDType
		   AND c.RowID = cid.CustomerRID
    WHERE
        @sIsexec_Customer = 'Y'
        AND cid.RecStatus = 'A'
        AND c.RecStatus = 'A';
    --check whether the cust data exist in sys
    DECLARE @sExistCust CHAR(1) = 'N';
    SELECT @sExistCust = CASE WHEN ExistCust = 'Y' THEN 'Y' ELSE 'N' END
    FROM #sExistCustomer;


    UPDATE
        vdsspc
    SET
        vdsspc.RowID = sec.CustomerRID
    FROM @vDataSet_SetCustomer vdsspc
    INNER JOIN #sExistCustomer sec
        ON sec.ExistCust = 'Y';

    UPDATE
        vdssptc
    SET
        vdssptc.ReferRID = sec.CustomerRID
    FROM @vDataSet_SetPitTranCust vdssptc
    INNER JOIN #sExistCustomer sec
        ON sec.ExistCust = 'Y'
    WHERE
        vdssptc.CustType = 'CUST';

    UPDATE
        vdssp
    SET
        vdssp.RefRid = sec.CustomerRID
    FROM @vDataSet_SetPreference vdssp
    INNER JOIN #sExistCustomer sec
        ON sec.ExistCust = 'Y'
    WHERE
        vdssp.IsAgent = 'N'
        AND vdssp.RowID = 0
        AND vdssp.RefRid = 0;


    SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');

    IF @sExistCust = 'N'
    BEGIN
        --Customer
        ;WITH cteCustomer AS
         (
             SELECT
                 0 AS RowID,
                 '' AS CustomerID,
                 vdsspc.CustName,
                 vdsspc.NickName,
                 '' AS BirthDate,
                 '' AS Nationality,
                 '' AS PlaceOfBirth,
                 '-' AS Sex,
                 '' AS Lang,
                 '' AS SMSLang,
                 vdsspc.IsOwner,
                 0 AS Introducer,
                 vdsspc.CustRemark,
                 vdsspc.RecStatus,
                 vdsspc.UpdBy,
                 @sUpdDT AS UpdDT,
                 vdsspc.RecordState
             FROM @vDataSet_SetCustomer vdsspc
             WHERE
                 vdsspc.RecordState = 'I'
                 AND vdsspc.RowID = 0
                 AND vdsspc.CustomerRID = 0

             UNION ALL

             SELECT
                 vdsspc.RowID,
                 '' AS CustomerID,
                 vdsspc.CustName,
                 vdsspc.NickName,
                 c.BirthDate,
                 c.Nationality,
                 c.PlaceOfBirth,
                 c.Sex,
                 c.Lang,
                 c.SMSLang,
                 vdsspc.IsOwner,
                 c.Introducer,
                 c.CustRemark,
                 vdsspc.RecStatus,
                 vdsspc.UpdBy,
                 @sUpdDT AS UpdDT,
                 vdsspc.RecordState
             FROM @vDataSet_SetCustomer vdsspc
             INNER JOIN dbo.Customer c
                 ON vdsspc.CustomerRID = c.CustomerID
             WHERE
                 vdsspc.CustomerRID > 0
                 AND vdsspc.RecordState = 'D'
                 OR vdsspc.RecordState = 'U'
         )
        INSERT INTO #sCustomer
        (
            RowID,
            CustomerID,
            CustName,
            NickName,
            BirthDate,
            CrtTimestamp,
            Nationality,
            PlaceOfBirth,
            Sex,
            Lang,
            SMSLang,
            IsOwner,
            Introducer,
            CustRemark,
            RecStatus,
            UpdBy,
            UpdDt,
            RecordState
        )
        SELECT
            ctc.RowID,
            ctc.CustomerID,
            ctc.CustName,
            ctc.NickName,
            ctc.BirthDate,
            dbo.fnUTC8Now() AS CrtTimestamp,
            ctc.Nationality,
            ctc.PlaceOfBirth,
            ctc.Sex,
            ctc.Lang,
            ctc.SMSLang,
            ctc.IsOwner,
            ctc.Introducer,
            ctc.CustRemark,
            ctc.RecStatus,
            ctc.UpdBy,
            ctc.UpdDT,
            ctc.RecordState
        FROM cteCustomer ctc;
    END

	INSERT INTO #sPitShiftSetPit
	(
	    PitDate,
	    StartDT,
	    EndDT
	)
	SELECT PitDate, StartDT, EndDT FROM dbo.PitShift
	WHERE CompNo = @sCompNo AND CageCodeIn = @sCageCodeIn

			
	DECLARE @sCurrPitDate DATE
	SELECT @sCurrPitDate = spss.PitDate
	FROM #sPitShiftSetPit spss
	WHERE spss.EndDT = dbo.fnShiftCurrEndDT()


	-- check @vDataSet_SetPitTran

	SELECT 
	@sIsNewSetPitTran = 'N'
	FROM @vDataSet_SetPitTran vdsspt
    WHERE vdsspt.RowID > 0;


    --pitTran
    ;
    WITH ctePitTran AS
    (
        SELECT
            0 AS RowID,
            vdsspt.CompNo,
            vdsspt.CageCodeIn,
            dbo.fnUTC8Now() AS CrtTimestamp,
            vdsspt.PitDate,
            vdsspt.CheckInDT,
			CASE WHEN ISDATE(CAST(vdsspt.CheckOutPitDate AS VARCHAR(10))) = 0 THEN NULL ELSE vdsspt.CheckOutPitDate END AS CheckOutPitDate,
            CASE WHEN ISDATE(CAST(vdsspt.CheckOutDT AS VARCHAR(10))) = 0 THEN NULL ELSE vdsspt.CheckOutDT END AS CheckOutDT,
            vdsspt.AgentCodeIn,
            vdsspt.PitAuthType,
            vdsspt.AgentType,
            vdsspt.MDAgentType,
            vdsspt.RollTranNo,
			ISNULL(vdsspt.RollTranSection, 1) AS RollTranSection,
            vdsspt.AgentStaffName,
            ISNULL(ert.wCurrCode, '') AS CurrCode,
            ISNULL(ert.wChipCode, '') AS ChipCode,
            ISNULL(ert.wPlayType, '') AS PlayType,
            ISNULL(ert.wFxRate, 1) AS FxRate,
            CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'OP' ELSE vdsspt.OperateType END AS OperateType,
            vdsspt.RouteUsrID,
            vdsspt.Remark,
            vdsspt.SMSRemark,
            vdsspt.AdmissionID,
            vdsspt.RecStatus,
			ISNULL(CASE WHEN vdsspt.IsNextShiftCheckIn = '' THEN 'N' ELSE vdsspt.IsNextShiftCheckIn END , 'N') AS IsNextShiftCheckIn, 
			ISNULL(CASE WHEN vdsspt.IsNextShiftCheckOut = '' THEN 'N' ELSE vdsspt.IsNextShiftCheckOut END, 'N') AS IsNextShiftCheckOut,
			'N' AS IsEnableContact,
			-- vdsspt.ProgramCentreRID,  --removed on 20/01/2020
            vdsspt.UpdBy,
            @sUpdDT AS UpdDT,
            'I' AS RecordState
        FROM @vDataSet_SetPitTran vdsspt
		LEFT JOIN Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
			ON vdsspt.RollTranNo = ert.wTranNo
        WHERE
            vdsspt.RowID = 0

        UNION ALL
		--check有冇改到checkinDt, checkoutDt
		--有改既話就update埋pitDate, checkoutPitDate
        SELECT
            vdsspt.RowID,
            vdsspt.CompNo,
            vdsspt.CageCodeIn,
            dbo.fnUTC8Now() AS CrtTimestamp,
            CASE WHEN vdsspt.CheckInDT <> pt.CheckInDT THEN CASE WHEN pt.IsNextShiftCheckIn = 'N' THEN sps.PitDate ELSE DATEADD(DAY, 1, sps.PitDate)END 
			ELSE pt.PitDate END AS PitDate,
            vdsspt.CheckInDT,
			CASE WHEN vdsspt.CheckOutDT <> pt.CheckOutDT THEN CASE WHEN pt.IsNextShiftCheckOut = 'N' THEN sps2.PitDate ELSE DATEADD(DAY, 1, sps2.PitDate) END
			ELSE pt.CheckOutPitDate END AS CheckOutPitDate,
            CASE WHEN ISDATE(CAST(vdsspt.CheckOutDT AS VARCHAR(10))) = 0 THEN NULL ELSE vdsspt.CheckOutDT END AS CheckOutDT,
            vdsspt.AgentCodeIn,
            vdsspt.PitAuthType,
            vdsspt.AgentType,
            vdsspt.MDAgentType,
            vdsspt.RollTranNo,
			ISNULL(pt.RollTranSection, 1) AS RollTranSection,
            vdsspt.AgentStaffName,
            ISNULL(ert.wCurrCode, '') AS CurrCode,
            ISNULL(ert.wChipCode, '') AS ChipCode,
            ISNULL(ert.wPlayType, '') AS PlayType,
            ISNULL(ert.wFxRate, 1) AS FxRate,
            CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'OP' ELSE vdsspt.OperateType END AS OperateType,
            vdsspt.RouteUsrID,
            vdsspt.Remark,
            vdsspt.SMSRemark,
            vdsspt.AdmissionID,
            vdsspt.RecStatus,
			ISNULL(vdsspt.IsNextShiftCheckIn, 'N') AS IsNextShiftCheckIn,
			ISNULL(vdsspt.IsNextShiftCheckOut, 'N') AS IsNextShiftCheckOut,
			pt.IsEnableContact,
			--pt.ProgramCentreRID,  --removed on 20/01/2020
            vdsspt.UpdBy,
            pt.UpdDT AS UpdDT,
            'U' AS RecordState
        FROM @vDataSet_SetPitTran vdsspt
        INNER JOIN dbo.PitTran pt
            ON pt.RowID = vdsspt.RowID
		LEFT JOIN Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
			ON vdsspt.RollTranNo = ert.wTranNo
		LEFT JOIN #sPitShiftSetPit sps ON vdsspt.CheckInDT BETWEEN sps.StartDT AND sps.EndDT
		LEFT JOIN #sPitShiftSetPit sps2 ON vdsspt.CheckOutDT BETWEEN sps2.StartDT AND sps2.EndDT
        WHERE
            vdsspt.RowID > 0
    )
    INSERT INTO #sPitTran
    (
        RowID,
        CompNo,
        CageCodeIn,
        CrtTimestamp,
        PitDate,
        CheckInDT,
        CheckOutPitDate,
        CheckOutDT,
        AgentCodeIn,
        PitAuthType,
        AgentType,
        MDAgentType,
        RollTranNo,
		RollTranSection,
        AgentStaffName,
        CurrCode,
        ChipCode,
        PlayType,
        FxRate,
        OperateType,
        RouteUsrID,
        Remark,
        SMSRemark,
        AdmissionID,
        RecStatus,
        IsNextShiftCheckIn,
        IsNextShiftCheckOut,
		IsEnableContact,
        UpdBy,
        UpdDT,
		--ProgramCentreRID,  --removed on 20/01/2020
        RecordState
		
    )
    SELECT
        cpt.RowID,
        cpt.CompNo,
        cpt.CageCodeIn,
        cpt.CrtTimestamp,
        cpt.PitDate,
        cpt.CheckInDT,
		cpt.CheckOutPitDate,
        cpt.CheckOutDT,
        cpt.AgentCodeIn,
        cpt.PitAuthType,
        cpt.AgentType,
        cpt.MDAgentType,
        cpt.RollTranNo,
		cpt.RollTranSection,
        cpt.AgentStaffName,
        cpt.CurrCode,
        cpt.ChipCode,
        cpt.PlayType,
        cpt.FxRate,
        cpt.OperateType,
        cpt.RouteUsrID,
        cpt.Remark,
        cpt.SMSRemark,
        cpt.AdmissionID,
        cpt.RecStatus,
		cpt.IsNextShiftCheckIn,
		cpt.IsNextShiftCheckOut,
		cpt.IsEnableContact,
        cpt.UpdBy,
        cpt.UpdDT,
		--cpt.ProgramCentreRID, -- added on 16/01/2020
        cpt.RecordState
    FROM ctePitTran cpt;

	--IsEnableContact logic 
	--股東身份/黑卡身份/鉑金咭
	--60天或以上未進場
	--首次集團
	UPDATE spt SET spt.IsEnableContact = 'Y'
	FROM #sPitTran spt
	INNER JOIN RollsMary.dbo.magent ma ON spt.AgentCodeIn = ma.wAgentCodeIn
	where ma.wAccountType IN (
	'S01',
	'S02',
	'A04',
	'G04',
	'G05',
	'G06'
	) 

	UPDATE #sPitTran 
	SET IsEnableContact = 'Y' WHERE 
	(
	SELECT 
		1
	FROM #sPitTran spt
	INNER JOIN dbo.PitTran pt
		ON pt.AgentCodeIn = spt.AgentCodeIn
		AND pt.PitDate < spt.PitDate
	WHERE pt.RecStatus <> 'D'
	GROUP BY 
	spt.PitDate
	HAVING DATEDIFF(DAY, MAX(pt.PitDate), spt.PitDate) > 60) = 1

	UPDATE spt 
	SET IsEnableContact = 'Y'
	FROM #sPitTran spt
	LEFT JOIN dbo.PitTran pt
		ON pt.AgentCodeIn = spt.AgentCodeIn
		AND spt.RowID <> pt.RowID
	WHERE 
	 pt.RowID IS NULL
	
	
    DECLARE @sActionType_Tran CHAR(1);
    SELECT
        @sActionType_Tran = RecordState
    FROM #sPitTran;

	  BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

	IF (
          SELECT 1 AS RowID FROM #sPitTran spt WHERE spt.CheckOutDT < spt.CheckInDT
       ) > 0
    BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'離場時間不能早過入場時間.';
        RAISERROR(@pErrMsg, 11, 1);
    END;

	IF (
          SELECT 1 AS RowID FROM #sPitTran spt WHERE ISNULL(spt.AgentCodeIn, '') = ''
       ) > 0
    BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'戶口尚未輸入';
        RAISERROR(@pErrMsg, 11, 1);
    END;


    IF (
           SELECT
               1 AS TimeDiff
           FROM dbo.PitTran pt
           INNER JOIN #sPitTran AS spt
               ON pt.RowID = spt.RowID AND DATEDIFF(SECOND, pt.UpdDT, spt.UpdDT) <> 0
       ) > 0
       AND @sActionType_Tran = 'U'
    BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
        RAISERROR(@pErrMsg, 11, 1);
    END;
	--如果PitTranCust無野, 唔俾save
	    IF @sIsexec_Cust = 'N' AND @sActionType_Tran = 'I'
    BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'操作人/客人資料尚未輸入';
        RAISERROR(@pErrMsg, 11, 1);
    END;

	IF @sIsDuplicateCheck = 'Y' BEGIN
	
	INSERT INTO #sDuplicateCustCheck
	(
	    AgentCodeIn,
	    CustName,
	    ExistCustSeatID,
	    ExistCustTableCName,
	    SeatID,
	    TableCName
	)
  SELECT	TOP 1
             pt.AgentCodeIn,
			 ptc.CustName,
			 CASE WHEN ISNULL(pts.SeatID, 0) = 0 THEN N'企' ELSE CONVERT(VARCHAR(2), pts.SeatID) END,
			 ISNULL(mt.wTableCName, ''),
			CASE WHEN ISNULL(vdsspt.SeatID, 0) = 0 THEN N'企' ELSE CONVERT(VARCHAR(2), vdsspt.SeatID) END,
			 ISNULL(mt2.wTableCName, '')
           FROM dbo.PitTran pt
           INNER JOIN @vDataSet_SetPitTran vdsspt
            ON vdsspt.CompNo = pt.CompNo AND vdsspt.CageCodeIn = pt.CageCodeIn
			AND vdsspt.AgentCodeIn = pt.AgentCodeIn AND vdsspt.RowID = 0 AND pt.RecStatus = 'A'			   
			INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID = pt.RowID 
			INNER JOIN @vDataSet_SetPitTranCust vdssptc ON vdssptc.CustName = ptc.CustName
			LEFT JOIN dbo.PitTranSeat pts ON pts.PitTranRID = ptc.PitTranRID AND pts.RecStatus = 'A'
			LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID = pts.TableRID
			AND mt.wCompNo = vdsspt.CompNo AND mt.wCageCodeIn = vdsspt.CageCodeIn
			LEFT JOIN RollsMary.dbo.mTable mt2 ON mt2.RowID = vdsspt.TableRID
			AND mt2.wCompNo = vdsspt.CompNo AND mt2.wCageCodeIn = vdsspt.CageCodeIn

		

		
	IF (SELECT COUNT(AgentCodeIn) FROM #sDuplicateCustCheck) > 0
	BEGIN
        SET @pErrCode = 333;
        SELECT @pErrMsg = N'客人'+ sdcc.CustName + N' 已新增到'+sdcc.ExistCustTableCName+ '(' + sdcc.ExistCustSeatID +N'), 是否新增同名客人到'+ sdcc.TableCName + '(' + sdcc.SeatID +')' FROM #sDuplicateCustCheck sdcc
		RAISERROR(@pErrMsg, 11, 1);	
    END;
	END

	
    SET @sXML_Tran = '';
    SELECT @sXML_Tran = (
        SELECT
            spt.RowID,
            spt.CompNo,
            spt.CageCodeIn,
            spt.CrtTimestamp,
            spt.PitDate,
            spt.CheckInDT,
			spt.CheckOutPitDate,
            spt.CheckOutDT,
            spt.AgentCodeIn,
            spt.PitAuthType,
            spt.AgentType,
            spt.MDAgentType,
            spt.RollTranNo,
			spt.RollTranSection,
            spt.AgentStaffName,
            spt.CurrCode,
            spt.ChipCode,
            spt.PlayType,
            spt.FxRate,
            spt.OperateType,
            spt.RouteUsrID,
            spt.Remark,
            spt.SMSRemark,
            spt.AdmissionID,
            spt.RecStatus,
			spt.IsNextShiftCheckIn,
			spt.IsNextShiftCheckOut,			
            spt.UpdBy,
            @sUpdDT AS UpdDT,
			spt.IsEnableContact
			--,spt.ProgramCentreRID  --removed on 20/01/2020
        FROM #sPitTran AS spt
        FOR XML RAW('Record'), ROOT('DataSet')
    );



        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        --get SetPitTran RowId = PitTranRowId

			SELECT @sIsPitTranNewRowID = 'Y' FROM @vDataSet_SetPitTran
			WHERE RowID = 0
			SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
			IF @sIsPitTranNewRowID = 'N' AND @sEnablePitLog = 'Y' BEGIN
			SELECT @sPitTranRID = RowID FROM @vDataSet_SetPitTran	
			INSERT INTO @sOrgPitTranLog
				(
					RowID,
					PitTranRID,
					CompNo,
					CageCodeIn,
					AgentCodeIn,
					UUID,
					PitAuthType,
					AgentType,
					TableRID,
					SeatType,
					SeatID,
					SeatStatus,
					CapitalRemark,
					LeaveRemark,
					CurrCode,
					WinLoss,
					RollingAmt,
					TableAmt,
					TmpTableAmt,
					TableUpAmt,
					AuthName,
					CustName,
					FromFollowBy,
					ToFollowBy,
					OperateType,
					Remark,
					SMSRemark,
					FollowBy,
					UpdBy,
					UpdDT,
					StartDT,
					EndDT,
					PitStatus,
				    CustNickName,  -- added on 10/02/2020
					CapitalAmt, -- added on 18/02/2020
					ChangeSeatType -- added on 18/02/2020
				)
				EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint
			END

        INSERT INTO @PitTranRowId ( PitTranRowID )
        EXEC spa.SetPitTran
            @pXML = @sXML_Tran,               -- xml
            @pActionType = @sActionType_Tran, --char
            @pMainCompNo = @pMainCompNo,      -- int
            @pTestMode = @pTestMode,          --int
            @pNonceToken = '',                -- varchar(64)
            @pErrCode = @pErrCode OUTPUT,     -- int
            @pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;


        SELECT
            @sPitTranRID = PitTranRowID
        FROM @PitTranRowId;
        UPDATE
            @vDataSet_SetPitTran
        SET
            RowID = @sPitTranRID;


	

        DECLARE
            @sCheckInSMS      CHAR(1) = 'N',
            @sCheckOutSMS     CHAR(1) = 'N',
            @sEditSMS         CHAR(1) = 'N',
            @sAddCapitalSMS   CHAR(1) = 'N',
            @sPotentialSMS    CHAR(1) = 'N',
            @sFollowSMS       CHAR(1) = 'N',
            @sAddCapitalAmt   NUMERIC(18, 4),
			@sDelCapitalAmt	  NUMERIC(18, 4),
            @sTotalCapitalAmt NUMERIC(18, 4);

        --SMS Logic
        DECLARE
            @sCount_PitTranCapital  INT = 0, @sOrgCount_PitTranCapital INT = 0

		DECLARE
			@sPitTranCapital NUMERIC(18,4) = 0, @sOrgPitTranCapital NUMERIC(18,4) = 0

		DECLARE 
			@sDataSetCapitalCount INT = 0, @sDataSetLeaveCount INT = 0

		DECLARE
			@sOrgPitTranStatus CHAR(1) = '', @sPitTranStatus CHAR(1) = ''

		DECLARE
			@sPitTranSMSCount INT = 0

		SELECT @sPitTranSMSCount = COUNT(1)
		FROM @vDataSet_SetPitTran AS vdsspt
		INNER JOIN dbo.PitTranSMS AS pts ON pts.PitTranRID = vdsspt.RowID

		SELECT @sDataSetCapitalCount = SUM(CASE WHEN RecType = 'CAPITAL' THEN 1 ELSE 0 END), 
			@sDataSetLeaveCount = SUM(CASE WHEN RecType = 'LEAVE' THEN 1 ELSE 0 END)
		FROM @vDataSet_SetPitTranCapital AS vdssptc

		SELECT @sOrgPitTranStatus = ISNULL(pt.RecStatus,''), @sPitTranStatus = vdsspt.RecStatus 
		FROM @vDataSet_SetPitTran AS vdsspt
		LEFT JOIN dbo.PitTran AS pt ON pt.RowID = vdsspt.RowID
				
		SELECT @sCount_PitTranCapital = ISNULL(SUM(CASE WHEN RecStatus = 'A' THEN 1 ELSE 0 END),0), 
			@sOrgCount_PitTranCapital = COUNT(1)
		FROM dbo.PitTranCapital  WHERE PitTranRID = @sPitTranRID
		AND RecType = 'CAPITAL' AND RecStatus = 'A'

        SELECT @sAddCapitalAmt = ISNULL(SUM(Amt), 0) FROM @vDataSet_SetPitTranCapital
        WHERE RecType = 'CAPITAL' AND RecordState = 'I' ;
		 SELECT @sDelCapitalAmt = ISNULL(SUM(Amt), 0) FROM @vDataSet_SetPitTranCapital
        WHERE RecType = 'CAPITAL' AND RecordState = 'D' ;
	
		
        SELECT @sTotalCapitalAmt = ISNULL(SUM(ptc.Amt), 0) + @sAddCapitalAmt - @sDelCapitalAmt, @sOrgPitTranCapital =  ISNULL(SUM(ptc.Amt), 0), @sPitTranCapital = ISNULL(SUM(ptc.Amt), 0) + @sAddCapitalAmt - @sDelCapitalAmt
		FROM dbo.PitTranCapital ptc
        WHERE ptc.RecType = 'CAPITAL' AND ptc.PitTranRID = @sPitTranRID AND ptc.RecStatus = 'A';

       ;WITH cteCapitalCount AS (
			SELECT SUM(CASE WHEN RecordState = 'I' AND RowID = 0 THEN 1 ELSE 0 END) AS InsPitTranCapitalCount,
				SUM(CASE WHEN RecordState = 'D' THEN 1 ELSE 0 END) AS DelPitTranCapitalCount
			FROM @vDataSet_SetPitTranCapital WHERE RecType = 'CAPITAL'
			GROUP BY PitTranRID 
		)
		SELECT @sCount_PitTranCapital = @sCount_PitTranCapital + InsPitTranCapitalCount - DelPitTranCapitalCount
		FROM cteCapitalCount


        DECLARE
            @sPotentialCapital NUMERIC(18, 4),
            @sFollowCapital    NUMERIC(18, 4);

        SELECT TOP 1
            @sPotentialCapital = wValue
        FROM Rollsmary.dbo.mSysTable
        INNER JOIN @vDataSet_SetPitTran vdsspt
            ON 1 = 1
        WHERE
            wItemCode = 'Potential_Capital_' + vdsspt.CurrCode;

        SELECT TOP 1
            @sFollowCapital = wValue
        FROM Rollsmary.dbo.mSysTable
        INNER JOIN @vDataSet_SetPitTran vdsspt
            ON 1 = 1
        WHERE
            wItemCode = 'Follow_Capital_' + vdsspt.CurrCode;

		DECLARE @sHasCapital CHAR(1) = 'N';

		SELECT @sHasCapital = 'Y'
		FROM @vDataSet_SetPitTran vdsspt
		INNER JOIN Rollsmary.dbo.mAgentBal AS mab ON mab.wAgentCodeIn = vdsspt.AgentCodeIn
		WHERE mab.wCapitalAmt + mab.wForeignCapitalAmt > 0;
		
        SELECT
            @sPotentialSMS = 'Y'
        FROM @vDataSet_SetPitTran vdsspt
        WHERE
            vdsspt.OperateType = 'EXOP'
            OR (vdsspt.AgentType = 'GAMBLERS' AND @sHasCapital = 'Y')
            OR ( @sTotalCapitalAmt) >= @sPotentialCapital;
            --OR vdsspt.IsTableUp = 'Y';

        SELECT
            @sFollowSMS = 'Y'
        FROM @vDataSet_SetPitTran vdsspt
        WHERE
            ( @sTotalCapitalAmt) >= @sFollowCapital
            AND ( @sTotalCapitalAmt) < @sPotentialCapital
            AND @sPotentialSMS = 'N';

        --checkinSMS, editSMS, addCapitalSMS 冇入capital唔會Y
        IF @sIsexec_Capital = 'Y'
        BEGIN
            IF @sCount_PitTranCapital = 1 OR ( @sCount_PitTranCapital > 0 AND @sPitTranSMSCount = 0)
            BEGIN
                SET @sCheckInSMS = 'Y';
            END;
            ELSE IF @sCount_PitTranCapital > 1 AND @sDataSetCapitalCount > 0
            BEGIN
                SET @sAddCapitalSMS = 'Y';
            END;

			IF ((@sPitTranCapital <> @sOrgPitTranCapital AND (@sCount_PitTranCapital = @sOrgCount_PitTranCapital OR @sCount_PitTranCapital < @sOrgCount_PitTranCapital)) 
				OR (@sCount_PitTranCapital <> @sOrgCount_PitTranCapital AND @sPitTranCapital = @sOrgPitTranCapital)
				OR (@sCount_PitTranCapital = @sOrgCount_PitTranCapital AND @sPitTranCapital = @sOrgPitTranCapital AND @sDataSetCapitalCount > 0)
				OR (@sOrgPitTranStatus = @sPitTranStatus AND @sOrgPitTranStatus = 'T' AND @sDataSetLeaveCount > 0)) 
			AND @sPitTranSMSCount > 0 AND @sOrgPitTranStatus <> '' BEGIN
				SET @sEditSMS = 'Y';
			END;
            
			/*
            SELECT
                @sEditSMS = 'Y'
            FROM @vDataSet_SetPitTranCapital vdssptc
			INNER JOIN @vDataSet_SetPitTran vdsspt ON vdsspt.RowID= vdssptc.PitTranRID
            WHERE
                (vdssptc.RecordState = 'D' AND vdssptc.RowID > 0) OR (vdsspt.RecStatus = 'T' );
			*/
        END

        --PitTranSMS
		;WITH ctePitTranSMS AS
		(
		    SELECT
		        0 AS RowID,
		        CASE
		            WHEN vdsspt.RowID = 0 THEN
		                @sPitTranRID
		            ELSE
		                vdsspt.RowID
		        END AS PitTranRID,
		        dbo.fnUTC8Now() AS CrtTimestamp,
		        vdsspt.InputType,
		        CASE
		            WHEN vdsspt.RecStatus = 'A'
		                 AND @sCheckInSMS = 'Y' THEN
		                'Y'
		            ELSE
		                'N'
		        END AS CheckInSMS,
		        CASE
		            WHEN vdsspt.RecStatus = 'T' THEN
		                'Y'
		            ELSE
		                'N'
		        END AS CheckOutSMS,
		        @sEditSMS AS EditSMS,
		        @sAddCapitalSMS AS AddCapitalSMS,
		        @sPotentialSMS AS PotentialSMS,
		        @sFollowSMS AS FollowSMS,
		        'A' AS RecStatus,
		        @sUUID AS UUID,
		        vdsspt.MacAddress,
		        vdsspt.UpdBy,
		        @sUpdDT AS UpdDT,
		        'I' AS RecordState
		    FROM @vDataSet_SetPitTran vdsspt

		    UNION ALL

		    SELECT
		        pts.RowID,
		        pts.PitTranRID,
		        pts.CrtTimestamp,
		        pts.InputType,
		        pts.CheckInSMS,
		        pts.CheckOutSMS,
		        pts.EditSMS,
		        pts.AddCapitalSMS,
		        pts.PotentialSMS,
		        pts.FollowSMS,
		        'T' AS RecStatus,
		        pts.UUID,
		        pts.MacAddress,
		        pts.UpdBy,
		        @sUpdDT AS UpdDT,
		        'U' AS RecordState
		    FROM @vDataSet_SetPitTran vdsspt
		    INNER JOIN dbo.PitTranSMS pts
		        ON pts.PitTranRID = vdsspt.RowID
		    WHERE
		        pts.RecStatus = 'A'
		)
		INSERT INTO #sPitTranSMS
		(
		    RowID,
		    PitTranRID,
		    CrtTimestamp,
		    InputType,
		    CheckInSMS,
		    CheckOutSMS,
		    EditSMS,
		    AddCapitalSMS,
		    PotentialSMS,
		    FollowSMS,
		    RecStatus,
		    UUID,
		    MacAddress,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
		SELECT
		    pr.RowID,
		    pr.PitTranRID,
		    pr.CrtTimestamp,
		    pr.InputType,
		    pr.CheckInSMS,
		    pr.CheckOutSMS,
		    pr.EditSMS,
		    pr.AddCapitalSMS,
		    pr.PotentialSMS,
		    pr.FollowSMS,
		    pr.RecStatus,
		    pr.UUID,
		    pr.MacAddress,
		    pr.UpdBy,
		    pr.UpdDT,
		    pr.RecordState
		FROM ctePitTranSMS pr

        --checking --use pittranRid, recstatus and ctrtimestamp to do comparasion(tableupAmt)
        --get latest record to do checking
		

        
       INSERT into #sLatestPitTranRoll
       (
           TableAmt,
           TmpTableAmt,
           WinLoss,
           Rolling
       )
            SELECT
                TOP 1		
                ptr.TableAmt AS TableAmt,
                ptr.TmpTableAmt AS TmpTableAmt,
                ptr.WinLoss,
                ptr.Rolling
            FROM dbo.PitTranRoll ptr
            INNER JOIN @vDataSet_SetPitTran vdsspt
                ON ptr.PitTranRID = vdsspt.RowID
            WHERE
                ptr.RecStatus = 'A'
                AND IsShiftSum = 'N'
            ORDER BY
                CrtTimestamp DESC
        
        SELECT
            @sIsexec_Roll = 'N'
        FROM #sLatestPitTranRoll clptr
        INNER JOIN @vDataSet_SetPitTran vdsspt
            ON clptr.TableAmt = vdsspt.TableAmt
            AND clptr.WinLoss = vdsspt.WinLoss
            AND clptr.Rolling = vdsspt.Rolling
            AND clptr.TmpTableAmt = vdsspt.TmpTableAmt;

		SELECT @sLatestTableAmt = TableAmt FROM #sLatestPitTranRoll



        --PitTranRoll
        IF @sIsexec_Roll = 'Y'
        BEGIN

            DECLARE @PitTranWinLoss TABLE
            (
                WinLoss NUMERIC(18, 4)
            );

            DECLARE @sRecStatus CHAR(1);

            SELECT
                @sRecStatus = RecStatus
            FROM @vDataSet_SetPitTran AS vdsspt;

			--insert CurrPitDate into PitTranRoll 11/6/2019 BY JOE



            INSERT INTO #sPitTranRoll
            (
                RowID,
                PitTranRID,
                PitDate,
                CrtTimestamp,
                Rolling,
                WinLoss,
                TableAmt,
                TmpTableAmt,
                UUID,
                RecStatus,
                IsShiftSum,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                0 AS RowID,
                CASE
                    WHEN vdsspt.RowID = 0 THEN
                        @sPitTranRID
                    ELSE
                        vdsspt.RowID
                END AS PitTranRID,
                CASE WHEN vdsspt.InputType = 'SCM' OR (vdsspt.IsNextShiftCheckIn = 'Y' AND @sIsPitTranNewRowID = 'Y') THEN vdsspt.PitDate ELSE @sCurrPitDate END ,
                dbo.fnUTC8Now() AS CrtTimestamp,
                ISNULL(ptr.Rolling, vdsspt.Rolling),
                vdsspt.WinLoss,
                CASE WHEN vdsspt.InputType = 'SCM' OR @sIsPitTranNewRowID = 'Y' THEN vdsspt.TableAmt ELSE ISNULL(@sLatestTableAmt, vdsspt.TableAmt) END,
                ISNULL(vdsspt.TmpTableAmt, 0),
                @sUUID AS UUID,
                'A' AS RecStatus,
                'N' AS IsShiftSum,
                vdsspt.UpdBy,
                @sUpdDT AS UpdDT,
                'I' AS RecordState
            FROM @vDataSet_SetPitTran vdsspt
			LEFT JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID = vdsspt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N' AND @sActionType_Tran = 'U'


            INSERT INTO #sPitTranRoll
            (
                RowID,
                PitTranRID,
                PitDate,
                CrtTimestamp,
                Rolling,
                WinLoss,
                TableAmt,
                TmpTableAmt,
                UUID,
                RecStatus,
                IsShiftSum,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                ptr.RowID,
                ptr.PitTranRID,
                ptr.PitDate,
                ptr.CrtTimestamp,
                ptr.Rolling,
                ptr.WinLoss,
                ptr.TableAmt,
                ISNULL(ptr.TmpTableAmt, 0),
                ptr.UUID,
                'T' AS RecStatus,
                ptr.IsShiftSum,
                ptr.UpdBy,
                ptr.UpdDT AS UpdDT,
                'U' AS RecordState
            FROM @vDataSet_SetPitTran vdsspt
            INNER JOIN dbo.PitTranRoll ptr
                ON ptr.PitTranRID = vdsspt.RowID
            WHERE
                ptr.RecStatus = 'A'
                AND ptr.IsShiftSum = 'N';

        END



        --do checking ----check pittranseat -- use pittranrid,  ctrtimestamp, recstatus to do comparasion(TableRID SeatType OccupiedTable SeatID IsTableUp TableUpAmt)      
        ;
        WITH cteLatestPitTranSeat AS
        (
            SELECT
                TOP 1
                pts.TableRID AS TableRID,
                pts.SeatType AS SeatType,
                pts.OccupiedTable AS OccupiedTable,
				ISNULL(pts.OccupiedRoom,'N') AS OccupiedRoom, -- added on 10/10/2019
                pts.SeatID AS SeatID,
                pts.IsTableUp AS IsTableUp,
                pts.TableUpAmt AS TableUpAmt
            FROM dbo.PitTranSeat pts
            INNER JOIN @vDataSet_SetPitTran vdsspt
                ON pts.PitTranRID = vdsspt.RowID
            WHERE
                pts.RecStatus = 'A'
            ORDER BY
                CrtTimestamp DESC
        )
        SELECT
            @sIsexec_Seat = 'N'
        FROM cteLatestPitTranSeat clpts
        INNER JOIN @vDataSet_SetPitTran vdsspt
            ON clpts.TableRID = vdsspt.TableRID
            AND clpts.SeatType = vdsspt.SeatType
            AND clpts.OccupiedTable = vdsspt.OccupiedTable 
			AND clpts.OccupiedRoom = vdsspt.OccupiedRoom -- added on 10/10/2019
            AND clpts.SeatID = vdsspt.SeatID
            AND clpts.IsTableUp = vdsspt.IsTableUp
            AND clpts.TableUpAmt = vdsspt.TableUpAmt;


        IF @sIsexec_Seat = 'Y'
        BEGIN

            ;WITH ctePitTranSeat AS
             (
                 SELECT
                     0 AS RowID,
                     CASE
                         WHEN vdsspt.RowID = 0 THEN
                             @sPitTranRID
                         ELSE
                             vdsspt.RowID
                     END AS PitTranRID,
                     dbo.fnUTC8Now() AS CrtTimestamp,
                     vdsspt.TableRID,
                     vdsspt.SeatType,
                     vdsspt.OccupiedTable,
					 ISNULL(vdsspt.OccupiedRoom, 'N') AS OccupiedRoom, -- added on 10/10/2019
                     vdsspt.SeatID,
                     vdsspt.IsTableUp,
                     vdsspt.TableUpAmt,
                     vdsspt.FollowBy,
                     'A' AS RecStatus,
                     @sUUID AS UUID,
                     vdsspt.UpdBy,
                     @sUpdDT AS UpdDT,
                     'I' AS RecordState
                 FROM @vDataSet_SetPitTran vdsspt
                 UNION ALL
                 SELECT
                     pts.RowID,
                     pts.PitTranRID,
                     pts.CrtTimestamp,
                     pts.TableRID,
                     pts.SeatType,
                     pts.OccupiedTable,
					 ISNULL(pts.OccupiedRoom,'N') AS OccupiedRoom, -- added on 10/10/2019
                     pts.SeatID,
                     pts.IsTableUp,
                     pts.TableUpAmt,
                     pts.FollowBy,
                     'T' AS RecStatus,
                     pts.UUID,
                     pts.UpdBy,
                     @sUpdDT AS UpdDT,
                     'U' AS RecordState
                 FROM @vDataSet_SetPitTran vdsspt
                 INNER JOIN dbo.PitTranSeat pts
                     ON pts.PitTranRID = vdsspt.RowID
                 WHERE
                     pts.RecStatus = 'A'
                     OR pts.RecStatus = 'P'
             )
            INSERT INTO #sPitTranSeat
            (
                RowID,
                PitTranRID,
                CrtTimestamp,
                TableRID,
                SeatType,
                OccupiedTable,
				OccupiedRoom, -- added on 10/10/2019
                SeatID,
                IsTableUp,
                TableUpAmt,
                FollowBy,
                RecStatus,
                UUID,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                cpts.RowID,
                cpts.PitTranRID,
                cpts.CrtTimestamp,
                cpts.TableRID,
                cpts.SeatType,
                cpts.OccupiedTable,
				cpts.OccupiedRoom, -- added on 10/10/2019
                cpts.SeatID,
                cpts.IsTableUp,
                cpts.TableUpAmt,
                cpts.FollowBy,
                cpts.RecStatus,
                cpts.UUID,
                cpts.UpdBy,
                @sUpdDT AS UpdDT,
                cpts.RecordState
            FROM ctePitTranSeat cpts;
        END;


        -- Check SeatID

        IF (
               SELECT
                   COUNT(pts.RowID)
               FROM dbo.PitTranSeat pts
               INNER JOIN dbo.PitTran pt
                   ON pt.RowID = pts.PitTranRID
               INNER JOIN @vDataSet_SetPitTran vdsspt
                   ON pts.TableRID = vdsspt.TableRID
                    AND pts.SeatType = 'SIT'
                    AND vdsspt.SeatType = 'SIT'
                    AND pts.SeatID = vdsspt.SeatID
                    AND pts.PitTranRID != vdsspt.RowID
               WHERE
                   pts.RecStatus = 'A'
                   AND pt.RecStatus = 'A'
           ) > 0
        BEGIN
            SET @pErrCode = 1;
            SET @pErrMsg = N'這位置已有客人, 請重新選擇';
            RAISERROR(@pErrMsg, 11, 1);
        END;


        --;WITH ctePitTranMax AS (
        --SELECT MAX(@sUpdDT) AS UpdDT FROM dbo.PitTranRoll ptr INNER JOIN #sPitTranRoll sptr ON ptr.PitTranRID = sptr.PitTranRID WHERE sptr.RecordState = 'U' AND ptr.RecStatus = 'A' )
        INSERT INTO #sPitTranRollMax
        (
            PitTranRID,
            UpdDT
        )
        SELECT
            ptr.PitTranRID,
            MAX(ptr.UpdDT)
        FROM dbo.PitTranRoll ptr
        INNER JOIN #sPitTranRoll AS sptr
            ON ptr.PitTranRID = sptr.PitTranRID
        WHERE
            sptr.RecordState = 'U'
			AND ptr.IsShiftSum = 'N'
        GROUP BY
            ptr.PitTranRID;


		IF (
               SELECT
                   1 AS TimeDiff
               FROM #sPitTranRollMax sptrm
               INNER JOIN #sPitTranRoll sptr
                   ON sptr.PitTranRID = sptrm.PitTranRID
                      AND sptr.RecordState = 'U' AND  DATEDIFF(SECOND, sptrm.UpdDT, sptr.UpdDT) <> 0
           ) > 0
        BEGIN
            SET @pErrCode = 2;
            SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
            RAISERROR(@pErrMsg, 11, 1);
        END;


        SET @sXML_SMS = '';
        SELECT
            @sXML_SMS = (
                SELECT
                    spts.RowID,
                    spts.PitTranRID,
                    spts.CrtTimestamp,
                    spts.InputType,
                    spts.CheckInSMS,
                    spts.CheckOutSMS,
                    spts.EditSMS,
                    spts.AddCapitalSMS,
                    spts.PotentialSMS,
                    spts.FollowSMS,
                    spts.RecStatus,
                    spts.UUID,
                    spts.MacAddress,
                    spts.UpdBy,
                    spts.UpdDT,
                    spts.RecordState
                FROM #sPitTranSMS spts
                FOR XML RAW('Record'), ROOT('DataSet')
            );

        EXEC spa.SetPitTranSMS
            @pXML = @sXML_SMS,            -- xml
            @pMainCompNo = @pMainCompNo,  -- int
            @pTestMode = @pTestMode,      --int
            @pNonceToken = '',            -- varchar(64)
            @pErrCode = @pErrCode OUTPUT, -- int
            @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)exec spa,

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF @sIsexec_Roll = 'Y'
        BEGIN
            SET @sXML_Roll = '';
            SELECT
                @sXML_Roll = (
                    SELECT
                        sptr.RowID,
                        sptr.PitTranRID,
                        sptr.PitDate,
                        sptr.CrtTimestamp,
                        sptr.Rolling,
                        sptr.WinLoss,
                        sptr.TableAmt,
                        sptr.TmpTableAmt,
                        sptr.UUID,
                        sptr.RecStatus,
                        sptr.IsShiftSum,
                        sptr.UpdBy,
                        sptr.UpdDT,
                        sptr.RecordState
                    FROM #sPitTranRoll sptr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranRoll
                @pXML = @sXML_Roll,           -- xml
                @pMainCompNo = @pMainCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        IF @sIsexec_Seat = 'Y'
        BEGIN
            SET @sXML_Seat = '';
            SELECT
                @sXML_Seat = (
                    SELECT
                        spts.RowID,
                        spts.PitTranRID,
                        spts.CrtTimestamp,
                        spts.TableRID,
                        spts.SeatType,
                        spts.OccupiedTable,
						spts.OccupiedRoom, -- added on 10/10/2019
                        spts.SeatID,
                        spts.IsTableUp,
                        spts.TableUpAmt,
                        spts.FollowBy,
                        spts.RecStatus,
                        spts.UUID,
                        spts.UpdBy,
                        spts.UpdDT,
                        spts.RecordState
                    FROM #sPitTranSeat spts
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranSeat
                @pXML = @sXML_Seat,           -- xml
                @pMainCompNo = @pMainCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;


        --新增操作人#sAgent
        --IF @sIsexec_Agent = 'Y'
        --BEGIN
        --    DECLARE
        --        @sUsrSMSTel      XML = '<DataSet/>',
        --        @sUsrSMSGroupSet XML;

        --    SET @sUsrSMSGroupSet
        --        = '<DataSet>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
        --<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
        --</DataSet>';

        --    SET @sLoopStart = 1;
        --    WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetAgent))
        --    BEGIN
        --        INSERT INTO #sAgentInsert
        --        (
        --            wAgentCodeIn,
        --            wCName,
        --            wNickName,
        --            wIDType,
        --            wIDNo,
        --            wType,
        --            wAuthIdentity
        --        )
        --        SELECT
        --            wAgentCodeIn,
        --            wCName,
        --            wNickName,
        --            wIDType,
        --            wIDNo,
        --            wType,
        --            wAuthIdentity
        --        FROM @vDataSet_SetAgent
        --        WHERE
        --            wRowNum = @sLoopStart;

        --        SET @sXML_Agent = '';

        --        SELECT
        --            @sXML_Agent = (
        --                SELECT
        --                    0 AS RowID,
        --                    @sCompNo AS wCompNo,
        --                    @sCageCodeIn AS wCageCodeIn,
        --                    ma.wAgentCode,
        --                    '.' AS wAgentCodeIn,
        --                    sai.wCName AS wCName,
        --                    '' AS wEName,
        --                    sai.wNickName AS wNickName,
        --                    'M' AS wSex,
        --                    '' AS wTel,
        --                    '' AS wTelSMS,
        --                    '' AS wTelSMS_Roll,
        --                    sai.wIDType AS wIDType,
        --                    sai.wIDNo AS wIDNo,
        --                    '' AS wNationality,
        --                    'CN' AS wLang1,
        --                    'EN' AS wLang2,
        --                    ma.wAgentLevel,
        --                    sai.wAgentCodeIn AS wUpLvlAgentCodeIn,
        --                    ma.wAccountType,
        --                    @sNow AS wCreateDate,
        --                    ma.wLineGrp,
        --                    ma.wStatus,
        --                    'AUTH' AS wType,
        --                    @sUpdBy AS wUpdBy,
        --                    @sNow AS wUpdDt,
        --                    '' AS wTelSMS_IOU,
        --                    'N' AS wStoreLock,
        --                    'N' AS wStoreNegative,
        --                    ' ' AS wIsShareGrp,
        --                    'N' AS wStoreNoInt,
        --                    '' AS wTelSMS_Exp,
        --                    'AUTH' AS wAuthIdentity,
        --                    0 AS wAuthBy,
        --                    ma.wGroupNo,
        --                    ma.wAgentNo,
        --                    ma.wAgentCode_Src,
        --                    ma.wAgentCode_Old,
        --                    ma.wShareGrp,
        --                    ma.wAgentCode_Display,
        --                    '' AS wSpokenLang,
        --                    '' AS wSpokenOther,
        --                    '' AS wWrittenLang,
        --                    '' AS wContactMethod,
        --                    ' ' AS wCanBeElite,
        --                    ' ' AS wIsInterestedInGoft,
        --                    ' ' AS wIsBindingMobileSunApps,
        --                    ' ' AS wIsNameCardProvided,
        --                    ' ' AS wOverseasVIPExp,
        --                    ' ' AS wOverseasVIPExpDtl,
        --                    '' AS wAgentType,
        --                    '' AS wLevelType,
        --                    0 AS wHoldStoreCashChip,
        --                    0 AS wStoreNegativeAmt,
        --                    '' AS wOverseasArea,
        --                    '' AS wIOUContractNo,
        --                    '' AS wCashIOUContractNo,
        --                    '' AS wIsDirectCreditAcc,
        --                    'N' AS wNoIVR,
        --                    '' AS wEliteMember,
        --                    'CNY' AS wTelebetCurrCode,
        --                    'N' AS wIsSysTelbPw,
        --                    'CREDIT' AS wTelbCashType,
        --                    '' AS wLineGrp_CompCName
        --                FROM Rollsmary.dbo.mAgent ma
        --                INNER JOIN #sAgentInsert sai
        --                    ON sai.wAgentCodeIn = ma.wAgentCodeIn
        --                FOR XML RAW('Record'), ROOT('DataSet')
        --            );

        --        DECLARE
        --            @pRtnCode    INT,
        --            @pErrMessage NVARCHAR(2000);


        --        BEGIN TRY

        --            INSERT INTO #sAgentDtls
        --            EXEC Rollsmary.spa.SetAgentInsert
        --                @pSessionInfo = N'',                 -- nvarchar(255)
        --                @pRtnCode = @pRtnCode OUTPUT,        -- int
        --                @pErrMessage = @pErrMessage OUTPUT,  -- nvarchar(2000)
        --                @pRowCompNo = @sCompNo,              -- int
        --                @pMAgent = @sXML_Agent,              -- xml
        --                @pIsSyncOthLineGrp = 1,              -- bit
        --                @pUsrSMSTel = @sUsrSMSTel,           -- xml
        --                @pUsrSMSGroupSet = @sUsrSMSGroupSet; -- xml

        --            IF @pRtnCode <> 0
        --            BEGIN
        --                RAISERROR(@pErrMessage, 16, 1);
        --            END;
        --        END TRY
        --        BEGIN CATCH
        --            RAISERROR(@pErrMessage, 16, 1);
        --        END CATCH;

        --        SET @sLoopStart = @sLoopStart + 1;
        --    END;


        --    UPDATE
        --        vdsspf
        --    SET
        --        vdsspf.RefRid = sadl.RowID
        --    FROM @vDataSet_SetPreference vdsspf
        --    INNER JOIN #sAgentDtls sadl
        --        ON 1 = 1
        --    WHERE
        --        vdsspf.IsAgent = 'Y';

        --    UPDATE
        --        vdssptc
        --    SET
        --        vdssptc.ReferRID = sadl.RowID
        --    FROM @vDataSet_SetPitTranCust vdssptc
        --    INNER JOIN #sAgentDtls sadl
        --        ON 1 = 1
        --    WHERE
        --        vdssptc.CustType = 'AUTH';
        --END;


        IF @sIsexec_Capital = 'Y'
        BEGIN
            --pitTran
            ;WITH ctePitTranCapital AS
             (
                 SELECT
                     0 AS RowID,
                     CASE
                         WHEN vdssptc.PitTranRID = 0 THEN
                             @sPitTranRID
                         ELSE
                             vdssptc.PitTranRID
                     END AS PitTranRID,
                     vdssptc.SeqNo,
                     vdssptc.PitDate, --updated on 28/5/2019
                     dbo.fnUTC8Now() AS CrtTimestamp,
                     vdssptc.RecType,
                     vdssptc.LeaveAction,
                     vdssptc.Amt,
                     vdssptc.AmtType,
                     vdssptc.IsAddCapital,
                     vdssptc.RecStatus,
                     @sUUID AS UUID,
                     vdssptc.UpdBy,
                     @sUpdDT AS UpdDT,
                     @sUUID AS VoidUUID,
                     vdssptc.VoidBy,
                     vdssptc.VoidDT,
                     'I' AS RecordState
                 FROM @vDataSet_SetPitTranCapital vdssptc
                 WHERE
                     vdssptc.RowID = 0
                     AND vdssptc.RecordState = 'I'
                 UNION ALL
                 SELECT
                     ptc.RowID,
                     vdssptc.PitTranRID,
                     vdssptc.SeqNo,
                     vdssptc.PitDate,
                     dbo.fnUTC8Now() AS CrtTimestamp,
                     vdssptc.RecType,
                     vdssptc.LeaveAction,
                     vdssptc.Amt,
                     vdssptc.AmtType,
                     vdssptc.IsAddCapital,
                     'T' AS RecStatus,
                     ptc.UUID,
                     vdssptc.UpdBy,
                     vdssptc.UpdDT,
                     @sUUID AS VoidUUID,
                     vdssptc.VoidBy,
                     vdssptc.VoidDT,
                     vdssptc.RecordState AS RecordState
                 FROM @vDataSet_SetPitTranCapital vdssptc
                 INNER JOIN dbo.PitTranCapital ptc
                     ON ptc.PitTranRID = vdssptc.PitTranRID
                        AND ptc.RowID = vdssptc.RowID
                 WHERE
                     vdssptc.RowID > 0
                     AND vdssptc.PitTranRID > 0
                     AND (vdssptc.RecordState = 'D')
             )
            INSERT INTO #sPitTranCapital
            (
                RowID,
                PitTranRID,
                SeqNo,
                PitDate,
                CrtTimestamp,
                RecType,
                LeaveAction,
                Amt,
                AmtType,
                IsAddCapital,
                RecStatus,
                UUID,
                UpdBy,
                UpdDT,
                VoidUUID,
                VoidBy,
                VoidDT,
                RecordState
            )
            SELECT
                cptc.RowID,
                cptc.PitTranRID,
                cptc.SeqNo,
                cptc.PitDate,
                cptc.CrtTimestamp,
                cptc.RecType,
                cptc.LeaveAction,
                cptc.Amt,
                cptc.AmtType,
                cptc.IsAddCapital,
                cptc.RecStatus,
                cptc.UUID,
                cptc.UpdBy,
                cptc.UpdDT,
                cptc.VoidUUID,
                cptc.VoidBy,
                cptc.VoidDT,
                cptc.RecordState
            FROM ctePitTranCapital cptc;


            SET @sXML_Capital = '';
            SELECT
                @sXML_Capital = (
                    SELECT
                        sptc2.RowID,
                        sptc2.PitTranRID,
                        sptc2.SeqNo,
                        sptc2.PitDate,
                        sptc2.CrtTimestamp,
                        sptc2.RecType,
                        sptc2.LeaveAction,
                        sptc2.Amt,
                        sptc2.AmtType,
                        sptc2.IsAddCapital,
                        sptc2.RecStatus,
                        sptc2.UUID,
                        sptc2.UpdBy,
                        sptc2.UpdDT,
                        sptc2.VoidUUID,
                        sptc2.VoidBy,
                        sptc2.VoidDT,
                        sptc2.RecordState
                    FROM #sPitTranCapital AS sptc2
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranCapital
                @pXML = @sXML_Capital,        -- xml
                @pMainCompNo = @pMainCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
			


			-- call spa.SetProgramCentreDtl SUM all captial at create PitTran
			-- added on 17/01/2020
			IF (@sIsNewSetPitTran  = 'Y' AND @pProgramCentreRID <> 0)
			BEGIN

			-- prepare #sProgramCentreDtl
			-- cte sum of capital
			--;WITH ctePitTranCapitalSum AS (
			--	SELECT 
			--	vdsspt.RowID AS PitTranRID,
			--	SUM(ptc.Amt) AS Amount
			--	FROM @vDataSet_SetPitTran vdsspt 
			--	INNER JOIN	dbo.PitTranCapital ptc
			--	ON ptc.PitTranRID = vdsspt.RowID
			--	WHERE 
			--	ptc.RecType ='CAPITAL'
			--	AND
			--	ptc.RecStatus = 'A'
			--	GROUP BY vdsspt.RowID
			--)
			INSERT INTO #sProgramCentreDtl
			(
			    RowID,
			    CrtTimestamp,
			    ProgramCentreRID,
			    UUID,
				RefTable, -- added on 20/01/2020
			    RefRID,
			    RefNo,
			    RecType,
			    TranType,
			    CurrCode,
			    Amount,
			    RecStatus,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
			SELECT
			0 AS RowID,
			@sUpdDT AS CrtTimestamp,
			@pProgramCentreRID AS ProgramCentreRID,
			@sUUID AS UUID,
			'PitTran' AS RefTable, -- added on 20/01/2020
			vdsspt.RowID AS RefRID,
			'' AS RefNo,
			'PIT' AS RecType,
			'' AS TranType,
			vdsspt.CurrCode,
			0 AS Amount,
			'A' AS RecStatus,
			vdsspt.UpdBy,
			@sUpdDT AS UpdDT,
			'I'
			FROM @vDataSet_SetPitTran vdsspt


			DECLARE @sJson NVARCHAR(MAX) = '';
			SELECT @sJson = 
			(	SELECT
				spcd.RowID,
				spcd.CrtTimestamp,
				spcd.ProgramCentreRID,
				spcd.UUID,
				spcd.RefTable, -- added on 20/01/2020
				spcd.RefRID,
				spcd.RefNo,
				spcd.RecType,
				spcd.TranType,
				spcd.CurrCode,
				spcd.Amount,
				spcd.RecStatus,
				spcd.UpdBy,
				spcd.UpdDT,
				spcd.RecordState
				FROM #sProgramCentreDtl spcd
				FOR JSON PATH, INCLUDE_NULL_VALUES)
			
			EXEC spa.SetProgramCentreDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
			                             @pJson = @sJson,                 -- nvarchar(max)
			                             @pMainCompNo = @pMainCompNo,             -- int
			                             @pIsReturnRID = 'N',           -- char(1)
			                             @pErrCode = @pErrCode OUTPUT, -- int
			                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;


			-- update dbo.ProgramCentre to recstatus : 'A'
			SET @sJson = ''
			SELECT @sJson = 
			(	SELECT
				pc.RowID,
                pc.CompNo,
                pc.CageCodeIn,
                pc.CrtTimestamp,
                pc.AgentCodeIn,
                pc.ProgramGroupRID,
                pc.ProgramRID,
                pc.RefNo,
                pc.CustType,
                pc.CustomerRID,
                pc.CustName,
                pc.NickName,
                pc.IDType,
                pc.IDNo,
                pc.CustRemark,
                'A' AS RecStatus,
                pc.CurrCode,
                pc.CapitalAmt,
                pc.StartDate,
                pc.EndDate,
                pc.ExpFreeAmt,
                pc.Remark,
                pc.UpdBy,
                pc.UpdDT,
				'U' AS RecordState
				FROM dbo.ProgramCentre pc
				WHERE RowID = @pProgramCentreRID
				FOR JSON PATH, INCLUDE_NULL_VALUES)
				

				EXEC spa.SetProgramCentre @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
				                          @pJson = @sJson,                 -- nvarchar(max)
				                          @pMainCompNo = @pMainCompNo,             -- int
				                          @pIsReturnRID = 'N',           -- char(1)
				                          @pErrCode = @pErrCode OUTPUT, -- int
				                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

			

			END
        END;-- end of if @sIsexec_Capital


		

        --SMSQue
		IF @sIsSendSMS = 'Y' BEGIN
        SELECT
            @sIsSetSMSQue = 'Y'
        FROM #sPitTranSMS
        WHERE
            RecStatus = 'A'
            AND (
                    CheckInSMS = 'Y'
                    OR CheckOutSMS = 'Y'
                    OR AddCapitalSMS = 'Y'
                    OR EditSMS = 'Y'
                );

		SELECT
            @sIsSetTRSMSQue = 'Y'
        FROM #sPitTranSMS
        WHERE
            RecStatus = 'A'
            AND (
                    CheckInSMS = 'Y'
                    OR AddCapitalSMS = 'Y'
                    OR EditSMS = 'Y'
                )
			AND CheckOutSMS = 'N';

        DECLARE @pIsSend CHAR(1);
        EXEC spq.GetSMSPitTranTripChecking
            @pRowID = @sPitTranRID,     -- bigint
            @pUUID = @sUUID,            -- varchar(30)
            @pIsSend = @pIsSend OUTPUT; -- char(1)

       

        SELECT
            @sIsSetTripSMSQue = 'Y'
        FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
        WHERE
            @sIsSetSMSQue = 'Y'
            AND @pIsSend = 'Y'
            AND (
                    wAgentIdentity = 'GAMBLERS'
                    OR wAgentIdentity = 'CREDIT_GAMBLERS'
                );

        SELECT
            @sIsSetMDTripSMSQue = 'Y'
        FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
        WHERE
            @sIsSetSMSQue = 'Y'
			AND @pIsSend = 'Y'
            AND (
                    wAgentIdentity = 'GAMBLERS'
                    OR wAgentIdentity = 'CREDIT_GAMBLERS'
                );


        DECLARE @sVarCompNo VARCHAR(10) = '';
        DECLARE @sRowID VARCHAR(30) = '';
        DECLARE @sVarUpdBy VARCHAR(30) = '';
		DECLARE @sUpdUsrID VARCHAR(30) = '';

        SELECT
            @sVarCompNo = CONVERT(VARCHAR(10), @sCompNo);
        SELECT
            @sRowID = CONVERT(VARCHAR(30), @sPitTranRID);
        SELECT
            @sVarUpdBy = CONVERT(VARCHAR(30), @sUpdBy);
		SELECT @sUpdUsrID = CONVERT(VARCHAR(30), mu.wUsrId) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @sUpdBy

		IF @sDataSetCapitalCount > 0 OR @sOrgPitTranStatus <> @sPitTranStatus OR (@sPitTranStatus = 'T' AND @sDataSetLeaveCount > 0) BEGIN
			IF (SELECT COUNT(1) FROM @vDataSet_SetPitTran AS vdsspt) > 1 BEGIN
				DECLARE @sRtnCodeLog1 INT,
				@sErrMessageLog1 NVARCHAR(4000);
				DECLARE @slogMsg NVARCHAR(2000);
				SET @slogMsg = 'Pit count > 0' + CAST(@pXML AS NVARCHAR(MAX));
				EXEC spa.WriteErrorLog 99, 99, 'DB', 'SETQUEPROCS', 'SetPit', @slogMsg, @sRtnCodeLog1 OUTPUT, @sErrMessageLog1 OUTPUT
			END
        --場面SMSQue
			IF @sIsSetSMSQue = 'Y'
			BEGIN
			    SET @sJsonSMSQueRequest
			        = N'{"pSMSType":"PITTRAN","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
			          + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
			          + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_SMSQue = (
			                           SELECT --TOP 1
			                               0 AS RowID,
			                               vdsspt.CompNo AS CompNo,
			                               'PITTRAN' AS SMSType,
			                               vdsspt.RowID AS ReferRID,
			                               @sUUID AS UUID,
			                               @sJsonSMSQueRequest AS JsonRequest,
			                               '' AS JsonContent,
			                               'O' AS RecStatus,
			                               GETDATE() AS CrtDT,
			                               vdsspt.UpdBy AS CrtBy,
			                               GETDATE() AS UpdDT,
			                               vdsspt.UpdBy AS UpdBy,
			                               '' AS Response,
			                               5 AS Priority,
			                               GETDATE() AS ActionDT
			                           FROM @vDataSet_SetPitTran vdsspt
									   LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = vdsspt.AgentCodeIn
									   WHERE mst.wValue IS NULL
			                           FOR XML RAW('Record'), ROOT('DataSet')
			                       );

				IF EXISTS
					(
						SELECT 1
						FROM #sPitTranSMS
						WHERE RecStatus = 'A'
							  AND
							  (
								  CheckInSMS = 'Y'
								  AND EditSMS = 'N'
							  )
					)
					BEGIN
						DECLARE @sJsonRelatedAgentSMSQueRequest NVARCHAR(4000), 
								@sXML_RelatedAgentSMSQue XML;

						SET @sJsonRelatedAgentSMSQueRequest
							= N'{"pSMSType":"PITTRAN_RELATED_AGENT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"' + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'
							  + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

						SET @sXML_RelatedAgentSMSQue =
						(
							SELECT --TOP 1
								0								AS RowID,
								vdsspt.CompNo					AS CompNo,
								'PITTRAN_RELATED_AGENT'			AS SMSType,
								vdsspt.RowID					AS ReferRID,
								@sUUID							AS UUID,
								@sJsonRelatedAgentSMSQueRequest AS JsonRequest,
								''								AS JsonContent,
								'O'								AS RecStatus,
								GETDATE()						AS CrtDT,
								vdsspt.UpdBy					AS CrtBy,
								GETDATE()						AS UpdDT,
								vdsspt.UpdBy					AS UpdBy,
								''								AS Response,
								5								AS Priority,
								GETDATE()						AS ActionDT
							FROM @vDataSet_SetPitTran         AS vdsspt
							LEFT JOIN Rollsmary.dbo.mSysTable AS mst
								ON mst.wItemCode IN ( 'PROPS_CHIP_ACCT', 'PROPS_CHIP_ACCT_SCMV3' )
								   AND mst.wValue = vdsspt.AgentCodeIn
							WHERE mst.wValue IS NULL
							FOR XML RAW('Record'), ROOT('DataSet')
						);

						EXEC spa.SetSMSQueProcs
							@pXML = @sXML_RelatedAgentSMSQue,
							@pActionType = 'I',
							@pMainCompNo = 99,
							@pTestMode = 0,
							@pIsReturnRID = 'N',
							@pNonceToken = '',
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT;
						IF @pErrCode > 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;
					END
			END;

			--客人場面入場加彩SMSQue
			IF @sIsSetTRSMSQue = 'Y'
			BEGIN
			    SET @sJsonTRSMSQueRequest
			        = N'{"pSMSType":"PITTRAN_TABLEROLL","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
			          + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
			          + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_TRSMSQue = (
			                           SELECT --TOP 1
			                               0 AS RowID,
			                               vdsspt.CompNo AS CompNo,
			                               'PITTRAN_TABLEROLL' AS SMSType,
			                               vdsspt.RowID AS ReferRID,
			                               @sUUID AS UUID,
			                               @sJsonTRSMSQueRequest AS JsonRequest,
			                               '' AS JsonContent,
			                               'O' AS RecStatus,
			                               GETDATE() AS CrtDT,
			                               vdsspt.UpdBy AS CrtBy,
			                               GETDATE() AS UpdDT,
			                               vdsspt.UpdBy AS UpdBy,
			                               '' AS Response,
			                               5 AS Priority,
			                               GETDATE() AS ActionDT
			                           FROM @vDataSet_SetPitTran vdsspt
									   LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = vdsspt.AgentCodeIn
									   WHERE mst.wValue IS NULL
			                           FOR XML RAW('Record'), ROOT('DataSet')
			                       );
			END;

			--Trip SMSQue
			IF @sIsSetTripSMSQue = 'Y'
			BEGIN
			    SET @sJsonTripSMSQueRequest
			        = N'{"pSMSType":"PITTRAN_TRIP","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID
			          + N',"pUUID":"' + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'
			          + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_TripSMSQue = (
			                               SELECT --TOP 1
			                                   0 AS RowID,
			                                   vdsspt.CompNo AS CompNo,
			                                   'PITTRAN_TRIP' AS SMSType,
			                                   vdsspt.RowID AS ReferRID,
			                                   @sUUID AS UUID,
			                                   @sJsonTripSMSQueRequest AS JsonRequest,
			                                   '' AS JsonContent,
			                                   'O' AS RecStatus,
			                                   GETDATE() AS CrtDT,
			                                   vdsspt.UpdBy AS CrtBy,
			                                   GETDATE() AS UpdDT,
			                                   vdsspt.UpdBy AS UpdBy,
			                                   '' AS Response,
			                                   5 AS Priority,
			                                   GETDATE() AS ActionDT
			                               FROM @vDataSet_SetPitTran vdsspt
										   LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = vdsspt.AgentCodeIn
										   WHERE mst.wValue IS NULL
			                               FOR XML RAW('Record'), ROOT('DataSet')
			                           );
			END;

			--MDTrip SMSQue
			IF @sIsSetMDTripSMSQue = 'Y'
			BEGIN
			    SET @sJsonTripSMSQueRequest
			        = N'{"pSMSType":"MD_TRIP","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
			          + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
			          + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_MDTripSMSQue = (
			                                 SELECT --TOP 1
			                                     0 AS RowID,
			                                     vdsspt.CompNo AS CompNo,
			                                     'MD_TRIP' AS SMSType,
			                                     vdsspt.RowID AS ReferRID,
			                                     @sUUID AS UUID,
			                                     @sJsonTripSMSQueRequest AS JsonRequest,
			                                     '' AS JsonContent,
			                                     'O' AS RecStatus,
			                                     GETDATE() AS CrtDT,
			                                     vdsspt.UpdBy AS CrtBy,
			                                     GETDATE() AS UpdDT,
			                                     vdsspt.UpdBy AS UpdBy,
			                                     '' AS Response,
			                                     5 AS Priority,
			                                     GETDATE() AS ActionDT
			                                 FROM @vDataSet_SetPitTran vdsspt
											 LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = vdsspt.AgentCodeIn
											 WHERE mst.wValue IS NULL
			                                 FOR XML RAW('Record'), ROOT('DataSet')
			                             );
			END;

			IF @sIsSetTRSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_TRSMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;

			IF @sIsSetSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_SMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;

			IF @sIsSetTripSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_TripSMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;

			IF @sIsSetMDTripSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_MDTripSMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;
		END
	
		IF EXISTS(SELECT 1 FROM #sPitTranSMS WHERE CheckOutSMS = 'Y')
		BEGIN
			EXEC 
				[RollsMary].[spa].[SetQueProcsSMSPitTran10MLoss] 
				@pRowID = @sPitTranRID, 
				@pUUID = @sUUID
		END
	END

        IF @sIsexec_Customer = 'Y'
        BEGIN
            IF @sExistCust = 'N'
            BEGIN
                SET @sXML_Customer = '';
                SELECT
                    @sXML_Customer = (
                        SELECT
                            sc.RowID,
                            sc.CustomerID,
                            sc.CustName,
                            sc.NickName,
                            sc.BirthDate,
                            sc.Nationality,
                            sc.PlaceOfBirth,
                            sc.Sex,
                            sc.Lang,
                            sc.SMSLang,
                            sc.IsOwner,
                            sc.Introducer,
                            sc.CustRemark,
                            sc.RecStatus,
                            sc.UpdBy,
                            sc.UpdDt
                        FROM #sCustomer sc
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );
			
                DECLARE @sActionType_Customer CHAR(1);
                SELECT
                    @sActionType_Customer = RecordState
                FROM #sCustomer;

                INSERT INTO @CustomerRowId
                (
                    RowID
                )
                EXEC spa.SetCustomer
                    @pXML = @sXML_Customer,               -- xml
                    @pActionType = @sActionType_Customer, --char
                    @pMainCompNo = @pMainCompNo,          -- int
                    @pTestMode = @pTestMode,              --int
                    @pNonceToken = '',                    -- varchar(64)
                    @pErrCode = @pErrCode OUTPUT,         -- int
                    @pErrMsg = @pErrMsg OUTPUT;           -- nvarchar(200)

                IF @pErrCode > 0
                BEGIN
                    RAISERROR(@pErrMsg, 16, 1);
                END;


                SELECT
                    @sCustomerRID = RowID
                FROM @CustomerRowId;

                UPDATE
                    vdsspc
                SET
                    vdsspc.CustomerRID = @sCustomerRID
                FROM @vDataSet_SetCustomer vdsspc;

                UPDATE
                    vdssptc
                SET
                    vdssptc.ReferRID = @sCustomerRID
                FROM @vDataSet_SetPitTranCust vdssptc
                WHERE
                    vdssptc.CustType = 'CUST'


                --CustomerID
                ;WITH cteCustomerID AS
                (
                    SELECT
                        0 AS RowID,
                        vdsspc.CustomerRID,
                        vdsspc.IDType,
                        vdsspc.IDNo,
                        '' AS IDNationality,
                        vdsspc.CustName AS IDName,
                        vdsspc.RecStatus,
                        vdsspc.UpdBy,
                        @sUpdDT AS UpdDT,
                        vdsspc.RecordState
                    FROM @vDataSet_SetCustomer vdsspc
                    WHERE
                        vdsspc.RowID = 0
                    UNION ALL
                    SELECT
                        vdsspc.RowID,
                        vdsspc.CustomerRID,
                        vdsspc.IDType,
                        vdsspc.IDNo,
                        '' AS IDNationality,
                        vdsspc.CustName AS IDName,
                        vdsspc.RecStatus,
                        vdsspc.UpdBy,
                        @sUpdDT AS UpdDT,
                        vdsspc.RecordState
                    FROM @vDataSet_SetCustomer vdsspc
                    INNER JOIN dbo.CustomerID cid
                        ON vdsspc.CustomerRID = cid.CustomerRID
                           AND vdsspc.RowID = cid.RowID
                    WHERE
                        vdsspc.RowID > 0
                )
                INSERT INTO #sCustomerID
                (
                    RowID,
                    CustomerRID,
                    CrtTimestamp,
                    IDType,
                    IDNo,
                    IDNationality,
                    IDName,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    RecordState
                )
                SELECT
                    cid.RowID,
                    cid.CustomerRID,
                    dbo.fnUTC8Now() AS CrtTimestamp,
                    cid.IDType,
                    cid.IDNo,
                    cid.IDNationality,
                    cid.IDName,
                    cid.RecStatus,
                    cid.UpdBy,
                    cid.UpdDT,
                    cid.RecordState
                FROM cteCustomerID cid;

                --CustomerPreference


                IF @sIsexec_Member = 'Y'
                BEGIN
                    INSERT INTO #sCustomerMemberClub
                    (
                        CustomerRID,
                        MemberClubCode,
                        MemberCodeID,
                        RecStatus,
                        UpdBy,
                        UpdDT,
                        RecordState
                    )
                    SELECT
                        @sCustomerRID AS CustomerRID,
                        vdsscmc.MemberClubCode,
                        vdsscmc.MemberCodeID,
                        vdsscmc.RecStatus AS RecStatus,
                        vdsscmc.UpdBy,
                        @sUpdDT  AS UpdDT,
                        vdsscmc.RecordState
                    FROM @vDataSet_SetCustomerMemberClub vdsscmc;
                END;
            END;

            --checking
            IF (
                   SELECT
                       COUNT(cr.CustomerRID)
                   FROM @vDataSet_SetCustomer vdsspc
                   INNER JOIN dbo.CustomerRelate cr
                       ON cr.CustomerRID = vdsspc.CustomerRID
                   WHERE
                       vdsspc.RowID = 0
               ) > 0
            BEGIN
                SET @pErrCode = 1;
                SET @pErrMsg = N'新增客人已有紀錄';
                RAISERROR(@pErrMsg, 11, 1);
            END

            --CustomerRelate
            ;WITH cteCustomerRelate AS
            (
                SELECT
                    vdsspc.CustomerRID,
                    vdsspc.AgentCodeIn,
                    vdsspc.RecStatus,
                    vdsspc.UpdBy,
                    @sUpdDT AS UpdDT,
                    'I' AS RecodState
                FROM @vDataSet_SetCustomer vdsspc
                WHERE
                    vdsspc.RowID = 0
                UNION ALL
                SELECT
                    cr.CustomerRID,
                    cr.AgentCodeIn,
                    vdsspc.RecStatus,
                    vdsspc.UpdBy,
                    @sUpdDT AS UpdDT,
                    'U' AS RecodState
                FROM @vDataSet_SetCustomer vdsspc
                INNER JOIN dbo.CustomerRelate cr
                    ON vdsspc.CustomerRID = cr.CustomerRID
                WHERE
                    vdsspc.RowID > 0
            )
            INSERT INTO #sCustomerRelate
            (
                CustomerRID,
                AgentCodeIn,
                RecStatus,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                ccr.CustomerRID,
                ccr.AgentCodeIn,
                ccr.RecStatus,
                ccr.UpdBy,
                ccr.UpdDT,
                ccr.RecodState
            FROM cteCustomerRelate ccr;


            UPDATE
                vdssp
            SET
                vdssp.RefRid = @sCustomerRID
            FROM @vDataSet_SetPreference vdssp
            WHERE
                vdssp.IsAgent = 'N'
                AND vdssp.RowID = 0
                AND vdssp.RefRid = 0;
        END;

		--CustomerExt
		IF @sIsexec_CustomerExt = 'Y' AND @sExistCust = 'N' --要check埋@sExistCust, 如@sExistCust = 'Y', 唔會call spa.setcustomer
		BEGIN

		;WITH cteCustomerExt AS 
		(
			SELECT 0 AS RowID ,
                   vdssc.CustomerRID ,
                   vdssce.ExtType ,
                   vdssce.ExtValue ,
                   vdssc.UpdBy ,
                   vdssc.UpdDT ,
                   vdssce.RecordState FROM @vDataSet_SetCustomerExt vdssce
				   INNER JOIN @vDataSet_SetCustomer vdssc ON 1 = 1
				   WHERE vdssce.RecordState = 'I'
		)

		INSERT INTO #sCustomerExt ( RowID ,
		                            CustomerRID ,
		                            ExtType ,
		                            ExtValue ,
		                            UpdBy ,
		                            UpdDT ,
		                            RecordState )
		SELECT cteCustomerExt.RowID ,
               cteCustomerExt.CustomerRID ,
               cteCustomerExt.ExtType ,
               cteCustomerExt.ExtValue ,
               cteCustomerExt.UpdBy ,
               cteCustomerExt.UpdDT ,
               cteCustomerExt.RecordState FROM cteCustomerExt

		END
        --Preference
        IF @sIsexec_Preference = 'Y'
        BEGIN
            DECLARE @sIsAgentPreference CHAR(1);
            SELECT
                @sIsAgentPreference = IsAgent
            FROM @vDataSet_SetPreference;

            WITH cteCustomerPreference AS
            (
                SELECT
                    0 AS RowID,
                    vdsspf.RefRid,
                    vdsspf.PreferenceCode,
                    vdsspf.PreferenceValue,
                    vdsspf.RecStatus,
                    vdsspf.CrtBy,
                    vdsspf.CrtDT,
                    vdsspf.UpdBy,
                    @sUpdDT AS UpdDt,
                    'I' AS RecordState
                FROM @vDataSet_SetPreference vdsspf
                WHERE
                    vdsspf.RecordState = 'I'
                    AND vdsspf.RowID = 0
                    AND vdsspf.IsAgent = 'N'
                UNION ALL
                SELECT
                    cp.RowID,
                    cp.CustomerRID,
                    vdsspf.PreferenceCode,
                    vdsspf.PreferenceValue,
                    vdsspf.RecStatus,
                    vdsspf.CrtBy,
                    vdsspf.CrtDT,
                    vdsspf.UpdBy,
                    @sUpdDT AS UpdDt,
                    'U' AS RecordState
                FROM @vDataSet_SetPreference vdsspf
                INNER JOIN dbo.CustomerPreference cp
                    ON vdsspf.RefRid = cp.CustomerRID
                    AND vdsspf.RowID = cp.RowID
                WHERE
                    vdsspf.RefRid > 0
                    AND (
                            vdsspf.RecordState = 'D'
                            OR vdsspf.RecordState = 'U'
                               AND vdsspf.IsAgent = 'N'
                        )
            )
            INSERT INTO #sCustomerPreference
            (
                RowID,
                CustomerRID,
                PreferenceCode,
                PreferenceValue,
                RecStatus,
                CrtBy,
                CrtDT,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                cCP.RowID,
                cCP.RefRid,
                cCP.PreferenceCode,
                cCP.PreferenceValue,
                cCP.RecStatus,
                cCP.CrtBy,
                cCP.CrtDT,
                cCP.UpdBy,
                cCP.UpdDt,
                cCP.RecordState
            FROM cteCustomerPreference cCP;
            WITH cteAgentPreference AS
            (
                SELECT
                    0 AS RowID,
                    'mAgent' AS wRefTable,
                    vdsspf.RefRid AS wRefRid,
                    vdsspf.PreferenceCode AS wPreferenceCd,
                    vdsspf.PreferenceValue AS wValue,
                    vdsspf.RecStatus AS wStatus,
                    vdsspf.CrtDT AS wCrtDt,
                    vdsspf.CrtBy AS wCrtBy,
                    @sUpdDT AS wUpdDT,
                    vdsspf.UpdBy AS wUpdBy,
                    'I' AS RecordState
                FROM @vDataSet_SetPreference vdsspf
                WHERE
                    vdsspf.RecordState = 'I'
                    AND vdsspf.RowID = 0
                    AND vdsspf.IsAgent = 'Y'
                UNION ALL
                SELECT
                    map.RowID,
                    'mAgent' AS wRefTable,
                    map.wRefRid AS wRefRid,
                    vdsspf.PreferenceCode AS wPreferenceCd,
                    vdsspf.PreferenceValue AS wValue,
                    vdsspf.RecStatus AS wStatus,
                    vdsspf.CrtDT AS wCrtDt,
                    vdsspf.CrtBy AS wCrtBy,
                    @sUpdDT AS wUpdDT,
                    vdsspf.UpdBy AS wUpdBy,
                    'U' AS RecordState
                FROM @vDataSet_SetPreference vdsspf
                INNER JOIN Rollsmary.dbo.mAgentPreference map
                    ON vdsspf.RefRid = map.wRefRid
                       AND map.RowID = vdsspf.RowID
                WHERE
                    vdsspf.RefRid > 0
                    AND (
                            vdsspf.RecordState = 'D'
                            OR vdsspf.RecordState = 'U'
                               AND vdsspf.IsAgent = 'Y'
                        )
            )
            INSERT INTO #sAgentPreference
            (
                RowID,
                wRefTable,
                wRefRid,
                wPreferenceCd,
                wValue,
                wStatus,
                wCrtDt,
                wCrtBy,
                wUpdDt,
                wUpdBy,
                RecordState
            )
            SELECT
                cap.RowID,
                cap.wRefTable,
                cap.wRefRid,
                cap.wPreferenceCd,
                cap.wValue,
                cap.wStatus,
                cap.wCrtDt,
                cap.wCrtBy,
                cap.wUpdDT,
                cap.wUpdBy,
                cap.RecordState
            FROM cteAgentPreference cap;
        END;


        SET @sXML_CustomerID = '';
        SELECT
            @sXML_CustomerID = (
                SELECT
                    scid.RowID,
                    scid.CustomerRID,
                    scid.CrtTimestamp,
                    scid.IDType,
                    scid.IDNo,
                    scid.IDNationality,
                    scid.IDName,
                    scid.RecStatus,
                    scid.UpdBy,
                    scid.UpdDT
                FROM #sCustomerID scid
                FOR XML RAW('Record'), ROOT('DataSet')
            );

        DECLARE @sActionType_CustomerID CHAR(1);
        SELECT
            @sActionType_CustomerID = RecordState
        FROM #sCustomerID;

        EXEC spa.SetCustomerID
            @pXML = @sXML_CustomerID,               -- xml
            @pActionType = @sActionType_CustomerID, -- char(1)
            @pMainCompNo = @pMainCompNo,            -- int
            @pTestMode = @pTestMode,                -- int
            @pIsReturnRID = 'N',                    -- char(1)
            @pNonceToken = '',                      -- varchar(64)
            @pErrCode = @pErrCode OUTPUT,           -- int
            @pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;


        SET @sXML_CustomerRelate = '';
        SELECT
            @sXML_CustomerRelate = (
                SELECT
                    scr.CustomerRID,
                    scr.AgentCodeIn,
                    scr.RecStatus,
                    scr.UpdBy,
                    scr.UpdDT,
                    scr.RecordState
                FROM #sCustomerRelate scr
                FOR XML RAW('Record'), ROOT('DataSet')
            );

        EXEC spa.SetCustomerRelate
            @pXML = @sXML_CustomerRelate, -- xml
            @pMainCompNo = @pMainCompNo,  -- int
            @pTestMode = @pTestMode,      --int
            @pNonceToken = '',            -- varchar(64)
            @pErrCode = @pErrCode OUTPUT, -- int
            @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF @sIsexec_Member = 'Y'
        BEGIN
            SET @sXML_CustomerMemberClub = '';
            SELECT
                @sXML_CustomerMemberClub = (
                        SELECT
                            scm.CustomerRID,
                            scm.MemberClubCode,
                            scm.MemberCodeID,
                            scm.RecStatus,
                            scm.UpdBy,
                            scm.UpdDT,
                            scm.RecordState
                        FROM #sCustomerMemberClub scm
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

            EXEC spa.SetCustomerMemberClub
                @pXML = @sXML_CustomerMemberClub, -- xml
                @pMainCompNo = @pMainCompNo,      -- int
                @pTestMode = @pTestMode,          --int
                @pNonceToken = '',                -- varchar(64)
                @pErrCode = @pErrCode OUTPUT,     -- int
                @pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

        END;


        IF @sIsexec_Cust = 'Y'
        BEGIN
            --pitTran
            ;WITH ctePitTranCust AS
             (
                 SELECT
                     0 AS RowID,
                     CASE
                         WHEN vdssptc.PitTranRID = 0 THEN
                             @sPitTranRID
                         ELSE
                             vdssptc.PitTranRID
                     END AS PitTranRID,
                     vdssptc.CustType,
                     vdssptc.ReferRID,
                     vdssptc.CustName,
                     vdssptc.NickName,
					 CASE WHEN vdssptc.CustType = 'WALKIN' THEN vdssptc.CustRemark ELSE '' END AS CustRemark,
                     vdssptc.UpdBy,
                     @sUpdDT AS UpdDT,
                     'I' AS RecordState
                 FROM @vDataSet_SetPitTranCust vdssptc
                 WHERE
                     vdssptc.RowID = 0
                     AND vdssptc.RecordState = 'I'
                 UNION ALL
                 SELECT
                     ptc.RowID,
                     ptc.PitTranRID,
                     vdssptc.CustType,
                     vdssptc.ReferRID,
                     vdssptc.CustName,
                     vdssptc.NickName,
					 vdssptc.CustRemark,
                     vdssptc.UpdBy,
                     @sUpdDT AS UpdDT,
                     'U' AS RecordState
                 FROM @vDataSet_SetPitTranCust vdssptc
                 INNER JOIN dbo.PitTranCust ptc
                     ON ptc.PitTranRID = vdssptc.PitTranRID
                        AND ptc.RowID = vdssptc.RowID
                 WHERE
                     vdssptc.PitTranRID > 0
                     AND vdssptc.RecordState = 'U'
             )
            INSERT INTO #sPitTranCust
            (
                RowID,
                PitTranRID,
                CustType,
                ReferRID,
                CustName,
                NickName,
                CustRemark,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                cptc.RowID,
                cptc.PitTranRID,
                cptc.CustType,
                cptc.ReferRID,
                cptc.CustName,
                cptc.NickName,
				cptc.CustRemark,
                cptc.UpdBy,
                cptc.UpdDT,
                cptc.RecordState
            FROM ctePitTranCust cptc;

            SET @sXML_Cust = '';
            SELECT
                @sXML_Cust = (
                    SELECT
                        sptc.RowID,
                        sptc.PitTranRID,
                        sptc.CustType,
                        sptc.ReferRID,
                        sptc.CustName,
                        sptc.NickName,
						sptc.CustRemark,
                        sptc.UpdBy,
                        sptc.UpdDT,
                        sptc.RecordState
                    FROM #sPitTranCust sptc
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranCust
                @pXML = @sXML_Cust,           -- xml
                @pMainCompNo = @pMainCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        --Customer/Agent Preference
        IF @sIsexec_Preference = 'Y'
        BEGIN

            SET @sXML_CustomerPreference = '';
            SELECT
                @sXML_CustomerPreference = (
                        SELECT
                            scp.RowID,
                            scp.CustomerRID,
                            scp.PreferenceCode,
                            scp.PreferenceValue,
                            scp.RecStatus,
                            scp.CrtBy,
                            scp.CrtDT,
                            scp.UpdBy,
                            scp.UpdDT,
                            scp.RecordState
                        FROM #sCustomerPreference scp
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

            EXEC spa.SetCustomerPreference
                @pXML = @sXML_CustomerPreference, -- xml
                @pMainCompNo = @pMainCompNo,      -- int
                @pTestMode = @pTestMode,          --int
                @pIsReturnRID = 'N',              -- char(1)
                @pNonceToken = '',                -- varchar(64)
                @pErrCode = @pErrCode OUTPUT,     -- int
                @pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

            SET @sXML_AgentPreference = '';
            SELECT
                @sXML_AgentPreference = (
                        SELECT
                            sap.RowID,
                            sap.wRefTable,
                            sap.wRefRid,
                            sap.wPreferenceCd,
                            sap.wValue,
                            sap.wStatus,
                            sap.wCrtDt,
                            sap.wCrtBy,
                            sap.wUpdDt,
                            sap.wUpdBy,
                            sap.RecordState
                        FROM #sAgentPreference sap
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

            EXEC Rollsmary.spa.SetAgentPreference
                @pXML = @sXML_AgentPreference, -- xml
                @pMainCompNo = @pMainCompNo,   -- int
                @pTestMode = @pTestMode,       --int
                @pNonceToken = '',             -- varchar(64)
                @pReturnResultSet = 'N',       -- CHAR(1)
                @pErrCode = @pErrCode OUTPUT,  -- int
                @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

		IF @sIsexec_CustomerExt = 'Y' AND @sExistCust = 'N' BEGIN
		SET @sXML_CustomerExt = '';
		 SELECT
                @sXML_CustomerExt = (
                        SELECT
                            sce.RowID ,
                            sce.CustomerRID ,
                            sce.ExtType ,
                            sce.ExtValue ,
                            sce.UpdBy ,
                            sce.UpdDT ,
                            sce.RecordState
                        FROM #sCustomerExt sce
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

				EXEC spa.SetCustomerExt @pXML = @sXML_CustomerExt ,                 -- xml
										@pMainCompNo = @pMainCompNo,   -- int
										@pTestMode = @pTestMode,       --int
										@pNonceToken = '',             -- varchar(64)
				                        @pErrCode = @pErrCode OUTPUT , -- int
				                        @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
				
		END

		DECLARE @sAuthName NVARCHAR(150),
		@sCustName NVARCHAR(150)
		;WITH cteCustName AS (
		SELECT
		sptc.CustName
		FROM #sPitTranCust sptc
		INNER JOIN @vDataSet_SetPitTran vdsspt ON vdsspt.RowID = @sPitTranRID
		WHERE  vdsspt.AgentType = 'GAMBLERS' AND sptc.CustType IN ('OWNER','BOSS')
		UNION
		SELECT
		sptc.CustName
		FROM #sPitTranCust sptc
		INNER JOIN @vDataSet_SetPitTran vdsspt ON vdsspt.RowID = @sPitTranRID
		WHERE vdsspt.AgentType = 'AGENT' AND sptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
		)

		SELECT @sCustName = STUFF(
		(SELECT 
		spc.CustName + N'、 '
		FROM cteCustName spc  
		FOR XML PATH (''))
		, 1, 0, '')  
		SELECT @sCustName =  LEFT(@sCustName, LEN(@sCustName)-1)

		SELECT @sAuthName = STUFF(
		(SELECT 
		spc.CustName + N'、 '
		FROM #sPitTranCust spc 
		WHERE spc.CustType = 'AUTH'  
		FOR XML PATH (''))
		, 1, 0, '')  
		SELECT @sAuthName =  LEFT(@sAuthName, LEN(@sAuthName)-1)


		
		IF @sEnablePitLog = 'Y' BEGIN

		


		


		-- 拎本金
		;WITH cteCapitalRemark AS (
			SELECT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '') AS CapitalDisplay
		
		FROM dbo.PitTranCapital ptc
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.PitTranRID = @sPitTranRID
			AND ptc.RecStatus = 'A' AND ptc.RecType = 'CAPITAL'
		
		)
		INSERT INTO #sPitCapital
		(
			PitTranRID,
			CapitalAmt, -- added on 18/02/2020
			CapitalDisplay
		)
		SELECT 
			clr.PitTranRID,
			SUM(clr.Amt) AS CapitalAmt,  -- added on 18/02/2020
			STRING_AGG(clr.CapitalDisplay, N' + ' ) AS CapitalDisplay
		FROM cteCapitalRemark clr
		GROUP BY clr.PitTranRID

		
			
		;WITH cteLeaveRemark AS (
		SELECT
			ptc.PitTranRID,
			ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
			ptc.PitTranRID = @sPitTranRID
			AND ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'

		)

		INSERT INTO #sPitLeave
		(
			PitTranRID,
			LeaveDisplay
		)
		SELECT 
			clr.PitTranRID,
			STRING_AGG(clr.AmtDisplay, N' + ' ) AS LeaveDisplay

		FROM cteLeaveRemark clr
		GROUP BY clr.PitTranRID


	   --寫log
	   --如果新增客人, @sOrgPitTranLog = @sNewPitTranLog, 如果更新客人,  @sOrgPitTranLog = @sNewPitTranLog, 再Upadate返@sNewPitTranLog
	   IF @sIsPitTranNewRowID = 'Y' BEGIN
	   INSERT INTO @sOrgPitTranLog
	   (   RowID,
		   PitTranRID,
		   CompNo,
		   CageCodeIn,
		   AgentCodeIn,
		   UUID,
		   PitAuthType,
		   AgentType,
		   TableRID,
		   SeatType,
		   SeatID,
		   SeatStatus,
		   CapitalRemark,
		   LeaveRemark,
		   CurrCode,
		   WinLoss,
		   RollingAmt,
		   TableAmt,
		   TmpTableAmt,
		   TableUpAmt,
		   AuthName,
		   CustName,
		   FromFollowBy,
		   ToFollowBy,
		   OperateType,
		   Remark,
		   SMSRemark,
		   FollowBy,
		   UpdBy,
		   UpdDT,
		   StartDT,
		   EndDT,
		   PitStatus,
		   CustNickName,
		   CapitalAmt, -- added on 18/02/2020
		   ChangeSeatType -- added on 18/02/2020
	   )
	   SELECT 
		   0,
		   @sPitTranRID,
		   vdsspt.CompNo,
		   vdsspt.CageCodeIn,
		   vdsspt.AgentCodeIn,
		   sptsms.UUID,
		   vdsspt.PitAuthType,
		   vdsspt.AgentType,
		   spts.TableRID,
		   spts.SeatType,
		   spts.SeatID,
		   spts.RecStatus,
		   ISNULL(spc.CapitalDisplay, '')  AS CapitalDisplay,
	       ISNULL(spl.LeaveDisplay , '') AS LeaveRemark,
		   --ISNULL('NEW' + RIGHT(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display,
		   --CASE WHEN (LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display) - 1) > 0 THEN LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display) - 1 ELSE 0 END), '') ,
		   --ISNULL('NEW' + RIGHT(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display + spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display, 
		   --CASE WHEN (LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display +  spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display) - 1) > 0 THEN LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display +  spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display) - 1 ELSE 0 END), '') ,
		   vdsspt.CurrCode,
		   ISNULL(sptr.WinLoss,0) AS WinLoss,
		   ISNULL(sptr.Rolling,0) AS Rolling,
		   ISNULL(sptr.TableAmt,0) AS TableAmt,
		   ISNULL(sptr.TmpTableAmt,0) AS TmpTableAmt,
		   spts.TableUpAmt,
		   ISNULL(@sAuthName, ''),
		   ISNULL(@sCustName,''),
		   0,
		   0,
		   vdsspt.OperateType,
		   vdsspt.Remark,
		   vdsspt.SMSRemark,
		   spts.FollowBy,
		   vdsspt.UpdBy,
		   vdsspt.UpdDT,
		   vdsspt.CheckInDT,
		   CASE WHEN vdsspt.CheckOutDT IN ('1900-01-01 00:00:00.0000000', '0001-01-01 00:00:00.0000000') THEN NULL ELSE vdsspt.CheckOutDT end,
		   vdsspt.RecStatus,
		   sptc.NickName AS CustNickName,
		   spc.CapitalAmt, -- added on 18/02/2020
		   NULL AS ChangeSeatType -- added on 18/02/2020

		   FROM @vDataSet_SetPitTran vdsspt
		   INNER JOIN #sPitTranSMS sptsms ON sptsms.PitTranRID = vdsspt.RowID AND sptsms.RecStatus = 'A'
		   INNER JOIN #sPitTranSeat spts ON spts.PitTranRID = vdsspt.RowID AND spts.RecStatus = 'A'
		   LEFT JOIN #sPitTranRoll sptr ON sptr.PitTranRID = vdsspt.RowID AND sptr.RecStatus = 'A'
		   LEFT JOIN #sPitCapital spc ON spc.PitTranRID = vdsspt.RowID 
		   LEFT JOIN #sPitLeave spl ON spl.PitTranRID = vdsspt.RowID 
		   LEFT JOIN #sPitTranCust sptc -- added on 10/02/2020
				ON sptc.PitTranRID = vdsspt.RowID AND sptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
		   
	   END 


	   INSERT INTO @sNewPitTranLog
	   (   RowID,   
		   PitTranRID,
		   CompNo,
		   CageCodeIn,
		   AgentCodeIn,
		   UUID,
		   PitAuthType,
		   AgentType,
		   TableRID,
		   SeatType,
		   SeatID,
		   SeatStatus,
		   CapitalRemark,
		   LeaveRemark,
		   CurrCode,
		   WinLoss,
		   RollingAmt,
		   TableAmt,
		   TmpTableAmt,
		   TableUpAmt,
		   AuthName,
		   CustName,
		   FromFollowBy,
		   ToFollowBy,
		   OperateType,
		   Remark,
		   SMSRemark,
		   FollowBy,
		   UpdBy,
		   UpdDT,
		   StartDT,
		   EndDT,
		   PitStatus,
		   CustNickName,
		   CapitalAmt, -- added on 18/02/2020
		   ChangeSeatType -- added on 18/02/2020
	   )
	   SELECT          RowID,
					   PitTranRID,
					   CompNo,
					   CageCodeIn,
					   AgentCodeIn,
					   UUID,
					   PitAuthType,
					   AgentType,
					   TableRID,
					   SeatType,
					   SeatID,
		               SeatStatus,
					   CapitalRemark,
					   LeaveRemark,
					   CurrCode,
					   WinLoss,
					   RollingAmt,
					   TableAmt,
					   TmpTableAmt,
					   TableUpAmt,
					   AuthName,
					   CustName,
		               FromFollowBy,
		               ToFollowBy,
					   OperateType,
					   Remark,
					   SMSRemark,
					   FollowBy,
					   UpdBy,
					   UpdDT,
					   StartDT,
					   EndDT,
					   PitStatus,
					   CustNickName,
					   CapitalAmt, -- added on 18/02/2020
					   ChangeSeatType -- added on 18/02/2020
					   FROM @sOrgPitTranLog

	   IF @sIsPitTranNewRowID = 'N' BEGIN
	   UPDATE snptrl SET 
	   snptrl.UUID = sptsms.UUID,
	   snptrl.TableRID = ISNULL(spts.TableRID, snptrl.TableRID),
	   snptrl.SeatType = ISNULL(spts.SeatType, snptrl.SeatType),
	   snptrl.SeatID =  ISNULL(spts.SeatID, snptrl.SeatID),
	   snptrl.SeatStatus = ISNULL(spts.RecStatus, snptrl.SeatStatus),
	   --snptrl.CapitalRemark = CASE WHEN spc.PitTranRID IS NOT NULL THEN (snptrl.CapitalRemark + spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display) ELSE snptrl.CapitalRemark END,
	   --snptrl.LeaveRemark = CASE WHEN spc.PitTranRID IS NOT NULL THEN (snptrl.LeaveRemark + spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display + spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display) ELSE snptrl.LeaveRemark END,
	   snptrl.CapitalRemark = ISNULL(spc.CapitalDisplay , ''),
	   snptrl.LeaveRemark = ISNULL(spl.LeaveDisplay, ''),
	   snptrl.WinLoss = ISNULL(sptr.WinLoss, snptrl.WinLoss),
	   snptrl.RollingAmt =ISNULL(sptr.Rolling, snptrl.RollingAmt),
	   snptrl.TableAmt = ISNULL(sptr.TableAmt, snptrl.TableAmt),
	   snptrl.TmpTableAmt = ISNULL(sptr.TmpTableAmt, snptrl.TmpTableAmt),
	   snptrl.TableUpAmt =ISNULL(spts.TableUpAmt, snptrl.TableUpAmt),
	   snptrl.FollowBy = ISNULL(spts.FollowBy, snptrl.FollowBy),
	   snptrl.UpdBy = vdsspt.UpdBy,
	   snptrl.UpdDT = vdsspt.UpdDT,
	   snptrl.StartDT = vdsspt.CheckInDT,
	   snptrl.EndDT =  CASE WHEN vdsspt.CheckOutDT IN ('1900-01-01 00:00:00.0000000', '0001-01-01 00:00:00.0000000') THEN NULL ELSE vdsspt.CheckOutDT end,
	   snptrl.PitStatus = vdsspt.RecStatus,
	   snptrl.CustNickName = ISNULL(sptc.NickName, snptrl.CustNickName),
	   snptrl.CapitalAmt = ISNULL(spc.CapitalAmt, snptrl.CapitalAmt), -- added on 18/02/2020
	   snptrl.ChangeSeatType = CASE WHEN @sIsexec_Seat = 'Y' THEN '' ELSE snptrl.ChangeSeatType END  -- added on 18/02/2020

	   FROM @sNewPitTranLog snptrl
	   INNER JOIN @vDataSet_SetPitTran vdsspt ON vdsspt.RowID = snptrl.PitTranRID
	   INNER JOIN #sPitTranSMS sptsms ON sptsms.PitTranRID = vdsspt.RowID AND sptsms.RecStatus = 'A'
	   LEFT JOIN #sPitTranSeat spts ON spts.PitTranRID = vdsspt.RowID AND spts.RecStatus = 'A'
	   LEFT JOIN #sPitCapital spc ON spc.PitTranRID = vdsspt.RowID
	   LEFT JOIN #sPitLeave spl ON spc.PitTranRID = vdsspt.RowID
	   LEFT JOIN #sPitTranRoll sptr ON sptr.PitTranRID = vdsspt.RowID AND sptr.RecStatus = 'A'   
	   LEFT JOIN #sPitTranCust sptc -- added on 10/02/2020
			ON sptc.PitTranRID = vdsspt.RowID AND sptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
	   
	   END

	  



	 
	   SET @sOrgXMLStr = (SELECT tempXML.RowID,
										  tempXML.PitTranRID,
										  tempXML.CompNo,
										  tempXML.CageCodeIn,
										  tempXML.AgentCodeIn,
										  tempXML.UUID,
										  tempXML.PitAuthType,
										  tempXML.AgentType,
										  tempXML.TableRID,
										  tempXML.SeatType,
										  tempXML.SeatID,
									      tempXML.SeatStatus,
										  tempXML.CapitalRemark,
										  tempXML.LeaveRemark,
										  tempXML.CurrCode,
										  tempXML.WinLoss,
										  tempXML.RollingAmt,
										  tempXML.TableAmt,
										  tempXML.TmpTableAmt,
										  tempXML.TableUpAmt,
										  tempXML.AuthName,
										  tempXML.CustName,
									      tempXML.FromFollowBy,
										  tempXML.ToFollowBy,
										  tempXML.OperateType,
										  tempXML.Remark,
										  tempXML.SMSRemark,
										  tempXML.FollowBy,
										  tempXML.UpdBy,
										  tempXML.UpdDT,
										  tempXML.StartDT,
										  tempXML.EndDT,
										  tempXML.PitStatus,
										  tempXML.CustNickName,
										  tempXML.CapitalAmt, -- added on 18/02/2020
										  tempXML.ChangeSeatType -- added on 18/02/2020
										  FROM @sOrgPitTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet'));   

	   SET @sLogXMLStr = (SELECT tempXML.RowID,
									      tempXML.PitTranRID,
										  tempXML.CompNo,
										  tempXML.CageCodeIn,
										  tempXML.AgentCodeIn,
										  tempXML.UUID,
										  tempXML.PitAuthType,
										  tempXML.AgentType,
										  tempXML.TableRID,
										  tempXML.SeatType,
										  tempXML.SeatID,
										  tempXML.SeatStatus,
										  tempXML.CapitalRemark,
										  tempXML.LeaveRemark,
										  tempXML.CurrCode,
										  tempXML.WinLoss,
										  tempXML.RollingAmt,
										  tempXML.TableAmt,
										  tempXML.TmpTableAmt,
										  tempXML.TableUpAmt,
										  tempXML.AuthName,
										  tempXML.CustName,
										  tempXML.FromFollowBy,
										  tempXML.ToFollowBy,
										  tempXML.OperateType,
										  tempXML.Remark,
										  tempXML.SMSRemark,
										  tempXML.FollowBy,
										  tempXML.UpdBy,
										  tempXML.UpdDT,
										  tempXML.StartDT,
										  tempXML.EndDT,
										  tempXML.PitStatus,
										  tempXML.CustNickName,
										  tempXML.CapitalAmt, -- added on 18/02/2020
										  tempXML.ChangeSeatType -- added on 18/02/2020
										  FROM @sNewPitTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet'));   

	   EXEC spa.ProcessPitTranLog @pXML = @sLogXMLStr,      -- xml
								  @pOldXML = @sOrgXMLStr,   -- xml
								  @pActionType = 'I', -- char(1)
								  @pMainCompNo = @pMainCompNo,  -- int
								  @pNonceToken = NULL, -- varchar(64)
								  @pRtnRowID = 0,    -- bigint
								  @pErrCode = @pErrCode OUTPUT , -- int
				@pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
		 RAISERROR (@pErrMsg, 16, 1);
		END


		SELECT * FROM  @sNewPitTranLog

		SELECT * FROM @sOrgPitTranLog

	END


	--2019-03-31 PitTran加上行程Rollsmary.dbo.eTripDtl綁定（調用SetProcessTripActionFlow ）
	--有參考原本的參考 原本的spa.SetWinLoss_PLACE Line 1299
	-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
	-- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
	--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
	--BEGIN


		IF NOT EXISTS (SELECT 1
								FROM RollsMary.dbo.eTrip AS et
								WHERE et.wAgentCodeIn = @sAgentCodeIn
									AND @sCheckInDT BETWEEN et.wStartDateTime AND et.wEndDateTime
							) AND EXISTS (SELECT 1 FROM #sPitTran WHERE RecordState = 'I')
		BEGIN
			--update wEndDateTime  eTrip
			DECLARE @sTripXML NVARCHAR(MAX),
					@pFlowGuid UNIQUEIDENTIFIER = NEWID();

			SET @sTripXML = (   SELECT TOP 1
								et.RowID,
								et.wAgentCodeIn,
								et.wTripTitle,
								et.wLocationGrp,
								et.wStartDateTime,
								DATEADD(HOUR, 24, et.wEndDateTime) AS wEndDateTime,
								et.wType,
								et.wTripType,
								et.wRemark,
								et.wStatus,
								et.wCreateDateTime,
								et.wCreateBy,
								@sUpdBy AS wUpdBy,
								@sUpdDt AS wUpdDt,
								'U' AS RecordState
							FROM RollsMary.dbo.eTrip AS et
							WHERE et.wAgentCodeIn = @sAgentCodeIn
									AND @sCheckInDT BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime)
									AND et.wStatus <> 'T'
							FOR XML RAW('Record'), ROOT('DataSet')
							);

			EXEC RollsMary.spa.SetTrip
				@pXML = @sTripXML,		   -- xml
				@pMainCompNo = @pMainCompNo,  -- int
				@pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
				@pTestMode = 0,			   -- int
				@pNonceToken = '',		   -- varchar(64)
				@pReturnResultSet = 'N',	   -- char(1)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
				  RAISERROR (@pErrMsg, 16, 1);
				END
		END;


	  DECLARE @sTripDtlXMLStr NVARCHAR(MAX) -- 
	  SELECT @sTripDtlXMLStr = ( SELECT spt.AgentCodeIn AS wAgentCodeIn,'PitTran' AS wTableName, ptr.PitTranRowId AS wTableRid,'MARY' AS wFromType,  
								spt.CheckInDT AS wStartDateTime,  
								spt.CheckOutDT AS wEndDateTime, 
									'A' AS wStatus, spt.RecordState,
								spt.UpdBy AS wUpdBy, spt.UpdDT AS wUpdDt,  'SUNERP.spa.SetPit' AS wCreateSrc, spt.CompNo AS wCompNo
								FROM #sPitTran AS spt
								LEFT JOIN @PitTranRowId ptr ON 1=1
						FOR XML RAW('Record'),ROOT('DataSet'))

	  EXEC [RollsMary].[spa].[SetProcessTripActionFlow] @sTripDtlXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

	  IF ISNULL(@pErrMsg,'') <> ''
	  BEGIN
		 RAISERROR(@pErrMsg, 11, 1);
	  END

	  
	  --SUNFACE
	  DECLARE @sIsCallSunFace CHAR(1) = 'N'
	  SELECT @sIsCallSunFace = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_SunFace'

	  IF  @sIsCallSunFace = 'Y' BEGIN
	  DECLARE @sSyncUrl	AS nvarchar(3000)
	  SELECT @sSyncUrl = ItemValue FROM dbo.SysTable WHERE ItemCode = 'SunFace_API_URL'
	   DECLARE @sSunFaceDataStr AS nvarchar(max) = ''
	  --PitTran同Customer都係做insert record先call SUNFACE
	  IF @sIsPitTranNewRowID = 'Y' AND @sIsCustomerNewRowID = 'Y' BEGIN
	
	 
	  DECLARE @sSunFaceCustomer VARCHAR(100) = @sSyncUrl + '/api/v1/pitpad/customers'
	 


	  DECLARE @sSunFaceAccountJSONdata NVARCHAR(MAX) =
          (
          SELECT  
		  'rollsmary' AS relate_system,
		  @sAgentCodeIn AS relate_system_id, 
		  'A' AS relate_system_status,
		  a.wCName AS name,
		  a.wAgentCode_Display AS display_name, 
		  a.wAgentCode AS name2,
		  @sNow AS createDatetime
		  FROM RollsMary.dbo.mAgent a
		  WHERE  a.wAgentCodeIn= @sAgentCodeIn
		  AND wStatus='A'AND wType = 'AGENT'
		  FOR JSON AUTO, INCLUDE_NULL_VALUES,  WITHOUT_ARRAY_WRAPPER 
          );  

	 DECLARE @sSunFaceCustomerJsondata NVARCHAR(MAX) = 
	      (
          SELECT  
		  'CUST' AS type,
		  'rollsmary' AS relate_system,
		  CustomerRID AS relate_system_id, 
		  'A' AS relate_system_status,
		  CustName AS name_c,
		  CustName AS name_e, 
		  NickName AS nickname,
		  CONVERT(varchar(23), @sNow, 121) AS createDatetime
		  FROM @vDataSet_SetCustomer
		  FOR JSON AUTO, INCLUDE_NULL_VALUES,  WITHOUT_ARRAY_WRAPPER 
          );
	
	SET @sSunFaceDataStr = N'{"account":' + @sSunFaceAccountJSONdata + N', "customer":' + @sSunFaceCustomerJsondata +N',"create_by":"' + @sUpdUsrID + N'"}'

	


	  --IF @sSunFaceDataStr <> '' BEGIN
	  --EXEC RollsMary.spa.WriteApiLog @pCompNo = @pMainCompNo,                       -- int
	  --                               @pApiName = 'SunFaceCustomer',                     -- varchar(50)
	  --                               @pQueryStr = @sSunFaceCustomer ,                   -- nvarchar(max)
	  --                               @pPostData = @sSunFaceDataStr,                   -- nvarchar(max)
	  --                               @pTranType = 'O',                    -- varchar(1)
	  --                               @pSrc = @sInputType,                         -- varchar(10)
	  --                               @pResponse = N'',                   -- nvarchar(max)
	  --                               @pFailCnt = 0,                      -- int
	  --                               @pReferRID = @sPitTranRID,                     -- bigint
	  --                               @pStatus = 'O',                      -- varchar(1)
	  --                               @pActionDt = NULL, -- datetime2(7)
	  --                               @pType = 'SYNC',                        -- varchar(10)
	  --                               @pRtnCode = @pRtnCode OUTPUT,       -- int
			--						 @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
		 --  IF @pErrCode > 0
			--BEGIN
			--	RAISERROR(@pErrMsg, 16, 1);
			--END;
		 --END
	  END
	   --SUNFACE Create pit tran record with customer(optional)
	   IF @sIsPitTranNewRowID = 'Y' BEGIN
	 
	   SELECT @sSunFaceCustomer  = @sSyncUrl + '/api/v1/pitpad/pit_tran'
	  

	  DECLARE @sSunFacePitTranCustomerJSONdata NVARCHAR(MAX) =
          (
          SELECT  
		  ReferRID AS relate_system_id,
		  'rollsmary' AS relate_system, 
		  CASE 
		  WHEN CustType IN ('AUTH','OWNER','BOSS')
		  THEN 'AUTH' ELSE 'CUST' END AS type		
		  FROM @vDataSet_SetPitTranCust 
		  WHERE RecordState = 'I' AND CustType NOT IN ('TELBCUST', 'WALKIN')
		  FOR JSON AUTO, INCLUDE_NULL_VALUES
          );  

	
	
	SET @sSunFaceDataStr = N'{"pit_tran_id":' + @sRowID + N', "rollsmary_compno":' + @sVarCompNo + N', "relate_system_account": "Rollsmary"' + N', "relate_system_account_id":' + @sAgentCodeIn +N',"customers":' + @sSunFacePitTranCustomerJSONdata + N', "create_by":"' + @sUpdUsrID +N'"}'


	  --IF @sSunFaceDataStr <> '' BEGIN
	  --EXEC RollsMary.spa.WriteApiLog @pCompNo = @pMainCompNo,                       -- int
	  --                               @pApiName = 'SunFacePit_tran',                     -- varchar(50)
	  --                               @pQueryStr = @sSunFaceCustomer ,                   -- nvarchar(max)
	  --                               @pPostData = @sSunFaceDataStr,                   -- nvarchar(max)
	  --                               @pTranType = 'O',                    -- varchar(1)
	  --                               @pSrc = @sInputType,                         -- varchar(10)
	  --                               @pResponse = N'',                   -- nvarchar(max)
	  --                               @pFailCnt = 0,                      -- int
	  --                               @pReferRID = @sPitTranRID,                     -- bigint
	  --                               @pStatus = 'O',                      -- varchar(1)
	  --                               @pActionDt = NULL, -- datetime2(7)
	  --                               @pType = 'SYNC',                        -- varchar(10)
	  --                               @pRtnCode = @pRtnCode OUTPUT,       -- int
			--						 @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
		 --  IF @pErrCode > 0
			--BEGIN
			--	RAISERROR(@pErrMsg, 16, 1);
			--END;
		 --END
	   END
	   END
	   --黑名單
	   IF @pIsBlackList = 'Y' BEGIN

	   	  DECLARE @sBlackListBaseJSONdata NVARCHAR(MAX) =
          (
          SELECT  
		  @pTestMode AS TestMode,
		  '' AS NonceToken
		  FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER 
          );  
		 
		  DECLARE @sBlackListJSONdata NVARCHAR(MAX) =
          (
          SELECT  
		  @sCompNo AS CompNo,
		  @sCageCodeIn AS CageCodeIn,
		  @sAgentCodeIn AS AgentCodeIn,
		  'PitTranCust' AS CustFromDB,
		  ptc.RowID AS CustomerRID,
		  'PIT' As LogTransferType,
		 'CHECKIN' AS LogTranType,
		 '' AS LogFinancialTranType,
		 'CHECKIN' AS LogActionType,
		  @sUUID AS UUID,
		  @sPitTranRID AS TranNo,
		  @pAuthBy AS AuthBy,
		  @sUpdBy AS UpdBy
		  FROM dbo.PitTranCust ptc WHERE ptc.PitTranRID = @sPitTranRID
		  FOR JSON PATH, INCLUDE_NULL_VALUES
          );  

		  IF ISNULL(@pAuthBy, 0) = 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'需要經手人確認';
			RAISERROR(@pErrMsg, 11, 1);
		END;


	   EXEC spa.SetProcessBlackListTranLog @pBaseJson = @sBlackListBaseJSONdata ,             -- nvarchar(max)
	                                       @pJson = @sBlackListJSONdata ,                 -- nvarchar(max)
	                                       @pErrCode = @pErrCode OUTPUT , -- int
	                                       @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(2000)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;	   
	   END

    
     IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
         IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;				 
        END;
        --return PitTranRowId that has been updated
        SELECT
            PitTranRowID
        FROM @PitTranRowId;
    END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;

    IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL
        DROP TABLE #sPitTran;

    IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL
        DROP TABLE #sPitTranSMS;

    IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL
        DROP TABLE #sPitTranRoll;

    IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL
        DROP TABLE #sPitTranSeat;

    IF OBJECT_ID('tempdb..#sPitTranCust') IS NOT NULL
        DROP TABLE #sPitTranCust;

    IF OBJECT_ID('tempdb..#sPitTranCapital') IS NOT NULL
        DROP TABLE #sPitTranCapital;

    IF OBJECT_ID('tempdb..#sCustomer') IS NOT NULL
        DROP TABLE #sCustomer;

    IF OBJECT_ID('tempdb..#sCustomerID') IS NOT NULL
        DROP TABLE #sCustomerID;

    IF OBJECT_ID('tempdb..#sCustomerRelate') IS NOT NULL
        DROP TABLE #sCustomerRelate;

    IF OBJECT_ID('tempdb..#sCustomerMemberClub') IS NOT NULL
        DROP TABLE #sCustomerMemberClub;

    IF OBJECT_ID('tempdb..#sCustomerPreference') IS NOT NULL
        DROP TABLE #sCustomerPreference;

    IF OBJECT_ID('tempdb..#sAgentPreference') IS NOT NULL
        DROP TABLE #sAgentPreference;

    --IF OBJECT_ID('tempdb..#sAgentDtls') IS NOT NULL
    --    DROP TABLE #sAgentDtls;

    IF OBJECT_ID('tempdb..#sPitTranRollMax') IS NOT NULL
        DROP TABLE #sPitTranRollMax;

    IF OBJECT_ID('tempdb..#sAgentInsert') IS NOT NULL
        DROP TABLE #sAgentInsert;

    IF OBJECT_ID('tempdb..#sExistCustomer') IS NOT NULL
        DROP TABLE #sExistCustomer;

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL
        DROP TABLE #sPitCapital;

	IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL
        DROP TABLE #sPitLeave;

	 IF OBJECT_ID('tempdb..#sDuplicateCustCheck') IS NOT NULL
        DROP TABLE #sDuplicateCustCheck;

	 IF OBJECT_ID('tempdb..#sPitShiftSetPit') IS NOT NULL
        DROP TABLE #sPitShiftSetPit;

	IF OBJECT_ID('tempdb..#sLatestPitTranRoll') IS NOT NULL
        DROP TABLE #sLatestPitTranRoll;

	IF OBJECT_ID('tempdb..#sCustomerExt') IS NOT NULL
        DROP TABLE #sCustomerExt;		
		
END;













GO
