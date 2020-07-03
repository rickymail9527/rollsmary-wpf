SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPitInfoManagement]
/*
	Description:
	************
	版面 : 新增公告功能 (OP# 34848)
			
	Remarks: 
	********
	SetDocument, 如果未有SetPitInfoManagement, wRefRID FRONTEND PASS 0 
	@pJson 任何情況都要PASS
	if delete成條 PitInfoManagement  都要PASS @pDeleteDocJson

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pDocJson			NVARCHAR(MAX),
	@pDeleteDocJson		NVARCHAR(MAX),
	@pMainCompNo	INT,
	@pUpdDT			DATETIME2(7),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	
	/*
		Code Outline:
		0.1  Declare Variables
		0.2  Declare Tables
		0.3  Insert tables
		
		1.1 data validation 
		1.2  call spa.SetPitInfoManagement
		1.3  handle Documents , call RollsMary_Doc.spa.SetDocument (INSERT / DELETE)
		1.4  1.4  handle @vDataSet_DeleteDocument 


	*/

	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT
		)
		select * from @sResult return
		
	*/



	-- 0.1  Declare Variables
	DECLARE
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sLoopStart					INT = 1,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sPitInfoManagementRowID	BIGINT = 0,
	@sJson						NVARCHAR(MAX),
	@sXML						XML,
	@sFileData					VARBINARY(max)
	--,
	--@sPitInfoManagementUpdDT	DATETIME2(7)

	
	-- 0.2  Declare Tables
	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	-- 
	DECLARE @vDataSet_SetPitInfoManagement TABLE(
		RowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		DocName				nvarchar(100),
		DocDesc				nvarchar(100),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);

	DECLARE @vDataSet_SetDocument TABLE(
		RowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wRefTable			VARCHAR(50),
		wRefRID				BIGINT,
		-- wFileDataStreamID uniqueidentifier,
	    wDocName			NVARCHAR(100),
		wDocExt				VARCHAR(5),
		wType				VARCHAR(20),
		wCategory			VARCHAR(20),
		wFileData			VARBINARY(max),
		wFileDataMSize		VARBINARY(max),
		wFileDataSSize		VARBINARY(max),
		wDesc				NVARCHAR(100),
		wUpdBy				BIGINT,
	    wUpdDt				datetime2(0),
		wStatus				char(1),
		wSysRemark			NVARCHAR(200),
		wGuid				VARCHAR(30),
		wSizeType			CHAR(1),
		RecordState			VARCHAR(1)
	);

	DECLARE @vDataSet_DeleteDocument TABLE (
		wGuid				VARCHAR(30)
	);


	CREATE TABLE #sPitInfoManagementRowID (
		RowID BIGINT
	)

	CREATE TABLE #sSetDocumentRowID (
		RowID BIGINT
	)

	CREATE TABLE #sSetDocumentDeleteList(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wRefTable			VARCHAR(50),
		wRefRID				BIGINT,
		wFileDataStreamID	uniqueidentifier,
	    wDocName			NVARCHAR(100),
		wDocExt				VARCHAR(5),
		wType				VARCHAR(20),
		wCategory			VARCHAR(20),
		wFileData			VARBINARY(max),
		wDesc				NVARCHAR(100),
		wUpdBy				BIGINT,
	    wUpdDt				datetime2(0),
		wStatus				char(1),
		wSysRemark			NVARCHAR(200),
		wGuid				VARCHAR(30),
		wSizeType			CHAR(1)
	)

	-- 0.3  Insert tables

	-- insert baseJson and Json into temp tables 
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


	INSERT INTO @vDataSet_SetPitInfoManagement
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CrtTimestamp,
	    DocName,
	    DocDesc,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID,
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		DocName,
		DocDesc,
		RecStatus,
		UpdBy,
		UpdDT,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID', 
		CompNo				INT				'$.CompNo',
		CageCodeIn			VARCHAR(14)		'$.CageCodeIn',
		CrtTimestamp		DATETIME2(7)	'$.CrtTimestamp',
		DocName				nvarchar(100)	'$.DocName',
		DocDesc				nvarchar(100)	'$.DocDesc',
		RecStatus			CHAR(1)			'$.RecStatus',
		UpdBy				BIGINT			'$.UpdBy',
	    UpdDT				DATETIME2(7)	'$.UpdDT',
		RecordState			VARCHAR(1)		'$.RecordState'
	)


	INSERT INTO @vDataSet_SetDocument
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wRefTable,
	    wRefRID,
	    wDocName,
	    wDocExt,
	    wType,
	    wCategory,
	    wFileData,
	    wFileDataMSize,
	    wFileDataSSize,
	    wDesc,
	    wUpdBy,
	    wUpdDt,
	    wStatus,
	    wSysRemark,
	    wGuid,
	    wSizeType,
	    RecordState
	)
	SELECT
		RowID,
	    wCompNo,
	    wCageCodeIn,
	    wRefTable,
	    wRefRID,
	    wDocName,
	    wDocExt,
	    wType,
	    wCategory,
	    wFileData,
	    wFileDataMSize,
	    wFileDataSSize,
	    wDesc,
	    wUpdBy,
	    wUpdDt,
	    wStatus,
	    wSysRemark,
	    wGuid,
	    wSizeType,
	    RecordState
	FROM OPENJSON(@pDocJson) WITH (
		RowID				BIGINT				'$.RowID',
		wCompNo				INT					'$.wCompNo',
		wCageCodeIn			VARCHAR(14)			'$.wCageCodeIn',
		wRefTable			VARCHAR(50)			'$.wRefTable',
		wRefRID				BIGINT				'$.wRefRID',
	    wDocName			NVARCHAR(100)		'$.wDocName',
		wDocExt				VARCHAR(5)			'$.wDocExt',
		wType				VARCHAR(20)			'$.wType',
		wCategory			VARCHAR(20)			'$.wCategory',
		wFileData			VARBINARY(max)		'$.wFileData',
		wFileDataMSize		VARBINARY(max)		'$.wFileDataMSize',
		wFileDataSSize		VARBINARY(max)		'$.wFileDataSSize',
		wDesc				NVARCHAR(100)		'$.wDesc',
		wUpdBy				BIGINT				'$.wUpdBy',
	    wUpdDt				datetime2(0)		'$.wUpdDt',
		wStatus				char(1)				'$.wStatus',
		wSysRemark			NVARCHAR(200)		'$.wSysRemark',
		wGuid				VARCHAR(30)			'$.wGuid',
		wSizeType			CHAR(1)				'$.wSizeType',
		RecordState			VARCHAR(1)			'$.RecordState'
	)

	INSERT INTO @vDataSet_DeleteDocument
	(
	    wGuid
	)
	SELECT
    wGuid
	FROM OPENJSON(@pDeleteDocJson) WITH (
		wGuid				VARCHAR(30)			'$.wGuid'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		
		-- 1.1 data validation 
		
		IF 
		(SELECT COUNT(1) FROM dbo.PitInfoManagement AS pim 
		INNER JOIN @vDataSet_SetPitInfoManagement AS vdsspim ON vdsspim.RowID = pim.RowID 
		WHERE DATEDIFF(SECOND, vdsspim.UpdDT, pim.UpdDT) <> 0 AND vdsspim.RecordState IN ('U','D')
		) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF 
		(SELECT COUNT(1) FROM @vDataSet_SetPitInfoManagement AS vdsspim WHERE vdsspim.RowID = 0 ) > 0
		AND	
		(SELECT COUNT(1) FROM @vDataSet_SetDocument AS vdssd) = 0 
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'新增資訊時, 需上傳文件';
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(1) FROM @vDataSet_SetDocument AS vdssd WHERE vdssd.RecordState = 'U') > 0
		BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N'不能修已上傳文件';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF (SELECT COUNT(1) FROM @vDataSet_SetPitInfoManagement AS vdsspim ) = 0 BEGIN
			SET @pErrCode = 4;
			SET @pErrMsg = N'任何情況都要需入場面資訊HEADER (@pJson)';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		

		-- 1.2  call spa.SetPitInfoManagement
		
		SET @sJson = ''
		SELECT @sJson =
			( SELECT 
			vdsspim.RowNum,
			vdsspim.RowID,
			vdsspim.CompNo,
			vdsspim.CageCodeIn,
			vdsspim.CrtTimestamp,
			vdsspim.DocName,
			vdsspim.DocDesc,
			vdsspim.RecStatus,
			vdsspim.UpdBy,
			@sNow AS UpdDT,
			vdsspim.RecordState
			FROM @vDataSet_SetPitInfoManagement AS vdsspim
		FOR JSON PATH, INCLUDE_NULL_VALUES)

			
		-- call spa.SetPitInfoManagement
		INSERT INTO #sPitInfoManagementRowID
		(
			RowID
		)
		EXEC spa.SetPitInfoManagement @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                            @pJson = @sJson,                 -- nvarchar(max)
			                            @pMainCompNo = @pMainCompNo,             -- int
			                            @pIsReturnRID = 'Y',           -- char(1)
			                            @pErrCode = @pErrCode OUTPUT, -- int
			                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

		IF @pErrCode > 0
		BEGIN					
			RAISERROR(@pErrMsg, 16, 1);				
		END;

		SELECT @sPitInfoManagementRowID = spimri.RowID
		FROM #sPitInfoManagementRowID AS spimri

	

		-- 1.3  handle Documents , call RollsMary_Doc.spa.SetDocument (INSERT)

		IF (
			SELECT COUNT(1)
			FROM @vDataSet_SetDocument AS vdssd
		) > 0 
		BEGIN
			-- use loop to call 
			-- and call SetDocument
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetDocument))
			BEGIN
				IF (SELECT vdssd.RecordState FROM @vDataSet_SetDocument AS vdssd WHERE vdssd.RowNum = @sLoopStart) = 'I'
				BEGIN
					
					-- call 三次SETDOCUMENT , wRefRID use @sPitInfoManagementRowID
					SET @sXML = ''
					SET @sFileData = NULL
					SELECT @sFileData = vdssd.wFileData
					FROM @vDataSet_SetDocument AS vdssd
						WHERE vdssd.RowNum = @sLoopStart 

					SELECT @sXML = (
						SELECT
                        vdssd.RowID,
                        vdssd.wCompNo,
                        vdssd.wCageCodeIn,
                        'PitInfoManagement' AS wRefTable,
                        @sPitInfoManagementRowID AS wRefRID,
                        vdssd.wDocName,
                        vdssd.wDocExt,
                        vdssd.wType,
                        vdssd.wCategory,
                        vdssd.wDesc,
                        vdssd.wUpdBy,
                        vdssd.wUpdDt,
                        vdssd.wStatus,
                        vdssd.wSysRemark,
                        vdssd.wGuid,
                        vdssd.wSizeType
						FROM @vDataSet_SetDocument AS vdssd
						WHERE vdssd.RowNum = @sLoopStart
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					INSERT INTO #sSetDocumentRowID
					(
					    RowID
					)
					EXEC RollsMary_Doc.spa.SetDocument @pXML = @sXML,                 -- xml
					                                   @pActionType = 'I',            -- char(1)
					                                   @pMainCompNo = @pMainCompNo,   -- int
					                                   @pFile = @sFileData,           -- varbinary(max)
					                                   @pNonceToken = '',             -- varchar(64)
					                                   @pErrCode = @pErrCode OUTPUT,  -- int
					                                   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
					
					-- set M Size and S Size if it is photo
					IF (SELECT vdssd.wType FROM @vDataSet_SetDocument AS vdssd WHERE vdssd.RowNum = @sLoopStart) = 'PHOTO'
					BEGIN
						SET @sXML = ''
						SET @sFileData = NULL
						SELECT @sFileData = vdssd.wFileDataMSize -- M Size
						FROM @vDataSet_SetDocument AS vdssd
							WHERE vdssd.RowNum = @sLoopStart 

						SELECT @sXML = (
							SELECT
							vdssd.RowID,
							vdssd.wCompNo,
							vdssd.wCageCodeIn,
							'PitInfoManagement' AS wRefTable,
							@sPitInfoManagementRowID AS wRefRID,
							vdssd.wDocName,
							vdssd.wDocExt,
							vdssd.wType,
							vdssd.wCategory,
							vdssd.wDesc,
							vdssd.wUpdBy,
							vdssd.wUpdDt,
							vdssd.wStatus,
							vdssd.wSysRemark,
							vdssd.wGuid,
							'M' AS wSizeType
							FROM @vDataSet_SetDocument AS vdssd
							WHERE vdssd.RowNum = @sLoopStart
							FOR XML RAW('Record'),
							ROOT('DataSet')
						);

						INSERT INTO #sSetDocumentRowID
						(
							RowID
						)
						EXEC RollsMary_Doc.spa.SetDocument @pXML = @sXML,                 -- xml
														   @pActionType = 'I',            -- char(1)
														   @pMainCompNo = @pMainCompNo,   -- int
														   @pFile = @sFileData,           -- varbinary(max)
														   @pNonceToken = '',             -- varchar(64)
														   @pErrCode = @pErrCode OUTPUT,  -- int
														   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)

						SET @sXML = ''
						SET @sFileData = NULL
						SELECT @sFileData = vdssd.wFileDataSSize -- S Size
						FROM @vDataSet_SetDocument AS vdssd
							WHERE vdssd.RowNum = @sLoopStart 
						SELECT @sXML = (
							SELECT
							vdssd.RowID,
							vdssd.wCompNo,
							vdssd.wCageCodeIn,
							'PitInfoManagement' AS wRefTable,
							@sPitInfoManagementRowID AS wRefRID,
							vdssd.wDocName,
							vdssd.wDocExt,
							vdssd.wType,
							vdssd.wCategory,
							vdssd.wDesc,
							vdssd.wUpdBy,
							vdssd.wUpdDt,
							vdssd.wStatus,
							vdssd.wSysRemark,
							vdssd.wGuid,
							'S' AS wSizeType
							FROM @vDataSet_SetDocument AS vdssd
							WHERE vdssd.RowNum = @sLoopStart
							FOR XML RAW('Record'),
							ROOT('DataSet')
						);


						INSERT INTO #sSetDocumentRowID
						(
							RowID
						)
						EXEC RollsMary_Doc.spa.SetDocument @pXML = @sXML,                 -- xml
														   @pActionType = 'I',            -- char(1)
														   @pMainCompNo = @pMainCompNo,   -- int
														   @pFile = @sFileData,           -- varbinary(max)
														   @pNonceToken = '',             -- varchar(64)
														   @pErrCode = @pErrCode OUTPUT,  -- int
														   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
						
					
					
					END

				END
				


				SET @sLoopStart = @sLoopStart + 1
			END
		END


		-- 1.4  handle @vDataSet_DeleteDocument
		IF (SELECT COUNT(1) FROM @vDataSet_DeleteDocument AS vdsdd ) > 0 
		BEGIN
			
			INSERT INTO #sSetDocumentDeleteList
			(
			    RowID,
				wCompNo,
				wCageCodeIn,
				wRefTable,
				wRefRID,
				wFileDataStreamID,
				wDocName,
				wDocExt,
				wType,
				wCategory,
				wFileData,
				wDesc,
				wUpdBy,
				wUpdDt,
				wStatus,
				wSysRemark,
				wGuid,
				wSizeType
			)
			SELECT
				ed.RowID,
				ed.wCompNo,
				ed.wCageCodeIn,
				ed.wRefTable,
				ed.wRefRID,
				ed.wFileDataStreamID,
				ed.wDocName,
				ed.wDocExt,
				ed.wType,
				ed.wCategory,
				ed.wFileData,
				ed.wDesc,	
				ed.wUpdBy,
				ed.wUpdDt,
				ed.wStatus,
				ed.wSysRemark,
				ed.wGuid,
				ed.wSizeType
			FROM RollsMary_Doc.dbo.eDocument AS ed
			INNER JOIN @vDataSet_DeleteDocument AS vdsdd
				ON ed.wGuid = vdsdd.wGuid
			WHERE 
			--ed.wRefRID = @sPitInfoManagementRowID
			--AND
			ed.wRefTable = 'PitInfoManagement'
			AND 
			ed.wSizeType IN ('O', 'M', 'S')
			
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sSetDocumentDeleteList))
			BEGIN
				SET @sXML = ''
				SET @sFileData = NULL
				SELECT @sFileData = ssddl.wFileData
				FROM #sSetDocumentDeleteList AS ssddl
					WHERE ssddl.RowNum = @sLoopStart 

				SELECT @sXML = (
					SELECT
					ssddl.RowID,
					ssddl.wCompNo,
					ssddl.wCageCodeIn,
					ssddl.wRefTable,
					ssddl.wRefRID,
					ssddl.wFileDataStreamID,
					ssddl.wDocName,
					ssddl.wDocExt,
					ssddl.wType,
					ssddl.wCategory,
					ssddl.wDesc,
					ssddl.wUpdBy,
					ssddl.wUpdDt,
					ssddl.wStatus,
					ssddl.wSysRemark,
					ssddl.wGuid,
					ssddl.wSizeType
					FROM #sSetDocumentDeleteList AS ssddl
					WHERE 
					ssddl.RowNum = @sLoopStart
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);

				INSERT INTO #sSetDocumentRowID
				(
					RowID
				)
				EXEC RollsMary_Doc.spa.SetDocument @pXML = @sXML,                 -- xml
													@pActionType = 'D',            -- char(1)
													@pMainCompNo = @pMainCompNo,   -- int
													@pFile = @sFileData,           -- varbinary(max)
													@pNonceToken = '',             -- varchar(64)
													@pErrCode = @pErrCode OUTPUT,  -- int
													@pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)


				SET @sLoopStart = @sLoopStart + 1
			END

			

		END
	 

	 -- Return RowID affected
	 SELECT @sPitInfoManagementRowID AS RowID
	 
	 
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
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitInfoManagementRowID') IS NOT NULL
        DROP TABLE #sPitInfoManagementRowID;

	IF OBJECT_ID('tempdb..#sSetDocumentRowID') IS NOT NULL
        DROP TABLE #sSetDocumentRowID;

	IF OBJECT_ID('tempdb..#sSetDocumentDeleteList') IS NOT NULL
        DROP TABLE #sSetDocumentDeleteList;
	
	
END
GO
