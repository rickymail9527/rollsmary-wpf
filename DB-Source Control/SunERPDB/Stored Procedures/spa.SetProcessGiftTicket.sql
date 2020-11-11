SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessGiftTicket]
    @pBaseJson		 NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
	@pJson			 NVARCHAR(MAX),
    @pMainCompNo     INT,
    @pErrCode        INT           = 0 OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT


AS
BEGIN
	-- Error Code list 
	/*
	Input Code type
	1001, 禮品類型不正確
	1002, 禮遇卷種類不正確
	1003, 同會籍升級發放規則不正確
	1004, 身份/層級變更後保留規則不正確
	1005, 身份/層級不正確
	1006, 兌換部門不正確
	1007, 語言不正確
	1008, 未設定最大使用值
	1009, 未設定列表圖標
	1010, 未設定詳細圖片

	Business Logic
	3001, 兌換已開始, 禮遇卷種類不能更改
	3002, 兌換已開始, 發放保留設定不能更改

	RecordState Type
	5001, Invalid GiftTicket RecordState
	5002, Invalid GiftTicketAcctTypeRule RecordState
	5003, Invalid GiftTicketTranslation RecordState
	5004, Invalid GiftTicketUserRole RecordState
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE
    @sBeginTranCount         INT           = 0,
	@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken VARCHAR(64) = '',			
	@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),
	@sGiftTicketRID			 BIGINT		   = 0,
	@sUpdDT                  DATETIME2(7)  = dbo.fnUTC8Now(),
	@sUpdBy					 BIGINT		   = 0,
	@sGiftTicketRecordState CHAR(1),
	@sCategoryCode VARCHAR(20),
	@sIssueType VARCHAR(50),
	@sImageData VARBINARY(MAX),
	@sImageName NVARCHAR(200),
	@sImageExt  VARCHAR(5),
	@sIconData VARBINARY(MAX),
	@sIconName NVARCHAR(200),
	@sIconExt  VARCHAR(5),
	@vSetGiftTicketJson NVARCHAR(MAX),
	@vSetGiftTicketAcctTypeRuleJson NVARCHAR(MAX),
	@vSetGiftTicketTranslationJson NVARCHAR(MAX),
	@vSetGiftTicketUserRoleJson NVARCHAR(MAX),
	@vImageDocumentJson NVARCHAR(MAX),
	@vSetImageDocumentXML XML,
	@vIconDocumentJson NVARCHAR(MAX),
	@vSetIconDocumentXML XML;

	CREATE TABLE #ds_GiftTicketRID (
		RowID BIGINT
	)

	CREATE TABLE #ds_ImageDocumentRID (
		RowID BIGINT
	)

	CREATE TABLE #ds_GiftTicketAcctTypeRule (
		RowID BIGINT,
		GiftTicketRID BIGINT,
		AccountType VARCHAR(30),
		IssueType VARCHAR(30),
		IssueRule VARCHAR(30),
		ReserveRule VARCHAR(30),
		Qty INT,
        IsUnlimited BIT,
		RecStatus CHAR(1),
		UpdBy BIGINT,
		RecordState CHAR(1)
	)

	CREATE TABLE #ds_GiftTicketTranslation (
		RowID BIGINT,
		GiftTicketRID BIGINT,
		LanguageCode VARCHAR(10),
		Name NVARCHAR(200),
		Content NVARCHAR(MAX),
		TermAndCondition NVARCHAR(MAX),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		RecordState CHAR(1)
	)

	CREATE TABLE #ds_GiftTicketUserRole (
		RowID BIGINT,
		GiftTicketRID BIGINT,
		UserRole VARCHAR(20),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		RecordState CHAR(1)
	)

	CREATE TABLE #ds_image_Document (
		RowID bigint, 
		CompNo int, 
		CageCodeIn varchar(14),
		RefTable varchar(50),
		RefRID bigint,
		FileDataStreamID uniqueidentifier,
		DocName nvarchar(100),
		DocExt varchar(5),
		DocType varchar(20),
		Category varchar(20),
		DocDesc nvarchar(100),
		RecStatus char(1),
		UpdBy bigint,
		UpdDt datetime2(7),
		SysRemark nvarchar(200),
		UUID VARCHAR(30),
		SizeType CHAR(1)
	)

	CREATE TABLE #ds_icon_Document (
		RowID bigint, 
		CompNo int, 
		CageCodeIn varchar(14),
		RefTable varchar(50),
		RefRID bigint,
		FileDataStreamID uniqueidentifier,
		DocName nvarchar(100),
		DocExt varchar(5),
		DocType varchar(20),
		Category varchar(20),
		DocDesc nvarchar(100),
		RecStatus char(1),
		UpdBy bigint,
		UpdDt datetime2(7),
		SysRemark nvarchar(200),
		UUID VARCHAR(30),
		SizeType CHAR(1)
	)

	SELECT TOP 1 
			@sTestMode = ISNULL(TestMode, 0),
			@sNonceToken = ISNULL(NonceToken, ''),
			@sLastUpdDT = ISNULL(LastUpdDT, dbo.fnUTC8Now())
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

	SELECT  TOP 1
			  @sGiftTicketRID = RowID
			, @sCategoryCode = CategoryCode
			, @sIssueType = IssueType
			, @sUpdBy = UpdBy
			, @sGiftTicketRecordState = RecordState
			, @vSetGiftTicketAcctTypeRuleJson = IIF(ISJSON(AgentRules) = 1, AgentRules, '[]')
			, @vSetGiftTicketTranslationJson = IIF(ISJSON(Translation) = 1, Translation, '[]')
			, @vSetGiftTicketUserRoleJson = IIF(ISJSON(UserRoles) = 1, UserRoles, '[]')
			, @vImageDocumentJson = IIF(ISJSON(ImageDocument) = 1, ImageDocument, '[]')
			, @vIconDocumentJson = IIF(ISJSON(IconDocument) = 1, IconDocument, '[]')
        FROM    
			OPENJSON(@pJson)		
		WITH (
			 RowID			BIGINT '$.RowID', 
			 CategoryCode	VARCHAR(20) '$.CategoryCode', 
			 IssueType		NVARCHAR(50) '$.IssueType', 
			 UpdBy			BIGINT '$.UpdBy', 
			 AgentRules		NVARCHAR(MAX) '$.AgentRules', 
			 Translation	NVARCHAR(MAX) '$.Translation', 
			 UserRoles		NVARCHAR(MAX) '$.UserRoles', 
			 ImageDocument	NVARCHAR(MAX) '$.ImageDocument',
			 IconDocument	NVARCHAR(MAX) '$.IconDocument',
			 RecordState	VARCHAR(1)
		);


	INSERT INTO #ds_GiftTicketAcctTypeRule (
		RowID,
		GiftTicketRID,
		AccountType,
		IssueType,
		IssueRule,
		ReserveRule,
		Qty,
        IsUnlimited,
		RecStatus,
		UpdBy,
		RecordState
	)
	SELECT  
			  RowID
			, @sGiftTicketRID
			, AccountType
			, @sIssueType
			, IssueRule
			, ReserveRule
			, Qty
            , IsUnlimited
			, RecStatus = IIF(RecordState = 'I', 'A', NULL)
			, @sUpdBy
			, RecordState
        FROM    
			OPENJSON(@vSetGiftTicketAcctTypeRuleJson)		
		WITH (
			 RowID			BIGINT '$.RowID', 
			 IssueRule		VARCHAR(20) '$.IssueRule', 
			 AccountType	VARCHAR(20) '$.AccountType', 
			 ReserveRule	VARCHAR(20) '$.ReserveRule',
			 Qty			INT  '$.Qty',
			 IsUnlimited	BIT  '$.IsUnlimited',
			 RecordState	VARCHAR(1)
		);
	-- reset it, reuse later
	SET @vSetGiftTicketAcctTypeRuleJson = '';


	INSERT INTO #ds_GiftTicketTranslation (
		RowID,
		GiftTicketRID,
		LanguageCode,
		Name,
		Content,
		TermAndCondition,
		RecStatus,
		UpdBy,
		RecordState
	)
	SELECT  
			  RowID
			, @sGiftTicketRID
			, LanguageCode
			, Name
			, Content
			, TermAndCondition
			, RecStatus = IIF(RecordState = 'I', 'A', NULL)
			, @sUpdBy
			, RecordState
        FROM    
			OPENJSON(@vSetGiftTicketTranslationJson)		
		WITH (
			 RowID				BIGINT '$.RowID', 
			 LanguageCode		VARCHAR(10) '$.LanguageCode', 
			 Name				NVARCHAR(200) '$.Name',
			 Content			NVARCHAR(MAX) '$.Content',
			 TermAndCondition	NVARCHAR(MAX) '$.TermAndCondition', 
			 RecordState		VARCHAR(1)
		);
	-- reset it, reuse later
	SET @vSetGiftTicketTranslationJson = '';

	INSERT INTO #ds_GiftTicketUserRole (
		RowID,
		GiftTicketRID,
		UserRole,
		RecStatus,
		UpdBy,
		RecordState
	)
	SELECT  
			  RowID
			, @sGiftTicketRID
			, UserRole
			, RecStatus = IIF(RecordState = 'I', 'A', NULL)
			, @sUpdBy
			, RecordState
		FROM    
			OPENJSON(@vSetGiftTicketUserRoleJson)		
		WITH (
				RowID		BIGINT '$.RowID', 
				UserRole	VARCHAR(20) '$.UserRole', 
				RecordState	VARCHAR(1)
		);
	-- reset it, reuse later
	SET @vSetGiftTicketUserRoleJson = '';


	-- Image Document
	SELECT 
		  @sImageData = FileData
		, @sImageName = FileName
		, @sImageExt = FileExt
	FROM 
		OPENJSON(@vImageDocumentJson)		
		WITH (
			 FileData	VARBINARY(MAX) '$.FileData', 
			 FileName	NVARCHAR(200) '$.FileName', 
			 FileExt	VARCHAR(5) '$.FileExt'
		);
	SET @vImageDocumentJson = '';

	IF (@sImageData IS NOT NULL)
	BEGIN
		INSERT INTO　#ds_image_Document
		SELECT	RowID = 0,
				CompNo = @pMainCompNo,
				CageCodeIn = '',
				RefTable = 'GiftTicket',
				RefRID = @sGiftTicketRID, 
				FileDataStreamID =NULL,
				DocName = @sImageName,
				DocExt = @sImageExt,
				DocType = 'PHOTO',
				Category = 'GIFT', 
				DocDesc = '', 
				RecStatus = 'A', 
				@sUpdBy AS UpdBy, 
				@sUpdDT AS UpdDt, 
				SysRemark = '', 
				UUID = '', 
				SizeType = 'O' 
	END
	-- End Image Document

	-- Icon Document
	SELECT 
		  @sIconData = FileData
		, @sIconName = FileName
		, @sIconExt = FileExt
	FROM 
		OPENJSON(@vIconDocumentJson)		
		WITH (
			 FileData	VARBINARY(MAX) '$.FileData', 
			 FileName	NVARCHAR(200) '$.FileName', 
			 FileExt	VARCHAR(5) '$.FileExt'
		);
	SET @vIconDocumentJson = '';

	IF (@sIconData IS NOT NULL)
	BEGIN
		INSERT INTO　#ds_icon_Document
		SELECT	RowID = 0,
				CompNo = @pMainCompNo,
				CageCodeIn = '',
				RefTable = 'GiftTicket',
				RefRID = @sGiftTicketRID, 
				FileDataStreamID =NULL,
				DocName = @sIconName,
				DocExt = @sIconExt,
				DocType = 'ICON',
				Category = 'GIFT', 
				DocDesc = '', 
				RecStatus = 'A', 
				@sUpdBy AS UpdBy, 
				@sUpdDT AS UpdDt, 
				SysRemark = '', 
				UUID = '', 
				SizeType = 'O' 
	END
	-- End Icon Document


	BEGIN TRY
	-- Checking 
	-- TODO 

	-- RecordState Type
	/*
	* I - Insert
	* U - Update
	* D - Terminate
	*/
	IF (@sGiftTicketRecordState <> 'I' AND @sGiftTicketRecordState <> 'U' AND @sGiftTicketRecordState <> 'D')
	BEGIN
		SET @pErrCode = 5001;
		SET @pErrMsg = 'Invalid GiftTicket RecordState'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (SELECT 1 FROM  #ds_GiftTicketAcctTypeRule WHERE RecordState NOT IN ('I', 'U', 'D'))
	BEGIN
		SET @pErrCode = 5002;
		SET @pErrMsg = 'Invalid GiftTicketAcctTypeRule RecordState'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (SELECT 1 FROM  #ds_GiftTicketTranslation WHERE RecordState NOT IN ('I', 'U', 'D'))
	BEGIN
		SET @pErrCode = 5003;
		SET @pErrMsg = 'Invalid GiftTicketTranslation RecordState'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (SELECT 1 FROM  #ds_GiftTicketUserRole WHERE RecordState NOT IN ('I', 'D'))
	BEGIN
		SET @pErrCode = 5004;
		SET @pErrMsg = 'Invalid GiftTicketUserRole RecordState'
		RAISERROR(@pErrMsg, 16, 1)
	END

	-- Input Code type
	IF (@sGiftTicketRecordState = 'I')
	BEGIN
	-- only checking input when insert
		IF NOT EXISTS (
			SELECT 1 FROM SUNERP.dbo.LookUpItem
			WHERE RecType = 'GIFT_TICKET_CATEGORY_CODE'
			AND RecCode = @sCategoryCode
		)
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = N'禮品類型不正確'
			RAISERROR(@pErrMsg, 16, 1)
		END

		IF NOT EXISTS (
			SELECT 1 FROM SUNERP.dbo.LookUpItem
			WHERE RecType = 'GIFT_TICKET_ISSUE_TYPE'
			AND RecCode = @sIssueType
		)
		BEGIN
			SET @pErrCode = 1002;
			SET @pErrMsg = N'禮遇卷種類不正確'
			RAISERROR(@pErrMsg, 16, 1)
		END

	END

	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketAcctTypeRule tmp
		LEFT JOIN dbo.LookUpItem look_up 
		ON (
			(tmp.IssueType = 'ONE_OFF' AND look_up.RecType = 'GIFT_TICKET_ISSUE_RULE_ONE_OFF')
		OR  (tmp.IssueType = 'PERIODICAL' AND look_up.RecType = 'GIFT_TICKET_ISSUE_RULE_PERIOD')
		)
		AND look_up.RecCode = tmp.IssueRule
		WHERE look_up.RowID IS NULL
		AND tmp.RecordState = 'I'
	)
	BEGIN
		SET @pErrCode = 1003;
		SET @pErrMsg = N'同會籍升級發放規則不正確'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketAcctTypeRule tmp
		LEFT JOIN dbo.LookUpItem look_up 
		ON look_up.RecType = 'GIFT_TICKET_REVERSE_RULES'
		AND look_up.RecCode = tmp.ReserveRule
		WHERE look_up.RowID IS NULL
		AND tmp.RecordState = 'I'
	)
	BEGIN
		SET @pErrCode = 1004;
		SET @pErrMsg = N'身份/層級變更後保留規則不正確'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketAcctTypeRule tmp
		LEFT JOIN dbo.LookUpItem look_up 
		ON look_up.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL'
		AND look_up.RecCode = tmp.AccountType
		WHERE look_up.RowID IS NULL
		AND tmp.RecordState = 'I'
	)
	BEGIN
		SET @pErrCode = 1005;
		SET @pErrMsg = N'身份/層級不正確'
		RAISERROR(@pErrMsg, 16, 1)
	END


	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketUserRole tmp
		LEFT JOIN dbo.LookUpItem look_up 
		ON look_up.RecType = 'GIFT_TICKET_USER_ROLE'
		AND look_up.RecCode = tmp.UserRole
		WHERE look_up.RowID IS NULL
		AND tmp.RecordState = 'I'
	)
	BEGIN
		SET @pErrCode = 1006;
		SET @pErrMsg = N'兌換部門不正確'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketTranslation tmp
		LEFT JOIN dbo.GiftLanguage lang 
		ON lang.Code = tmp.LanguageCode
		WHERE lang.RowID IS NULL
		AND tmp.RecordState = 'I'
	)
	BEGIN
		SET @pErrCode = 1007;
		SET @pErrMsg = N'語言不正確'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (
		SELECT 1 FROM #ds_GiftTicketAcctTypeRule tmp
		WHERE tmp.IsUnlimited  = 0
		AND tmp.Qty = 0
		AND tmp.RecordState IN ('I', 'U')
	)
	BEGIN
		SET @pErrCode = 1008;
		SET @pErrMsg = N'未設定最大使用值'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF (@sIconData IS NULL AND @sGiftTicketRecordState = 'I')
	BEGIN
		SET @pErrCode = 1009;
		SET @pErrMsg = N'未設定列表圖標'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF (@sImageData IS NULL AND @sGiftTicketRecordState = 'I')
	BEGIN
		SET @pErrCode = 1010;
		SET @pErrMsg = N'未設定詳細圖片'
		RAISERROR(@pErrMsg, 16, 1)
	END

	-- Business Logic
	-- 1. cannot update issue type & AcctRule when GiftTicket have been issued
	IF EXISTS (
		SELECT 1 
		FROM GiftTicket gt
		INNER JOIN dbo.GiftSummary gs
		ON gt.RowID = gs.GiftTicketRID
		WHERE gt.RowID = @sGiftTicketRID
		AND gt.IssueType <> @sIssueType
	)
	BEGIN
		SET @pErrCode = 3001;
		SET @pErrMsg = N'兌換已開始, 禮遇卷種類不能更改'
		RAISERROR(@pErrMsg, 16, 1)
	END

	IF EXISTS (
		SELECT 1 
		FROM GiftTicket gt
		INNER JOIN dbo.GiftSummary gs
		ON gt.RowID = gs.GiftTicketRID
		INNER JOIN #ds_GiftTicketAcctTypeRule tmp_gtatr
		ON gt.RowID = tmp_gtatr.GiftTicketRID
	)
	BEGIN
		SET @pErrCode = 3002;
		SET @pErrMsg = N'兌換已開始, 發放保留設定不能更改'
		RAISERROR(@pErrMsg, 16, 1)
	END

	-- END Checking

	-- Preparation (D / U)
	IF (@sGiftTicketRecordState = 'D')
	BEGIN
		-- Terminate all related GiftTicket records
		PRINT('Prepare Terminate')

		SET @vSetGiftTicketJson = (
			SELECT 
				  RowID = @sGiftTicketRID
				, UpdBy = @sUpdBy
				, RecordState = @sGiftTicketRecordState
			FOR JSON PATH
		)

		SET @vSetGiftTicketAcctTypeRuleJson = (
			SELECT 
				  gtatr.RowID
				, UpdBy = @sUpdBy
				, RecordState = 'D'
			FROM GiftTicketAcctTypeRule gtatr
			WHERE gtatr.GiftTicketRID = @sGiftTicketRID
			FOR JSON PATH
		)

		SET @vSetGiftTicketTranslationJson = (
			SELECT 
				  gtt.RowID
				, UpdBy = @sUpdBy
				, RecordState = 'D'
			FROM dbo.GiftTicketTranslation gtt
			WHERE gtt.GiftTicketRID = @sGiftTicketRID
			FOR JSON PATH
		)

		SET @vSetGiftTicketUserRoleJson = (
			SELECT 
				  gtur.RowID
				, UpdBy = @sUpdBy
				, RecordState = 'D'
			FROM dbo.GiftTicketUserRole gtur
			WHERE gtur.GiftTicketRID = @sGiftTicketRID
			FOR JSON PATH
		)
	END
	ELSE IF　(@sGiftTicketRecordState = 'U')
	BEGIN
		PRINT('Prepare Modify')

		-- Updated IssueType (一次性禮遇 / 週期性禮遇)
		IF EXISTS 
		(
			SELECT 1
			FROM dbo.GiftTicket gt
			WHERE gt.RowID = @sGiftTicketRID
			AND gt.IssueType <> @sIssueType
		)
		BEGIN 
			-- Terminate Origin IssueType Set
			INSERT INTO #ds_GiftTicketAcctTypeRule
			(
			    RowID,
			    UpdBy,
			    RecordState
			)
			SELECT 
				  gtatr.RowID
				, @sUpdBy
				, 'D'
			FROM GiftTicketAcctTypeRule gtatr
			WHERE gtatr.GiftTicketRID = @sGiftTicketRID
		END

		SET @vSetGiftTicketJson = (
			SELECT 
				  RowID = @sGiftTicketRID
				, CategoryCode = @sCategoryCode
				, IssueType = @sIssueType
				, UpdBy = @sUpdBy
				, RecordState = @sGiftTicketRecordState
			FOR JSON PATH
		)

	END
	-- END Preparation


	-- main logic
	SET @sBeginTranCount = @@trancount;

	SELECT
        @pErrCode = 0,
        @pErrMsg = '';


	
	IF @sBeginTranCount = 0
    BEGIN
        BEGIN TRAN;
    END;

	IF (@sGiftTicketRecordState = 'D' OR　@sGiftTicketRecordState = 'U')
	BEGIN
		PRINT('Action Terminate / Update')
		EXEC spa.SetGiftTicket @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                       @pJson = @vSetGiftTicketJson,                 -- nvarchar(max)
		                       @pMainCompNo = @pMainCompNo,             -- int
		                       @pIsReturnRID = 'N',       -- char(1)
		                       @pErrCode = @pErrCode OUTPUT, -- int
		                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END
	ELSE IF　(@sGiftTicketRecordState = 'I')
	BEGIN
		PRINT('Action Insert')

		SET @vSetGiftTicketJson = (
			SELECT 
				  RowID = 0
				, CategoryCode = @sCategoryCode
				, IssueType = @sIssueType
				, RecStatus = 'A'
				, UpdBy = @sUpdBy
				, RecordState = @sGiftTicketRecordState
			FOR JSON PATH
		)

		INSERT INTO #ds_GiftTicketRID (
			RowID
		)
		EXEC spa.SetGiftTicket @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                       @pJson = @vSetGiftTicketJson,                 -- nvarchar(max)
		                       @pMainCompNo = @pMainCompNo,             -- int
		                       @pIsReturnRID = 'Y',       -- char(1)
		                       @pErrCode = @pErrCode OUTPUT, -- int
		                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END

		SET @sGiftTicketRID = (SELECT TOP 1 RowID FROM #ds_GiftTicketRID)

		-- Update Master Table key 
		UPDATE #ds_GiftTicketAcctTypeRule SET GiftTicketRID = @sGiftTicketRID;
		UPDATE #ds_GiftTicketTranslation SET GiftTicketRID = @sGiftTicketRID;
		UPDATE #ds_GiftTicketUserRole SET GiftTicketRID = @sGiftTicketRID;
		UPDATE #ds_image_Document SET RefRID = @sGiftTicketRID;
		UPDATE #ds_icon_Document SET RefRID = @sGiftTicketRID;
		
	END

	-- Reform Json / XML from temp table
	IF (@sGiftTicketRecordState = 'I' OR  @sGiftTicketRecordState = 'U')
	BEGIN 
		SET @vSetGiftTicketAcctTypeRuleJson = (
			SELECT * FROM #ds_GiftTicketAcctTypeRule
			FOR JSON PATH
		);

		SET @vSetGiftTicketTranslationJson = (
			SELECT * FROM #ds_GiftTicketTranslation
			FOR JSON PATH
		);

		SET @vSetGiftTicketUserRoleJson = (
			SELECT * FROM #ds_GiftTicketUserRole
			FOR JSON PATH
		);

		SET @vSetImageDocumentXML = (
			SELECT * FROM #ds_image_Document
			FOR XML RAW('Record'), ROOT('DataSet')
		)

		SET @vSetIconDocumentXML = (
			SELECT * FROM #ds_icon_Document
			FOR XML RAW('Record'), ROOT('DataSet')
		)
	END
		
	IF ISJSON(@vSetGiftTicketAcctTypeRuleJson) = 1
	BEGIN
		EXEC spa.SetGiftTicketAcctTypeRule @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                @pJson = @vSetGiftTicketAcctTypeRuleJson,                 -- nvarchar(max)
			                                @pMainCompNo = @pMainCompNo,             -- int
			                                @pIsReturnRID = 'N',       -- char(1)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END

	IF ISJSON(@vSetGiftTicketTranslationJson) = 1
	BEGIN
		EXEC spa.SetGiftTicketTranslation @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                @pJson = @vSetGiftTicketTranslationJson,                 -- nvarchar(max)
			                                @pMainCompNo = @pMainCompNo,             -- int
			                                @pIsReturnRID = 'N',       -- char(1)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END

	IF ISJSON(@vSetGiftTicketUserRoleJson) = 1
	BEGIN
		PRINT('SetGiftTicketUserRole')
		EXEC spa.SetGiftTicketUserRole @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                @pJson = @vSetGiftTicketUserRoleJson,                 -- nvarchar(max)
			                                @pMainCompNo = @pMainCompNo,             -- int
			                                @pIsReturnRID = 'N',       -- char(1)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END

	-- Image
	IF (@vSetImageDocumentXML IS NOT NULL)
	BEGIN
		-- SUNERP_DOC.dbo.Document
		INSERT INTO #ds_ImageDocumentRID (
			ROWID
		)
		EXEC [spa].[SetDocument] @pXML = @vSetImageDocumentXML,         -- xml
								@pActionType = 'I',           -- char(1)
								@pMainCompNo = @pMainCompNo,  -- int
								@pFile = @sImageData,                -- varbinary(max)
								@pFromRollex = 'N',            -- char(1)
								@pNonceToken = '',            -- varchar(64)
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END

	-- Icon
	IF (@vSetIconDocumentXML IS NOT NULL)
	BEGIN
		-- SUNERP_DOC.dbo.Document
		INSERT INTO #ds_ImageDocumentRID (
			ROWID
		)
		EXEC [spa].[SetDocument] @pXML = @vSetIconDocumentXML,         -- xml
								@pActionType = 'I',           -- char(1)
								@pMainCompNo = @pMainCompNo,  -- int
								@pFile = @sIconData,                -- varbinary(max)
								@pFromRollex = 'N',            -- char(1)
								@pNonceToken = '',            -- varchar(64)
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	
		IF　(@pErrCode > 0 )
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
	END



		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;				 
        END;
       
	   -- REturn GiftTicket.RowID
	   SELECT @sGiftTicketRID RowID;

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

	DROP TABLE IF EXISTS #ds_GiftTicketAcctTypeRule;
	DROP TABLE IF EXISTS #ds_image_Document;
	DROP TABLE IF EXISTS #ds_icon_Document;
	DROP TABLE IF EXISTS #ds_ImageDocumentRID
	DROP TABLE IF EXISTS #ds_GiftTicketRID;
	DROP TABLE IF EXISTS #ds_GiftTicketTranslation;
	DROP TABLE IF EXISTS #ds_GiftTicketUserRole;



END
GO
