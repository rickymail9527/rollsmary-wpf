CREATE PROCEDURE [spq].[GetDocumentById]
(
	@pRowId BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE
		@sDbName AS 		VARCHAR(100),
		@sSql AS			NVARCHAR(MAX),
		@sWhere		AS		NVARCHAR(MAX) 	

	SELECT @sDbName = db_name();

	SET @sWhere = ' doc.RowID = '+ CAST(ISNULL(@pRowId,0) AS VARCHAR(100));
 
	SET @sSql = 'SELECT 
    	doc.*
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc WHERE '+ @sWhere;

	exec sp_executeSql @sSql
	/*
	SELECT  [RowID] AS RowID 
			,[wCompNo] AS wCompNo
		  ,[wCageCodeIn] AS wCageCodeIn
		  ,[wRefTable]	AS wRefTable
		  ,[wRefRID] AS wRefRID
		  ,[wFileDataStreamID] AS wFileDataStreamID
		  ,[wFileData] AS wFileData
		  ,[wDocName] AS wDocName
		  ,[wDocExt] AS wDocExt
		  ,[wType] AS wType
		  ,[wCategory] AS wCategory
		  ,[wDesc] AS wDesc
		  ,[wStatus] AS wStatus
		  ,[wUpdBy]	AS wUpdBy
		  ,[wUpdDt] AS wUpdDt
		  ,[wSysRemark] AS wSysRemark
		FROM [RollsMary_Doc].[dbo].[eDocument]
	*/
END
