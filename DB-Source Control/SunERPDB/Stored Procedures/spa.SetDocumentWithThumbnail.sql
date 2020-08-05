SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****122- eDocument ****/
CREATE PROCEDURE [spa].[SetDocumentWithThumbnail] (
    /*圖片管理*/
    @pXML		  XML,
    @pActionType CHAR(1),	   -- I/U/D
    @pMainCompNo INT,
    @pFile	  VARBINARY(MAX), -- Jay: this parameter makes this sp can only handle single record only
    @pMFile	  VARBINARY(MAX), -- M size
    @pSFile	  VARBINARY(MAX), -- S size
    @pFromRollex CHAR(1)		 = 'N',
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT

	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	  VARCHAR(50) = 'Document', -- For RowID
	   @sBeginTranCount	  INT	    = 0,
	   @sRecCount		  INT	    = 0,
	   @sRuningIndex	  INT	    = 1,
	   @sRowID		  BIGINT	    = 0,
	   @sDocHandle		  INT,
	   @sSQL			  NVARCHAR(MAX),
	   @sAgentPhotoRID	  BIGINT,
	   @sCustomerPhotoRID BIGINT;

    DECLARE @sReturnRowID TABLE (RowID BIGINT);
    --select * from @sReturnRowID

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  Document
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	 RowID BIGINT,
			  wCompNo INT,
			  wCageCodeIn VARCHAR(14),
			  wRefTable VARCHAR(50),
			  wRefRID BIGINT,
			  wDocName NVARCHAR(100),
			  wDocExt VARCHAR(5),
			  wType VARCHAR(20),
			  wCategory VARCHAR(20),
			  wDesc NVARCHAR(100),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(0),
			  wStatus CHAR(1),
			  wSysRemark NVARCHAR(200),
			  wGuid VARCHAR(30),
			  wSizeType CHAR(1)
		   );

    EXEC SUNERP_Doc.spa.SetDocumentWithThumbnail
	   @pXML = @pXML,
	   @pActionType = @pActionType,
	   @pMainCompNo = @pMainCompNo,
	   @pFile = @pFile,
	   @pMFile = @pMFile,
        @pSFile = @pSFile,
	   @pNonceToken = @pNonceToken,
	   @pErrCode = @pErrCode OUT,
	   @pErrMsg = @pErrMsg OUT;

    IF (@pErrCode <> 0)
	   RAISERROR(@pErrMsg, 16, 1);
    ------------------------------------------------------------------
    -- This part only for syncing to Rollex, once terminate, can remove
    ------------------------------------------------------------------
    IF @pFromRollex = 'N'
    BEGIN
	   DECLARE @sIsDeletePhotoCount INT = 0;
	   DECLARE @sSyncFile VARBINARY(MAX);
	   SET @sSyncFile = @pFile;
	   IF @pActionType = 'D'
	   BEGIN
		  DECLARE
			 @sCategory VARCHAR(20),
			 @sRefRID	  BIGINT,
			 @sType	  VARCHAR(20);
		  SELECT @sCategory = sds.wCategory, @sRefRID = sds.wRefRID, @sType = sds.wType FROM #sDataSet sds;

		  CREATE TABLE #tmpUpdateDoc (
			 RowID		    BIGINT,
			 wCompNo		    INT,
			 wCageCodeIn	    VARCHAR(14),
			 wRefTable	    VARCHAR(50),
			 wRefID		    BIGINT,
			 wFileDataStreamID UNIQUEIDENTIFIER,
			 wFileData	    VARBINARY(MAX),
			 wDocName		    NVARCHAR(100),
			 wDocExt		    VARCHAR(5),
			 wType		    VARCHAR(20),
			 wCategory	    VARCHAR(20),
			 wDesc		    NVARCHAR(100),
			 wStatus		    CHAR(1),
			 wUpdBy		    BIGINT,
			 wUpdDt		    DATETIME2(7),
			 wSysRemark	    NVARCHAR(200),
			 wUpdByCName	    NVARCHAR(30)
		  );

		  INSERT INTO #tmpUpdateDoc EXEC spq.GetDocumentByCategoryType @sRefRID, @sCategory, @sType, '20', '1';

		  SELECT @sIsDeletePhotoCount = COUNT(1)FROM #tmpUpdateDoc tud;
		  IF ISNULL(@sIsDeletePhotoCount, 0) > 0
		  BEGIN
			 SELECT TOP 1 @sSyncFile = tud.wFileData FROM #tmpUpdateDoc tud;
		  END;
		  ELSE
		  BEGIN
			 SET @sSyncFile = NULL;
		  END;
	   END;
	   --IF EXISTS (	  SELECT 1
				--  FROM #sDataSet
				--  WHERE wRefTable IN ('mAgent', 'mCustomer')
				--	   AND wType IN ('ID', 'PASSPORT', 'PHOTO', 'SIGNATURE', 'APPLICATION')
			 --  )
	   --BEGIN
		  ---- For Testing
		  ----SELECT * FROM #sDataSet ds WHERE ds.wRefTable = 'mAgent'

		  ---- make sure mAgentPhoto has such agent record
		  --IF EXISTS (	 SELECT 1
				--	 FROM #sDataSet ds
				--	 LEFT JOIN RollsMary.dbo.mAgentPhoto ap ON ds.wRefTable = 'mAgent'
				--						    AND CAST(ds.wRefRID AS VARCHAR(14)) = ap.wAgentCodeIn
				--	 WHERE ap.wAgentCodeIn IS NULL
				--  )
		  --BEGIN
			 --EXEC RollsMary.spa.GetRowID @pMainCompNo, 'mAgentPhoto', @sAgentPhotoRID OUTPUT;

			 --INSERT RollsMary.dbo.mAgentPhoto (   RowID,
				--			    wCompNo,
				--			    wCageCodeIn,
				--			    wAgentCodeIn
				--			)
			 --SELECT TOP 1
				--@sAgentPhotoRID,
				--ds.wCompNo,
				--ds.wCageCodeIn,
				--wRefRID
			 --FROM #sDataSet ds
			 --WHERE wRefTable = 'mAgent'
				--  AND ds.wType IN ('ID', 'PASSPORT', 'PHOTO', 'SIGNATURE', 'APPLICATION');
		  --END;

		  --UPDATE ap
		  --SET
			 --wIDCopy = CASE WHEN ds.wType = 'ID' THEN @sSyncFile ELSE ap.wIDCopy END,
			 --wIDCopyDt = CASE WHEN ds.wType = 'ID' THEN dbo.fnUTC8Now()ELSE ap.wIDCopyDt END,
			 --wPhoto = CASE WHEN ds.wType = 'PHOTO' THEN @sSyncFile ELSE ap.wPhoto END,
			 --wPhotoDt = CASE WHEN ds.wType = 'PHOTO' THEN dbo.fnUTC8Now()ELSE ap.wPhotoDt END,
			 --wPassport = CASE WHEN ds.wType = 'PASSPORT' THEN @sSyncFile ELSE ap.wPassport END,
			 --wPassportDt = CASE WHEN ds.wType = 'PASSPORT' THEN dbo.fnUTC8Now()ELSE ap.wPassportDt END,
			 --wAppForm = CASE WHEN ds.wType = 'APPLICATION' THEN @sSyncFile ELSE ap.wAppForm END,
			 --wAppFormDt = CASE WHEN ds.wType = 'APPLICATION' THEN dbo.fnUTC8Now()ELSE ap.wAppFormDt END,
			 --wSignature = CASE WHEN ds.wType = 'SIGNATURE' THEN @sSyncFile ELSE ap.wSignature END,
			 --wSignatureDt = CASE WHEN ds.wType = 'SIGNATURE' THEN dbo.fnUTC8Now()ELSE ap.wSignatureDt END,
			 --wUpdBy = ds.wUpdBy
		  --FROM RollsMary.dbo.mAgentPhoto ap
		  --INNER JOIN #sDataSet ds ON ap.wAgentCodeIn = CAST(ds.wRefRID AS VARCHAR(14))
				--			    AND wRefTable = 'mAgent'
				--			    AND ds.wType IN ('ID', 'PASSPORT', 'PHOTO', 'SIGNATURE', 'APPLICATION');

		  ---- make sure mCustomerPhoto has such customer record
		  --IF EXISTS (	 SELECT 1
				--	 FROM #sDataSet ds
				--	 LEFT JOIN RollsMary.dbo.mCustomerPhoto ap ON ds.wRefTable = 'mCustomer'
				--							  AND ds.wRefRID = ap.wRefRid
				--	 WHERE ap.wRefRid IS NULL
				--  )
		  --BEGIN
			 --EXEC RollsMary.spa.GetRowID @pMainCompNo, 'mCustomerPhoto', @sCustomerPhotoRID OUTPUT;
			 --INSERT RollsMary.dbo.mCustomerPhoto (	  RowID,
				--				  wRefRid
				--			   )
			 --SELECT TOP 1
				--@sCustomerPhotoRID,
				--wRefRID
			 --FROM #sDataSet ds
			 --WHERE wRefTable = 'mCustomer'
				--  AND ds.wType IN ('ID', 'PASSPORT', 'PHOTO', 'SIGNATURE', 'APPLICATION');
		  --END;


		  --UPDATE ap
		  --SET
			 --wIDCopy = CASE WHEN ds.wType = 'ID' THEN @sSyncFile ELSE ap.wIDCopy END,
			 --wIDCopyDt = CASE WHEN ds.wType = 'ID' THEN dbo.fnUTC8Now()ELSE ap.wIDCopyDt END,
			 --wPhoto = CASE WHEN ds.wType = 'PHOTO' THEN @sSyncFile ELSE ap.wPhoto END,
			 --wPhotoDt = CASE WHEN ds.wType = 'PHOTO' THEN dbo.fnUTC8Now()ELSE ap.wPhotoDt END,
			 --wPassport = CASE WHEN ds.wType = 'PASSPORT' THEN @sSyncFile ELSE ap.wPassport END,
			 --wPassportDt = CASE WHEN ds.wType = 'PASSPORT' THEN dbo.fnUTC8Now()ELSE ap.wPassportDt END,
			 --wAppForm = CASE WHEN ds.wType = 'APPLICATION' THEN @sSyncFile ELSE ap.wAppForm END,
			 --wAppFormDt = CASE WHEN ds.wType = 'APPLICATION' THEN dbo.fnUTC8Now()ELSE ap.wAppFormDt END,
			 --wUpdBy = ds.wUpdBy
		  --FROM RollsMary.dbo.mCustomerPhoto ap
		  --INNER JOIN #sDataSet ds ON ap.wRefRid = ds.wRefRID
				--			    AND wRefTable = 'mCustomer'
				--			    AND ds.wType IN ('ID', 'PASSPORT', 'PHOTO', 'APPLICATION');
	   --END;
    END;
    ------------------------------------------------------------------
    -- END This part only for syncing to Rollex, once terminate, can remove
    ------------------------------------------------------------------

    DROP TABLE #sDataSet;
    EXEC sp_xml_removedocument @sDocHandle;
END;



GO
