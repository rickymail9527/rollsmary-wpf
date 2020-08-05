SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetDocument]
	(
	/*圖片管理*/
	--2020-03-11 FIX 字段報錯
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
		@pFile			varbinary(max), -- Jay: this parameter makes this sp can only handle single record only
        @pFromRollex	CHAR(1) = 'N',
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT

	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'Document', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
            @sSQL					NVARCHAR(MAX),
            @sAgentPhotoRID			BIGINT,
            @sCustomerPhotoRID		BIGINT

		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID
  
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eDocument
	    SELECT
	    	RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint, CompNo int, CageCodeIn varchar(14),RefTable varchar(50),RefRID bigint,
	                    DocName nvarchar(100),DocExt varchar(5),DocType varchar(20), Category varchar(20),DocDesc nvarchar(100),UpdBy bigint,
	                    UpdDt datetime2(0), RecStatus char(1), SysRemark NVARCHAR(200), UUID VARCHAR(30), SizeType CHAR(1)
	    )
        
		EXEC SUNERP_Doc.spa.SetDocument
			@pXML = @pXML,
			@pActionType = @pActionType,
			@pMainCompNo = @pMainCompNo,
			@pFile = @pFile,
			@pNonceToken = @pNonceToken,
			@pErrCode = @pErrCode OUT,
			@pErrMsg = @pErrMsg OUT

	   IF (@pErrCode <> 0)
		  RAISERROR(@pErrMsg, 16, 1);
        ------------------------------------------------------------------
        -- This part only for syncing to Rollex, once terminate, can remove
        ------------------------------------------------------------------
		IF @pFromRollex = 'N' BEGIN
			DECLARE @sIsDeletePhotoCount int = 0
			DECLARE @sSyncFile varbinary(max)
			SET @sSyncFile = @pFile
			IF @pActionType = 'D' BEGIN
				DECLARE @sCategory varchar(20), @sRefRID bigint, @sType varchar(20)
				SELECT @sCategory = sds.Category, @sRefRID = sds.RefRID, @sType = sds.DocType FROM #sDataSet sds

				CREATE TABLE #tmpUpdateDoc(
					RowID bigint, 
					wCompNo int, 
					wCageCodeIn varchar(14),
					wRefTable varchar(50),
					wRefID bigint,
					wFileDataStreamID uniqueidentifier,
					wFileData varbinary(max),
					wDocName nvarchar(100),
					wDocExt varchar(5),
					wType varchar(20),
					wCategory varchar(20),
					wDesc nvarchar(100),
					wStatus char(1),
					wUpdBy bigint,
					wUpdDt datetime2(7),
					wSysRemark nvarchar(200),
					wGuid VARCHAR(30),
					wSizeType CHAR(1),
					wUpdByCName nvarchar(30),
					RecordCount INT
				)

				INSERT INTO #tmpUpdateDoc
				EXEC spq.GetDocumentByCategoryType @sRefRID,@sCategory,@sType,'20','1' 

				SELECT @sIsDeletePhotoCount = COUNT(1) FROM #tmpUpdateDoc tud
				IF ISNULL(@sIsDeletePhotoCount,0) > 0 BEGIN 
					SELECT TOP 1 @sSyncFile = tud.wFileData FROM #tmpUpdateDoc tud
				END
				ELSE BEGIN
					SET @sSyncFile = NULL
				END
			END
			--IF EXISTS(SELECT 1 FROM #sDataSet WHERE RefTable IN ('mAgent','mCustomer') AND DocType IN ('ID','PASSPORT','PHOTO','SIGNATURE','APPLICATION')) BEGIN
			--	-- For Testing
			--	--SELECT * FROM #sDataSet ds WHERE ds.wRefTable = 'mAgent'

			--	-- make sure mAgentPhoto has such agent record
			--	IF EXISTS(SELECT 1 FROM #sDataSet ds LEFT JOIN RollsMary.dbo.mAgentPhoto ap ON ds.RefTable = 'mAgent' AND CAST(ds.RefRID AS VARCHAR(14)) = ap.wAgentCodeIn WHERE ap.wAgentCodeIn IS NULL) BEGIN
			--		EXEC spa.GetRowID @pMainCompNo, 'mAgentPhoto', @sAgentPhotoRID OUTPUT

			--		INSERT 
			--    		RollsMary.dbo.mAgentPhoto (RowID, wCompNo, wCageCodeIn, wAgentCodeIn)
			--		SELECT
			--    		TOP 1
			--			@sAgentPhotoRID AS RowID, ds.CompNo AS wCompNo, ds.CageCodeIn AS wCageCodeIn, CAST(ds.RefRID AS VARCHAR(14)) AS wAgentCodeIn
			--		FROM
			--    		#sDataSet ds
			--		WHERE
			--    		RefTable = 'mAgent' AND ds.DocType IN ('ID','PASSPORT','PHOTO','SIGNATURE','APPLICATION')
			--	END
  
			--	UPDATE
			--		ap
			--	SET
			--		wIDCopy = CASE WHEN ds.DocType = 'ID' THEN @sSyncFile ELSE ap.wIDCopy END,                
			--		wIDCopyDt = CASE WHEN ds.DocType = 'ID' THEN dbo.fnUTC8Now() ELSE ap.wIDCopyDt END,   
			--		wPhoto = CASE WHEN ds.DocType = 'PHOTO' THEN @sSyncFile ELSE ap.wPhoto END,                
			--		wPhotoDt = CASE WHEN ds.DocType = 'PHOTO' THEN dbo.fnUTC8Now() ELSE ap.wPhotoDt END,
			--		wPassport = CASE WHEN ds.DocType = 'PASSPORT' THEN @sSyncFile ELSE ap.wPassport END,                
			--		wPassportDt = CASE WHEN ds.DocType = 'PASSPORT' THEN dbo.fnUTC8Now() ELSE ap.wPassportDt END,
			--		wAppForm = CASE WHEN ds.DocType = 'APPLICATION' THEN @sSyncFile ELSE ap.wAppForm END,                
			--		wAppFormDt = CASE WHEN ds.DocType = 'APPLICATION' THEN dbo.fnUTC8Now() ELSE ap.wAppFormDt END,
			--		wSignature = CASE WHEN ds.DocType = 'SIGNATURE' THEN @sSyncFile ELSE ap.wSignature END,                
			--		wSignatureDt = CASE WHEN ds.DocType = 'SIGNATURE' THEN dbo.fnUTC8Now() ELSE ap.wSignatureDt END,
			--		wUpdBy = ds.UpdBy           
			--	FROM
			--		RollsMary.dbo.mAgentPhoto ap
			--	INNER JOIN
			--		#sDataSet ds ON ap.wAgentCodeIn = CAST(ds.RefRID AS VARCHAR(14)) AND RefTable = 'mAgent' AND ds.DocType IN ('ID','PASSPORT','PHOTO','SIGNATURE','APPLICATION')
			
			--	-- make sure mCustomerPhoto has such customer record
			--	IF EXISTS(SELECT 1 FROM #sDataSet ds LEFT JOIN RollsMary.dbo.mCustomerPhoto ap ON ds.RefTable = 'mCustomer' AND ds.RefRID = ap.wRefRID WHERE ap.wRefRID IS NULL) BEGIN
			--		EXEC spa.GetRowID @pMainCompNo, 'mCustomerPhoto', @sCustomerPhotoRID OUTPUT
			--		INSERT 
			--    		RollsMary.dbo.mCustomerPhoto (RowID, wRefRID)
			--		SELECT
			--    		TOP 1
			--			@sCustomerPhotoRID, RefRID AS wRefRID
			--		FROM
			--    		#sDataSet ds
			--		WHERE
			--    		RefTable = 'mCustomer' AND ds.DocType IN ('ID','PASSPORT','PHOTO','SIGNATURE','APPLICATION')
			--	END
  
			
			--	UPDATE
			--		ap
			--	SET
			--		wIDCopy = CASE WHEN ds.DocType = 'ID' THEN @sSyncFile ELSE ap.wIDCopy END,                
			--		wIDCopyDt = CASE WHEN ds.DocType = 'ID' THEN dbo.fnUTC8Now() ELSE ap.wIDCopyDt END,   
			--		wPhoto = CASE WHEN ds.DocType = 'PHOTO' THEN @sSyncFile ELSE ap.wPhoto END,                
			--		wPhotoDt = CASE WHEN ds.DocType = 'PHOTO' THEN dbo.fnUTC8Now() ELSE ap.wPhotoDt END,
			--		wPassport = CASE WHEN ds.DocType = 'PASSPORT' THEN @sSyncFile ELSE ap.wPassport END,                
			--		wPassportDt = CASE WHEN ds.DocType = 'PASSPORT' THEN dbo.fnUTC8Now() ELSE ap.wPassportDt END,
			--		wAppForm = CASE WHEN ds.DocType = 'APPLICATION' THEN @sSyncFile ELSE ap.wAppForm END,                
			--		wAppFormDt = CASE WHEN ds.DocType = 'APPLICATION' THEN dbo.fnUTC8Now() ELSE ap.wAppFormDt END,
			--		wUpdBy = ds.UpdBy       
			--	FROM
			--		RollsMary.dbo.mCustomerPhoto ap
			--	INNER JOIN
			--		#sDataSet ds ON ap.wRefRid = ds.RefRID AND RefTable = 'mCustomer' AND ds.DocType IN ('ID','PASSPORT','PHOTO','APPLICATION')
			--END
		END
        ------------------------------------------------------------------
        -- END This part only for syncing to Rollex, once terminate, can remove
        ------------------------------------------------------------------
        
        DROP TABLE #sDataSet;
        EXEC sp_xml_removedocument @sDocHandle;
	END

GO
