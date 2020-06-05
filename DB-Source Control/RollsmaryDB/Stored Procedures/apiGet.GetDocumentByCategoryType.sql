SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetDocumentByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	--@pSizeType varchar(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
--EXEC [apiGet].[GetDocumentByCategoryType] '','','',20,1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();

	
	--SELECT TOP 10 doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
	--	doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, 
	--	wUpdByCName = mu.wCName FROM RollsMary_Doc.dbo.eDocument Doc
	--INNER JOIN RollsMary.dbo.mUsr mu
	--ON doc.wUpdBy = mu.RowID
	--where 1 = 0
 --   RETURN;
	 
	    
	SET @sSql = '
	DECLARE @wRefRID BIGINT   ='+ CAST (ISNULL(@pRefRID,0) AS VARCHAR(100))+',
	        @wCategory VARCHAR(20) = '''+ CAST (ISNULL(@pCategory,0) AS VARCHAR(100))+''',
			@wType  VARCHAR(20) =  '''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+''',
			@wSizeType VARCHAR(1) = ''O'',
			@offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			@pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			@wStatus varchar(1) = ''A'',
			@empty varchar(1) = '''';
	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,ISNULL(doc.wDocName, '''') AS wDocName,
		ISNULL(doc.wDocExt, '''') AS wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,ISNULL(doc.wUpdBy, 0) wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = ISNULL(s.wCName, '''')
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @wRefRID
    AND 
		doc.wCategory = @wCategory
    AND
		doc.wType = @wType
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @wSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET @offsetRow  ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	EXECUTE(@sSql) 


END
GO
