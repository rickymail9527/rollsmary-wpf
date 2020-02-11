CREATE PROCEDURE [spq].[GetDocumentByRowID]
(
	@pAgentCodeIn		VARCHAR(14),
	@pRowID				bigint,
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

	SET @sSql = 'SELECT 
    	doc.*, 
        wUpdByCName = s.wCName
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = '''+CAST (ISNULL(@pAgentCodeIn,0) AS VARCHAR(100))+'''
    AND 
		doc.RowID = '+CAST (ISNULL(@pRowID,0) AS VARCHAR(100))+'
	AND
    	doc.wStatus = ''A''
    ORDER BY
    	doc.wUpdDt DESC OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	EXECUTE(@sSql)
    
 --   SELECT 
 --   	doc.*, 
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pAgentCodeIn
 --   AND 
	--	doc.RowID = @pRowID
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END