SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetDocumentByCategoryType]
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
    --    LEFT JOIN mUsr s ON doc.wUpdBy = s.RowID
	SET @sSql = 'SELECT doc.*, ''''  AS wUpdByCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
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

 --   SELECT 
 --   	doc.*, 
 --     '' AS  wUpdByCName 
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --  -- LEFT JOIN
 --   	--mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pRefRID
 --   AND 
	--	doc.wCategory = @pCategory
	--AND
	--	doc.wType = @pType
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END



GO
