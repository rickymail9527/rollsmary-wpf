SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitContactAction] 
/*
	Description:
	************
	This SP is a process SP To insert or update dbo.PitContact and dbo.PitContactDtl

	Remarks: 
	********
	#OP : 35500 [場面V3] 接觸介面內新增可選擇接觸對像 
	In this SP, We assume there's only one header shared by the details of the xml input. So no looping in handling PitContact

	PIT_CONTACT_CONTENT_TYPE 係MULTIPLE CHOICE , 所以FRONTEND 要比UNTICK 左既RECORD, 轉 基本接觸 要UNTICK 番之前TICK 過既接觸內容



	27/04/2020 

	*/
    @pXML			XML,
	@pXMLDetail		XML,
    @pMainCompNo	INT,
	@pUpdBy			BIGINT, -- wUsrId from loginInfo , used for Header 
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SET NOCOUNT ON;
		DECLARE
    	@sBeginTranCount		INT = 0,
		@sActionType			CHAR(1),
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sPitContactXML			XML,
		@sPitContactDtlXML		XML,
		@sPitContactLogXML		XML,
		@sContactCode			VARCHAR(30)

	-- table placeholder for 
	DECLARE @vDataSet_SetPitContact TABLE(
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		PitTranRID			BIGINT,
	    CrtTimestamp		DATETIME2(7),
		PitAuthType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
	    ContactDetail		NVARCHAR(1000),
	    RecStatus			CHAR(1),
		CreateBy			BIGINT
	);

	DECLARE @vDataSet_SetPitContactDtl TABLE(
		ActionDtlRowID		BIGINT,
		PitContactRID		BIGINT, 
		RecType				VARCHAR(30),
		ItemCode			VARCHAR(30),
		ContactValue		CHAR(1)
	);

	CREATE TABLE #sPitContactLogDtl
	(
		RowID BIGINT,
		PitContactRID BIGINT,
		PitTranRID BIGINT,
		Step INT,
		CrtTimestamp DATETIME2(7),
		ContactCode VARCHAR(1000),
		PersonalizedContactType  VARCHAR(1000),
		ContactContentCode VARCHAR(1000),
		PitAuthType varchar(10),
		ReferRID BIGINT,
		CustName nvarchar(50),
		ContactDetail NVARCHAR(1000),
		CreateBy BIGINT,
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);


	CREATE TABLE #sPitContactList(
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		PitTranRID			BIGINT,
	    CrtTimestamp		DATETIME2(7),
		PitAuthType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
	    ContactDetail		NVARCHAR(1000),
	    RecStatus			CHAR(1),
		CreateBy			BIGINT,
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sPitContactDtlList (
		RowID				BIGINT,
		PitContactRID		BIGINT,
		RecType				VARCHAR(30),
		ItemCode			VARCHAR(30),
		ContactValue		CHAR(1),
		UpdBy				BIGINT, -- Dtl's UpdBy, not Header's ()
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)

	)

	CREATE TABLE #sPitContactRID (
		RowID			BIGINT
	)
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	-- get data from XML, store in @vDataSet_SetPitContactAction

	INSERT INTO @vDataSet_SetPitContact
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
		PitAuthType,
		ReferRID,
		CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy
	)
	SELECT
		RowID				= T.tmp.value('@RowID',					'BIGINT'), 
		CompNo				= T.tmp.value('@CompNo',				'INT'), 
		CageCodeIn			= T.tmp.value('@CageCodeIn',			'VARCHAR(14)'), 
	    PitTranRID			= T.tmp.value('@PitTranRID',			'BIGINT'),
	    CrtTimestamp		= T.tmp.value('@CrtTimestamp',			'DATETIME2(7)'),
		PitAuthType			= T.tmp.value('@PitAuthType',			'VARCHAR(10)'),
		ReferRID			= T.tmp.value('@ReferRID',				'BIGINT'),
		CustName			= T.tmp.value('@CustName',				'NVARCHAR(50)'),
	    ContactDetail		= T.tmp.value('@ContactDetail',			'NVARCHAR(1000)'),
	    RecStatus			= T.tmp.value('@RecStatus',				'CHAR(1)'),
	    CreateBy			= T.tmp.value('@CreateBy',				'BIGINT')
	FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	-- dtl xml
	INSERT INTO @vDataSet_SetPitContactDtl
	(
		-- Dtl
	    ActionDtlRowID,
	    PitContactRID,
		RecType,
	    ItemCode,
	    ContactValue
	)
	SELECT
		-- Dtl
	    ActionDtlRowID		= T.tmp.value('@ActionDtlRowID',		'BIGINT'),
	    PitContactRID		= T.tmp.value('@PitContactRID',			'BIGINT'), 
		RecType				= T.tmp.value('@RecType',				'VARCHAR(30)'),
		ItemCode			= T.tmp.value('@ItemCode',				'VARCHAR(30)'),
	    ContactValue		= T.tmp.value('@ContactValue',			'CHAR(1)')
	FROM @pXMLDetail.nodes('/DataSet/Record') T (tmp)

	

	-- Set Data to Insert

	-- Detail
	INSERT INTO #sPitContactDtlList
	(
	    RowID,
	    PitContactRID,
		RecType,
	    ItemCode,
	    ContactValue,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		vdsspcd.ActionDtlRowID,
		vdsspcd.PitContactRID,
		vdsspcd.RecType,
		vdsspcd.ItemCode,
		vdsspcd.ContactValue,
		@pUpdBy AS UpdBy,
		@sNow AS UpdDT,
		CASE WHEN vdsspcd.ActionDtlRowID = 0 THEN 'I' ELSE 'U' END

	FROM @vDataSet_SetPitContactDtl vdsspcd

	-- get ItemCode 
	SELECT TOP(1)
	@sContactCode = spcdl.ItemCode
	FROM #sPitContactDtlList spcdl
	WHERE spcdl.RecType = 'PIT_CONTACT_TYPE'


	-- header
	--  We assume there's only one header shared by the details of the xml input. So We only get the top record from @vDataSet_SetPitContactAction

	INSERT INTO #sPitContactList
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
		PitAuthType,		
		ReferRID,		
		CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy,
	    UpdBy,
	    UpdDT
	)
	SELECT TOP (1)
		vdsspc.RowID,
		vdsspc.CompNo,
		vdsspc.CageCodeIn,
		vdsspc.PitTranRID,
		CASE WHEN vdsspc.RowID = 0 THEN @sNow ELSE vdsspc.CrtTimestamp END,
		vdsspc.PitAuthType,		
		vdsspc.ReferRID,		
		vdsspc.CustName,
		vdsspc.ContactDetail,
		vdsspc.RecStatus,
		CASE WHEN vdsspc.RowID = 0 THEN @pUpdBy ELSE vdsspc.CreateBy END, -- use old CreateBy if the header record exist
		@pUpdBy AS UpdBy,
		@sNow AS UpdDT
	FROM @vDataSet_SetPitContact vdsspc

	SELECT TOP (1)
		@sActionType = CASE WHEN RowID = 0 THEN 'I' ELSE 'U' END
	FROM @vDataSet_SetPitContact

	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		-- validation logic , check if original header record exists
		DECLARE @sCheckingRowID BIGINT = NULL;
		SELECT
			 @sCheckingRowID = pc.RowID 
		FROM dbo.PitContact pc
		INNER JOIN @vDataSet_SetPitContact vdsspc 
		ON vdsspc.PitTranRID = pc.PitTranRID

		--add validation
		IF @sActionType = 'I' AND @sCheckingRowID IS NOT NULL
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'已有接觸記錄, 請更新後再輸入'
			RAISERROR (@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(*) FROM #sPitContactList spcl WHERE spcl.PitAuthType = '') > 0 BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'接觸對象選項為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		IF @sActionType = 'I' AND (SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_TYPE' ) = 0 BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N'接觸類型選項為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		IF @sActionType = 'I' AND (SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' ) = 0 BEGIN
			SET @pErrCode = 4;
			SET @pErrMsg = N'個性化接觸選項為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		IF	@sActionType = 'I' 
			AND
			(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND  spcdl.ItemCode <> 'PRIMARYCONTACT') > 0 
			AND
            (SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_CONTENT_TYPE' ) = 0 
		BEGIN
			SET @pErrCode = 5;
			SET @pErrMsg = N'基本接觸以外的接觸內容選項為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		-- call Header and Detail SPs here 

		-- Header SP 
		SET @sPitContactXML = ''
		SELECT @sPitContactXML = (
			SELECT
				spcl.RowID,
				spcl.CompNo,
				spcl.CageCodeIn,
				spcl.PitTranRID,
				spcl.CrtTimestamp,
				spcl.PitAuthType,		
				spcl.ReferRID,		
				spcl.CustName,
				spcl.ContactDetail,
				spcl.RecStatus,
				spcl.CreateBy,
				spcl.UpdBy,
				spcl.UpdDT
			FROM #sPitContactList spcl
			FOR XML RAW('Record'),
					ROOT('DataSet'));

		INSERT INTO #sPitContactRID (RowID)
		EXEC spa.SetPitContact	@pXML = @sPitContactXML,		-- xml
								@pMainCompNo = @pMainCompNo,	-- int
								@pActionType = @sActionType,   -- char(1)
								@pTestMode = 0,               -- int
				                @pIsReturnRID = 'Y',           -- char(1)
				                @pNonceToken = NULL,            -- varchar(64)
				                @pErrCode = @pErrCode OUTPUT, -- int
				                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END


		SELECT @sRowID = spcr.RowID FROM #sPitContactRID spcr

		-- Where assume all details share the same header
		UPDATE #sPitContactList
		SET RowID = @sRowID

		UPDATE spcdl
		SET spcdl.PitContactRID = @sRowID
		FROM #sPitContactDtlList spcdl

		-- insert all existing Ys that are not the same ContactCode in PitContactDtl 
		-- FRONTEND比一個 Detail , 然後BACKEND(SP) AUTO UNTICK(Y -> N) 其他Y 左既DETAIL
		-- added on 17/07/2019
		INSERT INTO #sPitContactDtlList
		(
			RowID,
			PitContactRID,
			RecType,
			ItemCode,
			ContactValue,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT
			pcd.RowID,
			pcd.PitContactRID,
			pcd.RecType,
			pcd.ItemCode,
			'N' AS ContactValue,
			@pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'U'
		FROM dbo.PitContactDtl pcd
		WHERE pcd.PitContactRID = @sRowID
		AND pcd.ItemCode <> @sContactCode
		AND pcd.ContactValue = 'Y'
		AND pcd.RecType = 'PIT_CONTACT_TYPE'


		IF	@sActionType = 'U' 
			AND
			(
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_TYPE' AND spcdl.ContactValue = 'N') > 1 
				OR 
				(
					(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_TYPE' AND spcdl.ContactValue = 'N') = 1
					AND	
					(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_TYPE') = 1
				)
			)
		BEGIN
			SET @pErrCode = 6;
			SET @pErrMsg = N'接觸類型選項為必填, 不能修改為無接觸類型'
			RAISERROR (@pErrMsg, 11, 1);
		END 


		IF	@sActionType = 'U' 
			AND
			(
				(SELECT COUNT(*) FROM dbo.PitContactDtl pcd WHERE pcd.PitContactRID = @sRowID AND pcd.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND pcd.ContactValue = 'Y' ) +
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND spcdl.ContactValue = 'Y' ) -
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND spcdl.ContactValue = 'N' ) 
			) <= 0 
		BEGIN
			SET @pErrCode = 7;
			SET @pErrMsg = N'個性化接觸選項為必填, 不能修改為無個性化接觸'
			RAISERROR (@pErrMsg, 11, 1);
		END 
		
		IF	@sActionType = 'U' 
			AND
			(
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND spcdl.ContactValue = 'Y' AND spcdl.ItemCode <> 'PRIMARYCONTACT' ) > 0 
				OR
                (
					-- no update but original PIT_PERSONALIZED_CONTACT_TYPE is not PRIMARYCONTACT
					(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE') = 0
					AND
					(SELECT COUNT(*) FROM dbo.PitContactDtl pcd WHERE pcd.PitContactRID = @sRowID AND pcd.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND pcd.ContactValue = 'Y' AND pcd.ItemCode <> 'PRIMARYCONTACT') > 0 
                )
				OR
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND spcdl.ContactValue = 'N' AND spcdl.ItemCode = 'PRIMARYCONTACT' ) > 0
			)
			AND
            -- oringinal count + insert count - delete count <= 0   PIT_CONTACT_CONTENT_TYPE
			(
				(SELECT COUNT(*) FROM dbo.PitContactDtl pcd WHERE pcd.PitContactRID = @sRowID AND pcd.RecType = 'PIT_CONTACT_CONTENT_TYPE' AND pcd.ContactValue = 'Y' ) +
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_CONTENT_TYPE' AND spcdl.ContactValue = 'Y' ) -
				(SELECT COUNT(*) FROM #sPitContactDtlList spcdl WHERE spcdl.RecType = 'PIT_CONTACT_CONTENT_TYPE' AND spcdl.ContactValue = 'N' ) 
			) <= 0

		BEGIN
			SET @pErrCode = 8;
			SET @pErrMsg = N'基本接觸以外的接觸內容選項為必填, 不能修改為無接觸內容'
			RAISERROR (@pErrMsg, 11, 1);
		END 


		SET @sPitContactDtlXML = ''
		SELECT @sPitContactDtlXML = (
			SELECT
				spcdl.RowID,
				spcdl.PitContactRID,
				spcdl.RecType,
				spcdl.ItemCode,
				spcdl.ContactValue,
				spcdl.UpdBy,
				spcdl.UpdDT,
				spcdl.RecordState
			FROM #sPitContactDtlList spcdl
			WHERE spcdl.PitContactRID = @sRowID
			FOR XML RAW('Record'),
					ROOT('DataSet'));

			EXEC spa.SetPitContactDtl	@pXML = @sPitContactDtlXML, -- xml
										@pMainCompNo = @pMainCompNo,             -- int
				                        @pTestMode = 0,               -- int
				                        @pIsReturnRID = 'N',           -- char(1)
				                        @pNonceToken = NULL,            -- varchar(64)
				                        @pErrCode = @pErrCode OUTPUT, -- int
				                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		
		
		;WITH ctePersonalizedContactType AS(
			SELECT 
			PitContactRID, STRING_AGG(ItemCode, ',')  AS PersonalizedContactTypeStr 
			FROM dbo.PitContactDtl
			WHERE PitContactRID = @sRowID AND ContactValue = 'Y' AND RecType = 'PIT_PERSONALIZED_CONTACT_TYPE'
			GROUP BY PitContactRID
		), 
		ctePitContactLog AS(
			SELECT 
			PitContactRID, STRING_AGG(ItemCode, ',')  AS ContactContentCodeStr 
			FROM dbo.PitContactDtl
			WHERE PitContactRID = @sRowID AND ContactValue = 'Y' AND RecType = 'PIT_CONTACT_CONTENT_TYPE'
			GROUP BY PitContactRID
		)
		INSERT INTO #sPitContactLogDtl
		(
		    RowID,
		    PitContactRID,
		    PitTranRID,
		    Step,
		    CrtTimestamp,
		    ContactCode,
		    PersonalizedContactType,
			ContactContentCode,
			PitAuthType,		
			ReferRID,		
			CustName,
		    ContactDetail,
		    CreateBy,
		    UpdBy,
		    UpdDT
		)
		SELECT 0,
               @sRowID,
               spcl.PitTranRID,
			   0,
			   @sNow,
               spcdl.ItemCode AS ContactCode,
			   ISNULL(cpct.PersonalizedContactTypeStr, '') AS PersonalizedContactType,
			   ISNULL(cpcl.ContactContentCodeStr, '') AS ContactContentCode,
			   spcl.PitAuthType,		
			   spcl.ReferRID,		
			   spcl.CustName,
               spcl.ContactDetail,
               spcl.CreateBy ,
			   @pUpdBy,
			   @sNow
			   FROM #sPitContactList spcl			   
			   INNER JOIN dbo.PitContactDtl spcdl ON spcl.RowID = spcdl.PitContactRID AND spcdl.RecType = 'PIT_CONTACT_TYPE' AND spcdl.ContactValue = 'Y'
			   LEFT JOIN ctePersonalizedContactType cpct ON cpct.PitContactRID = spcl.RowID
			   LEFT JOIN ctePitContactLog cpcl ON cpcl.PitContactRID = spcl.RowID

			   	SET @sPitContactLogXML = ''
				SELECT @sPitContactLogXML = (
				SELECT RowID,
                       PitContactRID,
                       PitTranRID,
                       Step,
                       CrtTimestamp,
                       ContactCode,
					   PersonalizedContactType,
					   ContactContentCode,
					   PitAuthType,		
					   ReferRID,		
					   CustName,
                       ContactDetail,
                       CreateBy,
                       UpdBy,
                       UpdDT FROM #sPitContactLogDtl
			FOR XML RAW('Record'),
					ROOT('DataSet'));
			   
			
			EXEC spa.SetPitContactLog @pXML = @sPitContactLogXML,                   -- xml
			                          @pActionType = 'I',              -- char(1)
			                          @pMainCompNo = @pMainCompNo,               -- int
			                          @pNonceToken = '',              -- varchar(64)
			                          @pErrCode = @pErrCode OUTPUT,   -- int
			                          @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)


		--SUNERP.util.SetAgentLabel_COMPLAINT---------------------------------------------------------------------------------------------------------------------
			DECLARE 
			@sCompNo        INT,
			@sSpParam	    VARCHAR(2000),
			@sAgentCodeIn	VARCHAR(14)

		SELECT TOP 1 @sCompNo = spcl.CompNo,
		@sAgentCodeIn = pt.AgentCodeIn
		FROM #sPitContactList AS spcl
		inner JOIN dbo.PitTran AS pt
		ON spcl.PitTranRID = pt.RowID

		IF ISNULL(@sCompNo, 0) != 0 AND ISNULL(@sAgentCodeIn, '') != ''  BEGIN

		SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
						',@pIsUpdate = ''Y''' +
						',@pErrCode=@pErrCode OUTPUT' + 
						',@pErrMsg=@pErrMsg OUTPUT' 

		EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

		INSERT INTO RollsMary.dbo.eQueProcs
		(
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
		)
		VALUES
		(   
			@sRowID,             -- RowID - bigint
			@sCompNo,             -- wCompNo - int
			'SETAGENTLABEL_COMPLAINT',            -- wProcsType - varchar(50)
			'SUNERP.util.SetAgentLabel_COMPLAINT',            -- wSpName - varchar(50)
			@sSpParam,           -- wSpParam - nvarchar(max)
			'O',            -- wStatus - varchar(1)
			SYSDATETIME(), -- wCrtDt - datetime2(7)
			@pUpdBy,             -- wCrtBy - bigint
			SYSDATETIME(), -- wUpdDt - datetime2(7)
			@pUpdBy,             -- wUpdBy - bigint
			N'',           -- wResponse - nvarchar(max)
			5              -- wPriority - int
		)
	END
		
	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH




	IF OBJECT_ID('tempdb..#sPitContactList') IS NOT NULL 
		DROP TABLE #sPitContactList

	IF OBJECT_ID('tempdb..#sPitContactDtlList') IS NOT NULL 
		DROP TABLE #sPitContactDtlList

	IF OBJECT_ID('tempdb..#sPitContactRID') IS NOT NULL 
		DROP TABLE #sPitContactRID

		
	IF OBJECT_ID('tempdb..#sPitContactLogDtl') IS NOT NULL 
		DROP TABLE #sPitContactLogDtl


		
END




GO
