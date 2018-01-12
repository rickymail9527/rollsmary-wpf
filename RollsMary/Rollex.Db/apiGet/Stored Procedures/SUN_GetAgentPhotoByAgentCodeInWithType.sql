

CREATE PROCEDURE [apiGet].[SUN_GetAgentPhotoByAgentCodeInWithType]
(
	/*
		exec [apiGet].[SUN_GetAgentPhotoByAgentCodeInWithType] '1000010180', 'ID'
	*/
	@pAgentCodeIn		VARCHAR(14),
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

	/*
	--dbml
	Select cast(null as varbinary(max)) as wFileData
	return 
	*/

	SELECT @sDbName = db_name();

	SET @sSql = 'SELECT 
    	doc.wFileData
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    WHERE
    	doc.wRefRID = '''+CAST (ISNULL(@pAgentCodeIn,0) AS VARCHAR(100))+'''
    AND 
		doc.wType = '''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+'''
	AND
    	doc.wStatus = ''A''
    ORDER BY
    	doc.wUpdDt DESC OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	EXECUTE(@sSql)    
END