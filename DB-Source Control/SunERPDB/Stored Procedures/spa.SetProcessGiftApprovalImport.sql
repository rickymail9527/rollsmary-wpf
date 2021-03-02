SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessGiftApprovalImport]
    @pBaseJson		 NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
	@pJson			 NVARCHAR(MAX),
	@pDocumentJson	 NVARCHAR(MAX) = '[]',
    @pMainCompNo     INT,
	@pUsrRid		 BIGINT,
	@pUploadCode	 INT = 0 OUTPUT,
    @pErrCode        INT           = 0 OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT


AS
BEGIN
	-- Upload Error
	/*
		戶口不存在
		戶口重覆
		匯入的標籤不正確
		取消特批不能與其他標籤同時使用
		特批凍結禮遇與特批解凍禮遇不能同時使用
		特批凍結服務與特批解凍服務不能同時使用
		戶口已涷結禮遇
		戶口已涷結服務
		戶口未涷結禮遇
		戶口未涷結服務
		特批凍結禮遇已生效
		特批凍結服務已生效
		特批解凍禮遇已生效
		特批解凍服務已生效
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
	SET NOCOUNT ON;
    DECLARE
    @sBeginTranCount         INT           = 0,
	@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken VARCHAR(64) = '',			
	@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),
	@sRowIndex INT = 1,
	@sTotal INT = 0,
	@sFileData VARBINARY(MAX),
	@sFileName NVARCHAR(200),
	@sFileExt  VARCHAR(5),
	@vSetDocumentXML XML,
	@vSetAgentIdentityXML XML,
	@vSetGiftApprovalImportTranJson NVARCHAR(MAX),
	@sCancelType NVARCHAR(20) = N'取消特批',
	@sDeptRID BIGINT = 0;

	/* 標籤
	* 特批解凍禮遇 - DE_FREEZE_GIFT		(able to upload)
	* 特批解凍服務 - DE_FREEZE_SERVICE	(able to upload)
	* 特批凍結禮遇 - FREEZE_GIFT			(able to upload)
	* 特批凍結服務 - FREEZE_SERVICE		(able to upload)
	* 取消特批	  - CANCEL				(able to upload, is not standard code)
	* 系統凍結禮遇 - HOLDGIFT				(unable to upload)
	* 系統凍結服務 - HOLDSERVICE			(unable to upload)
	*/
	CREATE TABLE #sDataSet_GiftApprovalStatus (
		StatusCode		VARCHAR(50),
		StatusCodeDesc	NVARCHAR(50)
	)
	INSERT INTO #sDataSet_GiftApprovalStatus
	SELECT 
		 wCode, wTitle
	FROM RollsMary.dbo.mLookUp
	WHERE wType = 'AG_ID_MEMBER'
	AND	wActive = 'Y'
	UNION
	SELECT wCode = 'CANCEL',  wTitle = @sCancelType -- No this code, just a special action rm GiftApproval on Agent

	CREATE TABLE #ds_GiftApprovalImportTranRID (
		RowID BIGINT
	)

	CREATE TABLE #ds_DocumentRID (
		RowID BIGINT
	)

	CREATE TABLE #tmp_AgentFreezeLabel (
		AgentCodeIn VARCHAR(14),
		Category	VARCHAR(10),
		CurrentFreezeType VARCHAR(30)
	);

	CREATE TABLE #sDataSet_ErrorRow (
		RowNum INT,
		ErrMsg NVARCHAR(100)
	) 

	CREATE TABLE #sDataSet_Result (
		UploadMessage  NVARCHAR(200)
	)

	CREATE TABLE #ds_Document (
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

	-- Excel File
	SELECT 
		  @sFileData = FileData
		, @sFileName = FileName
		, @sFileExt = FileExt
	FROM 
		OPENJSON(@pDocumentJson)		
		WITH (
			 FileData	VARBINARY(MAX) '$.FileData', 
			 FileName	NVARCHAR(200) '$.FileName', 
			 FileExt	VARCHAR(5) '$.FileExt'
	);

	IF (@sFileData IS NOT NULL)
	BEGIN
		INSERT INTO　#ds_Document
		SELECT	RowID = 0,
				CompNo = @pMainCompNo,
				CageCodeIn = '',
				RefTable = 'GiftApprovalImportTran',
				RefRID = 0,  -- Update Later 
				FileDataStreamID =NULL,
				DocName = @sFileName,
				DocExt = @sFileExt,
				DocType = 'EXCEL',
				Category = 'GIFT', 
				DocDesc = '', 
				RecStatus = 'A', 
				@pUsrRid AS UpdBy, 
				@sLastUpdDT AS UpdDt, 
				SysRemark = '', 
				UUID = '', 
				SizeType = 'O' 
	END


	-- Data
	SELECT 
		  AgentCodeIn = CAST('' AS VARCHAR(100))
		, AgentCodeOld
		, RowNum
		, AgentIdentityType = ltrim(rtrim(value))
	INTO #ds_GiftApproval 
    FROM    
		OPENJSON(@pJson)		
	WITH (
			AgentCodeOld		NVARCHAR(40) '$.AgentCodeOld', 
			AgentIdentityTypes	NVARCHAR(200) '$.AgentIdentityTypes', 
			RowNum				INT			 '$.RowNum'
	)
	CROSS APPLY STRING_SPLIT(AgentIdentityTypes, ',');
	-- Split column into rows


	UPDATE tmp
		SET AgentCodeIn  = ma.wAgentCodeIn
	FROM #ds_GiftApproval tmp
	INNER JOIN RollsMary.dbo.mAgent ma
	ON ma.wAgentCode_Old = tmp.AgentCodeOld
	AND ma.wType = 'AGENT'
	AND ma.wStatus = 'A'

	-- Query: Request data
	--SELECT * FROM #ds_GiftApproval

	SELECT DISTINCT AgentCodeIn
	INTO #tmp_AgentCode
	FROM #ds_GiftApproval;

	;WITH cte_AgentCurrentFreezeType AS (
		SELECT AgentCodeIn, Category, CurrentFreezeType
			, RowNum = ROW_NUMBER() OVER (PARTITION BY AgentCodeIn, Category ORDER BY CrtTimestamp DESC)
		FROM SUNERP.dbo.GiftFreezeLog
	)
	INSERT INTO #tmp_AgentFreezeLabel (AgentCodeIn, Category, CurrentFreezeType)
	SELECT AgentCodeIn, Category, CurrentFreezeType
	FROM cte_AgentCurrentFreezeType cte_aft
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentCode tmp
		WHERE cte_aft.AgentCodeIn = tmp.AgentCodeIn
	)
	AND RowNum = 1
	
	-- Query: Agent Label
	--SELECT * FROM #tmp_AgentFreezeLabel


	--Get Gift Member Department
	Select @sDeptRID = RowID FROM RollsMary.dbo.mDepartment WHERE wCode = 'MEMBER'

	-- Checking 
	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口不存在'
	FROM #ds_GiftApproval tga
	WHERE tga.AgentCodeIn = '';


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口重覆'
	FROM #ds_GiftApproval tga
	WHERE EXISTS (
		SELECT 1
		FROM #ds_GiftApproval tga2
		WHERE tga.AgentCodeOld = tga2.AgentCodeOld
		AND tga.RowNum <> tga2.RowNum
	);
	
	;WITH cteLineGrp AS (
		SELECT mclg.wLineGrp 
		FROM RollsMary.dbo.mCompanyLineGrp mclg
		WHERE mclg.wLineGrp <> ''
		AND mclg.wExpireYearMth = ''
	)
	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'只有太陽城戶口才能使用'
	FROM #ds_GiftApproval tga
	INNER JOIN RollsMary.dbo.mAgent ma
	ON ma.wAgentCodeIn = tga.AgentCodeIn
	LEFT JOIN cteLineGrp c
	ON c.wLineGrp = ma.wLineGrp
	LEFT JOIN cteLineGrp cc
	ON cc.wLineGrp = ma.wShareGrp
	WHERE ma.wType = 'AGENT'
	AND ma.wStatus = 'A' 
	AND (
		c.wLineGrp IS NOT NULL
	OR  cc.wLineGrp IS NOT NULL
	);
	

	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'匯入的標籤不正確'
	FROM #ds_GiftApproval tga
	WHERE NOT EXISTS (
		SELECT 1
		FROM #sDataSet_GiftApprovalStatus 
		WHERE AgentIdentityType = StatusCodeDesc
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'取消特批不能與其他標籤同時使用'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus cancel
	ON tga.AgentIdentityType = cancel.StatusCodeDesc
	AND cancel.StatusCode = 'CANCEL'
	WHERE EXISTS (
		SELECT 1
		FROM #ds_GiftApproval tga2
		INNER JOIN #sDataSet_GiftApprovalStatus tgas
		ON tga2.AgentIdentityType = tgas.StatusCodeDesc
		WHERE tga.RowNum = tga2.RowNum
		AND tgas.StatusCode <> 'CANCEL'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批凍結禮遇與特批解凍禮遇不能同時使用'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'FREEZE_GIFT'
	WHERE EXISTS (
		SELECT 1
		FROM #ds_GiftApproval tga2
		INNER JOIN #sDataSet_GiftApprovalStatus tgas2
		ON tga2.AgentIdentityType = tgas2.StatusCodeDesc
		AND tgas2.StatusCode = 'DE_FREEZE_GIFT'
		WHERE tga.RowNum = tga2.RowNum
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批凍結服務與特批解凍服務不能同時使用'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'FREEZE_SERVICE'
	WHERE EXISTS (
		SELECT 1
		FROM #ds_GiftApproval tga2
		INNER JOIN #sDataSet_GiftApprovalStatus tgas2
		ON tga2.AgentIdentityType = tgas2.StatusCodeDesc
		AND tgas2.StatusCode = 'DE_FREEZE_SERVICE'
		WHERE tga.RowNum = tga2.RowNum
	);

	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口已涷結禮遇'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'FREEZE_GIFT'
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'HOLD'
		AND tal.Category = 'GIFT'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口已涷結服務'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'FREEZE_SERVICE'
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'HOLD'
		AND tal.Category = 'SERVICE'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口未涷結禮遇'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'DE_FREEZE_GIFT'
	WHERE NOT EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'HOLD'
		AND tal.Category = 'GIFT'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'戶口未涷結服務'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND tgas.StatusCode = 'DE_FREEZE_SERVICE'
	WHERE NOT EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'HOLD'
		AND tal.Category = 'SERVICE'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批凍結禮遇已生效'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND  (
		tgas.StatusCode = 'DE_FREEZE_GIFT'
	OR	tgas.StatusCode = 'FREEZE_GIFT'
	)
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'FREEZE'
		AND tal.Category = 'GIFT'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批凍結服務已生效'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND  (
		tgas.StatusCode = 'DE_FREEZE_SERVICE'
	OR	tgas.StatusCode = 'FREEZE_SERVICE'
	)
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'FREEZE'
		AND tal.Category = 'SERVICE'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批解凍禮遇已生效'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND  (
		tgas.StatusCode = 'DE_FREEZE_GIFT'
	OR	tgas.StatusCode = 'FREEZE_GIFT'
	)
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'DE_FREEZE'
		AND tal.Category = 'GIFT'
	);


	INSERT INTO #sDataSet_ErrorRow
	(
		RowNum,
		ErrMsg
	)
	SELECT	tga.RowNum, 
			N'特批解凍服務已生效'
	FROM #ds_GiftApproval tga
	INNER JOIN #sDataSet_GiftApprovalStatus tgas
	ON tga.AgentIdentityType = tgas.StatusCodeDesc
	AND  (
		tgas.StatusCode = 'DE_FREEZE_SERVICE'
	OR	tgas.StatusCode = 'FREEZE_SERVICE'
	)
	WHERE EXISTS (
		SELECT 1
		FROM #tmp_AgentFreezeLabel tal
		WHERE tal.AgentCodeIn = tga.AgentCodeIn
		AND tal.CurrentFreezeType = 'DE_FREEZE'
		AND tal.Category = 'SERVICE'
	);
	-- End Checking

	IF (SELECT COUNT(*) FROM #sDataSet_ErrorRow) > 0
	BEGIN
		-- Write Errors & skip process
		INSERT INTO #sDataSet_Result
		(
			UploadMessage
		)
		SELECT CONCAT(N'Row ', RowNum, N' : ', ErrMsg)
		FROM #sDataSet_ErrorRow
		ORDER BY RowNum;

		SET @pUploadCode = 1;
	END
	ELSE
	BEGIN
		-- Start Process
		BEGIN TRY
		
			-- main logic
			SET @sBeginTranCount = @@trancount;

			SELECT
				@pErrCode = 0,
				@pErrMsg = '';

			-- Form Cancel Records
			SELECT
				  mai.RowID
				, mai.wAgentCodeIn
				, mai.wDeptRid
				, mai.wType
				, wValue = 'N'
				, mai.wCurDateTime
				, wUpdBy = @pUsrRid
				, wUpdDt = @sLastUpdDT
				, mai.wRemark
				, RecordState = 'D'
			INTO #ds_CancelAgentIdentity
			FROM #ds_GiftApproval tga
			INNER JOIN RollsMary.dbo.mAgentIdentity mai
			ON mai.wAgentCodeIn = tga.AgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wDeptRid = @sDeptRID
			WHERE tga.AgentIdentityType = @sCancelType

			-- Form Apply AgentIdentity Records
			SELECT
				  RowID = ISNULL(mai.RowID, 0)
				, wAgentCodeIn = tga.AgentCodeIn
				, wDeptRid = @sDeptRID
				, wType = ISNULL(mai.wType, tgas.StatusCode)
				, wValue = 'Y'
				, wCurDateTime = ISNULL(mai.wCurDateTime, @sLastUpdDT)
				, wUpdBy = @pUsrRid
				, wUpdDt = @sLastUpdDT
				, wRemark = ISNULL(mai.wRemark, '')
				, RecordState = IIF(mai.RowID > 0, 'U', 'I')
			INTO #ds_ApplyAgentIdentity
			FROM #ds_GiftApproval tga
			INNER JOIN #sDataSet_GiftApprovalStatus tgas
			ON tga.AgentIdentityType = tgas.StatusCodeDesc
			LEFT JOIN RollsMary.dbo.mAgentIdentity mai
			ON mai.wAgentCodeIn = tga.AgentCodeIn
			AND mai.wValue = 'Y'
			AND mai.wDeptRid = @sDeptRID
			WHERE tga.AgentIdentityType <> @sCancelType
	
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;
			
			-- Cancel (取消特批)
			SELECT @vSetAgentIdentityXML = (
				SELECT
					*
				FROM #ds_CancelAgentIdentity 
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			IF (@vSetAgentIdentityXML IS NOT NULL)
			BEGIN
				PRINT('Cancel Agent Identity')
				--SELECT * from #ds_CancelAgentIdentity
				EXEC RollsMary.spa.SetAgentIdentity @pXML = @vSetAgentIdentityXML,                 -- xml
				                                    @pMainCompNo = @pMainCompNo,             -- int
				                                    @pIsReturnRowID = 'N',         -- char(1)
				                                    @pNonceToken = @sNonceToken,            -- varchar(64)
				                                    @pErrCode = @pErrCode OUTPUT, -- int
				                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF　(@pErrCode > 0 )
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END
				
			END
			SET @vSetAgentIdentityXML = NULL;

			-- Others (特批 凍結 / 解凍)
			SELECT @vSetAgentIdentityXML = (
				SELECT
					*
				FROM #ds_ApplyAgentIdentity 
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			IF (@vSetAgentIdentityXML IS NOT NULL)
			BEGIN
				PRINT('Apply Agent Identity')
				--Select * from #ds_ApplyAgentIdentity
				EXEC RollsMary.spa.SetAgentIdentity @pXML = @vSetAgentIdentityXML,                 -- xml
				                                    @pMainCompNo = @pMainCompNo,             -- int
				                                    @pIsReturnRowID = 'N',         -- char(1)
				                                    @pNonceToken = @sNonceToken,            -- varchar(64)
				                                    @pErrCode = @pErrCode OUTPUT, -- int
				                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF　(@pErrCode > 0 )
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END
				
			END
			SET @vSetAgentIdentityXML = NULL;
			

			-- ImportTran
			SELECT @vSetGiftApprovalImportTranJson = (
				SELECT
					RowID = 0,
					UploadRecordCnt = (SELECT COUNT(DISTINCT RowNum) FROM #ds_GiftApproval),
					RecStatus = 'A',
					CrtTimestamp = @sLastUpdDT,
					UpdDT = @sLastUpdDT,
					UpdBy = @pUsrRid,
					CrtBy = @pUsrRid,
					RecordState = 'I'
				FOR JSON PATH
			)

			IF ISJSON(@vSetGiftApprovalImportTranJson) = 1
			BEGIN
				INSERT INTO #ds_GiftApprovalImportTranRID (
					RowID
				)
				EXEC spa.SetGiftApprovalImportTran @pBaseJson = @pBaseJson,             -- nvarchar(max)
													@pJson = @vSetGiftApprovalImportTranJson,                 -- nvarchar(max)
													@pMainCompNo = @pMainCompNo,             -- int
													@pIsReturnRID = 'Y',       -- char(1)
													@pErrCode = @pErrCode OUTPUT, -- int
													@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF　(@pErrCode > 0 )
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END

				UPDATE #ds_Document 
					SET RefRID = (SELECT TOP 1 RowID FROM #ds_GiftApprovalImportTranRID)
				WHERE RefRID = 0
			END

			-- Excel File
			SET @vSetDocumentXML = (
				SELECT * FROM #ds_Document
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			IF (@vSetDocumentXML IS NOT NULL)
			BEGIN
				-- SUNERP_DOC.dbo.Document
				INSERT INTO #ds_DocumentRID (
					ROWID
				)
				EXEC [spa].[SetDocument] @pXML = @vSetDocumentXML,         -- xml
										@pActionType = 'I',           -- char(1)
										@pMainCompNo = @pMainCompNo,  -- int
										@pFile = @sFileData,           -- varbinary(max)
										@pFromRollex = 'N',            -- char(1)
										@pNonceToken = @sNonceToken,            -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	
				IF　(@pErrCode > 0 )
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END
			END
			SET @vSetDocumentXML = NULL;


			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			PRINT('COMMIT / ROLLBACK')
			IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;				 
			END;

			INSERT INTO #sDataSet_Result
			(
				UploadMessage
			)
			VALUES (N'上傳成功');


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
			
			PRINT(CONCAT('xstate ', @xstate))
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
	END

	-- Return Result;
	SELECT DISTINCT * FROM #sDataSet_Result;

	DROP TABLE IF EXISTS #ds_GiftApproval;
	DROP TABLE IF EXISTS #sDataSet_GiftApprovalStatus;
	DROP TABLE IF EXISTS #tmp_AgentCode;
	DROP TABLE IF EXISTS #tmp_AgentFreezeLabel;
	DROP TABLE IF EXISTS #sDataSet_ErrorRow;
	DROP TABLE IF EXISTS #sDataSet_Result;
	DROP TABLE IF EXISTS #ds_GiftApprovalImportTranRID;
	DROP TABLE IF EXISTS #ds_Document;
	DROP TABLE IF EXISTS #ds_DocumentRID;
	DROP TABLE IF EXISTS #ds_CancelAgentIdentity;
	DROP TABLE IF EXISTS #ds_ApplyAgentIdentity;

END
GO
