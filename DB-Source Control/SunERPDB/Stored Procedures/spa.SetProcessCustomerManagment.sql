SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCustomerManagment]
/*
	Description:
	************
	版面 : 個人資料 - 聯絡紀錄更新 (打電話後popup)

	Remarks: 
	********
	

	*/
	@pBaseJson				NVARCHAR(MAX),
	@pCustomerJson			NVARCHAR(MAX),
	@pCustomerIDJson		NVARCHAR(MAX),
	@pCustomerExtJson		NVARCHAR(MAX),
	@pCustomerRelateJson    NVARCHAR(MAX),
	@pCustomerMemberClubJson    NVARCHAR(MAX),
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

--DECLARE
--@pBaseJson NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
--@pCustomerJson NVARCHAR(MAX) = N'[{"RowID":10000000010083,"CustomerID":"000255","CustName":"劉四好","NickName":"三好","BirthDate":"1958-07-14T00:00:00Z","Nationality":"VUT","PlaceOfBirth":"LAO","Sex":"M","Lang":"","SMSLang":"","IsOwner":"N","Introducer":0,"CustRemark":"三好","ProvinceCode":"","CityCode":"","CountyCode":"","Remark":"remark:三好","RecStatus":"A"}]',
--@pCustomerIDJson NVARCHAR(MAX) = N'[{"RowID":10000000010108,"CustomerRID":10000000010083,"IDType":"OTHERS","IDNo":"14195899","IDNationality":"","IDName":"劉四好","RecStatus":"A","RecordState":"U"}]',
--@pCustomerExtJson NVARCHAR(MAX) = N'[]',
--@pCustomerRelateJson NVARCHAR(MAX) =  N'[]',
--@pCustomerMemberClubJson NVARCHAR(MAX) = N'[]',
--@pUpdBy BIGINT = 0,
--@pUpdDT DATETIME2(7) = '2019-10-02 18:58:10 +00:00',
--@pMainCompNo	INT = 80,
--@pIsReturnRID	CHAR(1) = 'Y',
--@pErrCode		INT = 0 ,
--@pErrMsg		NVARCHAR(200) = ''






	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/

	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.

	 /*
	1.1 Checking
	1.2 SetCustomer
	1.3 SetCustomerID
	1.4 SetCustomerExt
	1.5 SetCustomerRelate
	1.6 SetCustomerMemberClub
	1.7 SetPitTranCust

	Checking
	
	1. 客人已存在
	2. 請填寫證件資料
	3. 證件重覆
	4. 證件號碼已被登記, 請通知主管處理
	5. 相關戶口已存在
	6. 請填寫相關戶口
	7. 保存失敗, 身份證類別的證件號碼重覆, 請檢查後重新提交
	*/

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sNewCustomerRowID		BIGINT = 0, --the rowid after inserting the CreditControlContact
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken			VARCHAR(64), -- added on 28/08/2019
	@sDuplicateIDType		VARCHAR(10) = '',
	@sNow					DATETIME2(7) = dbo.fnUTC8Now(), 
	@sUpdBy					BIGINT = @pUpdBy,
	@sXML					XML,
	@sNewCustomer			CHAR(1) = 'N' ,--新增就'Y'
	@sActionType			VARCHAR(1),
	@sCustomerID			VARCHAR(14),
	@sCustomerRID			BIGINT



	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCustomer TABLE(
		RowID  BIGINT,
		CustomerID  varchar(14),
		CustName  nvarchar(50),
		NickName  nvarchar(50),
		BirthDate  DATE,
		CrtTimestamp  datetime2(7),
		Nationality  varchar(3),
		PlaceOfBirth  varchar(3),
		Sex  char(1),
		Lang  varchar(3),
		SMSLang  varchar(3),
		IsOwner  char(1),
		Introducer  BIGINT,
		CustRemark  nvarchar(500),
		ProvinceCode  varchar(14),
		CityCode  varchar(14),
		CountyCode  varchar(14),
		Remark  nvarchar(500),
		RecStatus  char(1)
	);


	
	DECLARE @vDataSet_SetCustomerID Table(
		RowID  BIGINT,
		CustomerRID  BIGINT,
		CrtTimestamp  datetime2(7),
		IDType  varchar(10),
		IDNo  varchar(30),
		IDNationality  varchar(3),
		IDName  nvarchar(50),
		RecStatus  char(1),
		RecordState			VARCHAR(1) 
	)
	
	DECLARE @vDataSet_SetCustomerRelate Table(
		CustomerRID  BIGINT,		
		AgentCodeIn  varchar(14),
		RecStatus  char(1),
		RecType  varchar(20),
		RecordState		VARCHAR(1) 
	)
		
	DECLARE @vDataSet_SetCustomerExt Table(
		RowID  BIGINT,
		CustomerRID  BIGINT,
		CrtTimestamp  datetime2(7),
		ExtType  varchar(30),
		ExtValue  nvarchar(200),
		RecordState		VARCHAR(1) 
	)

	DECLARE @vDataSet_SetCustomerMemberClub Table(
	CustomerRID  bigint,
	MemberClubCode  varchar(30),
	MemberCodeID  varchar(50),
	RecStatus  char(1),
	Remark		NVARCHAR(2000),
	RecordState		VARCHAR(1)
	)

    DECLARE @CustomerRowId TABLE
    (
        RowID BIGINT
    );

	CREATE TABLE #sUpdatedCustomerID ( 
		RowID  BIGINT,
		CustomerRID  BIGINT,
		IDType  varchar(10),
		IDNo  varchar(30)	,
		RecStatus CHAR(1)
	)

	CREATE TABLE #sUpdatedCustomerRelate (
		CustomerRID  BIGINT,
		AgentCodeIn  varchar(14),
		RecStatus  char(1)
	)	

	CREATE TABLE #sCustomerRelate (
		CustomerRID  BIGINT,
		AgentCodeIn  varchar(14),
		RecStatus  char(1),
		RecType  varchar(20),
		RecordState	VARCHAR(1) ,
		UpdBy  BIGINT,
		UpdDT  datetime2(7)
	)


	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END
	
	INSERT INTO @vDataSet_SetCustomer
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
	    RecStatus
	)
	
	SELECT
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
	    RecStatus
	FROM OPENJSON(@pCustomerJson) WITH (
		RowID               varchar(14)  '$.RowID',
		CustomerID          VARCHAR(14) '$.CustomerID',
		CustName			nvarchar(50) '$.CustName',
		NickName			nvarchar(50) '$.NickName',
		BirthDate           DATE     '$.BirthDate',
		CrtTimestamp        datetime2(7) '$.CrtTimestamp', 
		Nationality         varchar(3) '$.Nationality', 
		PlaceOfBirth        varchar(3) '$.PlaceOfBirth', 
		Sex					char(1) '$.Sex', 
		Lang				VARCHAR(3) '$.Lang', 
		SMSLang				VARCHAR(3) '$.SMSLang', 
		IsOwner				CHAR(1) '$.IsOwner', 
		Introducer			BIGINT '$.Introducer', 
		CustRemark			NVARCHAR(500) '$.CustRemark', 
		ProvinceCode		varchar(14) '$.ProvinceCode', 
		CityCode			VARCHAR(14) '$.CityCode', 
		CountyCode			varchar(14) '$.CountyCode',
		Remark				NVARCHAR(500) '$.Remark',
		RecStatus			char(1) '$.RecStatus'	
	)
	
	INSERT INTO @vDataSet_SetCustomerID
	(
	    RowID,
	    CustomerRID,
	    CrtTimestamp,
	    IDType,
	    IDNo,
	    IDNationality,
	    IDName,
	    RecStatus,
	    RecordState
	)
	SELECT      
		RowID,
	    CustomerRID,
	    CrtTimestamp,
	    IDType,
	    UPPER(IDNo),  -- UPDATED on 26/03/2021 全部要入大楷
	    IDNationality,
	    IDName,
	    RecStatus,
	    RecordState
    FROM OPENJSON(@pCustomerIDJson) WITH (
		RowID			BIGINT '$.RowID',
		CustomerRID		BIGINT '$.CustomerRID',
		CrtTimestamp	DATETIME2(7) '$.CrtTimestamp',
		IDType			VARCHAR(10) '$.IDType',
		IDNo			VARCHAR(30) '$.IDNo',
		IDNationality	VARCHAR(3) '$.IDNationality',
		IDName			NVARCHAR(50) '$.IDName',		
		RecStatus		CHAR(1) '$.RecStatus',
		RecordState		VARCHAR(1)  '$.RecordState'
	)

	INSERT INTO @vDataSet_SetCustomerExt
	(
	    RowID,
	    CustomerRID,
	    CrtTimestamp,
	    ExtType,
	    ExtValue,
	    RecordState
	)
	SELECT      
		RowID,
	    CustomerRID,
	    CrtTimestamp,
	    ExtType,
	    ExtValue,
	    RecordState
    FROM OPENJSON(@pCustomerExtJson) WITH (
		RowID			BIGINT '$.RowID',
		CustomerRID		BIGINT '$.CustomerRID',
		CrtTimestamp	DATETIME2(7) '$.CrtTimestamp',
		ExtType			VARCHAR(30) '$.ExtType',
		ExtValue		NVARCHAR(200) '$.ExtValue',	
		RecordState		VARCHAR(1)  '$.RecordState'
	)

	INSERT INTO @vDataSet_SetCustomerRelate
	(
	    CustomerRID,
	    AgentCodeIn,
	    RecStatus,
	    RecType,
	    RecordState
	)
	SELECT      
		CustomerRID,
	    AgentCodeIn,
	    RecStatus,
	    RecType,
	    RecordState
    FROM OPENJSON(@pCustomerRelateJson) WITH (
		CustomerRID		BIGINT '$.CustomerRID',
		AgentCodeIn		VARCHAR(14) '$.AgentCodeIn',
		RecStatus		CHAR(1) '$.RecStatus',
		RecType			VARCHAR(20) '$.RecType',	
		RecordState		VARCHAR(1)  '$.RecordState'
	)

	INSERT INTO @vDataSet_SetCustomerMemberClub
	(
	    CustomerRID,
	    MemberClubCode,
	    MemberCodeID,
	    RecStatus,
		Remark,
	    RecordState
	)
	SELECT      
		CustomerRID,
	    MemberClubCode,
	    MemberCodeID,
	    RecStatus,
		Remark,
	    RecordState
    FROM OPENJSON(@pCustomerMemberClubJson) WITH (
		CustomerRID		BIGINT '$.CustomerRID',
		MemberClubCode	VARCHAR(30) '$.MemberClubCode',
		MemberCodeID	VARCHAR(50) '$.MemberCodeID',	
		RecStatus		CHAR(1) '$.RecStatus',		
		Remark		NVARCHAR(2000) '$.Remark',		
		RecordState		VARCHAR(1)  '$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	
	   SELECT @sNewCustomer = 'Y' FROM @vDataSet_SetCustomer AS vdssc
	   WHERE vdssc.RowID = 0
	   SELECT @sCustomerRID = RowID, @sCustomerID = vdssc.CustomerID FROM @vDataSet_SetCustomer AS vdssc
	   WHERE vdssc.RowID != 0
	--1.1 Checking -----------------------------------------------------------------------------------------------------------------------------------------

		IF (SELECT COUNT(1) FROM @vDataSet_SetCustomer AS vdssc
		INNER JOIN dbo.Customer AS c
		ON vdssc.CustName = c.CustName
		AND c.BirthDate = vdssc.BirthDate
		INNER JOIN dbo.CustomerID AS ci
		ON ci.CustomerRID = c.RowID
		INNER JOIN @vDataSet_SetCustomerID AS vdssci
		ON vdssci.IDType = ci.IDType
		AND vdssci.IDNo = ci.IDNo 
		WHERE c.RecStatus = 'A' AND ci.RecStatus = 'A' AND vdssci.RecordState != 'D') > 0 BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'客人已存在';
			RAISERROR(@pErrMsg, 11, 1);
		END		

		--證件type唔可以duplicate
		--先計del左既customerID, del左既CustomerID 就唔會同dataset到join
		

		IF (SELECT COUNT(CustomerRID) FROM @vDataSet_SetCustomerID AS vdssci) > 0 BEGIN
			INSERT INTO #sUpdatedCustomerID --只有valid ID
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
			WHERE ci.CustomerRID = @sCustomerRID and ci.RecStatus = 'A' 

			DELETE suc 
			FROM #sUpdatedCustomerID suc
			INNER JOIN @vDataSet_SetCustomerID AS vdssci
			ON suc.RowID = vdssci.RowID 
			WHERE vdssci.RecordState = 'D'
			
			UPDATE suc 
			SET suc.IDType = vdssci.IDType,
			suc.IDNo = vdssci.IDNo,
			suc.RecStatus = vdssci.RecStatus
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
				SET @pErrCode = 2;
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

			IF (
			SELECT COUNT(1) FROM @vDataSet_SetCustomerID AS vdssci 
			INNER JOIN dbo.CustomerID AS ci
			ON ci.IDNo = vdssci.IDNo
			WHERE 
			-- 2020/11/30 轉返做全世界都要check 
			--vdssci.IDType IN ('CNID', 'MOID', 'HKID', 'ID')
			--AND ci.IDType IN ('CNID', 'MOID', 'HKID', 'ID') 
			-- AND 
			ci.RecStatus = 'A'
			AND vdssci.RecStatus = 'A'
			AND vdssci.RecordState != 'D'
			) > 0 BEGIN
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
			    SET @pErrCode = 7;
				SET @pErrMsg = N'保存失敗, 身份證類別的證件號碼重覆, 請檢查後重新提交';
				RAISERROR(@pErrMsg, 11, 1);
			END


		END

		--相關戶口checking
		
			IF (SELECT COUNT(CustomerRID) FROM @vDataSet_SetCustomerRelate AS vdsscr) > 0 BEGIN
			INSERT INTO #sUpdatedCustomerRelate
			(
			    CustomerRID,
			    AgentCodeIn,
			    RecStatus
			)
			SELECT 
			CustomerRID,
			AgentCodeIn,
			RecStatus
			FROM dbo.CustomerRelate AS cr
			WHERE cr.CustomerRID = @sCustomerRID
			AND cr.RecStatus = 'A'
		
			DELETE sucr 
			FROM #sUpdatedCustomerRelate sucr
			INNER JOIN @vDataSet_SetCustomerRelate AS vdsscr 
			ON sucr.CustomerRID = vdsscr.CustomerRID
			AND vdsscr.AgentCodeIn = sucr.AgentCodeIn
			WHERE vdsscr.RecordState = 'D'

			
			INSERT INTO #sUpdatedCustomerRelate
			(
			    CustomerRID,
			    AgentCodeIn,
			    RecStatus
			)
			SELECT 
			CustomerRID,
			AgentCodeIn,
			RecStatus
			FROM @vDataSet_SetCustomerRelate AS vdsscr 
			WHERE vdsscr.RecordState = 'I'
			
			
			IF (
			SELECT COUNT(1) FROM #sUpdatedCustomerRelate AS sucr 
			WHERE sucr.RecStatus = 'A'
			GROUP BY sucr.AgentCodeIn
			HAVING COUNT(1) > 1
			) > 1 
			BEGIN
				 SET @pErrCode = 5;
				SET @pErrMsg = N'相關戶口已存在 ';
				RAISERROR(@pErrMsg, 11, 1);
			END
			
			IF (
			SELECT COUNT(1) FROM #sUpdatedCustomerRelate AS sucr
			WHERE sucr.RecStatus = 'A'
			) = 0
			BEGIN
				 SET @pErrCode = 6;
				SET @pErrMsg = N'請填寫相關戶口 ';
				RAISERROR(@pErrMsg, 11, 1);
			END
		END
		
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			--1.2 SetCustomer -----------------------------------------------------------------------------------------------------------------------------------------
			SET @sActionType = 'I'
			SELECT @sActionType = 'U'
			FROM @vDataSet_SetCustomer AS vdssc
			WHERE vdssc.RowID != 0
			
			SET @sXML = '';
			SELECT @sXML = (
			SELECT
				vdssc.RowID,
                  vdssc.CustomerID,
                  vdssc.CustName,
                  vdssc.NickName,
                  vdssc.BirthDate,
                  vdssc.CrtTimestamp,
                  vdssc.Nationality,
                  vdssc.PlaceOfBirth,
                  vdssc.Sex,
                  vdssc.Lang,
                  vdssc.SMSLang,
                  vdssc.IsOwner,
                  vdssc.Introducer,
                  vdssc.CustRemark,
                  vdssc.ProvinceCode,
                  vdssc.CityCode,
                  vdssc.CountyCode,
                  vdssc.Remark,
                  vdssc.RecStatus,
				  @pUpdBy AS UpdBy,
				  @pUpdDT AS UpdDt
				  FROM @vDataSet_SetCustomer AS vdssc
			FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			IF @sXML IS NOT NULL BEGIN
			INSERT INTO @CustomerRowId
			(
				RowID
			)
			EXEC spa.SetCustomer @pXML = @sXML,                 -- xml
			                     @pActionType = @sActionType,            -- char(1)
			                     @pMainCompNo = @pMainCompNo,             -- int
			                     @pTestMode = @sTestMode,               -- int
			                     @pNonceToken = @sNonceToken,            -- varchar(64)
			                     @pErrCode = @pErrCode OUTPUT, -- int
			                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;	

			SELECT @sNewCustomerRowID = cri.RowID 
			FROM @CustomerRowId AS cri

			SELECT @sCustomerID = c.CustomerID FROM dbo.Customer AS c
			WHERE c.RowID = @sNewCustomerRowID
			END

		

			
			--1.3 SetCustomerID -----------------------------------------------------------------------------------------------------------------------------------------
			SET @sXML = '';
			SELECT @sXML = (
			SELECT
				vdssci.RowID,
                CASE WHEN vdssci.CustomerRID = 0 THEN @sNewCustomerRowID ELSE vdssci.CustomerRID END AS CustomerRID,
                vdssci.CrtTimestamp,
                vdssci.IDType,
                vdssci.IDNo,
                vdssci.IDNationality,
                vdssci.IDName,
                vdssci.RecStatus,
                vdssci.RecordState,
				@pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT
				FROM @vDataSet_SetCustomerID AS vdssci 
			FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			IF @sXML IS NOT NULL BEGIN
			EXEC spa.SetCustomerID @pXML = @sXML,                  -- xml
			                       @pMainCompNo = @pMainCompNo,              -- int
			                       @pTestMode = @sTestMode,                -- int
			                       @pIsReturnRID = 'N',            -- char(1)
			                       @pNonceToken = @sNonceToken ,            -- varchar(64)
			                       @pErrCode = @pErrCode OUTPUT, -- int
			                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END

			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;
			
			--1.4 SetCustomerExt -----------------------------------------------------------------------------------------------------------------------------------------
			SET @sXML = '';
			SELECT @sXML = (
			SELECT
				vdssce.RowID,
                CASE WHEN vdssce.CustomerRID = 0 THEN @sNewCustomerRowID ELSE vdssce.CustomerRID END AS CustomerRID,
                vdssce.CrtTimestamp,
                vdssce.ExtType,
                vdssce.ExtValue,
                vdssce.RecordState,
				@pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT
				  FROM @vDataSet_SetCustomerExt AS vdssce 
			FOR XML RAW('Record'), ROOT('DataSet')
		);
			
			IF @sXML IS NOT NULL BEGIN
			EXEC spa.SetCustomerExt @pXML = @sXML,                 -- xml
									@pPitTranRID = 0, -- added on 21/01/2021, 呢個SP 同場面冇關, 入0 就OK 
				                    @pMainCompNo = @pMainCompNo,             -- int
				                    @pTestMode = @sTestMode,               -- int
				                    @pNonceToken = @sNonceToken,            -- varchar(64)
				                    @pErrCode = @pErrCode OUTPUT, -- int
				                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END
			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;
				
			--1.5 SetCustomerRelate -----------------------------------------------------------------------------------------------------------------------------------------

			INSERT INTO #sCustomerRelate
			(
			    CustomerRID,
			    AgentCodeIn,
			    RecStatus,
			    RecType,
				RecordState,
			    UpdBy,
			    UpdDT
			)
			SELECT
				CASE WHEN vdsscr.CustomerRID = 0 THEN @sNewCustomerRowID ELSE vdsscr.CustomerRID END AS CustomerRID,
                vdsscr.AgentCodeIn,
                vdsscr.RecStatus,
                vdsscr.RecType,
                vdsscr.RecordState ,
				@pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT
				FROM @vDataSet_SetCustomerRelate AS vdsscr


			UPDATE scr  -- avoid duplicate primary key, help to change status T--> A
			SET scr.RecordState = 'U'
			FROM #sCustomerRelate scr
			INNER JOIN dbo.CustomerRelate AS cr
			ON cr.CustomerRID = scr.CustomerRID
			AND cr.AgentCodeIn = scr.AgentCodeIn
			AND cr.RecType = scr.RecType
			WHERE scr.RecordState = 'I'

				
			SET @sXML = '';
			SELECT @sXML = (
			SELECT
				CustomerRID,
                AgentCodeIn,
                RecStatus,
                RecType,
                RecordState,
                UpdBy,
                UpdDT 
				FROM #sCustomerRelate
			FOR XML RAW('Record'), ROOT('DataSet')
			);

			IF @sXML IS NOT NULL BEGIN
			EXEC spa.SetCustomerRelate @pXML = @sXML,                 -- xml
			                           @pMainCompNo = @pMainCompNo,             -- int
			                           @pTestMode = @sTestMode,               -- int
			                           @pNonceToken = @sNonceToken,            -- varchar(64)
			                           @pErrCode = @pErrCode OUTPUT, -- int
			                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END
			
			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;

			--1.6 SetCustomerMemberClub -----------------------------------------------------------------------------------------------------------------------------------------
			SET @sXML = '';
			SELECT @sXML = (
			SELECT
				CASE WHEN vdsscmc.CustomerRID = 0 THEN @sNewCustomerRowID ELSE vdsscmc.CustomerRID END AS CustomerRID,
                vdsscmc.MemberClubCode,
                vdsscmc.MemberCodeID,
                vdsscmc.RecStatus,
				vdsscmc.Remark,
			    @pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT,
				CASE WHEN cmc.MemberCodeID IS NOT NULL AND vdsscmc.RecordState = 'I' THEN 'U' ELSE vdsscmc.RecordState END AS RecordState -- updated on 10/11/2020
				FROM @vDataSet_SetCustomerMemberClub AS vdsscmc
				LEFT JOIN dbo.CustomerMemberClub cmc
							ON cmc.CustomerRID = vdsscmc.CustomerRID
							AND cmc.MemberClubCode = vdsscmc.MemberClubCode
			FOR XML RAW('Record'), ROOT('DataSet')
			);
		

			IF @sXML IS NOT NULL BEGIN
			EXEC spa.SetCustomerMemberClub @pXML = @sXML,                 -- xml
			                               @pMainCompNo = @pMainCompNo,             -- int
										   @pTestMode = @sTestMode,               -- int
										   @pNonceToken = @sNonceToken,            -- varchar(64)
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END
			
			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;
			
			-- 1.7 SetPitTranCust
			SET @sXML = '';
			SELECT @sXML = (

				SELECT
                ptc.RowID,
				ptc.PitTranRID,
				ptc.CustType,
				ptc.ReferRID,
				vdssc.CustName,
				vdssc.NickName,
				ptc.CustRemark,
				@pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT,
				ptc.IsCust,
				'U' AS RecordState
				FROM @vDataSet_SetCustomer AS vdssc
				INNER JOIN dbo.PitTranCust AS ptc
					ON vdssc.RowID = ptc.ReferRID
						
				WHERE 
				vdssc.RowID <> 0 
				AND 
				ptc.CustType = 'CUST'
				AND
				ptc.ReferRID = vdssc.RowID
				AND 
				(vdssc.CustName <> ptc.CustName
				OR
				vdssc.NickName <> ptc.NickName
				)
				FOR XML RAW('Record') ,
							ROOT('DataSet')
			);

			IF @sXML IS NOT NULL BEGIN
				EXEC spa.SetPitTranCust @pXML = @sXML,                 -- xml
										@pMainCompNo = @pMainCompNo,             -- int
										@pTestMode = @sTestMode,               -- int
										@pNonceToken = @sNonceToken,            -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			END
			
			IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			IF @sNewCustomer = 'Y' BEGIN
			SELECT
        		@sNewCustomerRowID AS RowID, 
				@sCustomerID AS CustomerID
			END
			ELSE BEGIN
			SELECT
        		@sCustomerRID AS RowID, 
				@sCustomerID AS CustomerID
			END
		END

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
				
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		PRINT @pErrMsg
		--PRINT @pErrCode
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
	IF OBJECT_ID('tempdb..#sUpdatedCustomerID') IS NOT NULL
        DROP TABLE #sUpdatedCustomerID;	
	
	IF OBJECT_ID('tempdb..#sUpdatedCustomerRelate') IS NOT NULL
        DROP TABLE #sUpdatedCustomerRelate;	

	IF OBJECT_ID('tempdb..#sCustomerRelate') IS NOT NULL
        DROP TABLE #sCustomerRelate;	
		
END
GO
