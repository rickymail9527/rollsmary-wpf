SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	@pSizeType varchar(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
-- Sample Call:
-- EXEC Rollsmary.[spq].[GetDocumentByCategoryType] 0, 'CUSTOMER', NULL, 'O', 20, 1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();
-- For DBML

 --  SELECT 
 --  		doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
	--	doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, 
 --      wUpdByCName = s.wCName
 --  FROM 
 --  	RollsMary_Doc.dbo.eDocument doc
 --  LEFT JOIN
 --  	mUsr s ON doc.wUpdBy = s.RowID
	--where 1 = 0
 --   RETURN;


	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@pRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pCategory			VARCHAR(20) = '''+ CAST(ISNULL(@pCategory,0) AS VARCHAR(100)) + ''', ' + '
		@pType				VARCHAR(20) = '''+ CAST(ISNULL(@pType,0) AS VARCHAR(100)) + ''', ' + '
		@pStatus			VARCHAR(20) = ''A'', 
		@pGuid				VARCHAR(1) = '''',
		@pSizeType varchar(1) = '''+ ISNULL(@pSizeType, 'O') + '''; ' + '

	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM 
		' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.wCategory = @pCategory
	AND
		doc.wType = @pType
	AND
    	doc.wStatus = @pStatus
	AND 
		(doc.wSizeType = @pSizeType OR ISNULL(doc.wGuid,'''') = @pGuid)
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+ CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+ CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END
GO
