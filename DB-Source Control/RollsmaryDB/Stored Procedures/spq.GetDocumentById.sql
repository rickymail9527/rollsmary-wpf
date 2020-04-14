SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentById]
(
	@pRowId BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;

	--DECLARE @sRtn TABLE (
	--   RowID			  BIGINT,
	--   wCompNo		  INT,
	--   wCageCodeIn	  VARCHAR(14),
	--   wRefTable		  VARCHAR(50),
	--   wRefRID		  BIGINT,
	--   wFileDataStreamID UNIQUEIDENTIFIER,
	--   wFileData		  VARBINARY(MAX),
	--   wDocName		  NVARCHAR(100),
	--   wDocExt		  VARCHAR(5),
	--   wType			  VARCHAR(20),
	--   wCategory		  VARCHAR(20),
	--   wDesc			  NVARCHAR(100),
	--   wStatus		  CHAR(1) NOT NULL,
	--   wUpdBy		  BIGINT,
	--   wUpdDt		  DATETIME2(7),
	--   wSysRemark		  NVARCHAR(200),
	--   wGuid			  VARCHAR(30),
	--   wSizeType		  CHAR(1) NOT NULL,
	--   wUpdByCName	  NVARCHAR(30)
 --   );

 --   SELECT * FROM @sRtn AS sr; RETURN;

	DECLARE
		@sDbName AS 		VARCHAR(100),
		@sSql AS			NVARCHAR(MAX),
		@sWhere		AS		NVARCHAR(MAX) 	

	SELECT @sDbName = db_name();

	--SET @sWhere = ' doc.RowID = '+ CAST(ISNULL(@pRowId,0) AS VARCHAR(100));

	SET @sSql = '
	DECLARE 
		@pRowId	BIGINT = ' + CAST(ISNULL(@pRowId,0) AS VARCHAR(100)) + '; ' + '

	SELECT 
    	doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc WHERE doc.RowID = @pRowId';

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
GO
