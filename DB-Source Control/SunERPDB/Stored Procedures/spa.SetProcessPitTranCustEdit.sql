SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPitTranCustEdit]
    @pXMLCust       XML,
    @pXMLCustomer   XML,
	@pXMLCustomerExt XML,
	@pXMLCustomerMemberClub XML, -- added on 15/04/2020
	@pXMLCustomerID	 XML, -- added on 15/07/2020
	@pIsBlackList	 CHAR(1), -- added on 14/04/2020
    @pMainCompNo     INT,
	@pAuthBy		 BIGINT, -- added on 14/04/2020
	@pPitAuthType	 VARCHAR(10), -- added on 15/04/2020
	@pAgentType		 VARCHAR(15), -- added on 14/04/2020
	@pMacAddress	 VARCHAR(100),
    @pTestMode       INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode        INT           = 0 OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT


AS
BEGIN
	/*
		ErrorCode Ref:
		1001	客人只能夠在場時進行更改操作人及客人  (3)

		3019	請填寫證件資料
		3020	證件重覆 + @sDuplicateIDType

		2001	新增客人已有紀錄

		4001	有幕老/戶主 API資料輸入錯誤, 不能更改操作人及客人 (4)
		4002	更改場面數類型為玩家時不能有實名客人/街客 (5)
		4003	更改場面數類型為代理時,不能沒有實名客人/街客 (6)
		4004	更改場面數為幕老/戶主自賭 時, 不能有其他操作人/客人 (7)
		4005	幕老/戶主帶客時, 操作人不能多於一個人 (8)
		4006	伙記或幕老/戶主帶客時, 客人不能多於一個人 (9)

		5001	需要經手人確認 (4)
	
	*/
	-- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE
    @sBeginTranCount         INT           = 0,
	@sPitTranRID			 BIGINT		   = 0,
	@sXML_Tran				 XML, -- added on 14/04/2020
	@sXML_Cust               XML,
	@sXML_Customer           XML,
    @sXML_CustomerID         XML,
    @sXML_CustomerRelate     XML,
    @sXML_CustomerMemberClub XML,
	@sXML_CustomerExt        XML,
	@sXML_SMS				 XML,
    @sIsexec_Cust            CHAR(1)       = 'Y',
    @sIsexec_Customer        CHAR(1)       = 'Y',
	@sIsexec_CustomerExt     CHAR(1)       = 'Y',
    @sIsexec_Member          CHAR(1)       = 'Y',
    -- @sLoopStart              INT           = 1,
	@sUUID                   VARCHAR(30),  -- added on 14/04/2020
	@sUpdDT                  DATETIME2(7)  = dbo.fnUTC8Now(),
	@sCustomerRID            BIGINT,
    @sCompNo                 INT,
	@sCageCodeIn			 VARCHAR(14), -- added on 14/04/2020
	@sAgentCodeIn			 VARCHAR(14), -- added on 14/04/2020
	@sUpdBy					 BIGINT, -- added on 14/04/2020
	@sIsCustomerNewRowID	 CHAR(1) = 'N',
	@sOrgXMLStr NVARCHAR(MAX),
	@sLogXMLStr NVARCHAR(MAX),
	@sAuthName_Log			 NVARCHAR(150), -- added on 14/04/2020
	@sCustName_Log			 NVARCHAR(150), -- added on 14/04/2020
	@sCustNickName_Log		 NVARCHAR(50),  -- added on 14/04/2020
	@sEnablePitLog			 CHAR(1) = 'N', -- added on 14/04/2020
	@sOrgCustName			 NVARCHAR(50),
	@sNewCustName			 NVARCHAR(50),
	@sCustBirthDate_Log		 DATE,
	@sCustType_Log			 VARCHAR(10),
	@sIsSendSMS				 CHAR(1) = 'N',
	@sDuplicateIDType			VARCHAR(10);




	-- For SetPitTranCust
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

	DECLARE @vDataSet_SetCustomer TABLE
    (
        wRowNum      BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID        BIGINT,
        CustomerRID  BIGINT,
        AgentCodeIn  VARCHAR(14),
        CustName     NVARCHAR(50),
        NickName     NVARCHAR(50),
        IsOwner      CHAR(1),
        RecStatus    CHAR(1),
        CustRemark   NVARCHAR(500),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
		BirthDate	 DATE,
		Nationality		VARCHAR(3),
		ProvinceCode	VARCHAR(14),
		CityCode		VARCHAR(14),
		CountyCode		VARCHAR(14),
		Remark   NVARCHAR(500),
        RecordState  CHAR(1)
    );

	
    DECLARE @vDataSet_SetCustomerExt TABLE
    (
        RowID        BIGINT,
        ExtType		 VARCHAR(30),
        ExtValue     NVARCHAR(200),
        RecordState  CHAR(1)
    );

	-- add on 15/07/2020
	DECLARE @vDataSet_SetCustomerID TABLE
	(
		IDType			VARCHAR(10),
	    IDNo			VARCHAR(30),
		IDName			NVARCHAR(50),
		UpdBy			BIGINT
		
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
		IsCust		CHAR(1),
        RecordState CHAR(1)
    );

	-- added on 21/04/2020
	CREATE TABLE #sTmpPitTranCust(
		RowID       BIGINT,
        PitTranRID  BIGINT,
        CustType    VARCHAR(10),
        ReferRID    BIGINT,
        CustName    NVARCHAR(50),
        NickName    NVARCHAR(50),
        CustRemark  NVARCHAR(500),
        UpdBy       BIGINT,
        UpdDT       DATETIME2(7),
		IsCust		CHAR(1)
	)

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
		ProvinceCode	VARCHAR(14),
		CityCode		VARCHAR(14),
		CountyCode		VARCHAR(14),
		Remark		 NVARCHAR(500),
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
		RecType		VARCHAR(20),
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


	DECLARE @CustomerRowId TABLE
    (
        RowID BIGINT
    );


	DECLARE @PitTranRowId TABLE
    (
        PitTranRowID BIGINT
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
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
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
		CustNickName NVARCHAR(50), -- added on 10/02/2020	
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1), -- added on 18/02/2020
		CustBirthDate		DATE, -- added on 29/06/2020
		CustType			VARCHAR(10) -- added on 29/06/2020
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
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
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
		CustNickName NVARCHAR(50), -- added on 10/02/2020	
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1), -- added on 18/02/2020
		CustBirthDate		DATE, -- added on 29/06/2020
		CustType			VARCHAR(10) -- added on 29/06/2020
	)





	
	-- main logic
	SET @sBeginTranCount = @@trancount;

	SELECT
        @pErrCode = 0,
        @pErrMsg = '';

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

	--check if xml is empty
    SELECT
        @sIsexec_Cust = 'N'
    FROM @vDataSet_SetPitTranCust vdsptc
    HAVING
        COUNT(vdsptc.RowID) = 0;

	-- Get PitTranRID
	SELECT TOP (1)
	@sPitTranRID = vdsspt.PitTranRID,
	@sCompNo = pt.CompNo, 
	@sCageCodeIn = pt.CageCodeIn,
	@sAgentCodeIn = pt.AgentCodeIn,
	@sUpdBy = pt.UpdBy
	FROM @vDataSet_SetPitTranCust vdsspt
		 INNER JOIN dbo.PitTran pt  
			 ON pt.RowID = vdsspt.PitTranRID

	SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');
		
    INSERT INTO @vDataSet_SetCustomer
    (
        RowID,
        CustomerRID,
        AgentCodeIn,
        CustName,
        NickName,
        IsOwner,
        RecStatus,
        CustRemark,
        UpdBy,
        UpdDT,
        BirthDate,
        Nationality,
        ProvinceCode,
        CityCode,
        CountyCode,
		Remark,
        RecordState
    )
    SELECT
        RowID = T.tmp.value('@RowID', 'BIGINT'),
        CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
        AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
        CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
        NickName = T.tmp.value('@NickName', 'NVARCHAR(50)'),
        IsOwner = T.tmp.value('@IsOwner', 'CHAR(1)'),
        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
        CustRemark = T.tmp.value('@CustRemark', 'NVARCHAR(500)'),
        UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
        BirthDate = T.tmp.value('@BirthDate', 'DATE'),
		Nationality = T.tmp.value('@Nationality', 'VARCHAR(3)'),
		ProvinceCode = T.tmp.value('@ProvinceCode', 'VARCHAR(14)'),
		CityCode = T.tmp.value('@CityCode', 'VARCHAR(14)'),
		CountyCode = T.tmp.value('@CountyCode', 'VARCHAR(14)'),
		Remark = T.tmp.value('@Remark', 'NVARCHAR(500)') ,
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
	( 
	  RowID ,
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


	-- added on 15/04/2020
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
		0,
		MemberClubCode =  T.tmp.value('@MemberClubCode', 'VARCHAR(30)'),
		MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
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
		IDNo = T.tmp.value('@IDNo', 'nvarchar(30)'),
		IDName = T.tmp.value('@IDName', 'nvarchar(50)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT')
	FROM @pXMLCustomerID.nodes('/DataSet/Record') T(tmp)
	
	

	

	SELECT @sIsCustomerNewRowID = 'Y' FROM @vDataSet_SetCustomer vdsptc
	WHERE vdsptc.RowID = 0 AND @sIsexec_Customer = 'Y'

	-- use CustName to find existing customer
	INSERT INTO #sExistCustomer
    (
        ExistCust,
        CustomerRID
    )
    SELECT DISTINCT
        'Y',
        c.RowID
    FROM @vDataSet_SetCustomer vdsptc
    INNER JOIN dbo.Customer c
        ON c.CustName = vdsptc.CustName
    INNER JOIN dbo.CustomerID cid
        ON c.RowID = cid.CustomerRID
	INNER JOIN @vDataSet_SetCustomerID AS vdssci
		ON cid.IDNo = vdssci.IDNo         
		AND cid.IDType = vdssci.IDType
    WHERE
        @sIsexec_Customer = 'Y'
        AND cid.RecStatus = 'A'
        AND c.RecStatus = 'A';
	-- check whether the cust data exist in sys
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

	-- get CustomerRID and update @vDataSet_SetPitTranCust
    UPDATE 
        vdssptc
    SET
        vdssptc.ReferRID = sec.CustomerRID
    FROM @vDataSet_SetPitTranCust vdssptc
    INNER JOIN #sExistCustomer sec
        ON sec.ExistCust = 'Y'
    WHERE
        vdssptc.CustType = 'CUST';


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
                 vdsspc.BirthDate AS BirthDate,
                 vdsspc.Nationality AS Nationality,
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
                 vdsspc.Nationality,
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
            ProvinceCode,
            CityCode,
            CountyCode,
            RecStatus,
			Remark,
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
			ctc.RecStatus,
			ctc.Remark,
            ctc.UpdBy,
            ctc.UpdDT,
            ctc.RecordState
        FROM cteCustomer ctc;
    END

	BEGIN TRY
	IF @sBeginTranCount = 0
    BEGIN
        BEGIN TRAN;
    END;


	-- check if @sPitTranRID's record with Recstatus <> 'A'
	IF (SELECT RecStatus FROM dbo.PitTran WHERE RowID = @sPitTranRID) <> 'A'
	BEGIN
			SET @pErrCode = 1001;
            SET @pErrMsg = N'客人只能夠在場時進行更改操作人及客人';
            RAISERROR(@pErrMsg, 11, 1);
	END



	-- get log

	SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
	IF @sEnablePitLog = 'Y' BEGIN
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
		CustNickName,
		CapitalAmt, -- added on 18/02/2020
		ChangeSeatType, -- added on 18/02/2020
		CustBirthDate, -- added on 29/06/2020
		CustType -- added on 29/06/2020
	)
	EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint
	END

	-- Get Orginal CustName
	SELECT @sOrgCustName = ptc.CustName
	FROM dbo.PitTranCust AS ptc
	WHERE ptc.PitTranRID = @sPitTranRID
		  AND ptc.IsCust = 'Y';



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
			
                DECLARE @sActionType_Customer CHAR(1);
                SELECT
                    @sActionType_Customer = RecordState
                FROM #sCustomer;

                INSERT INTO @CustomerRowId(
                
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

				
				--- checking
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


                --CustomerID
                ;WITH cteCustomerID AS
                (
                   SELECT 
				    0 AS RowID,
					@sCustomerRID AS CustomerRID,
					vdssci.IDType,
					vdssci.IDNo,
					'' AS IDNationality,
					vdssci.IDName,
					'A' AS RecStatus,
					vdssci.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
				   FROM @vDataSet_SetCustomerID AS vdssci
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
                    @sUpdDT AS CrtTimestamp,
                    cid.IDType,
                    cid.IDNo,
                    cid.IDNationality,
                    cid.IDName,
                    cid.RecStatus,
                    cid.UpdBy,
                    cid.UpdDT,
                    cid.RecordState
                FROM cteCustomerID cid;

                --CustomerMemberClub

                SELECT @sIsexec_Member = 'N' FROM #sCustomerMemberClub AS scm HAVING COUNT(scm.MemberCodeID) = 0 

                IF @sIsexec_Member = 'Y'
                BEGIN
					UPDATE scmc 
					SET scmc.CustomerRID = @sCustomerRID
					FROM #sCustomerMemberClub AS scmc
					WHERE scmc.CustomerRID = 0
                    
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
                SET @pErrCode = 2001;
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
					'OTHER' AS RecType,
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
					cr.RecType,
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
				RecType,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT
                ccr.CustomerRID,
                ccr.AgentCodeIn,
                ccr.RecStatus,
                ccr.RecType,
				ccr.UpdBy,
                ccr.UpdDT,
                ccr.RecodState
            FROM cteCustomerRelate ccr;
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

		--當pittranCust只有一條 isCust = 'Y', CustType = 'OWNER'/'BOSS' --該OWNER/BOSS既是AUTH又是CUST

		------

		INSERT INTO #sTmpPitTranCust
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
		    IsCust
		)
		SELECT
		ptc.RowID,
        ptc.PitTranRID,
        ptc.CustType,
        ptc.ReferRID,
        ptc.CustName,
        ptc.NickName,
        ptc.CustRemark,
        ptc.UpdBy,
        ptc.UpdDT,
        ptc.IsCust
		FROM dbo.PitTranCust AS ptc
		WHERE PitTranRID = @sPitTranRID


		-- pseudo DELETE
		DELETE scptc
		FROM #sTmpPitTranCust scptc
		INNER JOIN  @vDataSet_SetPitTranCust AS vdssptc
			ON vdssptc.RowID = scptc.RowID
		WHERE
        vdssptc.RecordState = 'D'

		-- pseudo INSERT
		INSERT INTO #sTmpPitTranCust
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
		    IsCust
		)
		SELECT
        vdssptc.RowID,
        vdssptc.PitTranRID,
        vdssptc.CustType,
        vdssptc.ReferRID,
        vdssptc.CustName,
        vdssptc.NickName,
        vdssptc.CustRemark,
        vdssptc.UpdBy,
        vdssptc.UpdDT,
        vdssptc.IsCust
		FROM @vDataSet_SetPitTranCust AS vdssptc
		WHERE vdssptc.RecordState = 'I'

		-- pseudo UPDATE
		UPDATE scptc
		SET
		scptc.CustType = vdssptc.CustType,
		scptc.ReferRID = vdssptc.ReferRID,
		scptc.CustName = vdssptc.CustName,
		scptc.NickName = vdssptc.NickName,
		scptc.CustRemark = vdssptc.CustRemark,
		scptc.UpdBy = vdssptc.UpdBy,
		scptc.UpdDT = vdssptc.UpdDT,
		scptc.IsCust = vdssptc.IsCust

		FROM #sTmpPitTranCust scptc
		INNER JOIN @vDataSet_SetPitTranCust AS vdssptc
			ON scptc.RowID = vdssptc.RowID
		WHERE
		vdssptc.RecordState = 'U'
        


		-- data validation
		IF (
			(  -- 自賭 CASES
				@pAgentType = 'GAMBLERS' AND @pPitAuthType IN ('OWNER', 'BOSS')
				AND
				(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('OWNER','BOSS') AND IsCust <> 'Y'  ) > 0
			)
			OR
			(	
				@pAgentType = 'GAMBLERS' AND @pPitAuthType = 'AUTH'
				AND 
				-- have auth and boss/owner in #sTmpPitTranCust
				(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType = 'AUTH' ) > 0 
				AND 
				(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('OWNER','BOSS') AND IsCust <> 'Y' ) > 0
			)
			OR
            (	-- OWNER/ BOSS + CUST CASE
				@pAgentType = 'AGENT' AND @pPitAuthType IN ('OWNER', 'BOSS')
				AND
				(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('OWNER','BOSS') AND IsCust <> 'N'  ) > 0
			)
		)
		BEGIN
			SET @pErrCode = 4001;
            SET @pErrMsg = N'有幕老/戶主 API資料輸入錯誤, 不能更改操作人及客人';
            RAISERROR(@pErrMsg, 11, 1);
		END

		IF  (
			@pAgentType = 'GAMBLERS'
			AND 
			(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('CUST', 'WALKIN', 'TELBCUST') ) > 0
		)
		BEGIN
			SET @pErrCode = 4002;
            SET @pErrMsg = N'更改場面數類型為玩家時不能有實名客人/街客';
            RAISERROR(@pErrMsg, 11, 1);
		END

		IF (
			@pAgentType = 'AGENT'
			AND
			(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('CUST', 'WALKIN', 'TELBCUST') ) = 0
		)
		BEGIN
			SET @pErrCode = 4003;
            SET @pErrMsg = N'更改場面數類型為代理時,不能沒有實名客人/街客';
            RAISERROR(@pErrMsg, 11, 1);
		END


		IF (
			@pAgentType = 'GAMBLERS' AND @pPitAuthType IN ('OWNER', 'BOSS')
			AND
			(SELECT COUNT(*) FROM #sTmpPitTranCust ) > 1
		)
		BEGIN
			SET @pErrCode = 4004;
            SET @pErrMsg = N'更改場面數為幕老/戶主自賭 時, 不能有其他操作人/客人';
            RAISERROR(@pErrMsg, 11, 1);
		END

		IF (
			@pAgentType = 'AGENT' AND @pPitAuthType IN ('OWNER', 'BOSS')
			AND
            (SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType IN ('OWNER', 'BOSS') ) > 1
		)
		BEGIN
			SET @pErrCode = 4005;
            SET @pErrMsg = N'幕老/戶主帶客時, 操作人不能多於一個人';
            RAISERROR(@pErrMsg, 11, 1);
		END

		IF (
			(
				@pAgentType = 'AGENT' AND @pPitAuthType = 'AUTH'
				AND
				(SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType <> 'AUTH'  ) > 1
			)
			OR
			(
				@pAgentType = 'AGENT' AND @pPitAuthType IN ('OWNER', 'BOSS')
				AND
                (SELECT COUNT(*) FROM #sTmpPitTranCust WHERE CustType NOT IN ('OWNER', 'BOSS') ) > 1
			)
		)
		BEGIN
			SET @pErrCode = 4006;
            SET @pErrMsg = N'伙記或幕老/戶主帶客時, 客人不能多於一個人';
            RAISERROR(@pErrMsg, 11, 1);
		END




		-- exec SPs
		
		-- spa.SetCustomerID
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
                    scid.UpdDT,
					scid.RecordState
                FROM #sCustomerID scid
                FOR XML RAW('Record'), ROOT('DataSet')
            );

        --DECLARE @sActionType_CustomerID CHAR(1);
        --SELECT
        --    @sActionType_CustomerID = RecordState
        --FROM #sCustomerID;
	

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
            RAISERROR(@pErrMsg, 16, 1);
        END;

		-- spa.SetCustomerRelate
		SET @sXML_CustomerRelate = '';
        SELECT
            @sXML_CustomerRelate = (
                SELECT
                    scr.CustomerRID,
                    scr.AgentCodeIn,
                    scr.RecStatus,
					scr.RecType,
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

		-- spa.SetCustomerMemberClub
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
                            @sUpdDT AS UpdDT,
                            CASE WHEN cmc.MemberCodeID IS NULL THEN 'I' ELSE 'U' END AS RecordState
                        FROM #sCustomerMemberClub scm
						LEFT JOIN dbo.CustomerMemberClub cmc
							ON cmc.CustomerRID = scm.CustomerRID
							AND cmc.MemberClubCode = scm.MemberClubCode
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

			
            --pitTranCust
            ;WITH ctePitTranCust AS
             (
                 SELECT
                     0 AS RowID,
					 vdssptc.PitTranRID AS PitTranRID,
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
                     vdssptc.RecordState AS RecordState
                 FROM @vDataSet_SetPitTranCust vdssptc
                 INNER JOIN dbo.PitTranCust ptc
                     ON ptc.PitTranRID = vdssptc.PitTranRID
                        AND ptc.RowID = vdssptc.RowID
                 WHERE
                     vdssptc.PitTranRID > 0
                     AND (vdssptc.RecordState = 'U' OR vdssptc.RecordState = 'D') -- upadated on 09/01/2019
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

		------- update pittran if @pAgentType is changed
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
				@pPitAuthType AS PitAuthType,
				@pAgentType AS AgentType,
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
				@sUpdBy AS UpdBy,
				@sUpdDT AS UpdDT,
				spt.IsEnableContact,
				spt.ContactType
			FROM dbo.PitTran AS spt
			WHERE 
				spt.RowID = @sPitTranRID
			FOR XML RAW('Record'), ROOT('DataSet')	
		);

		IF @sXML_Tran IS NOT NULL
		BEGIN

			INSERT INTO @PitTranRowId ( PitTranRowID )
			EXEC spa.SetPitTran
				@pXML = @sXML_Tran,               -- xml
				@pActionType = 'U', --char
				@pMainCompNo = @pMainCompNo,      -- int
				@pTestMode = @pTestMode,          --int
				@pNonceToken = '',                -- varchar(64)
				@pErrCode = @pErrCode OUTPUT,     -- int
				@pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

		END

		-- Get New CustName
		SELECT @sNewCustName = ptc.CustName
		FROM dbo.PitTranCust AS ptc
		WHERE ptc.PitTranRID = @sPitTranRID
			  AND ptc.IsCust = 'Y';

		---- #sPitTranSMS		
		insert INTO #sPitTranSMS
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
			pts.UpdDT,
			'U' AS RecordState
		FROM dbo.PitTranSMS pts
		WHERE 
			pts.RecStatus = 'A'
			AND pts.PitTranRID = @sPitTranRID

		IF EXISTS
		(
			SELECT 1
			FROM dbo.PitTranSMS AS pts
			WHERE pts.PitTranRID = @sPitTranRID
				  AND
				  (
					  pts.CheckInSMS = 'Y'
					  OR pts.CheckOutSMS = 'Y'
					  OR pts.AddCapitalSMS = 'Y'
				  )
				  AND @sOrgCustName <> @sNewCustName
		)
		BEGIN
			SET @sIsSendSMS = 'Y';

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
			SELECT TOP 1
				   0                 AS RowID,
				   @sPitTranRID      AS PitTranRID,
				   @sUpdDT           AS CrtTimestamp,
				   'MARY'            AS InputType,
				   pts.CheckInSMS    AS CheckInSMS,
				   pts.CheckOutSMS   AS CheckOutSMS,
				   'Y'               AS EditSMS,
				   pts.AddCapitalSMS AS AddCapitalSMS,
				   pts.PotentialSMS  AS PotentialSMS,
				   pts.FollowSMS     AS FollowSMS,
				   'A'               AS RecStatus,
				   @sUUID            AS UUID,
				   @pMacAddress      AS MacAddress,
				   @sUpdBy           AS UpdBy,
				   @sUpdDT           AS UpdDT,
				   'I'               AS RecordState
			FROM dbo.PitTranSMS AS pts
			WHERE pts.PitTranRID = @sPitTranRID
				  AND
				  (
					  pts.CheckInSMS = 'Y'
					  OR pts.CheckOutSMS = 'Y'
					  OR pts.AddCapitalSMS = 'Y'
				  )
			ORDER BY pts.UpdDT DESC;
		END
		ELSE
		BEGIN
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
			SELECT TOP 1
				   0                AS RowID,
				   @sPitTranRID     AS PitTranRID,
				   @sUpdDT          AS CrtTimestamp,
				   'MARY'           AS InputType,
				   'N'              AS CheckInSMS,
				   'N'              AS CheckOutSMS,
				   'N'              AS EditSMS,
				   'N'              AS AddCapitalSMS,
				   pts.PotentialSMS AS PotentialSMS,
				   pts.FollowSMS    AS FollowSMS,
				   'A'              AS RecStatus,
				   @sUUID           AS UUID,
				   @pMacAddress     AS MacAddress,
				   @sUpdBy          AS UpdBy,
				   @sUpdDT          AS UpdDT,
				   'I'              AS RecordState
			FROM dbo.PitTranSMS AS pts
			WHERE pts.PitTranRID = @sPitTranRID
			ORDER BY pts.UpdDT DESC;
		END;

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

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);
				
		EXEC spa.SetPitTranSMS  @pXML = @sXML_SMS,                 -- xml
				                @pMainCompNo = @pMainCompNo,             -- int
								@pTestMode = @pTestMode,               -- int
				                @pNonceToken = '',            -- varchar(64)
				                @pErrCode = @pErrCode OUTPUT, -- int
				                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		------------------------------------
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
				SET @pErrCode = 5001;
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
		------------------------------------



		--寫log
		
		IF @sEnablePitLog = 'Y' BEGIN

			SELECT 
			@sCustName_Log = ISNULL(ptc.CustName,N''),
			@sCustNickName_Log = ISNULL(ptc.NickName, N''),
			@sCustBirthDate_Log = c.BirthDate,
			@sCustType_Log = ptc.CustType

			FROM dbo.PitTranCust AS ptc
			LEFT JOIN dbo.Customer c
				ON c.RowID = ptc.ReferRID
			WHERE
			ptc.PitTranRID = @sPitTranRID
			and
			ptc.IsCust = 'Y'

			SELECT 
			@sAuthName_Log = STRING_AGG(ptc.CustName, N'、 ')
			FROM dbo.PitTranCust AS ptc
			WHere
			ptc.PitTranRID = @sPitTranRID
			AND
			ptc.CustType = 'AUTH'



			INSERT INTO @sNewPitTranLog
			(	RowID,		 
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
				ChangeSeatType, -- added on 18/02/2020
				CustBirthDate, -- added on 29/06/2020
				CustType -- added on 29/06/2020
			)
			SELECT RowID,
                   PitTranRID,
                   CompNo,
                   CageCodeIn,
                   AgentCodeIn,
                   @sUUID AS UUID,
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
				   ChangeSeatType, -- added on 18/02/2020
				   CustBirthDate, -- added on 29/06/2020
				   CustType -- added on 29/06/2020
				   FROM @sOrgPitTranLog


				

					UPDATE swptl SET
					swptl.UpdBy = @sUpdBy,
					swptl.UpdDT = @sUpdDT,
					swptl.PitAuthType = @pPitAuthType,
					swptl.AgentType = @pAgentType,
					swptl.AuthName = @sAuthName_Log,
					swptl.CustName = @sCustName_Log,
					swptl.CustNickName = @sCustNickName_Log,
					swptl.CustBirthDate = @sCustBirthDate_Log,
					swptl.CustType = @sCustType_Log
					FROM @sNewPitTranLog swptl

				
				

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
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
									  FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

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
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
									  FROM @sNewPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			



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
		END
		
		--場面SMSQue----------------------------------------------------------------------------------------------------------------------------------------------
		IF @sIsSendSMS = 'Y'
		BEGIN
			DECLARE 
			@sVarPitTranRID  VARCHAR(30) = CONVERT(VARCHAR(30), @sPitTranRID),
			@sJsonSMSQueRequest NVARCHAR(MAX) = '',
			@sVarCompNo VARCHAR(10) = @sCompNo,					
			@sVarUpdBy VARCHAR(30) = @sUpdBy,
			@sXML_SMSQue	XML

			SET @sJsonSMSQueRequest
					= N'{"pSMSType":"PITTRAN","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sVarPitTranRID + N',"pUUID":"'
						+ @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
						+ N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			SET @sXML_SMSQue = (
									SELECT --TOP 1
										0 AS RowID,
										@sCompNo AS CompNo,
										'PITTRAN' AS SMSType,
										@sPitTranRID AS ReferRID,
										@sUUID AS UUID,
										@sJsonSMSQueRequest AS JsonRequest,
										'' AS JsonContent,
										'O' AS RecStatus,
										GETDATE() AS CrtDT,
										@sUpdBy AS CrtBy,
										GETDATE() AS UpdDT,
										@sUpdBy AS UpdBy,
										'' AS Response,
										5 AS Priority,
										GETDATE() AS ActionDT							
									FOR XML RAW('Record'), ROOT('DataSet')
								);

			EXEC spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = @pMainCompNo,
				@pTestMode = 0,
				@pIsReturnRID = 'N',
				@pNonceToken = '',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			BEGIN -- 關聯戶口欠M訊息
				DECLARE @sJsonRelatedAgentSMSQueRequest NVARCHAR(4000),
						@sXML_RelatedAgentSMSQue        XML;

				SET @sJsonRelatedAgentSMSQueRequest
					= N'{"pSMSType":"PITTRAN_RELATED_AGENT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sVarPitTranRID + N',"pUUID":"' + @sUUID
					  + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":'
					  + @sVarUpdBy + N'}';

				SET @sXML_RelatedAgentSMSQue =
				(
					SELECT --TOP 1
						0                               AS RowID,
						@sCompNo						AS CompNo,
						'PITTRAN_RELATED_AGENT'         AS SMSType,
						@sPitTranRID                    AS ReferRID,
						@sUUID                          AS UUID,
						@sJsonRelatedAgentSMSQueRequest AS JsonRequest,
						''                              AS JsonContent,
						'O'                             AS RecStatus,
						GETDATE()                       AS CrtDT,
						@sUpdBy							AS CrtBy,
						GETDATE()                       AS UpdDT,
						@sUpdBy							AS UpdBy,
						''                              AS Response,
						5                               AS Priority,
						GETDATE()                       AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetSMSQueProcs @pXML = @sXML_RelatedAgentSMSQue,
										@pActionType = 'I',
										@pMainCompNo = @pMainCompNo,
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

			BEGIN --客人場面入場加彩SMSQue
				DECLARE @sJsonTRSMSQueRequest NVARCHAR(4000),
						@sXML_TRSMSQue        XML;

				SET @sJsonTRSMSQueRequest
					= N'{"pSMSType":"PITTRAN_TABLEROLL","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sVarPitTranRID + N',"pUUID":"' + @sUUID
					  + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy
					  + N'}';

				SET @sXML_TRSMSQue =
				(
					SELECT --TOP 1
						0                     AS RowID,
						@sCompNo			  AS CompNo,
						'PITTRAN_TABLEROLL'   AS SMSType,
						@sPitTranRID          AS ReferRID,
						@sUUID                AS UUID,
						@sJsonTRSMSQueRequest AS JsonRequest,
						''                    AS JsonContent,
						'O'                   AS RecStatus,
						GETDATE()             AS CrtDT,
						@sUpdBy				  AS CrtBy,
						GETDATE()             AS UpdDT,
						@sUpdBy				  AS UpdBy,
						''                    AS Response,
						5                     AS Priority,
						GETDATE()             AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetSMSQueProcs @pXML = @sXML_TRSMSQue,
										@pActionType = 'I',
										@pMainCompNo = @pMainCompNo,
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

		END;


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;				 
        END;
       

		-- return sucess flag 
		IF @pErrCode > 0 
		BEGIN
			SELECT 0 AS Success
		END 
		ELSE BEGIN
			SELECT 1 AS Success
		END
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

    

    IF OBJECT_ID('tempdb..#sPitTranCust') IS NOT NULL
        DROP TABLE #sPitTranCust;

	IF OBJECT_ID('tempdb..#sTmpPitTranCust') IS NOT NULL
        DROP TABLE #sTmpPitTranCust;

    IF OBJECT_ID('tempdb..#sCustomer') IS NOT NULL
        DROP TABLE #sCustomer;

    IF OBJECT_ID('tempdb..#sCustomerID') IS NOT NULL
        DROP TABLE #sCustomerID;

    IF OBJECT_ID('tempdb..#sCustomerRelate') IS NOT NULL
        DROP TABLE #sCustomerRelate;

    IF OBJECT_ID('tempdb..#sCustomerMemberClub') IS NOT NULL
        DROP TABLE #sCustomerMemberClub;

    IF OBJECT_ID('tempdb..#sExistCustomer') IS NOT NULL
        DROP TABLE #sExistCustomer;

	IF OBJECT_ID('tempdb..#sCustomerExt') IS NOT NULL
        DROP TABLE #sCustomerExt;		

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL
        DROP TABLE #sPitTranSMS;



END
GO
