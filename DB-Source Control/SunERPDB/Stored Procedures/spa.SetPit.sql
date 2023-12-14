SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPit]
    @pXML					XML,
    @pXMLCust				XML,
    @pXMLCapital			XML,
    @pXMLCustomer			XML,
    @pXMLPreference			XML,
	@pXMLCustomerExt		XML,
	@pXMLCustomerMemberClub XML, -- added on 04/02/2020
	@pXMLCustomerID			XML, -- added on 15/07/2020
	@pIsBlackList			CHAR(1), 
	@pProgramCentreRID		BIGINT = 0, -- added on 16/01/2020
	@pAuthBy				BIGINT,
	@pPitTranRollUpdDTStr		VARCHAR(30),
	@pPitTranSeatUpdDTStr		VARCHAR(30),
    @pMainCompNo			INT,
    @pTestMode				INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode				INT           = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
AS
BEGIN

	/*
	DECLARE
		@pXML           XML =  N'<DataSet><Record RowID="0" CompNiso="54" CageCodeIn="5400000002" PitDate="2019-03-01T00:00:00Z" CheckInDT="2019-04-10T10:58:00Z" 
	CheckOutPitDate="0001-01-01T00:00:00Z" CheckOutDT="0001-01-01T00:00:00Z" AgentCodeIn="1000010180" PitAuthType="BOSS" AgentType="GAMBLERS" MDAgentType="" RollTranNo="8000020124" 
	RollTranSection="0" AgentStaffName="吳苦英" CurrCode="HKD" ChipCode="HKD" PlayType="LIVE" FxRate="1.000000" OperateType="" RouteUsrID="" Remark="" SMSRemark="" AdmissionID="11111" MacAddress="90CFBC56-BDB6-47DB" RecStatus="A" InputType="PITPAD" TableRID="1000020030" SeatType="STAND" OccupiedTable="N" OccupiedRoom="" SeatID="0" IsTableUp="N" TableUpAmt="20.000000" FollowBy="1000003973" TableAmt="100.000000" TmpTableAmt="200.000000" Rolling="100.000000" WinLoss="120.000000" IsCheckShiftSum="N" IsDuplicateCustCheck="N" IsNextShiftCheckIn="Y" IsNextShiftCheckOut="N" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z"></Record></DataSet>' ,
		@pXMLCust       XML = N'<DataSet><Record RowID="0" PitTranRID="0" CustType="CUST" ReferRID="0" CustName="John Lau" NickName="John" CustRemark="This is a John&#39;s Remark" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" IsCust="Y" RecordState="I"></Record><Record RowID="0" PitTranRID="0" CustType="AUTH" ReferRID="0" CustName="Joe Lau" NickName="Joe" CustRemark="This is a Joe&#39;s Remark"  IsCust="N" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" RecordState="I"></Record></DataSet>' ,
		@pXMLCapital    XML =  N'<DataSet><Record RowID="0" PitTranRID="0" SeqNo="1" PitDate="2019-03-01T00:00:00Z" RecType="CAPITAL" LeaveAction="" Amt="100.000000" AmtType="C" IsAddCapital="Y" RecStatus="A" UUID="" UpdBy="1000000000" UpdDT="2019-04-10T10:58:00Z" VoidUUID="" VoidBy="0" VoidDT="2019-04-10T10:58:00Z" RecordState="I"></Record></DataSet>' ,
		@pXMLCustomer   XML =  N'<DataSet></DataSet>' ,
		@pXMLPreference XML =  N'<DataSet></DataSet>' ,
		@pXMLCustomerExt XML = N'<DataSet></DataSet>' ,
		@pIsBlackList   CHAR(1) = N'', 
		@pProgramCentreRID BIGINT = 0,
		@pAuthBy        BIGINT = 0,
		@pMainCompNo    INT = 80,
		@pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pErrCode       INT           = 0 ,
		@pErrMsg        NVARCHAR(200) 
	*/

    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

	/*
		*** 單一做insert / update
		#1	Create Tmp Table
		#2	Create Local Variable
		#3	Convert XML to tmp table
		#4	Set Data to tmp table
			4.1	Customer
			4.2 Preference
			4.3 PitTran
			4.4	PitTranCust
			4.5 PitTranSMS
			4.6 PitTranRoll
			4.7 PitTranSeat
			4.8 PitTranCapital
		#5	接觸logic
		#6	Start Insert Table
			6.1		PitTran
			6.2		Customer
			6.3		CustomerID
			6.4		CustomerRelate
			6.5		CustomerMemberClub
			6.6		CustomerExt
			6.7		PitTranCust
			6.8		PitTranSMS
			6.9		PitTranRoll
			6.10	PittranSeat
			6.11	PitTranCapital
			6.12	Customer/Agent Preference
			6.13	ProgramCentre
		#7	SMSQue
		#8	PitLog

		Error Code
		1001			戶口尚未輸入
		1002			離場時間不能早過入場時間
		1003			操作人/客人資料尚未輸入
		1004			這位置已有客人, 請重新選擇
		1005			系統偵測到有數據更新, 請重新進入版面 (PitTran)
		1006			系統偵測到有數據更新, 請重新進入版面 (PitTranRoll)
		1007			系統偵測到有數據更新, 請重新進入版面 (PitTranSeat)
		1098			系統偵測到有數據更新, 請重新進入版面 (CurrPitDate)
		1099			客人已離場, 請更新數據
		2001			重覆新增

		3001			SetPitTran
		3002			Customer
		3003			CustomerID
		3004			CustomerRelate
		3005			CustomerMemberClub
		3006			CustomerExt
		3007			PitTranCust
		3008			PitTranSMS
		3009			PitTranRoll
		3010			PitTranSeat
		3011			PitTranCapital
		3012			CustomerPreference
		3013			AgentPreference
		3014			ProgramCentreDtl
		3015			ProgramCentre
		3016			PitLog
		3017			SetTrip
		3018			SetProcessTrip

		3019			請填寫證件資料
		3020			證件重覆 ....
		3021			證件號碼已被登記, 請通知主管處理
		3022			保存失敗, 身份證類別的證件號碼重覆, 請檢查後重新提交

		9000			是否新增同名客人到
		9001			帳房一條龍沒有提存卡操作，是否確認本金類型為C?
		9002			找不到客人，請重新填寫客人
		9003			本金不能為空
		9004			當選擇授權人+自賭時，操作人只能是全授權的授權人， 客人只能是戶主+幕佬+全授權的授權人
		9005			當選擇戶主/幕佬+自賭時，操作人只能是戶主+幕佬，客人只能是戶主+幕佬+全授權的授權人
		9006			當選擇沒有操作人+自賭時，沒有操作人，客人只能是戶主+幕佬+全授權的授權人
	*/

	-- #1	Create Tmp Table
    DECLARE @vDataSet_SetPitTran TABLE
    (
        wRowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID					BIGINT,
        CompNo					INT,
        CageCodeIn				VARCHAR(14),
        PitDate					DATE,
        CheckInDT				DATETIME2(7),
		CheckOutPitDate			DATE,
        CheckOutDT				DATETIME2(7),
        AgentCodeIn				VARCHAR(14),
        PitAuthType				VARCHAR(10),
        AgentType				VARCHAR(15),
        MDAgentType				VARCHAR(15),
        RollTranNo				VARCHAR(14),
		RollTranSection			INT,
        AgentStaffName			NVARCHAR(50),
        CurrCode				VARCHAR(3),
        ChipCode				VARCHAR(10),
        PlayType				VARCHAR(10),
        FxRate					NUMERIC(12, 6),
        OperateType				VARCHAR(5),
        RouteUsrID				VARCHAR(50),
        Remark					NVARCHAR(500),
        SMSRemark				NVARCHAR(500),
        AdmissionID				BIGINT,
        MacAddress				VARCHAR(100),
        RecStatus				CHAR(1),
        InputType				VARCHAR(10),
        TableRID				BIGINT,
        SeatType				VARCHAR(5),
        OccupiedTable			CHAR(1),
		OccupiedRoom			CHAR(1),  -- added on 10/10/2019
        SeatID					INT,
        IsTableUp				CHAR(1),
        TableUpAmt				NUMERIC(18, 4),
        FollowBy				BIGINT,
        TableAmt				NUMERIC(18, 4),
        TmpTableAmt				NUMERIC(18, 4),
        Rolling					NUMERIC(18, 4),
        WinLoss					NUMERIC(18, 4),
        IsCheckShiftSum			CHAR(1),
		IsDuplicateCustCheck	CHAR(1),
		IsSendSMS				CHAR(1),
		IsNextShiftCheckIn		CHAR(1),
		IsNextShiftCheckOut		CHAR(1),
		CurrPitDate				DATE,
		IsAnonymous				CHAR(1),
		AnonymousName			VARCHAR(5),
		IsCheckWithdrawRatio	VARCHAR(1),
        UpdBy					BIGINT,
        UpdDT					DATETIME2(7),
		MemberClubCode			VARCHAR(30), -- added on 02/11/2020
		MemberCodeID			VARCHAR(50), -- added on 02/11/2020
		PitRemark				NVARCHAR(500) -- added on 05/11/2021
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
		IsCust		CHAR(1),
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
        wRowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID			BIGINT,
        CustomerRID		BIGINT,
        AgentCodeIn		VARCHAR(14),
        CustName		NVARCHAR(50),
        NickName		NVARCHAR(50),
		BirthDate		DATE,
        IsOwner			CHAR(1),
        RecStatus		CHAR(1),
        CustRemark		NVARCHAR(500),
		ProvinceCode    varchar(14),
		CityCode		VARCHAR(14),
		CountyCode		VARCHAR(14),
		Nationality		VARCHAR(3),
		Remark			NVARCHAR(500),
        UpdBy			BIGINT,
        UpdDT			DATETIME2(7),
        RecordState		CHAR(1)
    );

	
    DECLARE @vDataSet_SetCustomerExt TABLE
    (
        RowID        BIGINT,
		CustomerRID  BIGINT,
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
	-- added on 04/02/2020
	DECLARE @vDataSet_SetCustomerMemberClub TABLE 
	(
		CustomerRID		BIGINT,
		MemberClubCode	VARCHAR(30),
        MemberCodeID	VARCHAR(50),
		RecStatus       CHAR(1),
		UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
		Remark			NVARCHAR(2000),
		RecordState     VARCHAR(1)
	);

	-- added on 15/07/2020
	DECLARE @vDataSet_SetCustomerID TABLE
	(
		IDType			VARCHAR(10),
	    IDNo			VARCHAR(30),
		IDName			NVARCHAR(50),
		UpdBy			BIGINT
	);

	DECLARE @sOrgPitTranLog TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), UUID VARCHAR(30), PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType VARCHAR(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark NVARCHAR(1000), 
		LeaveRemark NVARCHAR(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18, 4), RollingAmt NUMERIC(18, 4), TableAmt NUMERIC(18, 4), 
		TmpTableAmt NUMERIC(18, 4), TableUpAmt NUMERIC(18, 4), AuthName NVARCHAR(100), CustName NVARCHAR(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT DATETIME2(7), StartDT DATETIME2(7), EndDT DATETIME2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18, 4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 -- added on 11/12/2020
		CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), 
		CityCode VARCHAR(14), CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), 
		IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10),
		PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)

	DECLARE @sNewPitTranLog TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), UUID VARCHAR(30), PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType VARCHAR(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark NVARCHAR(1000), 
		LeaveRemark NVARCHAR(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18, 4), RollingAmt NUMERIC(18, 4), TableAmt NUMERIC(18, 4), 
		TmpTableAmt NUMERIC(18, 4), TableUpAmt NUMERIC(18, 4), AuthName NVARCHAR(100), CustName NVARCHAR(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT DATETIME2(7), StartDT DATETIME2(7), EndDT DATETIME2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18, 4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
		CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), 
		CityCode VARCHAR(14), CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), 
		IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10),
		PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)


    CREATE TABLE #sPitTran
    (
        RowID				BIGINT,
        CompNo				INT,
        CageCodeIn			VARCHAR(14),
        CrtTimestamp		DATETIME2(7),
        PitDate				DATE,
        CheckInDT			DATETIME2(7),
		CheckOutPitDate		DATE,
        CheckOutDT			DATETIME2(7),
        AgentCodeIn			VARCHAR(14),
        PitAuthType			VARCHAR(10),
        AgentType			VARCHAR(15),
        MDAgentType			VARCHAR(15),
        RollTranNo			VARCHAR(14),
		RollTranSection		INT,
        AgentStaffName		NVARCHAR(50),
        CurrCode			VARCHAR(3),
        ChipCode			VARCHAR(10),
        PlayType			VARCHAR(10),
        FxRate				NUMERIC(12, 6),
        OperateType			VARCHAR(5),
        RouteUsrID			VARCHAR(50),
        Remark				NVARCHAR(500),
        SMSRemark			NVARCHAR(500),
        AdmissionID			BIGINT,
        RecStatus			CHAR(1),
		IsNextShiftCheckIn	CHAR(1),
		IsNextShiftCheckOut	CHAR(1),
		IsEnableContact		CHAR(1),
		ContactType			VARCHAR(50),
		IsAnonymous			CHAR(1),
		AnonymousName		VARCHAR(5),
        UpdBy				BIGINT,
        UpdDT				DATETIME2(7),
		MemberClubCode			VARCHAR(30), -- added on 02/11/2020
		MemberCodeID			VARCHAR(50), -- added on 02/11/2020
		PitRemark			NVARCHAR(500), -- added on 05/11/2021
        RecordState			CHAR(1),
    );


    CREATE TABLE #sPitTranSMS
    (
        RowID				BIGINT,
        PitTranRID			BIGINT,
        CrtTimestamp		DATETIME2(7),
        InputType			VARCHAR(10),
        CheckInSMS			CHAR(1),
        CheckOutSMS			CHAR(1),
        EditSMS				CHAR(1),
        AddCapitalSMS		CHAR(1),
        PotentialSMS		CHAR(1),
        FollowSMS			CHAR(1),
        RecStatus			CHAR(1),
        UUID				VARCHAR(30),
        MacAddress			VARCHAR(100),
        UpdBy				BIGINT,
        UpdDT				DATETIME2(7),
        RecordState			CHAR(1)
    );

    CREATE TABLE #sPitTranRoll
    (
        RowID			BIGINT,
        PitTranRID		BIGINT,
        PitDate			DATE,
        CrtTimestamp	DATETIME2(7),
        Rolling			NUMERIC(18, 4),
        WinLoss			NUMERIC(18, 4),
        TableAmt		NUMERIC(18, 4),
        TmpTableAmt		NUMERIC(18, 4),
        UUID			VARCHAR(30),
        RecStatus		CHAR(1),
        IsShiftSum		CHAR(1),
        UpdBy			BIGINT,
        UpdDT			DATETIME2(7),
        RecordState		CHAR(1)
    );
    CREATE TABLE #sPitTranSeat
    (
        RowID			BIGINT,
        PitTranRID		BIGINT,
        CrtTimestamp	DATETIME2(7),
        TableRID		BIGINT,
        SeatType		VARCHAR(5),
        OccupiedTable	CHAR(1),
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
        SeatID			INT,
        IsTableUp		CHAR(1),
        TableUpAmt		NUMERIC(18, 4),
        FollowBy		BIGINT,
        RecStatus		CHAR(1),
        UUID			VARCHAR(30),
        UpdBy			BIGINT,
        UpdDT			DATETIME2(7),
        RecordState		CHAR(1)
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
		IsCust      CHAR(1),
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
		ProvinceCode VARCHAR(14),
		CityCode VARCHAR(14),
		CountyCode VARCHAR(14),
		Remark		 NVARCHAR(500),
        RecStatus    CHAR(1),
        UpdBy        BIGINT,
        UpdDt        DATETIME2(7),
        RecordState  CHAR(1)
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

	CREATE TABLE #sDuplicateCustCheck
	(
		AgentCodeIn				VARCHAR(14),
		CustName				NVARCHAR(50),
		ExistCustSeatID			NVARCHAR(5),
		ExistCustTableCName		NVARCHAR(30),
		SeatID					NVARCHAR(5),
		TableCName				NVARCHAR(30),
	)

    DECLARE @PitTranRowId TABLE
    (
        PitTranRowID BIGINT
    );

    DECLARE @CustomerRowId TABLE
    (
        RowID BIGINT
    );

	CREATE TABLE #sPitShiftSetPit
	(
		PitDate		DATE,
		StartDT		DATETIME2(7),
		EndDT		DATETIME2(7)
	);

	CREATE TABLE #sLatestPitTranRoll
	(
		TableAmt		NUMERIC(18, 4),
		TmpTableAmt		NUMERIC(18, 4),
		WinLoss			NUMERIC(18, 4),
		Rolling			NUMERIC(18, 4),
	)

	CREATE TABLE #sWithdrawRatio
	(
		wBatchGuid				VARCHAR(30),
		wSCC_Capital_before		NUMERIC(9, 6),
		wSCC_Capital_after		NUMERIC(9, 6)
	)

	-- added on 18/02/2021
	CREATE TABLE #sLatestPitTranSeat (
		TableRID	BIGINT,
        SeatType	VARCHAR(5),
		OccupiedTable	CHAR(1),
		OccupiedRoom	CHAR(1),
		SeatID			INT,
		IsTableUp		CHAR(1),
		TableUpAmt		NUMERIC(18,4)
	)

	-- #2	Create Local Variable
	DECLARE
        @sBeginTranCount			INT           = 0,
        @sXML_Tran					XML,
        @sXML_Roll					XML,
        @sXML_SMS					XML,
        @sXML_Seat					XML,
        @sXML_Cust					XML,
        @sXML_Capital				XML,
        @sXML_Customer				XML,
        @sXML_CustomerID			XML,
        @sXML_CustomerRelate		XML,
        @sXML_CustomerMemberClub	XML,
        @sXML_AgentPreference		XML,
        @sXML_CustomerPreference	XML,
        @sXML_SMSQue				XML,
		@sXML_TRSMSQue				XML,
        @sXML_TripSMSQue			XML,
        @sXML_MDTripSMSQue			XML,
		@sXML_CustomerExt			XML,
		@sXML_CheckInSMSQue			XML,
		-- added new setpit
        @sIsexec_Roll				CHAR(1)			= 'Y',
        @sIsexec_Seat				CHAR(1)			= 'Y',
		@sIsChangeSeatForLog		CHAR(1)			= 'Y',
        @sIsexec_Cust				CHAR(1)			= 'Y',
        @sIsexec_Capital			CHAR(1)			= 'Y',
        @sIsexec_Customer			CHAR(1)			= 'Y',
		@sIsexec_CustomerExt		CHAR(1)			= 'Y',
        @sIsexec_Member				CHAR(1)			= 'Y',
		@sIsexec_CustomerID			CHAR(1)			= 'Y',  -- added on 15/07/2020
        @sIsexec_Preference			CHAR(1)			= 'Y',
		@sExistCust					CHAR(1)			= 'N',

        @sUUID						VARCHAR(30),
        @sUpdDT						DATETIME2(7)	= dbo.fnUTC8Now(),
        @sNow						DATETIME2(7)	= dbo.fnUTC8Now(),
        @sPitTranRID				BIGINT			= 0,
        @sCustomerRID				BIGINT			= 0,
        @sCompNo					INT,
        @sCageCodeIn				VARCHAR(14),
        @sUpdBy						BIGINT,
		@sIsSendSMS					CHAR(1)			= 'Y',
        @sIsSetSMSQue				CHAR(1)			= 'N',
		@sIsSetTRSMSQue				CHAR(1)			= 'N',
        @sIsSetTripSMSQue			CHAR(1)			= 'N',
        @sIsSetMDTripSMSQue			CHAR(1)			= 'N',
		@sIsSetCheckInSMSQue		CHAR(1)			= 'N',
        @sAgentCodeIn				VARCHAR(14)		= '',
		@sInputType					VARCHAR(10)		= '',
		@sOrgXMLStr					NVARCHAR(MAX),
        @sLogXMLStr					NVARCHAR(MAX),
		@sEnablePitLog				CHAR(1)			= 'N',
        @sJsonTripSMSQueRequest		NVARCHAR(4000),
        @sJsonSMSQueRequest			NVARCHAR(4000),
		@sJsonTRSMSQueRequest		NVARCHAR(4000),
		@sJsonCheckInSMSQueRequest	NVARCHAR(4000),
		@sCheckInDT					DATETIME2(7),
		@sIsDuplicateCheck			CHAR(1)			= 'Y',
		@sIsPitTranNewRowID			CHAR(1)			= 'N',
		@sLatestTableAmt			NUMERIC(18, 4),
		@sIsCustomerNewRowID		CHAR(1)			= 'N',
		@sCheckDate					DATE,
		@sActionType_Tran			CHAR(1),
		@sCurrPitDate				DATE, 
		@sAuthName_Log				NVARCHAR(150),
		@sCustName_Log				NVARCHAR(150),
		@sPitCapital_Log			NVARCHAR(2000),
		@sPitCapital_LogAmt			NUMERIC(18, 4),
		@sPitLeave_Log				NVARCHAR(2000),
		@sCustBirthDate_Log			DATE,
		@sCustType_Log				VARCHAR(10),
		@sCustIDs_Log				NVARCHAR(100),
		@sContact_Log				NVARCHAR(2000),
		@sNationality_Log			VARCHAR(3),
		@sProvinceCode_Log			VARCHAR(14),
		@sCityCode_Log				VARCHAR(14),
		@sCountyCode_Log			VARCHAR(14),
		@sCustRemark_Log			NVARCHAR(500),
		@sCustomerRemark_Log		NVARCHAR(500),
		@sMaxPitTranRollDT			DATETIME2(7),
		@sMaxPitTranSeatDT			DATETIME2(7),
		@sDuplicateIDType			VARCHAR(10),
		@sRollTranNo				VARCHAR(14),
		@sIsCheckWithdrawRatio		CHAR(1)			= 'Y',
		@sReferrerRID				BIGINT			= 0,
		@sIsNextShiftCheckIn		CHAR(1) = '' -- OP#568 下更入場

	DECLARE 
		@sIsCallSunFace						CHAR(1)				= 'N',
		@sSyncUrl							NVARCHAR(3000)		= '',
		@sSunFaceDataStr					NVARCHAR(MAX)		= '',
		@sSunFaceCustomer					VARCHAR(100)		= '',
		@sSunFaceAccountJSONdata			NVARCHAR(MAX)		= '',
		@sSunFaceCustomerJsondata			NVARCHAR(MAX)		= '',
		@sSunFacePitTranCustomerJSONdata	NVARCHAR(MAX)		= ''

	--OP#44318,自賭功能優化
    DECLARE @sIsSelfPlay     CHAR(1)    = 'N', --自賭
            @sPitAuthType    VARCHAR(10),      --操作人類型
            @sIsValidCust    CHAR(1)    = 'N', --客人是 戶主/幕佬/全授權的授權人
            @sIsValidPitAuth CHAR(1)    = 'N'; --操作人，是 全授權的授權人

	SET @sCheckDate = DATEADD(DAY, -14, @sNow)
	SELECT @sIsCallSunFace = s.ItemValue FROM dbo.SysTable s WHERE s.ItemCode = 'Is_Enable_SunFace'
	SELECT @sSyncUrl = s.ItemValue FROM dbo.SysTable s WHERE s.ItemCode = 'SunFace_API_URL'
	SELECT @sEnablePitLog = s.ItemValue FROM dbo.SysTable s WHERE s.ItemCode = 'Is_Enable_PitLog'

    SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	-- #3	Convert XML to tmp table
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
		CurrPitDate,
		IsAnonymous,
		AnonymousName,
		IsCheckWithdrawRatio,
        UpdBy,
        UpdDT,
		MemberClubCode, -- added on 02/11/2020
		MemberCodeID, -- added on 02/11/2020
		PitRemark -- added on 05/11/2021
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
		CurrPitDate = T.tmp.value('@CurrPitDate', 'DATE'),
		IsAnonymous = T.tmp.value('@IsAnonymous', 'CHAR(1)'),
		AnonymousName = T.tmp.value('@AnonymousName', 'VARCHAR(5)'),
		IsCheckWithdrawRatio = T.tmp.value('@IsCheckWithdrawRatio', 'CHAR(1)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		MemberClubCode		= T.tmp.value('@MemberClubCode',		'VARCHAR(30)'),
		MemberCodeID		= T.tmp.value('@MemberCodeID',			'VARCHAR(50)'),
		PitRemark		= T.tmp.value('@PitRemark', 'NVARCHAR(500)')
    FROM @pXML.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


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
		IsCust,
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
		IsCust = T.tmp.value('@IsCust', 'CHAR(1)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCust.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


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


	INSERT INTO @vDataSet_SetCustomer
    (
        RowID,
        CustomerRID,
        AgentCodeIn,
        --IDType,
        --IDNo,
        CustName,
        NickName,
		BirthDate,
        IsOwner,
        RecStatus,
        CustRemark,
		ProvinceCode,
		CityCode,
		CountyCode,
		Nationality,
		Remark,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT
        RowID		= T.tmp.value('@RowID',			'BIGINT'),
        CustomerRID = T.tmp.value('@CustomerRID',	'BIGINT'),
        AgentCodeIn = T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'),
        CustName	= T.tmp.value('@CustName',		'NVARCHAR(50)'),
        NickName	= T.tmp.value('@NickName',		'NVARCHAR(50)'),
		BirthDate	= T.tmp.value('@BirthDate',		'DATE'),
        IsOwner		= T.tmp.value('@IsOwner',		'CHAR(1)'),
        RecStatus	= T.tmp.value('@RecStatus',		'CHAR(1)'),
        CustRemark	= T.tmp.value('@CustRemark',	'NVARCHAR(500)'),
		ProvinceCode = T.tmp.value('@ProvinceCode',	'VARCHAR(14)'),
		CityCode	= T.tmp.value('@CityCode',	'VARCHAR(14)'),
		CountyCode	= T.tmp.value('@CountyCode',	'VARCHAR(14)'),
		Nationality	= T.tmp.value('@Nationality',	'VARCHAR(3)'),
		Remark		= T.tmp.value('@Remark',	'NVARCHAR(500)'),
        UpdBy		= T.tmp.value('@UpdBy',			'BIGINT'),
        UpdDT		= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
        RecordState = T.tmp.value('@RecordState',	'CHAR(1)')
    FROM @pXMLCustomer.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


	INSERT INTO @vDataSet_SetCustomerExt 
	( 
		RowID,
		CustomerRID,
		ExtType,
		ExtValue,
		RecordState 
	)
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
		0,
        ExtType = T.tmp.value('@ExtType', 'VARCHAR(30)'),
        ExtValue = T.tmp.value('@ExtValue', 'NVARCHAR(200)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
    FROM @pXMLCustomerExt.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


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


	INSERT INTO @vDataSet_SetCustomerMemberClub
	(
		CustomerRID,
	    MemberClubCode,
	    MemberCodeID,
		RecStatus,
		UpdBy,
        UpdDT,
		Remark,
		RecordState
	)
	SELECT
		0,
		MemberClubCode =  T.tmp.value('@MemberClubCode', 'VARCHAR(30)'),
		MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		Remark = T.Tmp.value('@Remark','NVARCHAR(2000)'),
        RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
	FROM @pXMLCustomerMemberClub.nodes('/DataSet/Record') T(tmp)
	WHERE
		T.tmp.value('@MemberClubCode', 'VARCHAR(30)') IS NOT NULL
		AND T.tmp.value('@MemberCodeID', 'VARCHAR(50)') IS NOT NULL;

	INSERT INTO @vDataSet_SetCustomerID
	(
	    
	    IDType,
	    IDNo,
	    IDName,
		UpdBy
	)
	SELECT
		
		IDType = T.tmp.value('@IDType', 'nvarchar(10)'),	
		IDNo = UPPER(T.tmp.value('@IDNo', 'nvarchar(30)')), -- UPDATED on 26/03/2021 全部要入大楷
		IDName = T.tmp.value('@IDName', 'nvarchar(50)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT')
		
	FROM @pXMLCustomerID.nodes('/DataSet/Record') T(tmp)
	
	

	-- Set value
	SELECT
		@sPitTranRID = spt.RowID,
        @sCompNo = spt.CompNo,
        @sCageCodeIn = spt.CageCodeIn,
        @sUpdBy = spt.UpdBy,
		@sCheckInDT = spt.CheckInDT,
		@sIsDuplicateCheck = ISNULL(spt.IsDuplicateCustCheck, 'N'),
		@sIsCheckWithdrawRatio = ISNULL(spt.IsCheckWithdrawRatio, 'N'),
		@sIsSendSMS = ISNULL(spt.IsSendSMS,'Y'),
		@sAgentCodeIn = spt.AgentCodeIn,
		@sInputType = spt.InputType,
		@sIsPitTranNewRowID = CASE WHEN spt.RowID = 0 THEN 'Y' ELSE 'N' END,
		@sActionType_Tran = CASE WHEN spt.RowID = 0 THEN 'I' ELSE 'U' END,
		--OP#44318,自賭功能優化
        @sIsSelfPlay = CASE WHEN spt.AgentType = 'GAMBLERS' THEN 'Y' ELSE 'N' END,
        @sPitAuthType = spt.PitAuthType,
		@sIsNextShiftCheckIn = spt.IsNextShiftCheckIn -- OP#568 下更入場
    FROM @vDataSet_SetPitTran spt;

	--check if xml is empty
    SELECT @sIsexec_Cust = 'N'			FROM @vDataSet_SetPitTranCust vdsptc			HAVING COUNT(vdsptc.RowID) = 0;
	SELECT @sIsexec_Capital = 'N'		FROM @vDataSet_SetPitTranCapital vdsptc			HAVING COUNT(vdsptc.RowID) = 0;
	SELECT @sIsexec_Customer = 'N'		FROM @vDataSet_SetCustomer vdsptc				HAVING COUNT(vdsptc.RowID) = 0;
	SELECT @sIsexec_CustomerExt = 'N'	FROM @vDataSet_SetCustomerExt vdsce				HAVING COUNT(vdsce.RowID) = 0;
	SELECT @sIsexec_Preference = 'N'	FROM @vDataSet_SetPreference vdspf				HAVING COUNT(vdspf.RowID) = 0;
	SELECT @sIsexec_Member = 'N'		FROM @vDataSet_SetCustomerMemberClub vdsscmc	HAVING COUNT(vdsscmc.MemberCodeID) = 0 
	SELECT @sIsexec_CustomerID = 'N'	FROM @vDataSet_SetCustomerID AS vdssci			HAVING COUNT(vdssci.IDNo) = 0  -- added on 15/07/2020

	SELECT @sIsCustomerNewRowID = 'Y' FROM @vDataSet_SetCustomer vdsptc
	WHERE vdsptc.RowID = 0 AND @sIsexec_Customer = 'Y'

	SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');

	-- Check & Get CustomerRid 
    IF @sIsexec_Customer = 'Y'
	BEGIN
		SELECT
			@sCustomerRID = c.RowID
		FROM @vDataSet_SetCustomer vdsptc
		INNER JOIN dbo.Customer c
			ON c.CustName = vdsptc.CustName
		INNER JOIN dbo.CustomerID cid
			ON c.RowID = cid.CustomerRID
		INNER JOIN @vDataSet_SetCustomerID AS vdssci
			ON cid.IDNo = vdssci.IDNo         
			AND cid.IDType = vdssci.IDType
		WHERE
			cid.RecStatus = 'A'
			AND c.RecStatus = 'A';

		SET @sExistCust = CASE WHEN @sCustomerRID = 0 THEN 'N' ELSE 'Y' END

		UPDATE vdsspc 
		SET 
			vdsspc.RowID = @sCustomerRID,
			vdsspc.CustomerRID = @sCustomerRID
		FROM @vDataSet_SetCustomer vdsspc
		WHERE vdsspc.RowID = 0

		UPDATE vscmc SET vscmc.CustomerRID = @sCustomerRID
		FROM @vDataSet_SetCustomerMemberClub vscmc

		UPDATE vdsce SET vdsce.CustomerRID = @sCustomerRID
		FROM @vDataSet_SetCustomerExt vdsce

		UPDATE vdssptc SET vdssptc.ReferRID = @sCustomerRID
		FROM @vDataSet_SetPitTranCust vdssptc
		WHERE vdssptc.CustType = 'CUST' AND vdssptc.ReferRID = 0

		UPDATE
			vdssp
		SET
			vdssp.RefRid = @sCustomerRID
		FROM @vDataSet_SetPreference vdssp
		WHERE
			vdssp.IsAgent = 'N'
			AND vdssp.RowID = 0
			AND vdssp.RefRid = 0;
	END

	INSERT INTO #sPitShiftSetPit
	(
	    PitDate,
	    StartDT,
	    EndDT
	)
	SELECT 
		PitDate, 
		StartDT, 
		EndDT 
	FROM dbo.PitShift
	WHERE 
		CompNo = @sCompNo 
		AND CageCodeIn = @sCageCodeIn

	SELECT @sCurrPitDate = spss.PitDate
	FROM #sPitShiftSetPit spss
	WHERE spss.EndDT = dbo.fnShiftCurrEndDT()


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


	--do checking ----check pittranseat -- use pittranrid,  ctrtimestamp, recstatus to do comparasion(TableRID SeatType OccupiedTable SeatID IsTableUp TableUpAmt)      
    
	INSERT INTO #sLatestPitTranSeat
	(
	    TableRID,
	    SeatType,
	    OccupiedTable,
	    OccupiedRoom,
	    SeatID,
	    IsTableUp,
	    TableUpAmt
	)
	SELECT
        TOP 1
        pts.TableRID,
        pts.SeatType,
        pts.OccupiedTable,
		ISNULL(pts.OccupiedRoom, 'N') AS OccupiedRoom, -- added on 10/10/2019
        pts.SeatID,
        pts.IsTableUp,
        pts.TableUpAmt
    FROM dbo.PitTranSeat pts
    INNER JOIN @vDataSet_SetPitTran vdsspt
        ON pts.PitTranRID = vdsspt.RowID
    WHERE
        pts.RecStatus = 'A'
    ORDER BY
        pts.CrtTimestamp DESC
	
	--;WITH cteLatestPitTranSeat AS
 --   (
 --       SELECT
 --           TOP 1
 --           pts.TableRID,
 --           pts.SeatType,
 --           pts.OccupiedTable,
	--		ISNULL(pts.OccupiedRoom, 'N') AS OccupiedRoom, -- added on 10/10/2019
 --           pts.SeatID,
 --           pts.IsTableUp,
 --           pts.TableUpAmt
 --       FROM dbo.PitTranSeat pts
 --       INNER JOIN @vDataSet_SetPitTran vdsspt
 --           ON pts.PitTranRID = vdsspt.RowID
 --       WHERE
 --           pts.RecStatus = 'A'
 --       ORDER BY
 --           CrtTimestamp DESC
 --   )
    SELECT
        @sIsexec_Seat = 'N'
    FROM #sLatestPitTranSeat clpts
    INNER JOIN @vDataSet_SetPitTran vdsspt
        ON clpts.TableRID = vdsspt.TableRID
        AND clpts.SeatType = vdsspt.SeatType
        AND clpts.OccupiedTable = vdsspt.OccupiedTable 
		AND clpts.OccupiedRoom = vdsspt.OccupiedRoom -- added on 10/10/2019
        AND clpts.SeatID = vdsspt.SeatID
        AND clpts.IsTableUp = vdsspt.IsTableUp
        AND clpts.TableUpAmt = vdsspt.TableUpAmt;

	-- 如果只改升紅, 唔改SEAT, 都會GEN多左轉位 LOG, 所以開多個FLAG, 淨係睇佢有冇轉位
	SELECT
        @sIsChangeSeatForLog = 'N'
    FROM #sLatestPitTranSeat clpts
    INNER JOIN @vDataSet_SetPitTran vdsspt
        ON clpts.TableRID = vdsspt.TableRID
        AND clpts.SeatID = vdsspt.SeatID;
	
	-- #4	Set Data to tmp table
	-- #4.1	Customer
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
                 vdsspc.BirthDate,
                 vdsspc.Nationality,
                 '' AS PlaceOfBirth,
                 '-' AS Sex,
                 '' AS Lang,
                 '' AS SMSLang,
                 vdsspc.IsOwner,
                 0 AS Introducer,
                 vdsspc.CustRemark,
				 vdsspc.ProvinceCode,
				 vdsspc.CityCode,
				 vdsspc.CountyCode,
				 vdsspc.Remark,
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
				 vdsspc.ProvinceCode,
				 vdsspc.CityCode,
				 vdsspc.CountyCode,
				 vdsspc.Remark,
                 vdsspc.RecStatus,
                 vdsspc.UpdBy,
                 @sUpdDT AS UpdDT,
                 vdsspc.RecordState
             FROM @vDataSet_SetCustomer vdsspc
             INNER JOIN dbo.Customer c
                 ON vdsspc.CustomerRID = c.CustomerID
             WHERE
                 vdsspc.CustomerRID > 0
                 AND (vdsspc.RecordState = 'D' OR vdsspc.RecordState = 'U')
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
			ProvinceCode,
			CityCode,
			CountyCode,
			Remark,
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
			ctc.ProvinceCode,
			ctc.CityCode,
			ctc.CountyCode,
			ctc.Remark,
            ctc.RecStatus,
            ctc.UpdBy,
            ctc.UpdDT,
            ctc.RecordState
        FROM cteCustomer ctc;
    END


	-- #4.2 Preference
    IF @sIsexec_Preference = 'Y'
    BEGIN
        ;WITH cteCustomerPreference AS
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
                cp.CustomerRID AS RefRid,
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
                AND (vdsspf.RecordState = 'D' OR vdsspf.RecordState = 'U')
                AND vdsspf.IsAgent = 'N'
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

        ;WITH cteAgentPreference AS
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
                AND (vdsspf.RecordState = 'D' OR vdsspf.RecordState = 'U')
				AND vdsspf.IsAgent = 'Y'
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


	-- #4.3 PitTran
    ;WITH ctePitTran AS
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
			'' AS ContactType,
			ISNULL(vdsspt.IsAnonymous, 'N') AS IsAnonymous,
			ISNULL(vdsspt.AnonymousName, '') AS AnonymousName,
            vdsspt.UpdBy,
            @sUpdDT AS UpdDT,
			vdsspt.MemberClubCode, -- added on 02/11/2020
			vdsspt.MemberCodeID, -- added on 02/11/2020
			vdsspt.PitRemark, -- added on 05/11/2021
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
			pt.ContactType,
			ISNULL(vdsspt.IsAnonymous, pt.IsAnonymous) AS IsAnonymous,
			ISNULL(vdsspt.AnonymousName, pt.AnonymousName) AS AnonymousName,
            vdsspt.UpdBy,
            pt.UpdDT,
			ISNULL(vdsspt.MemberClubCode , pt.MemberClubCode) AS MemberClubCode, -- updated on 02/12/2020 
			ISNULL(vdsspt.MemberCodeID , pt.MemberCodeID) AS MemberCodeID, -- added on 02/12/2020
			vdsspt.PitRemark, -- added on 05/11/2021
            'U' AS RecordState
        FROM @vDataSet_SetPitTran vdsspt
        INNER JOIN dbo.PitTran pt
            ON pt.RowID = vdsspt.RowID
		LEFT JOIN Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
			ON vdsspt.RollTranNo = ert.wTranNo
		LEFT JOIN #sPitShiftSetPit sps 
			ON vdsspt.CheckInDT BETWEEN sps.StartDT AND sps.EndDT
		LEFT JOIN #sPitShiftSetPit sps2 
			ON vdsspt.CheckOutDT BETWEEN sps2.StartDT AND sps2.EndDT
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
		ContactType,
		IsAnonymous,
		AnonymousName,
        UpdBy,
        UpdDT,
		MemberClubCode, -- added on 02/11/2020
		MemberCodeID, -- added on 02/11/2020
		PitRemark, -- added on 05/11/2021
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
		cpt.ContactType,
		cpt.IsAnonymous,
		cpt.AnonymousName,
        cpt.UpdBy,
        cpt.UpdDT,
		cpt.MemberClubCode,
		cpt.MemberCodeID,
		cpt.PitRemark, -- added on 05/11/2021
        cpt.RecordState
    FROM ctePitTran cpt;


	-- #4.4 PitTranCust
	IF @sIsexec_Cust = 'Y'
	BEGIN
		--pitTran
		;WITH ctePitTranCust AS
		(
			SELECT
				0 AS RowID,
				vdssptc.PitTranRID,
				vdssptc.CustType,
				vdssptc.ReferRID,
				vdssptc.CustName,
				vdssptc.NickName,
				CASE WHEN vdssptc.CustType = 'WALKIN' THEN vdssptc.CustRemark ELSE '' END AS CustRemark,
				vdssptc.UpdBy,
				@sUpdDT AS UpdDT,
				vdssptc.IsCust,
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
				vdssptc.IsCust,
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
			IsCust,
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
			cptc.IsCust,
			cptc.RecordState
		FROM ctePitTranCust cptc;
	END;


	-- #4.5 PitTranSMS
	DECLARE
		@sCheckInSMS					CHAR(1)			= 'N',
		@sCheckOutSMS					CHAR(1)			= 'N',
		@sEditSMS						CHAR(1)			= 'N',
		@sAddCapitalSMS					CHAR(1)			= 'N',
		@sPotentialSMS					CHAR(1)			= 'N',
		@sFollowSMS						CHAR(1)			= 'N',
		@sAddCapitalAmt					NUMERIC(18, 4)	= 0,
		@sDelCapitalAmt					NUMERIC(18, 4)	= 0,
		@sTotalCapitalAmt				NUMERIC(18, 4)	= 0,

		--SMS Logic			
		@sCount_PitTranCapital			INT				= 0, 
		@sOrgCount_PitTranCapital		INT				= 0,
		@sPitTranCapital				NUMERIC(18,4)	= 0, 
		@sOrgPitTranCapital				NUMERIC(18,4)	= 0,
		@sDataSetCapitalCount			INT				= 0, 
		@sDataSetLeaveCount				INT				= 0,
		@sOrgPitTranStatus				CHAR(1)			= '', 
		@sPitTranStatus					CHAR(1)			= '',
		@sPitTranSMSCount				INT				= 0,
		@sPotentialCapital				NUMERIC(18, 4)	= 0,
		@sFollowCapital					NUMERIC(18, 4)	= 0,
		@sHasCapital					CHAR(1)			= 'N',
		@sOrgPitTranSMSRemark			NVARCHAR(500)	= '',
		@sPitTranSMSRemark				NVARCHAR(500)	= '',
		@sOrgPitRemark					NVARCHAR(500)	= '',--OP#43345離場更正訊息發送條件修改
		@sPitRemark						NVARCHAR(500)	= '';

	SELECT @sPitTranSMSCount = COUNT(1)
	FROM @vDataSet_SetPitTran AS vdsspt
	INNER JOIN dbo.PitTranSMS AS pts ON pts.PitTranRID = vdsspt.RowID

	SELECT @sDataSetCapitalCount = SUM(CASE WHEN RecType = 'CAPITAL' THEN 1 ELSE 0 END), 
		@sDataSetLeaveCount = SUM(CASE WHEN RecType = 'LEAVE' THEN 1 ELSE 0 END)
	FROM @vDataSet_SetPitTranCapital AS vdssptc

	SELECT @sOrgPitTranStatus = ISNULL(pt.RecStatus,''), @sPitTranStatus = vdsspt.RecStatus, @sOrgPitTranSMSRemark = ISNULL(pt.SMSRemark, ''), @sPitTranSMSRemark = vdsspt.SMSRemark, 
		@sOrgPitRemark = ISNULL(pt.PitRemark,''), @sPitRemark = vdsspt.PitRemark --OP#43345離場更正訊息發送條件修改
	FROM @vDataSet_SetPitTran AS vdsspt
	LEFT JOIN dbo.PitTran AS pt ON pt.RowID = vdsspt.RowID
				
	SELECT 
		@sCount_PitTranCapital = ISNULL(SUM(CASE WHEN RecStatus = 'A' THEN 1 ELSE 0 END),0), 
		@sOrgCount_PitTranCapital = COUNT(1)
	FROM dbo.PitTranCapital  
	WHERE 
		PitTranRID = @sPitTranRID
		AND RecType = 'CAPITAL' 
		AND RecStatus = 'A'

	SELECT @sAddCapitalAmt = ISNULL(SUM(Amt), 0) FROM @vDataSet_SetPitTranCapital
	WHERE RecType = 'CAPITAL' AND RecordState = 'I' ;

	SELECT @sDelCapitalAmt = ISNULL(SUM(Amt), 0) FROM @vDataSet_SetPitTranCapital
	WHERE RecType = 'CAPITAL' AND RecordState = 'D' ;
	
		
	SELECT @sTotalCapitalAmt = ISNULL(SUM(ptc.Amt), 0) + @sAddCapitalAmt - @sDelCapitalAmt, @sOrgPitTranCapital =  ISNULL(SUM(ptc.Amt), 0), @sPitTranCapital = ISNULL(SUM(ptc.Amt), 0) + @sAddCapitalAmt - @sDelCapitalAmt
	FROM dbo.PitTranCapital ptc
	WHERE ptc.RecType = 'CAPITAL' AND ptc.PitTranRID = @sPitTranRID AND ptc.RecStatus = 'A';

	;WITH cteCapitalCount AS (
		SELECT 
			SUM(CASE WHEN RecordState = 'I' AND RowID = 0 THEN 1 ELSE 0 END) AS InsPitTranCapitalCount,
			SUM(CASE WHEN RecordState = 'D' THEN 1 ELSE 0 END) AS DelPitTranCapitalCount
		FROM @vDataSet_SetPitTranCapital WHERE RecType = 'CAPITAL'
		GROUP BY PitTranRID 
	)
	SELECT @sCount_PitTranCapital = @sCount_PitTranCapital + InsPitTranCapitalCount - DelPitTranCapitalCount
	FROM cteCapitalCount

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
			OR (@sOrgPitTranStatus = @sPitTranStatus AND @sOrgPitTranStatus = 'T' AND @sDataSetLeaveCount > 0)
			--OR (@sOrgPitTranSMSRemark <> @sPitTranSMSRemark)
			) 
			AND @sPitTranSMSCount > 0 AND @sOrgPitTranStatus <> '' 
		BEGIN
			SET @sEditSMS = 'Y';
		END;
	END

	-- PitTranSMS
	;WITH ctePitTranSMS AS
	(
		SELECT
			0 AS RowID,
			vdsspt.RowID AS PitTranRID,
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


	-- #4.6 PitTranRoll
	IF @sIsexec_Roll = 'Y'
	BEGIN
		--insert CurrPitDate into PitTranRoll 11/6/2019 BY JOE
		;WITH ctePitTranRoll AS (
			SELECT
				TOP 1
				0 AS RowID,
				vdsspt.RowID AS PitTranRID,
				CASE WHEN vdsspt.InputType = 'SCM' OR (vdsspt.IsNextShiftCheckIn = 'Y' AND @sIsPitTranNewRowID = 'Y') THEN vdsspt.PitDate ELSE @sCurrPitDate END AS PitDate,
				dbo.fnUTC8Now() AS CrtTimestamp,
				ISNULL(ptr.Rolling, vdsspt.Rolling) AS Rolling,
				vdsspt.WinLoss,
				CASE WHEN vdsspt.InputType = 'SCM' OR @sIsPitTranNewRowID = 'Y' THEN vdsspt.TableAmt ELSE ISNULL(@sLatestTableAmt, vdsspt.TableAmt) END AS TableAmt,
				ISNULL(vdsspt.TmpTableAmt, 0) AS TmpTableAmt,
				@sUUID AS UUID,
				'A' AS RecStatus,
				'N' AS IsShiftSum,
				vdsspt.UpdBy,
				ISNULL(CONVERT(DATETIME2(7), @pPitTranRollUpdDTStr), vdsspt.UpdDT) AS UpdDT,
				'I' AS RecordState
			FROM @vDataSet_SetPitTran vdsspt
			LEFT JOIN dbo.PitTranRoll ptr 
				ON ptr.PitTranRID = vdsspt.RowID 
				AND ptr.RecStatus = 'A' 
				AND ptr.IsShiftSum = 'N'

			UNION ALL
            
			SELECT
				ptr.RowID,
				ptr.PitTranRID,
				ptr.PitDate,
				ptr.CrtTimestamp,
				ptr.Rolling,
				ptr.WinLoss,
				ptr.TableAmt,
				ISNULL(ptr.TmpTableAmt, 0) AS TmpTableAmt,
				ptr.UUID,
				'T' AS RecStatus,
				ptr.IsShiftSum,
				ptr.UpdBy,
				ptr.UpdDT,
				'U' AS RecordState
			FROM @vDataSet_SetPitTran vdsspt
			INNER JOIN dbo.PitTranRoll ptr
				ON ptr.PitTranRID = vdsspt.RowID
			WHERE
				ptr.RecStatus = 'A'
				AND ptr.IsShiftSum = 'N'		
		)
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
			cpr.RowID,
            cpr.PitTranRID,
            cpr.PitDate,
            cpr.CrtTimestamp,
            cpr.Rolling,
            cpr.WinLoss,
            cpr.TableAmt,
            cpr.TmpTableAmt,
            cpr.UUID,
            cpr.RecStatus,
            cpr.IsShiftSum,
            cpr.UpdBy,
            cpr.UpdDT,
            cpr.RecordState 
		FROM ctePitTranRoll cpr
	END


	-- #4.7 PitTranSeat
	IF @sIsexec_Seat = 'Y'
    BEGIN
        ;WITH ctePitTranSeat AS
        (
            SELECT
				TOP 1
                0 AS RowID,
                vdsspt.RowID AS PitTranRID,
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
                ISNULL(CONVERT(DATETIME2(7),@pPitTranSeatUpdDTStr), vdsspt.UpdDT) AS UpdDT,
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
                pts.UpdDT,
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
            cpts.UpdDT,
            cpts.RecordState
        FROM ctePitTranSeat cpts;
    END;


	-- #4.8 PitTranCapital
	IF @sIsexec_Capital = 'Y'
    BEGIN
        ;WITH ctePitTranCapital AS
        (
            SELECT
                0 AS RowID,
                vdssptc.PitTranRID AS PitTranRID,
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
                '' AS VoidUUID,
                NULL AS VoidBy,
                NULL AS VoidDT,
                'I' AS RecordState
            FROM @vDataSet_SetPitTranCapital vdssptc
            WHERE
                vdssptc.RowID = 0
                AND vdssptc.RecordState = 'I'

            UNION ALL

            SELECT
                ptc.RowID,
                ptc.PitTranRID,
                ptc.SeqNo,
                ptc.PitDate,
                ptc.CrtTimestamp,
                ptc.RecType,
                ptc.LeaveAction,
                ptc.Amt,
                ptc.AmtType,
                ptc.IsAddCapital,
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
                AND vdssptc.RecordState = 'D'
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
        FROM ctePitTranCapital cptc
	END


	-- #5	接觸logic 
	-- 最近旅程有投訴之客人
	-- 股東身份/黑卡身份/鉑金咭
	-- 當天生日
	-- 60天或以上未進場
	-- 500萬本金開工 (X)
	-- 200萬本金開工 2021-04-19 OP#43572, 場面開工本金接觸條件更改
	-- 批額戶口首次本廳(不限本金金額)
	-- 新開戶
	-- 首次集團
	
	IF (SELECT TOP 1 spt.IsEnableContact FROM #sPitTran spt) = 'N'
	BEGIN
		-- 最近旅程有投訴之客人
		;WITH cteComplaint AS (
			SELECT 
				DISTINCT
				ec.wAgentCodeIn
			FROM CRM.dbo.eComplaint ec
			INNER JOIN Rollsmary.dbo.eTrip et
				ON et.wAgentCodeIn = ec.wAgentCodeIn
			INNER JOIN #sPitTran spt
				ON ec.wAgentCodeIn = spt.AgentCodeIn
			WHERE 
				ec.wStatus = 'A' 
				AND spt.RowID = 0
				AND spt.IsEnableContact = 'N'
				AND ec.wTranDt >= @sCheckDate
				AND (
					(@sCheckDate < et.wStartDateTime AND @sNow > et.wStartDateTime)
					OR (@sCheckDate > et.wStartDateTime AND @sCheckDate < et.wEndDateTime))
		)
		UPDATE spt SET spt.IsEnableContact = 'Y', spt.ContactType = 'COMPLAINCUSTOMER'
		FROM cteComplaint cct
		INNER JOIN #sPitTran spt
			ON cct.wAgentCodeIn = spt.AgentCodeIn
		


		-- 股東身份/黑卡身份/鉑金咭
		UPDATE spt SET spt.IsEnableContact = 'Y', spt.ContactType = 'SHAREBLACKORPLAT_' + ma.wAccountType
		FROM #sPitTran spt
		INNER JOIN RollsMary.dbo.magent ma 
			ON spt.AgentCodeIn = ma.wAgentCodeIn
		WHERE 
			ma.wAccountType IN ('S01', 'S02', 'A04', 'G04', 'G05', 'G06')
			AND spt.RowID = 0
			AND spt.IsEnableContact = 'N'


		-- 當天生日
		UPDATE spt SET spt.IsEnableContact = 'Y', spt.ContactType = 'BIRTHDAY'
		FROM #sPitTran spt
		INNER JOIN RollsMary.dbo.mAgent ma
			ON spt.AgentCodeIn = ma.wAgentCodeIn
		WHERE
			spt.IsEnableContact = 'N'
			AND spt.RowID = 0
			AND CASE WHEN ma.wBirthDate IS NULL THEN '' ELSE RIGHT('00' + CAST(MONTH(ma.wBirthDate) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(ma.wBirthDate) AS VARCHAR(2)), 2) END = 
				RIGHT('00' + CAST(MONTH(@sNow) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(@sNow) AS VARCHAR(2)), 2)
		

		-- 60天或以上未進場
		;WITH cteLastCheckIn AS (
			SELECT 
				pt.AgentCodeIn,
				MAX(pt.PitDate) AS PitDate
			FROM #sPitTran spt
			INNER JOIN dbo.PitTran pt
				ON pt.AgentCodeIn = spt.AgentCodeIn
			WHERE
				pt.RecStatus IN ('A', 'T')
				AND spt.RowID = 0
				AND spt.IsEnableContact = 'N'
			GROUP BY 
				pt.AgentCodeIn
		)
		UPDATE spt 
		SET spt.IsEnableContact = 'Y', spt.ContactType = '60DAYSNOCHECKIN'
		FROM #sPitTran spt
		INNER JOIN cteLastCheckIn cli
			ON cli.AgentCodeIn = spt.AgentCodeIn
		WHERE 
			DATEDIFF(DAY, cli.PitDate, spt.PitDate) >= 60
			AND spt.IsEnableContact = 'N'


		-- 500萬本金開工
		;WITH cteCurrList AS (
			SELECT 
				wCurr AS CurrCode,
				wToCurr AS ToCurrCode,		
				ISNULL(wFxRate,1) AS FxRate
			FROM RollsMary.dbo.fnGetCurrListByDate('','HKD', @sNow)
		)
		UPDATE spt 
		SET spt.IsEnableContact = 'Y', spt.ContactType = '200CAPITALCHECKIN'--spt.ContactType = '500CAPITALCHECKIN'
		FROM #sPitTran spt
		LEFT JOIN cteCurrList ccl
			ON ccl.CurrCode = spt.CurrCode
		WHERE
			(@sTotalCapitalAmt * ISNULL(ccl.FxRate, 0)) >= 2000000--5000000
			AND spt.IsEnableContact = 'N'


		-- 批額戶口首次本廳(不限本金金額)
		;WITH cteIOURolling AS (
			SELECT 
				spt.AgentCodeIn,
				SUM(ertdr.wRollRatio) AS Rolling
			FROM #sPitTran spt
			INNER JOIN RollsMary.dbo.eRollTranDtl ertd
				ON spt.RollTranNo = ertd.wTranNo
			INNER JOIN RollsMary.dbo.eRollTranDtlRatio ertdr
				ON ertd.RowID = ertdr.wReferRID
				AND ertdr.wRollRatio > 0
			LEFT JOIN dbo.PitTran pt
				ON pt.CompNo = spt.CompNo
				AND pt.AgentCodeIn = spt.AgentCodeIn
				AND pt.AgentCodeIn = spt.AgentCodeIn
			WHERE
				ertdr.wRollTypeCode IN ('I', 'CI', 'S', 'MI')
				AND spt.RowID = 0
				AND spt.IsEnableContact = 'N'
				AND pt.RowID IS NULL
			GROUP BY 
				spt.AgentCodeIn
		)
		UPDATE spt
		SET IsEnableContact = 'Y', spt.ContactType = 'FIRSTCREDITCHECKIN'
		FROM #sPitTran spt
		INNER JOIN cteIOURolling cir
			ON cir.AgentCodeIn = spt.AgentCodeIn
		WHERE 
			cir.Rolling > 0
			AND spt.IsEnableContact = 'N'
		

		-- 新開戶
		UPDATE spt 
		SET IsEnableContact = 'Y', spt.ContactType = 'NEWAGENT'
		FROM #sPitTran spt
		INNER JOIN RollsMary.dbo.mAgent ma
			ON spt.AgentCodeIn = ma.wAgentCodeIn
		WHERE 
			spt.RowID = 0
			AND spt.IsEnableContact = 'N'
			AND CAST(ma.wCreateDate AS DATE) = CAST(@sNow AS DATE)


		-- 首次集團
		UPDATE spt 
		SET IsEnableContact = 'Y', spt.ContactType = 'FIRSTCHECKIN'
		FROM #sPitTran spt
		LEFT JOIN dbo.PitTran pt
			ON pt.AgentCodeIn = spt.AgentCodeIn
			AND pt.RecStatus <> 'D'
		WHERE 
			pt.RowID IS NULL
			AND spt.RowID = 0
			AND spt.IsEnableContact = 'N'

		-- OP# 45147 當沒有中接觸類型條件時，新增接觸類型 (其他)
		UPDATE spt
		SET IsEnableContact = 'Y', spt.ContactType = 'OTHERS'
		FROM #sPitTran spt
		WHERE
		spt.IsEnableContact = 'N'

	END	



	BEGIN TRY
		--frontend pass既更期唔UPDATE就要refresh

		
		IF (SELECT COUNT(vdsspt.RowID) FROM @vDataSet_SetPitTran AS vdsspt 			
			WHERE 
				vdsspt.CurrPitDate != @sCurrPitDate ) > 0 
			AND @sIsNextShiftCheckIn != 'Y' -- OP#568 下更入場狀態判斷  下更入場 = Y 本更入場 = N
		BEGIN
            SET @pErrCode = 1098;
            SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
            RAISERROR(@pErrMsg, 11, 1);
        END;
		
		
		IF (SELECT COUNT(spt.RowID) FROM #sPitTran spt
			INNER JOIN dbo.PitTran pt
				ON pt.RowID = spt.RowID
			WHERE 
				pt.RecStatus = 'T' AND spt.RecStatus = 'A') > 0
		BEGIN
            SET @pErrCode = 1099;
            SET @pErrMsg = N'客人已離場, 請更新數據';
            RAISERROR(@pErrMsg, 11, 1);
        END;

		-- Try to make the transaction scope as small as possible to reduce locking
		IF (SELECT ISNULL(spt.AgentCodeIn, '') FROM #sPitTran spt) = ''
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = N'戶口尚未輸入';
			RAISERROR(@pErrMsg, 11, 1);
		END;

		IF (SELECT COUNT(spt.RowID) FROM #sPitTran spt WHERE spt.CheckOutDT < spt.CheckInDT) > 0
		BEGIN
			SET @pErrCode = 1002;
			SET @pErrMsg = N'離場時間不能早過入場時間.';
			RAISERROR(@pErrMsg, 11, 1);
		END;		

		--如果PitTranCust無野, 唔俾save
		IF @sIsexec_Cust = 'N' AND @sActionType_Tran = 'I'
		BEGIN
			SET @pErrCode = 1003;
			SET @pErrMsg = N'操作人/客人資料尚未輸入';
			RAISERROR(@pErrMsg, 11, 1);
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
            SET @pErrCode = 1004;
            SET @pErrMsg = N'這位置已有客人, 請重新選擇';
            RAISERROR(@pErrMsg, 11, 1);
        END;

		IF (
			SELECT
				COUNT(pt.RowID)
			FROM dbo.PitTran pt
			INNER JOIN #sPitTran AS spt
				ON pt.RowID = spt.RowID AND DATEDIFF(SECOND, pt.UpdDT, spt.UpdDT) <> 0
		   ) > 0
		   AND @sActionType_Tran = 'U'
		BEGIN
			SET @pErrCode = 1005;
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR(@pErrMsg, 11, 1);
		END;
		
		-- checking added on 21/07/2020
		IF @sIsexec_Customer = 'Y' AND @sExistCust = 'N'
		BEGIN
			IF (SELECT COUNT(1) FROM @vDataSet_SetCustomerID AS vdssci) = 0
			BEGIN
				SET @pErrCode = 3019;
				SET @pErrMsg = N'請填寫證件資料';
				RAISERROR(@pErrMsg, 11, 1);
			END


			SELECT TOP 1 @sDuplicateIDType = IDType FROM @vDataSet_SetCustomerID 
			GROUP BY IDType
			HAVING COUNT(1) > 1 

			IF ( @sDuplicateIDType <> '')
			BEGIN
				SET @pErrCode = 3020;
				SET @pErrMsg = N'證件重覆 '+ @sDuplicateIDType;
				RAISERROR(@pErrMsg, 11, 1);
			END

			IF (SELECT COUNT(1) FROM @vDataSet_SetCustomerID AS vdssci
			INNER JOIN dbo.CustomerID AS ci
			ON vdssci.IDNo = ci.IDNo
			WHERE 
			ci.RecStatus = 'A'
			-- 2020/11/30 轉返做全世界都要check 
			--AND ci.IDType IN ('CNID', 'MOID', 'HKID', 'ID') 
			--AND vdssci.IDType IN ('CNID', 'MOID', 'HKID', 'ID') 
			) > 0 
			BEGIN
			    SET @pErrCode = 3021;
				SET @pErrMsg = N'證件號碼已被登記, 請通知主管處理';
				RAISERROR(@pErrMsg, 11, 1);
			END

			-- CHECK 埋REQUEST 自己有冇大細楷DUPLICATE (e.g. upperID1, Upperid1), 暫時 FRONTEND 未HANDLE , 幫佢BLOCK 左先
			IF (SELECT COUNT(1) FROM @vDataSet_SetCustomerID AS vdssci
			INNER JOIN @vDataSet_SetCustomerID AS vdssci2
				ON vdssci.IDNo = vdssci2.IDNo
			WHERE vdssci.IDType <> vdssci2.IDType
			) > 0 
			BEGIN
			    SET @pErrCode = 3022;
				SET @pErrMsg = N'保存失敗, 身份證類別的證件號碼重覆, 請檢查後重新提交';
				RAISERROR(@pErrMsg, 11, 1);
			END

		END

		-- 如果場面有新增本金係C類型的話, 就Check返一條龍WithdrawRatio
		SELECT @sRollTranNo = RollTranNo FROM @vDataSet_SetPitTran
		IF (SELECT COUNT(*) FROM #sPitTranCapital sptc WHERE sptc.RowID = 0 AND sptc.RecType = 'CAPITAL' AND sptc.AmtType IN ('C', 'WC', 'CC', 'CA')) > 0 AND @sRollTranNo != '' AND @sIsCheckWithdrawRatio = 'Y' -- C, WC, 卡C, 現
		BEGIN
			INSERT INTO #sWithdrawRatio
			(
			    wBatchGuid,
			    wSCC_Capital_before,
			    wSCC_Capital_after
			)
			EXEC RollsMary.spq.GetRollingCentreWithdrawRatio @pBatchGuid = '', -- varchar(30)
                                       @pTranNo = @sRollTranNo     -- varchar(14)

			IF (SELECT COUNT(*) FROM #sWithdrawRatio swr WHERE swr.wBatchGuid != '' AND (swr.wSCC_Capital_after IS NULL OR swr.wSCC_Capital_before IS NULL)) > 0
			BEGIN
				SET @pErrCode = 9001;
				SET @pErrMsg = N'帳房一條龍沒有提存卡操作，是否確認本金類型為C?';
				RAISERROR(@pErrMsg, 11, 1);
			END
		END

		IF (SELECT COUNT(vdssptc.RowID) FROM @vDataSet_SetPitTranCust vdssptc WHERE vdssptc.IsCust = 'Y') = 0 AND @sIsexec_Cust = 'Y'
			BEGIN
				SET @pErrCode = 9002;
				SET @pErrMsg = N'找不到客人，請重新填寫客人';
				RAISERROR(@pErrMsg, 11, 1);
			END 

		--OP#45405,本金不能為空
		IF (SELECT COUNT(1) FROM  #sPitTranCapital pc WHERE pc.amt > 0) = 0 --new is empty
			AND (SELECT COUNT(1) FROM dbo.PitTranCapital p WHERE p.PitTranRID = @sPitTranRID AND p.Amt > 0 AND p.RecType = 'CAPITAL') = 0 -- old IS empty
			--total 本金不能為空 handle by frontend
		BEGIN
			SET @pErrCode = 9003;
			SET @pErrMsg = N'本金不能為空';
			RAISERROR(@pErrMsg, 11, 1);
		END

		-- check 自賭功能, OP#44318 -- 17/11/2021 UAT 唔上住
        IF (@sIsSelfPlay = 'Y' AND @sIsexec_Cust = 'Y')
        BEGIN

            --全授權人
			;WITH
			cust AS 
				(	SELECT DISTINCT ReferRID 
					FROM @vDataSet_SetPitTranCust 
					WHERE CustType IN ( 'AUTH' ) AND ReferRID <> 0
				),
            cteAllAuth AS
               (   SELECT         maaa.wAgentCodeIn
                   FROM           RollsMary.dbo.mAgentAuthAccess maaa
                       INNER JOIN cust c
                                  ON maaa.wAgentCodeIn = CONVERT( VARCHAR(14), c.ReferRID )
                       LEFT JOIN  RollsMary.dbo.mLookUp mlu
                                  ON maaa.wAuTypeCode = mlu.wCode
                   WHERE          mlu.wCode IN ( 'AU_COMM', 'AU_IOU', 'AU_STORE' ) --有**取佣,取存碼,簽貸款**權限之授權人為全授權
                              AND maaa.wValue = 'Y'
                   GROUP BY       maaa.wAgentCodeIn
                   HAVING         COUNT( 1 ) = 3)
            SELECT        @sIsValidCust
                = CASE WHEN SUM( CASE WHEN pc.IsCust = 'Y' THEN 1 ELSE 0 END ) = 0 THEN 'Y'
                       WHEN SUM(
                                CASE WHEN pc.IsCust = 'Y'
                                           AND pc.RecordState <> 'D' --not delete
                                      AND NOT (pc.CustType IN ( 'OWNER', 'BOSS' )
                                                OR (pc.CustType = 'AUTH'
                                                     AND pc.ReferRID <> 0
                                                     AND aa.wAgentCodeIn IS NOT NULL)) THEN 1 ELSE 0 END ) = 0 THEN 'Y' ELSE
                                                                                                                            'N' END,
                          @sIsValidPitAuth
                              = CASE WHEN SUM( CASE WHEN pc.IsCust = 'N' THEN 1 ELSE 0 END ) = 0 THEN 'Y'
                                     WHEN SUM(
                                              CASE WHEN pc.IsCust = 'N'
                                                         AND pc.RecordState <> 'D'
                                                         AND ((@sPitAuthType = 'AUTH'
                                                                AND NOT (pc.CustType = 'AUTH'
                                                                          AND pc.ReferRID <> 0
                                                                          AND aa.wAgentCodeIn IS NOT NULL))
                                                               OR ((@sPitAuthType = 'OWNER' OR @sPitAuthType = 'BOSS')
                                                                    AND NOT (pc.CustType IN ( 'OWNER', 'BOSS' )))) THEN 1 ELSE
                                                                                                                              0 END ) = 0 THEN
                                         'Y' ELSE 'N' END
            FROM          @vDataSet_SetPitTranCust pc
                LEFT JOIN cteAllAuth aa
                          ON aa.wAgentCodeIn = CONVERT( VARCHAR(14), pc.ReferRID );

            -- check 當選擇授權人+自賭時，右邊操作人只會顯示有全授權的授權人，客人版面顯示戶主+幕佬+全授權的授權人
            IF (@sPitAuthType = 'AUTH') AND NOT (@sIsValidPitAuth = 'Y' AND @sIsValidCust = 'Y')
            BEGIN
                SET @pErrCode = 9004;
                SELECT @pErrMsg = N'當選擇授權人+自賭時，操作人只能是全授權的授權人， 客人只能是戶主+幕佬+全授權的授權人';
                RAISERROR( @pErrMsg, 11, 1 );
            END;
            ELSE
            -- check 當選擇戶主/幕佬+自賭時，右邊操作人只會顯示有戶主+幕佬，客人版面顯示戶主+幕佬+全授權的授權人
            IF (@sPitAuthType = 'OWNER' OR @sPitAuthType = 'BOSS')
           AND NOT (@sIsValidPitAuth = 'Y' AND @sIsValidCust = 'Y')
            BEGIN
                SET @pErrCode = 9005;
                SELECT @pErrMsg = N'當選擇戶主/幕佬+自賭時，操作人只能是戶主+幕佬，客人只能是戶主+幕佬+全授權的授權人';
                RAISERROR( @pErrMsg, 11, 1 );
            END;
            ELSE
            -- check 當選擇沒有操作人+自賭時，右邊操作人不顯示，客人版面顯示戶主+幕佬+全授權的授權人
            IF (@sPitAuthType = 'NONE') AND (@sIsValidCust <> 'Y' OR (SELECT COUNT(1) FROM @vDataSet_SetPitTranCust WHERE IsCust = 'N' AND RecordState <> 'D') > 0 )
            BEGIN
                SET @pErrCode = 9006;
                SELECT @pErrMsg = N'當選擇沒有操作人+自賭時，沒有操作人，客人只能是戶主+幕佬+全授權的授權人';
                RAISERROR( @pErrMsg, 11, 1 );
            END;
        END;

		-- Check 重覆新增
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
			SELECT
				TOP 1
				pt.AgentCodeIn,
				ptc.CustName,
				CASE WHEN ISNULL(pts.SeatID, 0) = 0 THEN N'企' ELSE CONVERT(VARCHAR(2), pts.SeatID) END,
				ISNULL(mt.wTableCName, ''),
				CASE WHEN ISNULL(vdsspt.SeatID, 0) = 0 THEN N'企' ELSE CONVERT(VARCHAR(2), vdsspt.SeatID) END,
				ISNULL(mt2.wTableCName, '')
			FROM dbo.PitTran pt
			INNER JOIN @vDataSet_SetPitTran vdsspt
				ON vdsspt.CompNo = pt.CompNo 
				AND vdsspt.CageCodeIn = pt.CageCodeIn
				AND vdsspt.AgentCodeIn = pt.AgentCodeIn 
				AND vdsspt.RowID = 0 
				AND pt.RecStatus = 'A'			   
			INNER JOIN dbo.PitTranCust ptc 
				ON ptc.PitTranRID = pt.RowID 
			INNER JOIN @vDataSet_SetPitTranCust vdssptc 
				ON vdssptc.CustName = ptc.CustName
			LEFT JOIN dbo.PitTranSeat pts 
				ON pts.PitTranRID = ptc.PitTranRID 
				AND pts.RecStatus = 'A'
			LEFT JOIN RollsMary.dbo.mTable mt 
				ON mt.RowID = pts.TableRID
				AND mt.wCompNo = vdsspt.CompNo 
				AND mt.wCageCodeIn = vdsspt.CageCodeIn
			LEFT JOIN RollsMary.dbo.mTable mt2 
				ON mt2.RowID = vdsspt.TableRID
				AND mt2.wCompNo = vdsspt.CompNo 
				AND mt2.wCageCodeIn = vdsspt.CageCodeIn

		
			IF (SELECT COUNT(AgentCodeIn) FROM #sDuplicateCustCheck) > 0
			BEGIN
				SET @pErrCode = 9000;
				SELECT @pErrMsg = N'客人'+ sdcc.CustName + N' 已新增到'+sdcc.ExistCustTableCName+ '(' + sdcc.ExistCustSeatID +N'), 是否新增同名客人到'+ sdcc.TableCName + '(' + sdcc.SeatID +')' FROM #sDuplicateCustCheck sdcc
				RAISERROR(@pErrMsg, 11, 1);	
			END;
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		-- #6	Start Insert Table		
		IF @sIsPitTranNewRowID = 'N' AND @sEnablePitLog = 'Y' BEGIN
			INSERT INTO @sOrgPitTranLog
			(
			    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
				LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
				Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
				IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			)
			EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID


		END


		-- #6.1 PitTran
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
				spt.IsEnableContact,
				spt.ContactType,
				spt.IsAnonymous,
				spt.AnonymousName,
				spt.MemberClubCode,
				spt.MemberCodeID,
				spt.PitRemark -- added on 05/11/2021
			FROM #sPitTran AS spt
			FOR XML RAW('Record'), ROOT('DataSet')
		);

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
			SET @pErrCode = 3001
			RAISERROR(@pErrMsg, 16, 1);
		END;

		-- update PitTranRid
		SELECT @sPitTranRID = PitTranRowID FROM @PitTranRowId;
		UPDATE #sPitTran SET RowID = @sPitTranRID;

		UPDATE sptc SET sptc.PitTranRID = @sPitTranRID
		FROM #sPitTranCust sptc WHERE sptc.PitTranRID = 0

		UPDATE spts SET spts.PitTranRID = @sPitTranRID
		FROM #sPitTranSMS spts WHERE spts.PitTranRID = 0

		UPDATE sptr SET sptr.PitTranRID = @sPitTranRID
		FROM #sPitTranRoll sptr WHERE sptr.PitTranRID = 0

		UPDATE spts SET spts.PitTranRID = @sPitTranRID
		FROM #sPitTranSeat spts WHERE spts.PitTranRID = 0

		UPDATE sptc SET sptc.PitTranRID = @sPitTranRID
		FROM #sPitTranCapital sptc WHERE sptc.PitTranRID = 0

		IF @sIsexec_Customer = 'Y'
		BEGIN
			IF @sExistCust = 'N'
			BEGIN
				-- #6.2 Customer
				SET @sXML_Customer = '';
				SELECT @sXML_Customer = (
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
							sc.ProvinceCode,
							sc.CityCode,
							sc.CountyCode,
							sc.Remark,
							sc.RecStatus,
							sc.UpdBy,
							sc.UpdDt
						FROM #sCustomer sc
						FOR XML RAW('Record'), ROOT('DataSet')
					);

				INSERT INTO @CustomerRowId
				(
					RowID
				)
				EXEC spa.SetCustomer
					@pXML = @sXML_Customer,               -- xml
					@pActionType = 'I', --char
					@pMainCompNo = @pMainCompNo,          -- int
					@pTestMode = @pTestMode,              --int
					@pNonceToken = '',                    -- varchar(64)
					@pErrCode = @pErrCode OUTPUT,         -- int
					@pErrMsg = @pErrMsg OUTPUT;           -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					SET @pErrCode = 3002
					RAISERROR(@pErrMsg, 16, 1);
				END;

				SELECT @sCustomerRID = RowID FROM @CustomerRowId;

				UPDATE vdsspc SET vdsspc.CustomerRID = @sCustomerRID
				FROM @vDataSet_SetCustomer vdsspc;

				UPDATE vscmc SET vscmc.CustomerRID = @sCustomerRID
				FROM @vDataSet_SetCustomerMemberClub vscmc
				WHERE vscmc.CustomerRID = 0

				UPDATE vdsce SET vdsce.CustomerRID = @sCustomerRID
				FROM @vDataSet_SetCustomerExt vdsce
				WHERE vdsce.CustomerRID = 0

				UPDATE sptc SET sptc.ReferRID = @sCustomerRID
				FROM #sPitTranCust sptc
				WHERE sptc.CustType = 'CUST' AND sptc.ReferRID = 0

				UPDATE
					vdssp
				SET
					vdssp.RefRid = @sCustomerRID
				FROM @vDataSet_SetPreference vdssp
				WHERE
					vdssp.IsAgent = 'N'
					AND vdssp.RowID = 0
					AND vdssp.RefRid = 0;


				-- #6.3 CustomerID


				SET @sXML_CustomerID = '';
				SELECT @sXML_CustomerID = (
						SELECT
						0 AS RowID,
                        @sCustomerRID AS CustomerRID,
						@sUpdDT AS CrtTimestamp,
                        vdssci.IDType,
                        vdssci.IDNo,
						'' AS IDNationality,
                        vdssci.IDName,
						'A' AS RecStatus,
                        vdssci.UpdBy,
						@sUpdDT AS UpdDT,
                        'I' AS RecordState
						FROM @vDataSet_SetCustomerID AS vdssci
						FOR XML RAW('Record'), ROOT('DataSet')

					);

				EXEC spa.SetCustomerID
					@pXML = @sXML_CustomerID,               -- xml
					@pMainCompNo = @pMainCompNo,            -- int
					@pTestMode = @pTestMode,                -- int
					@pIsReturnRID = 'N',                    -- char(1)
					@pNonceToken = '',                      -- varchar(64)
					@pErrCode = @pErrCode OUTPUT,           -- int
					@pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					SET @pErrCode = 3003
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END;

			-- 6.4 CustomerRelate
			SET @sXML_CustomerRelate = '';
			SELECT @sXML_CustomerRelate = (
					SELECT
						vdsspc.CustomerRID,
						vdsspc.AgentCodeIn,
						vdsspc.RecStatus,
						'OTHER' AS RecType,
						vdsspc.UpdBy,
						@sUpdDT AS UpdDT,
						CASE WHEN vdsspc.RowID = 0 OR cr.CustomerRID IS NULL THEN 'I' ELSE 'U' END AS RecordState
					FROM @vDataSet_SetCustomer vdsspc
					LEFT JOIN dbo.CustomerRelate cr
						ON vdsspc.CustomerRID = cr.CustomerRID
						AND cr.AgentCodeIn = vdsspc.AgentCodeIn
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
				SET @pErrCode = 3004
				RAISERROR(@pErrMsg, 16, 1);
			END;

			-- 6.5 CustomerMemberClub
			SET @sXML_CustomerMemberClub = '';
			SELECT @sXML_CustomerMemberClub = (
						SELECT
							vdsscmc.CustomerRID,
							vdsscmc.MemberClubCode,
							vdsscmc.MemberCodeID,
							vdsscmc.RecStatus AS RecStatus,
							vdsscmc.UpdBy,
							vdsscmc.Remark,
							@sUpdDT AS UpdDT,
							CASE WHEN cmc.MemberCodeID IS NULL THEN 'I' ELSE 'U' END AS RecordState
						FROM @vDataSet_SetCustomerMemberClub vdsscmc
						LEFT JOIN dbo.CustomerMemberClub cmc
							ON cmc.CustomerRID = vdsscmc.CustomerRID
							AND cmc.MemberClubCode = vdsscmc.MemberClubCode
						FOR XML RAW('Record'), ROOT('DataSet')
					);

			IF @sIsexec_Member = 'Y'
			BEGIN
				EXEC spa.SetCustomerMemberClub
					@pXML = @sXML_CustomerMemberClub, -- xml
					@pMainCompNo = @pMainCompNo,      -- int
					@pTestMode = @pTestMode,          --int
					@pNonceToken = '',                -- varchar(64)
					@pErrCode = @pErrCode OUTPUT,     -- int
					@pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					SET @pErrCode = 3005
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END


			-- 6.6 CustomerExt
			SET @sXML_CustomerExt = '';
			SELECT @sXML_CustomerExt = (
					SELECT 
						ISNULL(ce.RowID, 0) AS RowID,
						vdssce.CustomerRID,
						vdssce.ExtType,
						vdssce.ExtValue,
						vdssc.UpdBy,
						vdssc.UpdDT,
						CASE WHEN ce.ExtValue IS NULL THEN 'I' ELSE 'U' END RecordState
					FROM @vDataSet_SetCustomerExt vdssce
					INNER JOIN @vDataSet_SetCustomer vdssc
						ON vdssc.CustomerRID = vdssce.CustomerRID
					LEFT JOIN dbo.CustomerExt ce
						ON ce.CustomerRID = vdssce.CustomerRID
						AND ce.ExtType = vdssce.ExtType
					WHERE vdssce.RecordState = 'I'
					FOR XML RAW('Record'), ROOT('DataSet')
				);

			IF @sIsexec_CustomerExt = 'Y'
			BEGIN
				EXEC spa.SetCustomerExt @pXML = @sXML_CustomerExt ,                 -- xml
										@pPitTranRID = @sPitTranRID, -- added on 21/01/2021
										@pMainCompNo = @pMainCompNo,   -- int
										@pTestMode = @pTestMode,       --int
										@pNonceToken = '',             -- varchar(64)
										@pErrCode = @pErrCode OUTPUT , -- int
										@pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					SET @pErrCode = 3006
					RAISERROR(@pErrMsg, 16, 1);
				END;				
			END
		END

		-- 6.7 PitTranCust
		SET @sXML_Cust = '';
		SELECT @sXML_Cust = (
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
					sptc.IsCust,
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
			SET @pErrCode = 3007
			RAISERROR(@pErrMsg, 16, 1);
		END;

		-- 6.8 PitTranSMS
		SET @sXML_SMS = '';
		SELECT @sXML_SMS = (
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
			SET @pErrCode = 3008
			RAISERROR(@pErrMsg, 16, 1);
		END;

		-- 6.9 PitTranRoll
		SELECT
			@sMaxPitTranRollDT = MAX(ptr.UpdDT)
		FROM dbo.PitTranRoll ptr
		INNER JOIN #sPitTranRoll AS sptr
			ON ptr.PitTranRID = sptr.PitTranRID
		WHERE
			ptr.IsShiftSum = 'N'
		GROUP BY
			ptr.PitTranRID

		IF (SELECT COUNT(sptr.RowID) FROM #sPitTranRoll sptr
			WHERE sptr.RecordState = 'I' AND sptr.UpdDT < @sMaxPitTranRollDT) > 0
		BEGIN
			SET @pErrCode = 1006;
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR(@pErrMsg, 11, 1);
		END
		
		SET @sXML_Roll = '';
		SELECT @sXML_Roll = (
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
					@sUpdDT AS UpdDT,
					sptr.RecordState
				FROM #sPitTranRoll sptr
				FOR XML RAW('Record'), ROOT('DataSet')
			);

		IF @sIsexec_Roll = 'Y'
		BEGIN
			EXEC spa.SetPitTranRoll
				@pXML = @sXML_Roll,           -- xml
				@pMainCompNo = @pMainCompNo,  -- int
				@pTestMode = @pTestMode,      --int
				@pNonceToken = '',            -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				SET @pErrCode = 3009;
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END;

		-- 6.10 PittranSeat
		SELECT
			@sMaxPitTranSeatDT = MAX(pts.UpdDT)
		FROM dbo.PitTranSeat pts
		INNER JOIN #sPitTranSeat spts
			ON pts.PitTranRID = spts.PitTranRID
		GROUP BY
			pts.PitTranRID

		--SELECT @pPitTranSeatUpdDT
		--SELECT * FROM #sPitTranSeat

		IF (SELECT COUNT(spts.RowID) FROM #sPitTranSeat spts
			WHERE spts.RecordState = 'I' AND spts.UpdDT < @sMaxPitTranSeatDT) > 0
		BEGIN
			SET @pErrCode = 1007;
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR(@pErrMsg, 11, 1);
		END

		SET @sXML_Seat = '';
		SELECT @sXML_Seat = (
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
					@sUpdDT AS UpdDT,
					spts.RecordState
				FROM #sPitTranSeat spts
				FOR XML RAW('Record'), ROOT('DataSet')
			);

		IF @sIsexec_Seat = 'Y'
		BEGIN
			EXEC spa.SetPitTranSeat
				@pXML = @sXML_Seat,           -- xml
				@pMainCompNo = @pMainCompNo,  -- int
				@pTestMode = @pTestMode,      --int
				@pNonceToken = '',            -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				SET @pErrCode = 3010;
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END;


		-- 6.11	PitTranCapital
		SET @sXML_Capital = '';
		SELECT @sXML_Capital = (
				SELECT
					sptc.RowID,
					sptc.PitTranRID,
					sptc.SeqNo,
					sptc.PitDate,
					sptc.CrtTimestamp,
					sptc.RecType,
					sptc.LeaveAction,
					sptc.Amt,
					sptc.AmtType,
					sptc.IsAddCapital,
					sptc.RecStatus,
					sptc.UUID,
					sptc.UpdBy,
					sptc.UpdDT,
					sptc.VoidUUID,
					sptc.VoidBy,
					sptc.VoidDT,
					sptc.RecordState
				FROM #sPitTranCapital AS sptc
				FOR XML RAW('Record'), ROOT('DataSet')
			);

		IF @sIsexec_Capital = 'Y'
		BEGIN
			EXEC spa.SetPitTranCapital
				@pXML = @sXML_Capital,        -- xml
				@pMainCompNo = @pMainCompNo,  -- int
				@pTestMode = @pTestMode,      --int
				@pNonceToken = '',            -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				SET @pErrCode = 3011;
				RAISERROR(@pErrMsg, 16, 1);
			END			
		END


		-- 6.12	Customer/Agent Preference
		IF @sIsexec_Preference = 'Y'
		BEGIN
			SET @sXML_CustomerPreference = '';
			SELECT @sXML_CustomerPreference = (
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
				SET @pErrCode = 3012;
				RAISERROR(@pErrMsg, 16, 1);
			END;

			SET @sXML_AgentPreference = '';
			SELECT @sXML_AgentPreference = (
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
				SET @pErrCode = 3013;
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END;

		-- 6.13	ProgramCentre
		-- call spa.SetProgramCentreDtl SUM all captial at create PitTran
		-- added on 17/01/2020
		IF (@sIsPitTranNewRowID = 'Y' AND @pProgramCentreRID <> 0)
		BEGIN
			DECLARE @sJson NVARCHAR(MAX) = '';
			SELECT @sJson = (	
				SELECT
					0 AS RowID,
					@sUpdDT AS CrtTimestamp,
					@pProgramCentreRID AS ProgramCentreRID,
					@sUUID AS UUID,
					'PitTran' AS RefTable, -- added on 20/01/2020
					spt.RowID AS RefRID,
					'' AS RefNo,
					'PIT' AS RecType,
					'' AS TranType,
					spt.CurrCode,
					0 AS Amount,
					'A' AS RecStatus,
					spt.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
				FROM #sPitTran spt
				FOR JSON PATH, INCLUDE_NULL_VALUES)
			
			EXEC spa.SetProgramCentreDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
											@pJson = @sJson,                 -- nvarchar(max)
											@pMainCompNo = @pMainCompNo,             -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				SET @pErrCode = 3014;
				RAISERROR(@pErrMsg, 16, 1);
			END;

			-- update Referrer start date
			SELECT @sReferrerRID = pc.ReferrerRID FROM dbo.ProgramCentre pc WHERE pc.RowID = @pProgramCentreRID AND pc.RecStatus IN ('P', 'R')

			IF 
				ISNULL(@sReferrerRID, 0) <> 0 AND 
				(SELECT r.StartDate FROM dbo.Referrer r WHERE r.RowID = @sReferrerRID) IS NULL
			BEGIN
				SET @sJson = ''
				SELECT @sJson = (
					SELECT 
						r.RowID,
                        r.CrtTimestamp,
                        r.ReferrerName,
                        r.BirthDate,
                        r.IDType,
                        r.IDNo,
                        @sUpdDT AS StartDate,
                        r.RecStatus,
                        r.UpdBy,
                        @sUpdDT AS UpdDT 
					FROM dbo.Referrer r
					WHERE r.RowID = @sReferrerRID
				FOR JSON PATH, INCLUDE_NULL_VALUES)

				EXEC spa.SetReferrer @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
				                     @pJson = @sJson,                 -- nvarchar(max)
				                     @pActionType = 'U',            -- char(1)
				                     @pMainCompNo = @pMainCompNo,             -- int
				                     @pIsReturnRID = 'N',           -- char(1)
				                     @pErrCode = @pErrCode OUTPUT, -- int
				                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
			END

			-- update dbo.ProgramCentre to recstatus : 'A'
			SET @sJson = ''
			SELECT @sJson = (	
				SELECT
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
					pc.BirthDate,
					'A' AS RecStatus,
					pc.CurrCode,
					pc.CapitalAmt,
					pc.StartDate,
					pc.EndDate,
					pc.ExpFreeAmt,
					pc.Remark,
					pc.ReferrerRID,
					pc.ReferrerRecStatus,
					pc.UpdBy,
					pc.UpdDT,
					'U' AS RecordState
				FROM dbo.ProgramCentre pc
				WHERE 
					RowID = @pProgramCentreRID
					AND pc.RecStatus IN ('P', 'R')
				FOR JSON PATH, INCLUDE_NULL_VALUES)				

			EXEC spa.SetProgramCentre @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
				                        @pJson = @sJson,                 -- nvarchar(max)
				                        @pMainCompNo = @pMainCompNo,             -- int
				                        @pIsReturnRID = 'N',           -- char(1)
				                        @pErrCode = @pErrCode OUTPUT, -- int
				                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				SET @pErrCode = 3015;
				RAISERROR(@pErrMsg, 16, 1);
			END;

		END


		-- #7	SMSQue
		IF @sIsSendSMS = 'Y' 
		BEGIN
			DECLARE @pIsSend CHAR(1),
					@sVarCompNo VARCHAR(10) = '',
					@sRowID VARCHAR(30) = '',
					@sVarUpdBy VARCHAR(30) = '',
					@sUpdUsrID VARCHAR(30) = ''

			SELECT @sVarCompNo = CONVERT(VARCHAR(10), @sCompNo);
			SELECT @sRowID = CONVERT(VARCHAR(30), @sPitTranRID);
			SELECT @sVarUpdBy = CONVERT(VARCHAR(30), @sUpdBy);
			SELECT @sUpdUsrID = CONVERT(VARCHAR(30), mu.wUsrId) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @sUpdBy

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
				AND CheckOutSMS = 'N'
				AND (
						CheckInSMS = 'Y'
						OR AddCapitalSMS = 'Y'
						OR EditSMS = 'Y'
					)
				
			EXEC spq.GetSMSPitTranTripChecking
				@pRowID = @sPitTranRID,     -- bigint
				@pUUID = @sUUID,            -- varchar(30)
				@pIsSend = @pIsSend OUTPUT; -- char(1)

			SELECT
				@sIsSetTripSMSQue = 'Y'
			--FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
			WHERE
				@sIsSetSMSQue = 'Y'
				AND @pIsSend = 'Y';
				--AND (
				--		wAgentIdentity = 'GAMBLERS'
				--		OR wAgentIdentity = 'CREDIT_GAMBLERS'
				--	);

			SELECT
				@sIsSetMDTripSMSQue = 'Y'
			--FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
			WHERE
				@sIsSetSMSQue = 'Y'
				AND @pIsSend = 'Y';
				--AND (
				--		wAgentIdentity = 'GAMBLERS'
				--		OR wAgentIdentity = 'CREDIT_GAMBLERS'
				--	);

			IF EXISTS (
				SELECT 1 
				FROM RollsMary.dbo.mAgent ma
				INNER JOIN RollsMary.dbo.mAgentFollow AS maf ON maf.wAgentCodeIn = ma.wAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''
				INNER JOIN RollsMary.dbo.mDepartment AS md ON md.wCode = 'DEVELOP' AND md.RowID = maf.wDeptRid
				WHERE ma.wAgentCodeIn = @sAgentCodeIn AND wAgentLevel = 3 AND ma.wAgentType = 'GAMBLERS'
			) AND EXISTS (
				SELECT 1
				FROM RollsMary.dbo.mCage cage
				INNER JOIN RollsMary.dbo.mCompany comp ON comp.wCompNo = cage.wCompNo
				WHERE cage.wCageCodeIn = @sCageCodeIn AND comp.wLocation = 'macau'
			) AND @sCheckInSMS = 'Y' AND @sEditSMS = 'N'/*AND @sCheckOutSMS <> 'Y' AND @sAddCapitalSMS <> 'Y'*/
			BEGIN
				SET @sIsSetCheckInSMSQue = 'Y'
			END

			--#43345,離場更正訊息發送條件修改,加入 修改訊息備註或場面備註
			BEGIN
                IF @sCheckOutSMS = 'Y' AND ( @sOrgPitRemark <> @sPitRemark OR @sOrgPitTranSMSRemark <> @sPitTranSMSRemark)
                    SELECT @sEditSMS = 'Y', @sIsSetSMSQue = 'Y';
            END;
			IF @sDataSetCapitalCount > 0 OR @sOrgPitTranStatus <> @sPitTranStatus OR (@sPitTranStatus = 'T' AND @sDataSetLeaveCount > 0) 
				 OR @sOrgPitRemark <> @sPitRemark OR @sOrgPitTranSMSRemark <> @sPitTranSMSRemark--#43345,離場更正訊息發送條件修改
			BEGIN
				IF (SELECT COUNT(1) FROM @vDataSet_SetPitTran AS vdsspt) > 1 
				BEGIN
					DECLARE 
						@sRtnCodeLog1 INT,
						@sErrMessageLog1 NVARCHAR(4000),
						@slogMsg NVARCHAR(2000);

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
												@sRowID AS ReferRID,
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

					IF (@sCheckInSMS = 'Y' AND @sEditSMS = 'N')
					BEGIN
						EXEC RollsMary.spa.SetQueProcsSMSQuickIOUNotice @pAgentCodeIn = @sAgentCodeIn, @pRollTranNo = @sRollTranNo, @pPitTranRID = @sPitTranRID 
					END

					IF EXISTS(SELECT 1 FROM #sPitTranSMS WHERE RecStatus = 'A' AND CheckInSMS = 'Y' AND EditSMS = 'N')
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
								@sRowID							AS ReferRID,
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

						-- OP#44317, 關聯欠M訊息條件優化, duplicate sent v2
						SET @sJsonRelatedAgentSMSQueRequest
							= N'{"pSMSType":"PITTRAN_RELATED_AGENT_V2","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"' + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'
								+ @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

						SET @sXML_RelatedAgentSMSQue =
						(
							SELECT --TOP 1
								0								AS RowID,
								vdsspt.CompNo					AS CompNo,
								'PITTRAN_RELATED_AGENT_V2'			AS SMSType,
								@sRowID							AS ReferRID,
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
												@sRowID AS ReferRID,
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
													@sRowID AS ReferRID,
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
														@sRowID AS ReferRID,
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

				-- CheckInSMSQue
				IF @sIsSetCheckInSMSQue = 'Y'
				BEGIN 
					SET @sJsonCheckInSMSQueRequest
						= N'{"pSMSType":"PITTRAN_CHECKIN_LOCATION","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
							+ @sUUID + N'","pCompNo":' + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'"}';

					SET @sXML_CheckInSMSQue = (
													SELECT --TOP 1
														0 AS RowID,
														vdsspt.CompNo AS CompNo,
														'PITTRAN_CHECKIN_LOCATION' AS SMSType,
														@sRowID AS ReferRID,
														@sUUID AS UUID,
														@sJsonCheckInSMSQueRequest AS JsonRequest,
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
				END 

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

				IF @sIsSetCHECKINSMSQue = 'Y'
				BEGIN
					EXEC spa.SetSMSQueProcs
						@pXML = @sXML_CheckInSMSQue,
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

				IF EXISTS(SELECT 1 FROM #sPitTranSMS WHERE CheckOutSMS = 'Y')
				BEGIN
					EXEC [RollsMary].[spa].[SetQueProcsSMSPitTran10MLoss] 
						@pRowID = @sPitTranRID, 
						@pUUID = @sUUID
				END
			END
			
		END


		-- #8	PitLog
		IF @sEnablePitLog = 'Y' 
		BEGIN
			SELECT @sCustName_Log = sptc.CustName
			FROM #sPitTranCust sptc
			INNER JOIN #sPitTran spt
				ON spt.RowID = sptc.PitTranRID
			WHERE
			sptc.IsCust = 'Y'
				--((spt.AgentType = 'AGENT' AND sptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN'))
				--OR (spt.AgentType = 'GAMBLERS' AND sptc.CustType IN ('OWNER','BOSS')))		

			SELECT @sAuthName_Log = STRING_AGG(spc.CustName + CASE WHEN spc.NickName <> '' THEN ' (' + spc.NickName + ')' ELSE '' END , N'、 ')
			FROM #sPitTranCust spc 
			WHERE spc.IsCust = 'N'
			GROUP BY spc.PitTranRID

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
			SELECT 
				@sPitCapital_LogAmt = SUM(clr.Amt),
				@sPitCapital_Log = STRING_AGG(clr.CapitalDisplay, N' + ')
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
			SELECT 
				@sPitLeave_Log = STRING_AGG(clr.AmtDisplay, N' + ')
			FROM cteLeaveRemark clr
			GROUP BY clr.PitTranRID

			-- to remove
			--SELECT 
			--@sCustBirthDate_Log = c.BirthDate,
			--@sCustType_Log = sptc.CustType,
			--@sNationality_Log = c.Nationality,
			--@sProvinceCode_Log = c.ProvinceCode,
			--@sCityCode_Log = c.CityCode,
			--@sCountyCode_Log = c.CountyCode,
			--@sCustRemark_Log = c.CustRemark,
			--@sCustomerRemark_Log = c.Remark
			--FROM #sPitTranCust AS sptc
			--LEFT JOIN dbo.Customer AS c
			--	ON c.RowID = sptc.ReferRID
			--WHERE
			--sptc.IsCust = 'Y'
			--AND 
			--sptc.CustType = 'CUST'


			-- ID 
			SELECT
            @sCustIDs_Log = STRING_AGG(ci.IDType + N':' + ci.IDNo , N'、' )
			FROM #sPitTranCust AS sptc 
			INNER JOIN dbo.CustomerID AS ci
				ON sptc.ReferRID = ci.CustomerRID
			WHERE
			sptc.IsCust = 'Y'
			AND
            sptc.CustType = 'CUST'
			AND 
			ci.RecStatus = 'A'
			GROUP BY ci.CustomerRID

			-- @sContact_Log
			SELECT
			@sContact_Log = STRING_AGG(ce.ExtType + N':' + ce.ExtValue , N'、' )  WITHIN GROUP (ORDER BY ce.CrtTimestamp)
			FROM #sPitTranCust AS sptc 
			INNER JOIN dbo.CustomerExt AS ce
				ON sptc.ReferRID = ce.CustomerRID
			WHERE
			sptc.IsCust = 'Y'
			AND
			sptc.CustType = 'CUST'
			AND
			ce.ExtValue <> N''
			GROUP BY ce.CustomerRID

			--寫log
			--如果新增客人, @sOrgPitTranLog = @sNewPitTranLog, 如果更新客人,  @sOrgPitTranLog = @sNewPitTranLog, 再Upadate返@sNewPitTranLog
			IF @sIsPitTranNewRowID = 'Y' 
			BEGIN
				INSERT INTO @sOrgPitTranLog
				(
				    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
					LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
					Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
					-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
					CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
					IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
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
					ISNULL(@sPitCapital_Log, '')  AS CapitalDisplay,
					ISNULL(@sPitLeave_Log , '') AS LeaveRemark,
					vdsspt.CurrCode,
					ISNULL(sptr.WinLoss,0) AS WinLoss,
					ISNULL(sptr.Rolling,0) AS Rolling,
					ISNULL(sptr.TableAmt,0) AS TableAmt,
					ISNULL(sptr.TmpTableAmt,0) AS TmpTableAmt,
					spts.TableUpAmt,
					ISNULL(@sAuthName_Log, ''),
					ISNULL(@sCustName_Log,''),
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
					@sPitCapital_LogAmt AS CapitalAmt, -- added on 18/02/2020
					'' AS ChangeSeatType, -- added on 18/02/2020
					c.BirthDate AS CustBirthDate, -- added on 29/06/2020
					sptc.CustType, -- added on 29/06/2020
					-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
					ISNULL(sptc.ReferRID, 0) AS CustReferRID,		
					CASE WHEN vdsspt.MemberClubCode <> '' THEN 
						vdsspt.MemberClubCode + N'-' + vdsspt.MemberCodeID 
						ELSE N'' 
					END AS MemberClubCode,
					CASE WHEN sptc.CustType = 'CUST' THEN ISNULL(c.CustRemark, N'')
						 WHEN sptc.CustType = 'WALKIN' THEN sptc.CustRemark
						 ELSE N'' END AS CustRemark,
					ISNULL(@sCustIDs_Log, N'') AS ID,
					ISNULL(c.Nationality, '') AS Nationality,
					ISNULL(c.ProvinceCode, '') AS ProvinceCode,
					ISNULL(c.CityCode, '') AS CityCode,
					ISNULL(c.CountyCode, '' ) AS CountyCode,
					ISNULL(c.Remark, N'') AS CustomerRemark,
					vdsspt.AdmissionID,
					vdsspt.IsNextShiftCheckIn,
					vdsspt.IsNextShiftCheckOut,
					vdsspt.PitDate,
					vdsspt.CheckoutPitDate,
					ISNULL(@sContact_Log , N'') AS Contact,
					OBJECT_NAME(@@PROCID) AS SPName,
					sptsms.InputType,
					NULL,
					NULL,
					NULL,
					vdsspt.PitRemark
				FROM #sPitTran vdsspt
				INNER JOIN #sPitTranSMS sptsms 
					ON sptsms.PitTranRID = vdsspt.RowID 
					AND sptsms.RecStatus = 'A'
				INNER JOIN #sPitTranSeat spts 
					ON spts.PitTranRID = vdsspt.RowID 
					AND spts.RecStatus = 'A'
				LEFT JOIN #sPitTranRoll sptr 
					ON sptr.PitTranRID = vdsspt.RowID 
					AND sptr.RecStatus = 'A'
				LEFT JOIN #sPitTranCust sptc -- added on 10/02/2020
					ON sptc.PitTranRID = vdsspt.RowID AND sptc.IsCust = 'Y'
				LEFT JOIN dbo.Customer AS c
					ON c.RowID = sptc.ReferRID AND sptc.CustType = 'CUST' AND c.RecStatus = 'A'
			END 

			INSERT INTO @sNewPitTranLog
			(
			    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
				LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
				Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
				IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			)
			SELECT          
			opl.RowID, opl.PitTranRID, opl.CompNo, opl.CageCodeIn, opl.AgentCodeIn, opl.UUID, opl.PitAuthType, opl.AgentType, opl.TableRID, opl.SeatType, opl.SeatID, opl.SeatStatus, opl.CapitalRemark, 
			opl.LeaveRemark, opl.CurrCode, opl.WinLoss, opl.RollingAmt, opl.TableAmt, opl.TmpTableAmt, opl.TableUpAmt, opl.AuthName, opl.CustName, opl.FromFollowBy, opl.ToFollowBy, opl.OperateType, 
			opl.Remark, opl.SMSRemark, opl.FollowBy, opl.UpdBy, opl.UpdDT, opl.StartDT, opl.EndDT, opl.PitStatus, opl.CustNickName, opl.CapitalAmt, opl.ChangeSeatType, opl.CustBirthDate, opl.CustType, 
			opl.CustReferRID, opl.MemberClubCode, opl.CustRemark, opl.ID, opl.Nationality, opl.ProvinceCode, opl.CityCode, opl.CountyCode, opl.CustomerRemark, opl.AdmissionID, opl.IsNextShiftCheckIn, 
			opl.IsNextShiftCheckOut, opl.PitDate, opl.CheckoutPitDate, opl.Contact, opl.SPName, opl.InputType, opl.PitTranRollPitDate, opl.WinLossOld, opl.TableAmtOld, opl.PitRemark
			FROM @sOrgPitTranLog opl

			IF @sIsPitTranNewRowID = 'N' BEGIN
				UPDATE snptrl SET 
					snptrl.UUID = sptsms.UUID,
					snptrl.TableRID = ISNULL(spts.TableRID, snptrl.TableRID),
					snptrl.SeatType = ISNULL(spts.SeatType, snptrl.SeatType),
					snptrl.SeatID =  ISNULL(spts.SeatID, snptrl.SeatID),
					snptrl.SeatStatus = ISNULL(spts.RecStatus, snptrl.SeatStatus),
					snptrl.CapitalRemark = ISNULL(@sPitCapital_Log, ''),
					snptrl.LeaveRemark = ISNULL(@sPitLeave_Log, ''),
					snptrl.WinLoss = ISNULL(sptr.WinLoss, snptrl.WinLoss),
					snptrl.RollingAmt =ISNULL(sptr.Rolling, snptrl.RollingAmt),
					snptrl.TableAmt = ISNULL(sptr.TableAmt, snptrl.TableAmt),
					snptrl.TmpTableAmt = ISNULL(sptr.TmpTableAmt, snptrl.TmpTableAmt),
					snptrl.TableUpAmt =ISNULL(spts.TableUpAmt, snptrl.TableUpAmt),
					snptrl.FollowBy = ISNULL(spts.FollowBy, snptrl.FollowBy),
					snptrl.OperateType = ISNULL(vdsspt.OperateType, snptrl.OperateType), -- added on 17/02/2021
					snptrl.UpdBy = vdsspt.UpdBy,
					snptrl.UpdDT = vdsspt.UpdDT,
					snptrl.StartDT = vdsspt.CheckInDT,
					snptrl.EndDT =  CASE WHEN vdsspt.CheckOutDT IN ('1900-01-01 00:00:00.0000000', '0001-01-01 00:00:00.0000000') THEN NULL ELSE vdsspt.CheckOutDT end,
					snptrl.PitStatus = vdsspt.RecStatus,
					snptrl.SMSRemark = vdsspt.SMSRemark,
					snptrl.Remark = vdsspt.Remark,
					snptrl.CustNickName = ISNULL(sptc.NickName, snptrl.CustNickName),
					snptrl.CapitalAmt = ISNULL(@sPitCapital_LogAmt, snptrl.CapitalAmt), -- added on 18/02/2020
					snptrl.ChangeSeatType = CASE WHEN @sIsChangeSeatForLog = 'Y' THEN 'A' ELSE snptrl.ChangeSeatType END,  -- added on 18/02/2020
					snptrl.CustBirthDate = CASE WHEN sptc.CustType = 'CUST' THEN c.BirthDate ELSE snptrl.CustBirthDate END, -- added on 29/06/2020
					snptrl.CustType = ISNULL(sptc.CustType, snptrl.CustType ), -- added on 29/06/2020
					-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
					snptrl.MemberClubCode = CASE 
												WHEN vdsspt.MemberClubCode <> '' THEN 
												vdsspt.MemberClubCode + N'-' + vdsspt.MemberCodeID
												ELSE 
												N''
												END,
					snptrl.AdmissionID = vdsspt.AdmissionID,
					--snptrl.IsNextShiftCheckIn = vdsspt.IsNextShiftCheckIn,
					--snptrl.IsNextShiftCheckOut = vdsspt.IsNextShiftCheckOut,
					snptrl.PitDate = vdsspt.PitDate,
					snptrl.CheckoutPitDate = vdsspt.CheckoutPitDate,
					snptrl.SPName = OBJECT_NAME(@@PROCID),
					snptrl.InputType = sptsms.InputType,
					snptrl.PitRemark = vdsspt.PitRemark
				FROM @sNewPitTranLog snptrl
				INNER JOIN #sPitTran vdsspt 
					ON vdsspt.RowID = snptrl.PitTranRID
				INNER JOIN #sPitTranSMS sptsms 
					ON sptsms.PitTranRID = vdsspt.RowID 
					AND sptsms.RecStatus = 'A'
				LEFT JOIN #sPitTranSeat spts 
					ON spts.PitTranRID = vdsspt.RowID 
					AND spts.RecStatus = 'A'
				LEFT JOIN #sPitTranRoll sptr 
					ON sptr.PitTranRID = vdsspt.RowID 
					AND sptr.RecStatus = 'A'
				LEFT JOIN dbo.PitTranCust sptc -- added on 10/02/2020
					ON sptc.PitTranRID = vdsspt.RowID 
					AND sptc.IsCust = 'Y'
				LEFT JOIN dbo.Customer AS c
					ON c.RowID = sptc.ReferRID AND sptc.CustType = 'CUST' AND c.RecStatus = 'A'
			END
	 
			SET @sOrgXMLStr = (
			SELECT 
				tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID, 
				tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt, 
				tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, 
				tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType, 
				tempXML.CustBirthDate, tempXML.CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, 
				tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, tempXML.CheckoutPitDate, tempXML.Contact, '' AS SPName, '' AS InputType, 
				tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sOrgPitTranLog AS tempXML 
			FOR XML RAW('Record'),ROOT('DataSet'));   

			SET @sLogXMLStr = (
			SELECT 
				tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID, 
				tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt, 
				tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, 
				tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType, 
				tempXML.CustBirthDate, tempXML.CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, 
				tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, tempXML.CheckoutPitDate, tempXML.Contact, tempXML.SPName, tempXML.InputType,
				tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sNewPitTranLog AS tempXML 
			FOR XML RAW('Record'),ROOT('DataSet'));   

			EXEC spa.ProcessPitTranLog @pXML = @sLogXMLStr,      -- xml
									   @pOldXML = @sOrgXMLStr,   -- xml
									   @pActionType = 'I', -- char(1)
									   @pMainCompNo = @pMainCompNo,  -- int
									   @pNonceToken = NULL, -- varchar(64)
									   @pRtnRowID = 0,    -- bigint
									   @pErrCode = @pErrCode OUTPUT , -- int
									   @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 3016;
				RAISERROR (@pErrMsg, 16, 1);
			END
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
				SET @pErrCode = 3017;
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
			SET @pErrCode = 3018
			RAISERROR(@pErrMsg, 11, 1);
		END

		--SUNFACE
		IF @sIsCallSunFace = 'Y' 
		BEGIN
			--PitTran同Customer都係做insert record先call SUNFACE
			IF @sIsPitTranNewRowID = 'Y' AND @sIsCustomerNewRowID = 'Y' 
			BEGIN	 
				SET @sSunFaceCustomer = @sSyncUrl + '/api/v1/pitpad/customers';
				SET @sSunFaceAccountJSONdata = (
					SELECT  
						'rollsmary' AS relate_system,
						@sAgentCodeIn AS relate_system_id, 
						'A' AS relate_system_status,
						a.wCName AS name,
						a.wAgentCode_Display AS display_name, 
						a.wAgentCode AS name2,
						@sNow AS createDatetime
					FROM RollsMary.dbo.mAgent a
					WHERE 
						a.wAgentCodeIn= @sAgentCodeIn
						AND wStatus='A'
						AND wType = 'AGENT'
					FOR JSON AUTO, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER 
					);  

				SET @sSunFaceCustomerJsondata = (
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

				--IF @sSunFaceDataStr <> '' 
				--BEGIN
				--	EXEC RollsMary.spa.WriteApiLog	@pCompNo = @pMainCompNo,                       -- int
				--									@pApiName = 'SunFaceCustomer',                     -- varchar(50)
				--									@pQueryStr = @sSunFaceCustomer ,                   -- nvarchar(max)
				--									@pPostData = @sSunFaceDataStr,                   -- nvarchar(max)
				--									@pTranType = 'O',                    -- varchar(1)
				--									@pSrc = @sInputType,                         -- varchar(10)
				--									@pResponse = N'',                   -- nvarchar(max)	
				--									@pFailCnt = 0,                      -- int
				--									@pReferRID = @sPitTranRID,                     -- bigint
				--									@pStatus = 'O',                      -- varchar(1)
				--									@pActionDt = NULL, -- datetime2(7)
				--									@pType = 'SYNC',                        -- varchar(10)
				--									@pRtnCode = @pErrCode OUTPUT,       -- int
				--									@pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
				--	IF @pErrCode > 0
				--	BEGIN
				--		RAISERROR(@pErrMsg, 16, 1);
				--	END;
				--END
			END

			--SUNFACE Create pit tran record with customer(optional)
			IF @sIsPitTranNewRowID = 'Y' 
			BEGIN
				SELECT @sSunFaceCustomer  = @sSyncUrl + '/api/v1/pitpad/pit_tran'
				SET @sSunFacePitTranCustomerJSONdata =
					(
						SELECT  
							ReferRID AS relate_system_id,
							'rollsmary' AS relate_system, 
							CASE WHEN CustType IN ('AUTH','OWNER','BOSS') THEN 'AUTH' ELSE 'CUST' END AS [type]
						FROM @vDataSet_SetPitTranCust 
						WHERE RecordState = 'I' AND CustType NOT IN ('TELBCUST', 'WALKIN')
						FOR JSON AUTO, INCLUDE_NULL_VALUES
					);
	
				SET @sSunFaceDataStr = N'{"pit_tran_id":' + @sRowID + N', "rollsmary_compno":' + @sVarCompNo + N', "relate_system_account": "Rollsmary"' + N', "relate_system_account_id":' + @sAgentCodeIn +N',"customers":' + @sSunFacePitTranCustomerJSONdata + N', "create_by":"' + @sUpdUsrID +N'"}'

				--IF @sSunFaceDataStr <> '' 
				--BEGIN
				--	EXEC RollsMary.spa.WriteApiLog	@pCompNo = @pMainCompNo,                       -- int
				--									@pApiName = 'SunFacePit_tran',                     -- varchar(50)
				--									@pQueryStr = @sSunFaceCustomer ,                   -- nvarchar(max)
				--									@pPostData = @sSunFaceDataStr,                   -- nvarchar(max)
				--									@pTranType = 'O',                    -- varchar(1)
				--									@pSrc = @sInputType,                         -- varchar(10)
				--									@pResponse = N'',                   -- nvarchar(max)
				--									@pFailCnt = 0,                      -- int
				--									@pReferRID = @sPitTranRID,                     -- bigint
				--									@pStatus = 'O',                      -- varchar(1)
				--									@pActionDt = NULL, -- datetime2(7)
				--									@pType = 'SYNC',                        -- varchar(10)
				--									@pRtnCode = @pErrCode OUTPUT,       -- int
				--									@pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
				--	IF @pErrCode > 0
				--	BEGIN
				--		RAISERROR(@pErrMsg, 16, 1);
				--	END;
				--END
			END
		END

		--黑名單
		IF @pIsBlackList = 'Y' 
		BEGIN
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

		IF (@sIsPitTranNewRowID = 'Y' AND @pProgramCentreRID <> 0)
		BEGIN
			DECLARE @sQueErrCode INT,
					@sQueErrMsg NVARCHAR(200);
			EXEC spa.SetSMSQueProcsProgramCentreCheckInOut @pProgramCentreRID = @pProgramCentreRID,       -- bigint
                                               @pErrCode = @sQueErrCode OUTPUT, -- int
                                               @pErrMsg = @sQueErrMsg OUTPUT    -- nvarchar(200)
		END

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

    IF OBJECT_ID('tempdb..#sCustomerPreference') IS NOT NULL
        DROP TABLE #sCustomerPreference;

    IF OBJECT_ID('tempdb..#sAgentPreference') IS NOT NULL
        DROP TABLE #sAgentPreference;

    IF OBJECT_ID('tempdb..#sPitTranRollMax') IS NOT NULL
        DROP TABLE #sPitTranRollMax;

	 IF OBJECT_ID('tempdb..#sDuplicateCustCheck') IS NOT NULL
        DROP TABLE #sDuplicateCustCheck;

	 IF OBJECT_ID('tempdb..#sPitShiftSetPit') IS NOT NULL
        DROP TABLE #sPitShiftSetPit;

	IF OBJECT_ID('tempdb..#sLatestPitTranRoll') IS NOT NULL
        DROP TABLE #sLatestPitTranRoll;	

	IF OBJECT_ID('tempdb..#sWithdrawRatio') IS NOT NULL
        DROP TABLE #sWithdrawRatio;	

	IF OBJECT_ID('tempdb..#sLatestPitTranSeat') IS NOT NULL
        DROP TABLE #sLatestPitTranSeat;	
		
END;
GO
