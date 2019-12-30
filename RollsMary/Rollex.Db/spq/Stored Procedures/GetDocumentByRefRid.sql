CREATE PROCEDURE [spq].[GetDocumentByRefRid]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();

	SET @sSql = 'SELECT doc.*, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = '+ CAST (ISNULL(@pRefRID,0) AS VARCHAR(100))
   +' AND 
		doc.wCategory = '''+ CAST (ISNULL(@pCategory,0) AS VARCHAR(100))+'''
	AND
    	doc.wStatus = ''A''
	AND doc.wType NOT IN (''CC_DOC'',''ASSET'',''CONTRACT'',''RECORD'')
    ORDER BY
    	doc.wUpdDt DESC'

	EXECUTE(@sSql) 
END
