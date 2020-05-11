SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByGuid]
(
--2020-03-11 fix 報錯問題
	@pGuid VARCHAR(30),
	@pSizeType CHAR(1) = ''
)
AS
BEGIN 
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE (
	   RowID			  BIGINT,
	   wCompNo		  INT,
	   wCageCodeIn	  VARCHAR(14),
	   wRefTable		  VARCHAR(50),
	   wRefRID		  BIGINT,
	   wFileDataStreamID UNIQUEIDENTIFIER,
	   wFileData		  VARBINARY(MAX),
	   wDocName		  NVARCHAR(100),
	   wDocExt		  VARCHAR(5),
	   wType			  VARCHAR(20),
	   wCategory		  VARCHAR(20),
	   wDesc			  NVARCHAR(100),
	   wStatus		  CHAR(1) NOT NULL,
	   wUpdBy		  BIGINT,
	   wUpdDt		  DATETIME2(7),
	   wSysRemark		  NVARCHAR(200),
	   wGuid			  VARCHAR(30),
	   wSizeType		  CHAR(1) NOT NULL,
	   wUpdByCName	  NVARCHAR(30)
    );

    --SELECT * FROM @sRtn AS sr; RETURN;

	DECLARE
		@sDbName AS 		VARCHAR(100),
		@sSql AS			NVARCHAR(MAX),
		@sWhere		AS		NVARCHAR(MAX) 	

	SELECT @sDbName = DB_NAME();

	--SET @sWhere = ' doc.wGuid = '''+ ISNULL(@pGuid, '') + ''' AND (doc.wSizeType = ''' + @pSizeType + ''' OR ''' + ISNULL(@pSizeType, '') + ''' = '''') AND doc.wStatus = ''A''';

	SET @sSql = '
	DECLARE 
		@pGuid VARCHAR(30) = ''' + ISNULL(@pGuid, '') + ''', ' + '
		@pSizeType CHAR(1) = ''' + ISNULL(@pSizeType,'') + ''',
		@wStatus varchar(1) = ''A'',
		@empty varchar(1) = ''''; ' + '

	SELECT 
    	doc.RowID, doc.CompNo AS wCompNo, doc.CageCodeIn AS wCageCodeIn, doc.RefTable As wRefTable, doc.RefRID AS wRefRID, doc.FileDataStreamID AS wFileDataStreamID,
		doc.FileData AS wFileData, doc.DocName As wDocName, doc.DocExt AS wDocExt, doc.DocType AS wType, doc.Category AS wCategory, doc.DocDesc AS wDesc,
		doc.RecStatus AS wStatus, doc.UpdBy As wUpdBy, doc.UpdDt AS wUpdDt,doc.SysRemark AS wSysRemark, doc.UUID AS wGuid, doc.SizeType AS wSizeType
    FROM ' + @sDbName + '_Doc.dbo.Document doc 

	WHERE 
		doc.UUID = @pGuid
	AND (doc.SizeType = @pSizeType OR  @pSizeType = @empty)
	AND doc.RecStatus = @wStatus'

	EXEC sp_executeSql @sSql
END
GO
