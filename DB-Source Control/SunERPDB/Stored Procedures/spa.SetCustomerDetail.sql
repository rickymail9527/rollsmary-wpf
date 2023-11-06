SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerDetail]
    @pXML XML,
	@pXMLCustomerID XML,
	@pPitTranRID BIGINT,
	@pInputType VARCHAR(10),
	@pUpdBy BIGINT,
    @pMainCompNo INT,
	@pMacAddress VARCHAR(100),  -- added on 26/05/2020
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE 
            @sBeginTranCount	INT = 0 ,
			@sEnablePitLog CHAR(1) = 'N',
			@sXML_Tran			XML,
			@sXML_Customer		XML,
			@sXML_CustID		XML,
			@sXML_PitTranCust   XML,
			@sXML_SMS		    XML, -- added on 26/05/2020
			@sUUID                   VARCHAR(30),  -- added on 26/05/2020
			@sUpdBy					 BIGINT =  @pUpdBy,  -- added on 26/05/2020
			@sCompNo                 INT, -- added on 26/05/2020
			@sCageCodeIn			 VARCHAR(14), -- added on 26/05/2020
			@sAgentCodeIn			 VARCHAR(14), -- added on 26/05/2020
			@sOrgXMLStr NVARCHAR(MAX),
			@sLogXMLStr NVARCHAR(MAX),
			@sUpdDT DATETIME2(7) = dbo.fnUTC8Now(),
			@sOrgCustName NVARCHAR(50),
			@sNewCustName NVARCHAR(50),
			@sNewBirthDate DATE,
			@sIsSendSMS CHAR(1) = 'N',
			@sIsSendRelatedAgentSMS CHAR(1) = 'N',
			@sOrgCustBirthDate DATE,
			@sNewCustBirthDate DATE,
			@sPitTranRID BIGINT = @pPitTranRID,
			@sCustomerRID BIGINT,
			@sCustIDs_Log				NVARCHAR(100), -- add on 15/12/2020
			@sDuplicateIDType	VARCHAR(10) = '';

	DECLARE @vDataSet_SetCustomerDetail TABLE
	(
	    CustomerRID		BIGINT,
		MemberClubCode  VARCHAR(30),
	    MemberCodeID	VARCHAR(50),
	    CustRemark		NVARCHAR(500),
	    CustName		NVARCHAR(50),
	    NickName		NVARCHAR(50),
		BirthDate		DATE,
	    IDType			VARCHAR(10),
	    IDNo			VARCHAR(30),
		Nationality		VARCHAR(3),
		ProvinceCode	VARCHAR(14),
		CityCode		VARCHAR(14),
		CountyCode		VARCHAR(14),
		Remark			NVARCHAR(500)  -- 客人備註
	);

	DECLARE @vDataSet_SetCustomerID TABLE
	(
		RowID			BIGINT,
		CustomerRID		BIGINT,
		IDType			VARCHAR(10),
	    IDNo			VARCHAR(30),
		IDName			NVARCHAR(50),
		RecordState CHAR(1)
	);

	DECLARE @sPitTranRowId TABLE
    (
        PitTranRowID BIGINT
    );

	-- added on 02/11/2020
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
		PitRemark				NVARCHAR (500), -- added on 05/11/2021
        RecordState			CHAR(1)
		
    );

	CREATE TABLE #sCustomer 
	(
	    RowID BIGINT,
	    CustomerID VARCHAR(14),
	    CustName NVARCHAR(50),
	    NickName NVARCHAR(50),
	    BirthDate DATE,
	    CrtTimestamp DATETIME2(7),
	    Nationality VARCHAR(3),
	    PlaceOfBirth VARCHAR(3),
	    Sex CHAR(1),
	    Lang VARCHAR(3),
	    SMSLang VARCHAR(3),
	    IsOwner CHAR(1),
	    Introducer BIGINT,
	    CustRemark NVARCHAR(500),
		ProvinceCode VARCHAR(14),
		CityCode VARCHAR(14),
		CountyCode VARCHAR(14),
		Remark nvarchar(500),  -- 客人備註
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDt DATETIME2(7)
	);


	
	CREATE TABLE #sCustomerID
	(
	    RowID BIGINT,
	    CustomerRID BIGINT,
	    CrtTimestamp DATETIME2(7),
	    IDType VARCHAR(10),
	    IDNo VARCHAR(30),
	    IDNationality VARCHAR(3),
	    IDName NVARCHAR(50),
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7),
		RecordState CHAR(1)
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



	CREATE TABLE #sPitTranCust(
	        RowID				BIGINT, 
			PitTranRID			BIGINT, 
			CustType			VARCHAR(10),
			ReferRID			BIGINT, 
			CustName			NVARCHAR(50), 
			NickName			NVARCHAR(50), 
			CustRemark			NVARCHAR(500),
			UpdBy				BIGINT, 
			UpdDT				DATETIME2(7),
			IsCust				VARCHAR(1),
			RecordState			VARCHAR(1)
	);

	
	CREATE TABLE #sUpdatedCustomerID (
		RowID  BIGINT,
		CustomerRID  BIGINT,
		IDType  varchar(10),
		IDNo  varchar(30),
		RecStatus CHAR(1)
	)


	DECLARE @sOrgPitTranLog AS TABLE (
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

	DECLARE @sNewPitTranLog AS TABLE (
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

	

	INSERT INTO @vDataSet_SetCustomerDetail
	(
	    CustomerRID,
		MemberClubCode,
	    MemberCodeID,
	    CustRemark,
	    CustName,
	    NickName,
	    BirthDate,
	    IDType,
	    IDNo,
	    Nationality,
	    ProvinceCode,
	    CityCode,
	    CountyCode,
		Remark
	)
	SELECT 
		   CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
		   MemberClubCode = T.tmp.value('@MemberClubCode', 'VARCHAR(30)'),
		   MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
		   CustRemark = T.tmp.value('@CustRemark', 'nvarchar(500)'),
		   CustName = T.tmp.value('@CustName', 'nvarchar(50)'),
		   NickName = T.tmp.value('@NickName', 'nvarchar(50)'),
		   BirthDate = T.tmp.value('@BirthDate', 'DATE'),
		   IDType = T.tmp.value('@IDType', 'nvarchar(50)'),
		   IDNo = T.tmp.value('@IDNo', 'nvarchar(50)'),
		   Nationality = T.tmp.value('@Nationality', 'varchar(3)'),
		   ProvinceCode = T.tmp.value('@ProvinceCode', 'varchar(14)'),
		   CityCode = T.tmp.value('@CityCode', 'varchar(14)'),
		   CountyCode = T.tmp.value('@CountyCode', 'varchar(14)'),
		   Remark = T.tmp.value('@Remark', 'NVARCHAR(500)') 
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@CustomerRID', 'BIGINT') IS NOT NULL;
	
	-- added on 15/07/2020
	INSERT INTO @vDataSet_SetCustomerID
	(
	    RowID,
		CustomerRID,
	    IDType,
	    IDNo,
		IDName,
	    RecordState
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CustomerRID =  T.tmp.value('@CustomerRID', 'BIGINT'),
		IDType = T.tmp.value('@IDType', 'nvarchar(10)'),	
		IDNo = UPPER(T.tmp.value('@IDNo', 'nvarchar(30)')), -- UPDATED on 26/03/2021 全部要入大楷
		IDName = T.tmp.value('@IDName', 'nvarchar(50)'),
		RecordState = T.tmp.value('@RecordState', 'char(1)')
	FROM @pXMLCustomerID.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
		

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 , @pErrMsg = '';
	

			
	SELECT  
			@sCustomerRID = CustomerRID,
			@sNewCustName = CustName,
			@sNewCustBirthDate = BirthDate
	FROM @vDataSet_SetCustomerDetail

	-- param with xml_customerID only
	IF @sCustomerRID IS NULL AND (SELECT COUNT(1) FROM @vDataSet_SetCustomerID) > 0 
	BEGIN
		SELECT TOP 1 
			@sCustomerRID = CustomerRID
		FROM @vDataSet_SetCustomerID AS vdssci
	END

	SELECT
		@sCompNo = pt.CompNo,
		@sCageCodeIn = pt.CageCodeIn,
		@sAgentCodeIn = pt.AgentCodeIn,
		@sOrgCustName = ptc.CustName,
		@sOrgCustBirthDate = c.BirthDate
	FROM dbo.PitTran AS pt
	LEFT JOIN dbo.PitTranCust AS ptc
		ON ptc.PitTranRID = pt.RowID AND ptc.IsCust = 'Y'
	LEFT JOIN dbo.Customer AS c 
		ON c.RowID = ptc.ReferRID AND ptc.CustType = 'CUST'
	WHERE pt.RowID = @sPitTranRID

	SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');

	-- check if @sCustomerRID is 0, 0 means WALKIN
	IF @sCustomerRID <> 0 
	BEGIN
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
			UpdDt
		)
		SELECT c.RowID,
			   c.CustomerID,
			   vdscd.CustName,
			   vdscd.NickName,
			   vdscd.BirthDate,
			   c.CrtTimestamp,
			   vdscd.Nationality,
			   c.PlaceOfBirth,
			   c.Sex,
			   c.Lang,
			   c.SMSLang,
			   c.IsOwner,
			   c.Introducer,
			   vdscd.CustRemark,
			   vdscd.ProvinceCode,
			   vdscd.CityCode,
			   vdscd.CountyCode,
			   vdscd.Remark,
			   c.RecStatus,
			   @sUpdBy AS UpdBy,
			   @sUpdDT 
		FROM dbo.Customer c
		INNER JOIN @vDataSet_SetCustomerDetail vdscd 
			ON vdscd.CustomerRID = c.RowID
			AND c.RecStatus = 'A'
       
	   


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
		vdssci.RowID AS RowID, 
		vdssci.CustomerRID,
		@sUpdDT AS CrtTimestamp,
		vdssci.IDType,
		vdssci.IDNo,
		'' AS IDNationality,
		vdssci.IDName AS IDName,
		'A' AS RecStatus,
		@sUpdBy AS UpdBy,
		@sUpdDT AS UpdDT,
		'I' AS RecordState
		FROM @vDataSet_SetCustomerID AS vdssci
		WHERE
        vdssci.RowID = 0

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
		vdssci.RowID,
		vdssci.CustomerRID,
		ci.CrtTimestamp,
		vdssci.IDType,
		vdssci.IDNo,
		ci.IDNationality,
		vdssci.IDName,
		CASE 
			WHEN vdssci.RecordState = 'U' THEN 'A' 
			WHEN vdssci.RecordState = 'D' THEN 'T' 
		END AS RecStatus,
		@sUpdBy AS UpdBy,
		@sUpdDT AS UpdDT,
		vdssci.RecordState
		FROM @vDataSet_SetCustomerID AS vdssci 
		INNER JOIN dbo.CustomerID AS ci
			ON vdssci.RowID = ci.RowID
		WHERE vdssci.RowID <> 0


		


	END -- END of 'CUST' data preparation
	

	-- WALKIN / CUST BOTH NEED TO UPDATE PitTranCust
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
			ptc.RowID,
			ptc.PitTranRID,
			ptc.CustType,
			ptc.ReferRID,
			vdscd.CustName,
			vdscd.NickName,
			CASE WHEN ptc.CustType = 'WALKIN' THEN vdscd.CustRemark ELSE N'' END AS CustRemark,
			@sUpdBy AS UpdBy,
			@sUpdDT AS UpdDT,
			ptc.IsCust,
			'U' AS RecordState
		FROM dbo.PitTranCust ptc, @vDataSet_SetCustomerDetail vdscd 
		WHERE 
		(
		(ptc.CustType = 'CUST' AND ptc.ReferRID = vdscd.CustomerRID AND vdscd.CustomerRID <> 0 )
		OR 
		(ptc.CustType = 'WALKIN' AND ptc.PitTranRID = @sPitTranRID) )
		AND 
		(vdscd.CustName <> ptc.CustName
		OR
		vdscd.NickName <> ptc.NickName
		OR 
		(ptc.CustType = 'WALKIN' AND vdscd.CustRemark <> ptc.CustRemark)
		)


	-- prep PitTran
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
		pt.RowID,
        pt.CompNo,
        pt.CageCodeIn,
        pt.CrtTimestamp,
        pt.PitDate,
        pt.CheckInDT,
        pt.CheckOutPitDate,
        pt.CheckOutDT,
        pt.AgentCodeIn,
        pt.PitAuthType,
        pt.AgentType,
        pt.MDAgentType,
        pt.RollTranNo,
        pt.RollTranSection,
        pt.AgentStaffName,
        pt.CurrCode,
        pt.ChipCode,
        pt.PlayType,
        pt.FxRate,
        pt.OperateType,
        pt.RouteUsrID,
        pt.Remark,
        pt.SMSRemark,
        pt.AdmissionID,
        pt.RecStatus,
        pt.IsNextShiftCheckIn,
        pt.IsNextShiftCheckOut,
        pt.IsEnableContact,
        pt.ContactType,
        pt.IsAnonymous,
        pt.AnonymousName,
		pt.UpdBy,
        pt.UpdDT,
		vdsscd.MemberClubCode,
		vdsscd.MemberCodeID,
		pt.PitRemark,
		'U' AS RecordState
		FROM dbo.PitTran AS pt, @vDataSet_SetCustomerDetail AS vdsscd
		WHERE pt.RowID = @sPitTranRID
		

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
	IF (SELECT COUNT(CustomerRID) FROM @vDataSet_SetCustomerID AS vdssci) > 0 BEGIN
			INSERT INTO #sUpdatedCustomerID
			(
				RowID,
				CustomerRID,
				IDType,
				IDNo,
				RecStatus
			)
			SELECT DISTINCT
			ci.RowID,
			ci.CustomerRID,
			ci.IDType,
			ci.IDNo ,
			ci.RecStatus
			FROM dbo.CustomerID AS ci
			INNER JOIN @vDataSet_SetCustomerID AS vdssci
			ON vdssci.CustomerRID = ci.CustomerRID
			WHERE ci.RecStatus = 'A'

			DELETE suc 
			FROM #sUpdatedCustomerID suc
			INNER JOIN @vDataSet_SetCustomerID AS vdssci
			ON suc.RowID = vdssci.RowID 
			WHERE vdssci.RecordState = 'D'

			UPDATE suc 
			SET suc.IDType = vdssci.IDType,
			suc.IDNo = vdssci.IDNo
			FROM #sUpdatedCustomerID suc
			INNER JOIN @vDataSet_SetCustomerID AS vdssci
			ON suc.RowID = vdssci.RowID 
			WHERE vdssci.RecordState = 'U' 


			INSERT INTO #sUpdatedCustomerID
			(
				RowID,
				CustomerRID,
				IDType,
				IDNo,
				RecStatus
			)
			SELECT 
			RowID,
			CustomerRID,
			IDType,
			IDNo,
			'A'
			FROM @vDataSet_SetCustomerID AS vdssci
			WHERE vdssci.RowID = 0

			IF (SELECT COUNT(1) FROM #sUpdatedCustomerID AS suci
				WHERE suci.RecStatus = 'A'
			) = 0 BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'請填寫證件資料';
				RAISERROR(@pErrMsg, 11, 1);
			END

			SELECT TOP 1 @sDuplicateIDType = IDType FROM #sUpdatedCustomerID 
			WHERE RecStatus = 'A'
			GROUP BY IDType
			HAVING COUNT(1) > 1 

			IF ( @sDuplicateIDType != '')
			BEGIN
				SET @pErrCode = 3;
				SET @pErrMsg = N'證件重覆 '+ @sDuplicateIDType;
				RAISERROR(@pErrMsg, 11, 1);
			END

			
			IF (SELECT COUNT(1) FROM @vDataSet_SetCustomerID AS vdssci 
			INNER JOIN dbo.CustomerID AS ci
			ON vdssci.IDNo = ci.IDNo
			WHERE ci.RecStatus = 'A' 
			AND vdssci.RecordState = 'I'
			-- 2020/11/30 轉返做全世界都要check 
			--AND ci.IDType IN ('CNID', 'MOID', 'HKID', 'ID')
			--AND vdssci.IDType IN ('CNID', 'MOID', 'HKID', 'ID')
		    ) > 0 
			BEGIN
			    SET @pErrCode = 4;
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
			    SET @pErrCode = 5;
				SET @pErrMsg = N'保存失敗, 身份證類別的證件號碼重覆, 請檢查後重新提交';
				RAISERROR(@pErrMsg, 11, 1);
			END


		END
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;



			SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
			IF @sEnablePitLog = 'Y' BEGIN
				INSERT INTO @sOrgPitTranLog
				(
					RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
					LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
					Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
					-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
					CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
					IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
				)
				EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint
			END


			-- 改實名客人data, update埋pittranCust data
				IF (SELECT COUNT(1) FROM #sPitTranCust ) > 0 
				BEGIN
					SET @sXML_PitTranCust = '';					
						SELECT  @sXML_PitTranCust = (
						SELECT  ptc.RowID,
								ptc.PitTranRID,
								ptc.CustType,
								ptc.ReferRID,
								ptc.CustName,
								ptc.NickName,
								ptc.CustRemark,
								ptc.UpdBy,
								ptc.UpdDT,
								ptc.IsCust,
								ptc.RecordState
						FROM #sPitTranCust ptc
					FOR
						XML RAW('Record') ,
							ROOT('DataSet')
					);
				
				
					EXEC spa.SetPitTranCust @pXML = @sXML_PitTranCust,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = @pTestMode,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END



			IF @sCustomerRID <> 0 
			BEGIN -- CASE of CUST
				
				IF (SELECT COUNT(1) FROM #sCustomer ) > 0 
				BEGIN
					SET @sXML_Customer = '';					
					SELECT  @sXML_Customer = (
					SELECT RowID,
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
							UpdDt FROM #sCustomer
					FOR
						XML RAW('Record') ,
							ROOT('DataSet')
					);

			    

		
					EXEC spa.SetCustomer @pXML = @sXML_Customer,                 -- xml
										 @pActionType = 'U',            -- char(1)
										 @pMainCompNo = @pMainCompNo,             -- int
										 @pTestMode = @pTestMode,               -- int
										 @pNonceToken = '',            -- varchar(64)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
				
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				
				

				IF (SELECT COUNT(1) FROM #sCustomerID ) > 0 
				BEGIN
					SET @sXML_CustID = '';					
					SELECT  @sXML_CustID = (
					SELECT RowID,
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
							FROM #sCustomerID
					FOR
						XML RAW('Record') ,
							ROOT('DataSet')
					);

			    
					EXEC spa.SetCustomerID @pXML = @sXML_CustID,                 -- xml
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @pTestMode,               -- int
									   @pIsReturnRID = 'N',           -- char(1)
									   @pNonceToken = '',            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
					-- RETURN RowID
					SELECT @sCustomerRID AS RowID
					
			
				
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				

				
			END
			ELSE
			BEGIN -- Case of WALKIN
				
				-- Return RowID affected
				SELECT  RowID = RowID
				FROM    #sPitTranCust;

				
			END

			-- exec spa.SetPitTran

			-- SELECT * FROM #sPitTran

				IF (SELECT COUNT(1) FROM #sPitTran ) > 0 
				BEGIN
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
							spt.PitRemark
						FROM #sPitTran AS spt
						FOR XML RAW('Record'), ROOT('DataSet')
					);

					INSERT INTO @sPitTranRowId ( PitTranRowID )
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


		-- added on 26/05/2020
		-- call SetPitTranSMS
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
				  AND
				  (
					  @sOrgCustName <> @sNewCustName
					  OR @sOrgCustBirthDate <> @sNewCustBirthDate
				  )
		)
		BEGIN
			SET @sIsSendSMS = IIF(@sOrgCustName <> @sNewCustName, 'Y', 'N');
			SET @sIsSendRelatedAgentSMS = 'Y';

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
		END;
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

		-----------------------------------

		UPDATE pt SET pt.UpdBy = @sUpdBy, pt.UpdDT = @sUpdDT
		FROM dbo.PitTran pt
		WHERE pt.RowID = @sPitTranRID

		-- ID 
		SELECT
        @sCustIDs_Log = STRING_AGG(ci.IDType + N':' + ci.IDNo , N'、' )
		FROM dbo.PitTranCust AS sptc 
		INNER JOIN dbo.CustomerID AS ci
			ON sptc.ReferRID = ci.CustomerRID
		WHERE
		sptc.PitTranRID = @sPitTranRID
		AND 
		sptc.IsCust = 'Y'
		AND
        sptc.CustType = 'CUST'
		AND 
		ci.RecStatus = 'A'
		GROUP BY ci.CustomerRID

			
		--寫log
		
		IF @sEnablePitLog = 'Y' AND (SELECT COUNT(1) FROM @vDataSet_SetCustomerDetail) > 0 BEGIN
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
				RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, @sUUID AS UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
				LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
				Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
				IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, OBJECT_NAME(@@PROCID) AS SPName, @pInputType AS InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			FROM @sOrgPitTranLog

			UPDATE swptl 
			SET
				swptl.UpdBy = @sUpdBy,
				swptl.UpdDT = @sUpdDT,
				swptl.CustName = vdsscd.CustName,
				swptl.CustNickName = vdsscd.NickName,
				swptl.CustBirthDate = vdsscd.BirthDate,
				swptl.MemberClubCode = CASE 
											WHEN vdsscd.MemberClubCode <> '' THEN vdsscd.MemberClubCode + N'-' + vdsscd.MemberCodeID 
											ELSE N'' 
											END,
				swptl.CustRemark = vdsscd.CustRemark,
				swptl.ID = ISNULL(@sCustIDs_Log, swptl.ID),
				swptl.Nationality = ISNULL(c.Nationality, swptl.Nationality),
				swptl.ProvinceCode = ISNULL(c.ProvinceCode, swptl.ProvinceCode),
				swptl.CityCode = ISNULL(c.CityCode, swptl.CityCode),
				swptl.CountyCode = ISNULL(c.CountyCode, swptl.CountyCode)
			FROM @sNewPitTranLog swptl, @vDataSet_SetCustomerDetail vdsscd
			LEFT JOIN dbo.PitTranCust AS sptc
				ON sptc.PitTranRID = @sPitTranRID AND sptc.IsCust = 'Y'
			LEFT JOIN dbo.Customer AS c
					ON c.RowID = sptc.ReferRID AND sptc.CustType = 'CUST' AND c.RecStatus = 'A'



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
			FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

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

		DECLARE
			@sVarPitTranRID  VARCHAR(30) = CONVERT(VARCHAR(30), @sPitTranRID),
			@sVarCompNo VARCHAR(10) = @sCompNo,	
			@sVarUpdBy VARCHAR(30) = @sUpdBy;

		--場面SMSQue----------------------------------------------------------------------------------------------------------------------------------------------
		IF @sIsSendSMS = 'Y'
		BEGIN
			DECLARE 				
				@sJsonSMSQueRequest NVARCHAR(MAX) = '',										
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

		END

		-- 關聯戶口欠M訊息
		IF @sIsSendRelatedAgentSMS = 'Y'
		BEGIN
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
					@sCompNo                        AS CompNo,
					'PITTRAN_RELATED_AGENT'         AS SMSType,
					@sPitTranRID                    AS ReferRID,
					@sUUID                          AS UUID,
					@sJsonRelatedAgentSMSQueRequest AS JsonRequest,
					''                              AS JsonContent,
					'O'                             AS RecStatus,
					GETDATE()                       AS CrtDT,
					@sUpdBy                         AS CrtBy,
					GETDATE()                       AS UpdDT,
					@sUpdBy                         AS UpdBy,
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

			-- OP#44317, 關聯欠M訊息條件優化, duplicate sent v2
			SET @sJsonRelatedAgentSMSQueRequest
				= N'{"pSMSType":"PITTRAN_RELATED_AGENT_V2","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sVarPitTranRID + N',"pUUID":"' + @sUUID
				  + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":'
				  + @sVarUpdBy + N'}';

			SET @sXML_RelatedAgentSMSQue =
			(
				SELECT --TOP 1
					0                               AS RowID,
					@sCompNo                        AS CompNo,
					'PITTRAN_RELATED_AGENT_V2'         AS SMSType,
					@sPitTranRID                    AS ReferRID,
					@sUUID                          AS UUID,
					@sJsonRelatedAgentSMSQueRequest AS JsonRequest,
					''                              AS JsonContent,
					'O'                             AS RecStatus,
					GETDATE()                       AS CrtDT,
					@sUpdBy                         AS CrtBy,
					GETDATE()                       AS UpdDT,
					@sUpdBy                         AS UpdBy,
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


		-- trancount handling
		IF @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
        SET  @sErrorNum = ERROR_NUMBER();
        SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
        SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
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
        
			-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;

	IF OBJECT_ID('tempdb..#sCustomer') IS NOT NULL 
		DROP TABLE #sCustomer
	IF OBJECT_ID('tempdb..#sCustomerID') IS NOT NULL 
		DROP TABLE #sCustomerID

	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran   

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL
        DROP TABLE #sPitTranSMS;

	IF OBJECT_ID('tempdb..#sPitTranCust') IS NOT NULL
        DROP TABLE #sPitTranCust;

    END;
GO
