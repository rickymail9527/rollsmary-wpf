SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	@pSizeType varchar(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
-- Sample Call:
-- EXEC [spq].[GetDocumentByCategoryType] 39000000010687, 'CUSTOMER', 'ID', 20, 1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sRefRID			BIGINT = @pRefRID,
	@sCategory			VARCHAR(20) = @pCategory,
	@sType				VARCHAR(20) = @pType,
	@sSizeType varchar(1) = @pSizeType,
    @sPageSize			INT = @pPageSize,
    @sPageNum			INT = @pPageNum

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();
-- For DBML

 --  SELECT 
 --  		doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
	--	doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, 
 --      wUpdByCName = s.wCName
 --  FROM 
 --  	RollsMary_Doc.dbo.eDocument doc
 --  LEFT JOIN
 --  	mUsr s ON doc.wUpdBy = s.RowID
	--where 1 = 0
 --   RETURN;


	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@sRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pCategory			VARCHAR(20) = '''+ CAST(ISNULL(@sCategory,0) AS VARCHAR(100)) + ''', ' + '
		@pType				VARCHAR(20) = '''+ CAST(ISNULL(@sType,0) AS VARCHAR(100)) + ''', ' + '
		@pSizeType varchar(1) = '''+ ISNULL(@sSizeType, 'O') + ''',
		@offsetRow int = '+CAST (ISNULL(@sPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@sPageNum,0) AS VARCHAR(100))+' - 1),
		@pageSize int =  '+CAST (ISNULL(@sPageSize,0) AS VARCHAR(100))+',
		@wStatus varchar(1) = ''A'',
		@empty varchar(1) = '''';

	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,ISNULL(doc.wDocName, '''') AS wDocName,
		ISNULL(doc.wDocExt, '''') AS wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,ISNULL(doc.wUpdBy, 0) AS wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = ISNULL(s.wCName, '''')
	FROM 
		' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.wCategory = @pCategory
	AND
		doc.wType = @pType
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @pSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
	AND 
		((@pSizeType = ''M'' AND doc.wDocExt <> ''pdf'') OR (ISNULL(@pSizeType,''O'') <> ''M''))
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END

GO
