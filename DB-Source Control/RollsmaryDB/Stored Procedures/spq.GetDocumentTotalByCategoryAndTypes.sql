SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentTotalByCategoryAndTypes]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(500),
	@pSizeType CHAR(1) = 'O'
)
-- Sample Call:
-- EXEC [spq].[GetDocumentByCategoryType] 39000000010687, 'CUSTOMER', 'ID', 20, 1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sRefRID			VARCHAR(30) = CAST(@pRefRID AS VARCHAR(30)),
	@sCategory			VARCHAR(20) = ISNULL(@pCategory, ''),
	@sType				VARCHAR(500) = ISNULL(@pType, ''),
	@sSizeType CHAR(1) = ISNULL(@pSizeType, 'O')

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
		@pRefRID			BIGINT = ' + @sRefRID + ', ' + '
		@pCategory			VARCHAR(20) = '''+ @sCategory + ''', ' + '
		@pTypes				VARCHAR(500) = '''+ @sType + ''', ' + '
		@pSizeType char(1) = '''+ @sSizeType + ''',
		@wStatus char(1) = ''A'',
		@empty char(1) = '''';

	DECLARE @selectedTypes TABLE(
		type VARCHAR(30)
	)
	IF @pTypes <> ''''
	BEGIN
	INSERT INTO
		@selectedTypes
	SELECT item FROM dbo.fnSplit(@pTypes,''|'') WHERE item <> ''''
	END

	SELECT COUNT(1) AS Total
	FROM 
		' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.wCategory = @pCategory
	AND
		(@pTypes = '''' OR doc.wType IN (SELECT type FROM @selectedTypes))
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @pSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
	AND 
		((@pSizeType = ''M'' AND doc.wDocExt <> ''pdf'') OR (@pSizeType <> ''M''))' 

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END

GO
