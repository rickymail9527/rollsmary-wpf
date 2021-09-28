SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[UO_GetAgentPhotoByAgentCodeInWithType]
(
	/*
		exec [apiGet].[UO_GetAgentPhotoByAgentCodeInWithType] '1000010180', 'ID'
	*/
	@pAgentCodeIn		VARCHAR(14),
	@pType				VARCHAR(20),
	--@pSizeType CHAR(1) = 'O',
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
	--*/

	SELECT @sDbName = db_name();

	/*,
	doc.wGuid,
	doc.wSizeType*/

	SET @sSql = '
	DECLARE  @wRefRID VARCHAR(14) = '''+CAST (ISNULL(@pAgentCodeIn,0) AS VARCHAR(100))+''',
	         @wType VARCHAR(20) ='''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+''',
			 @wSizeType varchar(1) = ''O'',
			 @wStatus varchar(1) = ''A'',
			 @offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			 @pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			 @empty varchar(1) = '''';
	SELECT 
    	doc.wFileData
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    WHERE
    	doc.wRefRID = @wRefRID
    AND 
		doc.wType = @wType
    AND 
		(doc.wSizeType = @wSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
	AND
    	doc.wStatus = @wStatus
    ORDER BY
    	doc.wUpdDt DESC OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	EXECUTE(@sSql)    
END



GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentPhotoByAgentCodeInWithType] TO [ITUserSU]
GO
