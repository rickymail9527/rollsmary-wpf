SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetDocumentByCategoryType]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	@pSizeType VARCHAR(1) = 'O',
    @pPageSize			INT = 10,
    @pPageNum			INT = 1
)
-- Sample Call:
-- EXEC [spq].[GetDocumentByCategoryType] 39000000010687, 'CUSTOMER', 'ID', 20, 1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sRefRID			BIGINT = @pRefRID,
	@sCategory			VARCHAR(20) = @pCategory,
	@sType				VARCHAR(20) = @pType,
	@sSizeType varchar(1) = @pSizeType,
    @sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = DB_NAME();
-- For DBML

 --  SELECT doc.RowID,doc.CompNo as wCompNo,doc.CageCodeIn as wCageCodeIn,doc.RefTable as wRefTable,doc.RefRID as wRefRID,doc.FileDataStreamID as wFileDataStreamID,doc.FileData as wFileData,doc.DocName as wDocName,
	--	doc.DocExt as wDocExt,doc.DocType as wType,doc.Category as wCategory,doc.DocDesc as wDesc,doc.RecStatus as wStatus,doc.UpdBy as wUpdBy,doc.UpdDT as wUpdDt,doc.SysRemark as wSysRemark,doc.UUID as wGuid,doc.SizeType as wSizeType, wUpdByCName = s.wCName 
 --  FROM 
 --  	SUNERP_Doc.dbo.Document doc
 --  LEFT JOIN
 --  	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
	--where 1 = 0
 --   RETURN;



	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@sRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pCategory			VARCHAR(20) = '''+ CAST(ISNULL(@sCategory,0) AS VARCHAR(100)) + ''', ' + '
		@pType				VARCHAR(20) = '''+ CAST(ISNULL(@sType,0) AS VARCHAR(100)) + ''', ' + '
		@pSizeType varchar(1) = '''+ ISNULL(@sSizeType, 'O') + ''',
		@offsetRow int = '+CAST (ISNULL(@sPageSize,10) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@sPageNum,0) AS VARCHAR(100))+' - 1),
		@pageSize int =  '+CAST (ISNULL(@sPageSize,10) AS VARCHAR(100))+',
		@wStatus varchar(1) = ''A'',
		@empty varchar(1) = '''';

	; With rtn AS (	
   SELECT doc.RowID,
		  doc.CompNo as wCompNo,
		  doc.CageCodeIn as wCageCodeIn,
		  doc.RefTable as wRefTable,
		  doc.RefRID as wRefRID,
		  doc.FileDataStreamID as wFileDataStreamID,
		  doc.FileData as wFileData,
		  doc.DocName as wDocName,
		  doc.DocExt as wDocExt,
		  doc.DocType as wType,
		  doc.Category as wCategory,
		  doc.DocDesc as wDesc,
		  doc.RecStatus as wStatus,
		  doc.UpdBy as wUpdBy,
		  doc.UpdDT as wUpdDt,
		  doc.SysRemark as wSysRemark,
		  doc.UUID as wGuid,
		  doc.SizeType as wSizeType, 
		  wUpdByCName = s.wCName  
	FROM 
		' + @sDbName + '_Doc.dbo.Document doc
    LEFT JOIN
    	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
    WHERE
    	doc.RefRID = @pRefRID
    AND 
		doc.Category = @pCategory
	AND
		doc.DocType = @pType
	AND
    	doc.RecStatus = @wStatus
	AND 
		(doc.SizeType = @pSizeType OR doc.UUID is null OR doc.UUID = @empty)
	AND 
		((@pSizeType = ''M'' AND doc.DocExt <> ''pdf'') OR (ISNULL(@pSizeType,''O'') <> ''M''))
	), rtnCnt AS (
		SELECT COUNT(*) AS RecordCount FROM rtn
	)
	SELECT RowID,
		   wCompNo,
		   wCageCodeIn,
		   wRefTable,
		   wRefRID,
		   wFileDataStreamID,
		   wFileData,
		   wDocName,
		   wDocExt,
		   wType,
		   wCategory,
		   wDesc,
		   wStatus,
		   wUpdBy,
		   wUpdDt,
		   wSysRemark,
		   wGuid,
		   wSizeType, 
		   wUpdByCName,
		   rtnCnt.RecordCount
	FROM rtn, rtnCnt
    ORDER BY wUpdDT DESC
	OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	-- PRINT (@sSql)
	EXECUTE(@sSql) 
END



GO
