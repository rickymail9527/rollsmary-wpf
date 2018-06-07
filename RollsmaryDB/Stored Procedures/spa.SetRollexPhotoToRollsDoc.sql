SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRollexPhotoToRollsDoc]
(
	@pAgentCodeIn varchar(14),
	@pCustomerRowID bigint,
	@pTable varchar(20)
)
AS
BEGIN
	DECLARE @sPhoto varbinary(max), @sIDCopy varbinary(max),
		@sPassport varbinary(max), @sAppForm varbinary(max),
		@sSignature varbinary(max)
	
	DECLARE @sPhotoDt datetime2(7), @sIDCopyDt datetime2(7),
		@sPassportDt datetime2(7), @sAppFormDt datetime2(7),
		@sSignatureDt datetime2(7)
	
	DECLARE @sCompNo int, @sCageCodeIn varchar(14), @sRefRID bigint, @sUpdBy bigint

	DECLARE @sRefTable varchar(50), @sCategory varchar(20)
	
	DECLARE @sXML XML
	
	DECLARE @sXmlTable TABLE(
		wCompNo int,wCageCodeIn varchar(14),wRefTable varchar(50),wRefRID bigint,
		wDocName nvarchar(100),wDocExt varchar(5),wType varchar(20), wCategory varchar(20),wDesc nvarchar(100),wUpdBy bigint,
		wUpdDt datetime2(0), wStatus char(1), wSysRemark NVARCHAR(200), wGuid VARCHAR(30), wSizeType char(1)
	)

	DECLARE @sGuid VARCHAR(30)
	DECLARE @vQueProcsXML XML
	
	IF @pTable = 'mAgentPhoto'
	BEGIN
		SELECT TOP 1 @sPhoto = map.wPhoto, @sPhotoDt = map.wPhotoDt, @sIDCopy = map.wIDCopy, @sIDCopyDt = map.wIDCopyDt,
			@sPassport = map.wPassport, @sPassportDt = map.wPassportDt, @sAppForm = map.wAppForm, @sAppFormDt = map.wAppFormDt,
			@sSignature = map.wSignature, @sSignatureDt = map.wSignatureDt, @sCompNo = map.wCompNo, @sCageCodeIn = map.wCageCodeIn,
			@sRefRID = ma.RowID, @sUpdBy = map.wUpdBy
		FROM dbo.mAgentPhoto map
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = map.wAgentCodeIn
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		SET @sRefTable = 'mAgent'
		SET @sCategory = 'AGENT'
	END
	ELSE IF @pTable = 'mCustomerPhoto'
	BEGIN
		SELECT TOP 1 @sPhoto = mcp.wPhoto, @sPhotoDt = mcp.wPhotoDt, @sIDCopy = mcp.wIDCopy, @sIDCopyDt = mcp.wIDCopyDt,
			@sPassport = mcp.wPassport, @sPassportDt = mcp.wPassportDt, @sAppForm = mcp.wAppForm, @sAppFormDt = mcp.wAppFormDt,
			@sCompNo = mc.wCompNo, @sCageCodeIn = mc.wCageCodeIn,
			@sRefRID = mcp.wRefRid, @sUpdBy = mcp.wUpdBy
		FROM dbo.mCustomerPhoto mcp
		INNER JOIN dbo.mCustomer mc ON mc.RowID = mcp.wRefRid
		WHERE mcp.wRefRid = @pCustomerRowID

		SET @sRefTable = 'mCustomer'
		SET @sCategory = 'CUSTOMER'
	END

	BEGIN TRAN
	IF ISNULL(DATALENGTH(@sPhoto), -1) != -1
		BEGIN

		SET @sGuid = dbo.fnGetGuid(@sCompNo,'DOC')

		INSERT INTO @sXmlTable
		(
		    wCompNo,
		    wCageCodeIn,
		    wRefTable,
		    wRefRID,
		    wDocName,
		    wDocExt,
		    wType,
		    wCategory,
		    wDesc,
		    wUpdBy,
		    wUpdDt,
		    wStatus,
            wSysRemark,
			wGuid,
			wSizeType
		)
		VALUES
		(
		    @sCompNo, -- wCompNo - int
		    @sCageCodeIn, -- wCageCodeIn - varchar
		    @sRefTable, -- wRefTable - varchar
		    @sRefRID, -- wRefRID - bigint
		    N'PHOTO', -- wDocName - nvarchar
		    'jpg', -- wDocExt - varchar
		    'PHOTO', -- wType - varchar
		    @sCategory, -- wCategory - varchar
		    N'', -- wDesc - nvarchar
		    @sUpdBy, -- wUpdBy - bigint
		    @sPhotoDt, -- wUpdDt - datetime2
		    'A', -- wStatus - char
            'IMPORT', -- wSysRemark - NVARCHAR(200)
			@sGuid,
			'O'
		)

		SET @sXML = '<DataSet>'+(SELECT * FROM @sXmlTable sxt FOR XML RAW('Record'))+'</DataSet>'

	    EXEC spa.SetDocument
			@pXML = @sXML,
			@pActionType = 'I',
			@pMainCompNo = @sCompNo,
			@pFile = @sPhoto,
			@pFromRollex = 'Y',
			@pNonceToken = NULL,
			@pErrCode = NULL,
			@pErrMsg = NULL

		SELECT @vQueProcsXML = (SELECT 
						   		@sGuid as pGuid
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'DOCTHUMBNAIL', @vQueProcsXML, @pErrCode = NULL, @pErrMsg = NULL

		DELETE @sXmlTable
	END

	IF ISNULL(DATALENGTH(@sIDCopy), -1) != -1
		BEGIN

		SET @sGuid = dbo.fnGetGuid(@sCompNo,'DOC')

		INSERT INTO @sXmlTable
		(
		    wCompNo,
		    wCageCodeIn,
		    wRefTable,
		    wRefRID,
		    wDocName,
		    wDocExt,
		    wType,
		    wCategory,
		    wDesc,
		    wUpdBy,
		    wUpdDt,
		    wStatus,
            wSysRemark,
			wGuid,
			wSizeType
		)
		VALUES
		(
		    @sCompNo, -- wCompNo - int
		    @sCageCodeIn, -- wCageCodeIn - varchar
		    @sRefTable, -- wRefTable - varchar
		    @sRefRID, -- wRefRID - bigint
		    N'ID', -- wDocName - nvarchar
		    'jpg', -- wDocExt - varchar
		    'ID', -- wType - varchar
		    @sCategory, -- wCategory - varchar
		    N'', -- wDesc - nvarchar
		    @sUpdBy, -- wUpdBy - bigint
		    @sIDCopyDt, -- wUpdDt - datetime2
		    'A', -- wStatus - char
            'IMPORT', -- wSysRemark - NVARCHAR(200)
			@sGuid,
			'O'
		)

		SET @sXML = '<DataSet>'+(SELECT * FROM @sXmlTable sxt FOR XML RAW('Record'))+'</DataSet>'

	    EXEC spa.SetDocument
			@pXML = @sXML,
			@pActionType = 'I',
			@pMainCompNo = @sCompNo,
			@pFile = @sIDCopy,
			@pFromRollex = 'Y',
			@pNonceToken = NULL,
			@pErrCode = NULL,
			@pErrMsg = NULL

		SELECT @vQueProcsXML = (SELECT 
						   		@sGuid as pGuid
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'DOCTHUMBNAIL', @vQueProcsXML, @pErrCode = NULL, @pErrMsg = NULL

		DELETE @sXmlTable
	END

	IF ISNULL(DATALENGTH(@sPassport), -1) != -1
		BEGIN

		SET @sGuid = dbo.fnGetGuid(@sCompNo,'DOC')

		INSERT INTO @sXmlTable
		(
		    wCompNo,
		    wCageCodeIn,
		    wRefTable,
		    wRefRID,
		    wDocName,
		    wDocExt,
		    wType,
		    wCategory,
		    wDesc,
		    wUpdBy,
		    wUpdDt,
		    wStatus,
            wSysRemark,
			wGuid,
			wSizeType
		)
		VALUES
		(
		    @sCompNo, -- wCompNo - int
		    @sCageCodeIn, -- wCageCodeIn - varchar
		    @sRefTable, -- wRefTable - varchar
		    @sRefRID, -- wRefRID - bigint
		    N'PASSPORT', -- wDocName - nvarchar
		    'jpg', -- wDocExt - varchar
		    'PASSPORT', -- wType - varchar
		    @sCategory, -- wCategory - varchar
		    N'', -- wDesc - nvarchar
		    @sUpdBy, -- wUpdBy - bigint
		    @sPassportDt, -- wUpdDt - datetime2
		    'A', -- wStatus - char
            'IMPORT', -- wSysRemark - NVARCHAR(200)
			@sGuid,
			'O'
		)

		SET @sXML = '<DataSet>'+(SELECT * FROM @sXmlTable sxt FOR XML RAW('Record'))+'</DataSet>'

	    EXEC spa.SetDocument
			@pXML = @sXML,
			@pActionType = 'I',
			@pMainCompNo = @sCompNo,
			@pFile = @sPassport,
			@pFromRollex = 'Y',
			@pNonceToken = NULL,
			@pErrCode = NULL,
			@pErrMsg = NULL

		SELECT @vQueProcsXML = (SELECT 
						   		@sGuid as pGuid
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'DOCTHUMBNAIL', @vQueProcsXML, @pErrCode = NULL, @pErrMsg = NULL

		DELETE @sXmlTable
	END

	IF ISNULL(DATALENGTH(@sAppForm), -1) != -1
	BEGIN

	SET @sGuid = dbo.fnGetGuid(@sCompNo,'DOC')

		INSERT INTO @sXmlTable
		(
		    wCompNo,
		    wCageCodeIn,
		    wRefTable,
		    wRefRID,
		    wDocName,
		    wDocExt,
		    wType,
		    wCategory,
		    wDesc,
		    wUpdBy,
		    wUpdDt,
		    wStatus,
            wSysRemark,
			wGuid,
			wSizeType
		)
		VALUES
		(
		    @sCompNo, -- wCompNo - int
		    @sCageCodeIn, -- wCageCodeIn - varchar
		    @sRefTable, -- wRefTable - varchar
		    @sRefRID, -- wRefRID - bigint
		    N'APPLICATION', -- wDocName - nvarchar
		    'jpg', -- wDocExt - varchar
		    'APPLICATION', -- wType - varchar
		    @sCategory, -- wCategory - varchar
		    N'', -- wDesc - nvarchar
		    @sUpdBy, -- wUpdBy - bigint
		    @sAppFormDt, -- wUpdDt - datetime2
		    'A', -- wStatus - char
            'IMPORT', -- wSysRemark - NVARCHAR(200)
			@sGuid,
			'O'
		)

		SET @sXML = '<DataSet>'+(SELECT * FROM @sXmlTable sxt FOR XML RAW('Record'))+'</DataSet>'

	    EXEC spa.SetDocument
			@pXML = @sXML,
			@pActionType = 'I',
			@pMainCompNo = @sCompNo,
			@pFile = @sAppForm,
			@pFromRollex = 'Y',
			@pNonceToken = NULL,
			@pErrCode = NULL,
			@pErrMsg = NULL

		SELECT @vQueProcsXML = (SELECT 
						   		@sGuid as pGuid
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'DOCTHUMBNAIL', @vQueProcsXML, @pErrCode = NULL, @pErrMsg = NULL

		DELETE @sXmlTable
	END

	IF ISNULL(DATALENGTH(@sSignature), -1) != -1
		BEGIN

		SET @sGuid = dbo.fnGetGuid(@sCompNo,'DOC')

		INSERT INTO @sXmlTable
		(
		    wCompNo,
		    wCageCodeIn,
		    wRefTable,
		    wRefRID,
		    wDocName,
		    wDocExt,
		    wType,
		    wCategory,
		    wDesc,
		    wUpdBy,
		    wUpdDt,
		    wStatus,
            wSysRemark,
			wGuid,
			wSizeType
		)
		VALUES
		(
		    @sCompNo, -- wCompNo - int
		    @sCageCodeIn, -- wCageCodeIn - varchar
		    @sRefTable, -- wRefTable - varchar
		    @sRefRID, -- wRefRID - bigint
		    N'SIGNATURE', -- wDocName - nvarchar
		    'jpg', -- wDocExt - varchar
		    'SIGNATURE', -- wType - varchar
		    @sCategory, -- wCategory - varchar
		    N'', -- wDesc - nvarchar
		    @sUpdBy, -- wUpdBy - bigint
		    @sSignatureDt, -- wUpdDt - datetime2
		    'A', -- wStatus - char
            'IMPORT', -- wSysRemark - NVARCHAR(200)
			@sGuid,
			'O'
		)

		SET @sXML = '<DataSet>'+(SELECT * FROM @sXmlTable sxt FOR XML RAW('Record'))+'</DataSet>'

	    EXEC spa.SetDocument
			@pXML = @sXML,
			@pActionType = 'I',
			@pMainCompNo = @sCompNo,
			@pFile = @sSignature,
			@pFromRollex = 'Y',
			@pNonceToken = NULL,
			@pErrCode = NULL,
			@pErrMsg = NULL

		SELECT @vQueProcsXML = (SELECT 
						   		@sGuid as pGuid
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'DOCTHUMBNAIL', @vQueProcsXML, @pErrCode = NULL, @pErrMsg = NULL

		DELETE @sXmlTable
	END

	IF @pTable = 'mAgentPhoto'
	BEGIN
		DELETE dbo.mAgentPhotoCopyCheck 
		WHERE dbo.mAgentPhotoCopyCheck.wAgentCodeIn = @pAgentCodeIn

		INSERT INTO dbo.mAgentPhotoCopyCheck
		(
		    wAgentCodeIn,
		    wCopyed
		)
		VALUES
		(
		    @pAgentCodeIn, -- wAgentCodeIn - varchar
		    'Y' -- wCopyed - char
		)
	END
	ELSE IF @pTable = 'mCustomerPhoto'
	BEGIN
		DELETE dbo.mCustomerPhotoCopyCheck 
		WHERE dbo.mCustomerPhotoCopyCheck.wCustomerRowID = @pCustomerRowID

		INSERT INTO dbo.mCustomerPhotoCopyCheck
		(
		    wCustomerRowID,
		    wCopyed
		)
		VALUES
		(
		    @pCustomerRowID, -- wCustomerRowID - bigint
		    'Y' -- wCopyed - char
		)
	END
	COMMIT
END
GO
