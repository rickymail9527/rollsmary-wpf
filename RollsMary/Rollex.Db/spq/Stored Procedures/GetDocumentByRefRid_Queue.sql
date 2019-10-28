CREATE PROCEDURE [spq].[GetDocumentByRefRid_Queue]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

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
    ORDER BY
    	doc.wUpdDt DESC'

	EXECUTE(@sSql) 

	COMMIT;
 --   SELECT 
 --   	doc.*, 
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pRefRID
 --   AND 
	--	doc.wCategory = @pCategory
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
 
END
