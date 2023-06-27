SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentRIDByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	@pSizeType varchar(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
-- Sample Call:
-- EXEC [spq].[GetDocumentRIDByCategoryType]  0,'PIT', 'PHOTO', 'O', 20, 1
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
    @sSql AS			NVARCHAR(MAX)
 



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

	SELECT doc.RowID, doc.wGuid As Guid, doc.wSizeType As SizeType
	FROM RollsMary_Doc.dbo.eDocument doc
    LEFT JOIN
    	Rollsmary.dbo.mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	(doc.wRefRID = @pRefRID OR @pRefRID = 0)
    AND 
		doc.wCategory = @pCategory
	AND
		doc.wType = @pType
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @pSizeType OR doc.wGuid is null OR doc.wGuid = @empty OR @pSizeType = '''')
	AND 
		((@pSizeType = ''M'' AND doc.wDocExt <> ''pdf'') OR (ISNULL(@pSizeType,''O'') <> ''M''))
    ORDER BY
    	doc.wGuid, doc.wUpdDt DESC
	OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END




GO
