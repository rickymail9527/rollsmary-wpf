SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerDetail]
    @pXML XML,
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
			@sXML_Customer		XML,
			@sXML_CustMemberClub		XML,
			@sXML_CustID		XML,
			@sXML_PitTranCust   XML,
			@sXML_SMS		    XML, -- added on 26/05/2020
			@sUUID                   VARCHAR(30),  -- added on 26/05/2020
			@sUpdBy					 BIGINT,  -- added on 26/05/2020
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
			@sNewCustBirthDate DATE;

	DECLARE @vDataSet_SetCustomerDetail TABLE
	(
		PitTranRID		BIGINT,
	    CustomerRID		BIGINT,
	    MemberCodeID	VARCHAR(50),
	    CustRemark		NVARCHAR(500),
	    CustName		NVARCHAR(50),
	    NickName		NVARCHAR(50),
		BirthDate		DATE,
	    IDType			VARCHAR(10),
	    IDNo			VARCHAR(30),
	    UpdBy			BIGINT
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
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDt DATETIME2(7)
	);

	CREATE TABLE  #sCustomerMemberClub 
	(
	    CustomerRID BIGINT,
	    MemberClubCode VARCHAR(30),
	    MemberCodeID VARCHAR(50),
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7),
		RecordState CHAR(1)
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
	    UpdDT DATETIME2(7)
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

	

	INSERT INTO @vDataSet_SetCustomerDetail
	(
		PitTranRID,
		CustomerRID,
		MemberCodeID,
		CustRemark,
		CustName,
		NickName,
		BirthDate,
		IDType,
		IDNo,
		UpdBy
	)
	SELECT PitTranRID = T.tmp.value('@PitTranRID', 'BIGINT'),
		   CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
		   MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
		   CustRemark = T.tmp.value('@CustRemark', 'nvarchar(500)'),
		   CustName = T.tmp.value('@CustName', 'nvarchar(50)'),
		   NickName = T.tmp.value('@NickName', 'nvarchar(50)'),
		   BirthDate = T.tmp.value('@BirthDate', 'DATE'),
		   IDType = T.tmp.value('@IDType', 'nvarchar(50)'),
		   IDNo = T.tmp.value('@IDNo', 'nvarchar(50)'),
		   UpdBy = T.tmp.value('@UpdBy', 'BIGINT')
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@CustomerRID', 'BIGINT') IS NOT NULL;
	
	

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 , @pErrMsg = '';

	DECLARE @sPitTranRID  BIGINT,
			@sCustomerRID BIGINT;
			
	SELECT  @sPitTranRID	= PitTranRID,
			@sCustomerRID = CustomerRID,
			@sUpdBy = UpdBy,
			@sNewCustName = CustName,
			@sNewCustBirthDate = BirthDate
	FROM @vDataSet_SetCustomerDetail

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
			   c.Nationality,
			   c.PlaceOfBirth,
			   c.Sex,
			   c.Lang,
			   c.SMSLang,
			   c.IsOwner,
			   c.Introducer,
			   vdscd.CustRemark,
			   c.RecStatus,
			   vdscd.UpdBy,
			   @sUpdDT 
		FROM dbo.Customer c
		INNER JOIN @vDataSet_SetCustomerDetail vdscd 
			ON vdscd.CustomerRID = c.RowID
			AND c.RecStatus = 'A'
       
	   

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
			cmc.CustomerRID,
			cmc.MemberClubCode,
			vdscd.MemberCodeID,
			cmc.RecStatus,
			vdscd.UpdBy,
			@sUpdDT,
			'U' 
		FROM dbo.CustomerMemberClub cmc
		INNER JOIN @vDataSet_SetCustomerDetail vdscd ON vdscd.CustomerRID = cmc.CustomerRID
		WHERE  cmc.RecStatus = 'A' 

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
			UpdDT
		)
		SELECT cid.RowID,
			   cid.CustomerRID,
			   cid.CrtTimestamp,
			   vdscd.IDType,
			   vdscd.IDNo,
			   cid.IDNationality,
			   cid.IDName,
			   cid.RecStatus,
			   vdscd.UpdBy,
			   @sUpdDT FROM dbo.CustomerID cid
		INNER JOIN @vDataSet_SetCustomerDetail vdscd ON vdscd.CustomerRID = cid.CustomerRID
		WHERE cid.RecStatus = 'A'

	END -- END of 'CUST' data preparation
	ELSE
	BEGIN
		-- LOGIC for WALKIN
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
			vdscd.CustRemark,
			vdscd.UpdBy,
			@sUpdDT AS UpdDT,
			ptc.IsCust,
			'U' AS RecordState
		FROM dbo.PitTranCust ptc
		INNER JOIN @vDataSet_SetCustomerDetail vdscd 
		ON ptc.PitTranRID = vdscd.PitTranRID
		WHERE 
		ptc.PitTranRID = @sPitTranRID 
		AND 
		ptc.CustType = 'WALKIN'

		
	END 
		

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;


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


			IF @sCustomerRID <> 0 
			BEGIN -- CASE of CUST
				
        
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

				SET @sXML_CustMemberClub = '';					
				SELECT @sXML_CustMemberClub = (
					SELECT CustomerRID,
						   MemberClubCode,
						   MemberCodeID,
						   RecStatus,
						   UpdBy,
						   UpdDT,
						   RecordState
					FROM #sCustomerMemberClub
				FOR
					XML RAW('Record') ,
						ROOT('DataSet')
				);

				EXEC spa.SetCustomerMemberClub @pXML = @sXML_CustMemberClub,                 -- xml
											   @pMainCompNo = @pMainCompNo,             -- int
											   @pTestMode = @pTestMode,               -- int
											   @pNonceToken = '',            -- varchar(64)
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)			
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				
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
						UpdDT FROM #sCustomerID
				FOR
					XML RAW('Record') ,
						ROOT('DataSet')
				);

			    
				EXEC spa.SetCustomerID @pXML = @sXML_CustID,                 -- xml
								   @pActionType = 'U',            -- char(1)
								   @pMainCompNo = @pMainCompNo,             -- int
								   @pTestMode = @pTestMode,               -- int
								   @pIsReturnRID = 'N',           -- char(1)
								   @pNonceToken = '',            -- varchar(64)
								   @pErrCode = @pErrCode OUTPUT, -- int
								   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				
			END
			ELSE
			BEGIN -- Case of WALKIN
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

				-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sPitTranCust;

				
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

			
		--寫log
		
		IF @sEnablePitLog = 'Y' BEGIN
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

			UPDATE swptl 
			SET
				swptl.UpdBy = vdsscd.UpdBy,
				swptl.UpdDT = @sUpdDT,
				swptl.CustName = vdsscd.CustName,
				swptl.CustNickName = vdsscd.NickName,
				swptl.CustBirthDate = vdsscd.BirthDate
			FROM @sNewPitTranLog swptl, @vDataSet_SetCustomerDetail vdsscd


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
	IF OBJECT_ID('tempdb..#sCustomerMemberClub') IS NOT NULL 
		DROP TABLE #sCustomerMemberClub   

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL
        DROP TABLE #sPitTranSMS;

	IF OBJECT_ID('tempdb..#sPitTranCust') IS NOT NULL
        DROP TABLE #sPitTranCust;

    END;
GO
