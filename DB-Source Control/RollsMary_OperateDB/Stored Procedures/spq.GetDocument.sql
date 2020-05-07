SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetDocument]
(
	@pAgentCodeIn		VARCHAR(14),
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = DB_NAME();

	SET @sSql = 'SELECT 
    	doc.*, 
      '''' AS  wUpdByCName 
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
   
    WHERE
    	doc.wRefTable = ''mAgent''
    AND
    	doc.wType = ''DOC''
    AND
    	doc.wRefRID = '''+@pAgentCodeIn+'''
    AND
    	doc.wStatus = ''A''
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY'
	EXECUTE(@sSql)


 --   SELECT 
 --   	doc.RowID, doc.wCompNo, doc.wCageCodeIn, doc.wRefTable, doc.wRefRID, doc.wFileData, doc.wDocName, doc.wDocExt, doc.wType, doc.wCategory, doc.wDesc, doc.wStatus, doc.wUpdBy, doc.wUpdDt,
 --       '' AS wUpdByCName , doc.wSysRemark,doc.wFileDataStreamID
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefTable = 'mAgent'
 --   AND
 --   	doc.wType = 'DOC'
 --   AND
 --   	doc.wRefRID = @pAgentCodeIn
 --   AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END



GO
