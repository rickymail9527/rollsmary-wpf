SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByGuid]
(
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

	SELECT @sDbName = db_name();

	--SET @sWhere = ' doc.wGuid = '''+ ISNULL(@pGuid, '') + ''' AND (doc.wSizeType = ''' + @pSizeType + ''' OR ''' + ISNULL(@pSizeType, '') + ''' = '''') AND doc.wStatus = ''A''';

	SET @sSql = '
	DECLARE 
		@pGuid VARCHAR(30) = ''' + ISNULL(@pGuid, '') + ''', ' + '
		@pSizeType CHAR(1) = ''' + ISNULL(@pSizeType,'') + ''',
		@wStatus varchar(1) = ''A'',
		@empty varchar(1) = ''''; ' + '

	SELECT 
    	doc.*
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc 
	WHERE 
		doc.wGuid = @pGuid
	AND (doc.wSizeType = @pSizeType OR  @pSizeType = @empty)
	AND doc.wStatus = @wStatus'

	exec sp_executeSql @sSql
END


GO
