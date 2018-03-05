CREATE PROCEDURE [apiGet].[GetDocumentByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();

	--SELECT TOP 10 Doc.* , wUpdByCName = mu.wCName FROM RollsMary_Doc.dbo.eDocument Doc
	--INNER JOIN RollsMary.dbo.mUsr mu
	--ON doc.wUpdBy = mu.RowID
	    
	SET @sSql = 'SELECT doc.*, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = '+ CAST (ISNULL(@pRefRID,0) AS VARCHAR(100))
   +' AND 
		doc.wCategory = '''+ CAST (ISNULL(@pCategory,0) AS VARCHAR(100))
	+''' AND
		doc.wType = '''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+'''
	AND
    	doc.wStatus = ''A''
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	EXECUTE(@sSql) 


END