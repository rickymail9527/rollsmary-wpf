SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByRowAndRefIDs]
(
	@pRefRID			BIGINT,
	@pRowID				BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sRefRID			VARCHAR(30) = CAST(@pRefRID AS VARCHAR(30)),
	@sRowID			VARCHAR(30) = CAST(@pRowID AS VARCHAR(30))

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();


	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + @sRefRID + ',
		@pRowID			BIGINT = ' + @sRowID + '

	SELECT doc.wDocName, doc.wDocExt, doc.wFileData
	FROM 
		' + @sDbName + '_Doc.dbo.eDocument doc
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.RowID = @pRowID
	AND
    	doc.wStatus = ''A'''

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END

GO
