SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPitTranCustEdit]
	-- @pPitTranRID		BIGINT,
    @pXMLCust       XML,
    @pXMLCustomer   XML,

	@pXMLCustomerExt XML,
    @pMainCompNo    INT,
    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT           = 0 OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT


AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE
    @sBeginTranCount         INT           = 0,
	@sPitTranRID			 BIGINT		   = 0,
	@sXML_Cust               XML,
	@sXML_Customer           XML,
    @sXML_CustomerID         XML,
    @sXML_CustomerRelate     XML,
    @sXML_CustomerMemberClub XML,
	@sXML_CustomerExt        XML,
    @sIsexec_Cust            CHAR(1)       = 'Y',
    @sIsexec_Customer        CHAR(1)       = 'Y',
	@sIsexec_CustomerExt     CHAR(1)       = 'Y',
    @sIsexec_Member          CHAR(1)       = 'Y',
    -- @sLoopStart              INT           = 1,
	-- @sUUID                   VARCHAR(30),
	@sUpdDT                  DATETIME2(7)  = dbo.fnUTC8Now(),
	@sCustomerRID            BIGINT,
    @sCompNo                 INT,
	@sIsCustomerNewRowID	 CHAR(1) = 'N';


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
        IDType       VARCHAR(10),
        IDNo         VARCHAR(30),
        CustName     NVARCHAR(50),
        NickName     NVARCHAR(50),
        IsOwner      CHAR(1),
        RecStatus    CHAR(1),
        MemberCodeID VARCHAR(50),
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

	-- maybe??
	 --CREATE TABLE #sPitTranSMS
  --  (
  --      RowID         BIGINT,
  --      PitTranRID    BIGINT,
  --      CrtTimestamp  DATETIME2(7),
  --      InputType     VARCHAR(10),
  --      CheckInSMS    CHAR(1),
  --      CheckOutSMS   CHAR(1),
  --      EditSMS       CHAR(1),
  --      AddCapitalSMS CHAR(1),
  --      PotentialSMS  CHAR(1),
  --      FollowSMS     CHAR(1),
  --      RecStatus     CHAR(1),
  --      UUID          VARCHAR(30),
  --      MacAddress    VARCHAR(100),
  --      UpdBy         BIGINT,
  --      UpdDT         DATETIME2(7),
  --      RecordState   CHAR(1)
  --  );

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


	DECLARE @CustomerRowId TABLE
    (
        RowID BIGINT
    );
	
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
	@sPitTranRID = vdsspt.PitTranRID
	FROM @vDataSet_SetPitTranCust vdsspt

	
		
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
        MemberCodeID,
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
        MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)'),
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

	

	SELECT @sIsCustomerNewRowID = 'Y' FROM @vDataSet_SetCustomer vdsptc
	WHERE vdsptc.RowID = 0 AND @sIsexec_Customer = 'Y'

	-- use CustName to find existing customer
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

	-- may use
    -- SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');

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

	BEGIN TRY
	IF @sBeginTranCount = 0
    BEGIN
        BEGIN TRAN;
    END;

	-- check if @sPitTranRID's record with Recstatus <> 'A'
	IF (SELECT RecStatus FROM dbo.PitTran WHERE RowID = @sPitTranRID) <> 'A'
	BEGIN
			SET @pErrCode = 3;
            SET @pErrMsg = N'客人只能夠在場時進行更改操作人及客人';
            RAISERROR(@pErrMsg, 11, 1);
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
                SELECT
                    @sIsexec_Member = 'N'
                FROM @vDataSet_SetCustomer
                WHERE
                    MemberCodeID = ''
                    OR MemberCodeID IS NULL;

                IF @sIsexec_Member = 'Y'
                BEGIN
                    ;WITH cteMemberCode AS
                     (
                         SELECT
                             TOP 1
                             mcmc.wCode,
							 mcmc.wCompNo
                         FROM Rollsmary.dbo.mCompMemberClub mcmc
                         WHERE
                             mcmc.wCompNo = @sCompNo
                         ORDER BY
                             mcmc.wUpdDt DESC
                     ),
                     cteCustomerMemberClub AS (
                         SELECT
                             vdsspc.CustomerRID,
                             cmc.wCode AS MemberClubCode,
                             vdsspc.MemberCodeID,
                             vdsspc.RecStatus,
                             vdsspc.UpdBy,
                             @sUpdDT AS UpdDT,
                             'I' AS RecordState
                         FROM @vDataSet_SetCustomer vdsspc
                         INNER JOIN cteMemberCode cmc
                             ON 1 = 1
                         WHERE
                             vdsspc.RowID = 0
                         UNION ALL
                         SELECT
                             ccmc.CustomerRID,
                             ccmc.MemberClubCode,
                             ccmc.MemberCodeID,
                             vdsspc.RecStatus,
                             vdsspc.UpdBy,
                             @sUpdDT AS UpdDT,
                             'U' AS RecordState
                         FROM @vDataSet_SetCustomer vdsspc
                         INNER JOIN dbo.CustomerMemberClub ccmc
                             ON vdsspc.CustomerRID = ccmc.CustomerRID
                         WHERE
                             vdsspc.RowID > 0
                     )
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
                        ccmc.CustomerRID,
                        ccmc.MemberClubCode,
                        ccmc.MemberCodeID,
                        ccmc.RecStatus,
                        ccmc.UpdBy,
                        ccmc.UpdDT,
                        ccmc.RecordState
                    FROM cteCustomerMemberClub ccmc;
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

		-- data validation
		-- 操作人可轉為其他操作人，不能轉為無操作人
		-- 無操作人不能改成有操作人

		DECLARE 
		@sAuthInsertCount INT = 0,
		@sAuthDeleteCount INT = 0,
		@sOriginalAuthCount INT = 0,
		@sPitTranCustIsCustIsNCount INT = 0
		

		--AND ((spcl.CustType IN ('OWNER', 'BOSS', 'AUTH') AND Iscust = 'N') OR (spcl.CustType IN ('BOSS', 'OWNER') AND Iscust = 'Y' AND spcl.IsNotCustCount = 0))

		SELECT
		@sPitTranCustIsCustIsNCount = ISNULL(COUNT(1), 0)
		FROM dbo.PitTranCust ptc
		WHERE ptc.PitTranRID = @sPitTranRID
		AND ptc.IsCust = 'N'

		SELECT --當pittranCust只有一條 isCust = 'Y', CustType = 'OWNER'/'BOSS' --該OWNER/BOSS既是AUTH又是CUST
		@sOriginalAuthCount = COUNT(*)
		FROM dbo.PitTranCust ptc
		WHERE 
		ptc.PitTranRID = @sPitTranRID 
		AND 
		--ptc.CustType IN ('AUTH', 'OWNER', 'BOSS')
		(ptc.IsCust = 'N' AND ptc.CustType IN ('OWNER', 'BOSS', 'AUTH')) 
		OR (ptc.IsCust = 'Y' AND ptc.CustType IN ('OWNER', 'BOSS') AND @sPitTranCustIsCustIsNCount = 0)

		SELECT 
		@sAuthInsertCount = COUNT(*)
		FROM @vDataSet_SetPitTranCust vdssptc
		WHERE vdssptc.RecordState = 'I' AND vdssptc.CustType IN ('AUTH', 'OWNER', 'BOSS') AND vdssptc.IsCust = 'N'

		SELECT
		@sAuthDeleteCount = COUNT(*)
		FROM @vDataSet_SetPitTranCust vdssptc
		WHERE vdssptc.RecordState = 'D' AND vdssptc.CustType IN ('AUTH', 'OWNER', 'BOSS') AND vdssptc.IsCust = 'N'

		-- case 1 : 操作人可轉為其他操作人, 不能轉為無操作人
		IF @sOriginalAuthCount > 0 AND @sOriginalAuthCount + @sAuthInsertCount - @sAuthDeleteCount = 0 
		BEGIN
			SET @pErrCode = 2;
            SET @pErrMsg = N'本身有操作人的場面數 不能轉為無操作人';
            RAISERROR(@pErrMsg, 11, 1);
		END

		-- case 2 : 無操作人不能改成有操作人
		IF @sOriginalAuthCount = 0 AND @sOriginalAuthCount + @sAuthInsertCount - @sAuthDeleteCount > 0 
		BEGIN
			SET @pErrCode = 3;
            SET @pErrMsg = N'無操作人不能改成有操作人';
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

		-- spa.SetCustomerRelate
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
                     'I' AS RecordState
                 FROM @vDataSet_SetPitTranCust vdssptc
                 WHERE
                     vdssptc.RowID = 0
                     AND vdssptc.RecordState = 'I'
                 UNION ALL
				 -- TODO: check whether this is viable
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





END
GO
