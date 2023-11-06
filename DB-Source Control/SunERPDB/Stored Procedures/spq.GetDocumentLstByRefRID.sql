SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetDocumentLstByRefRID]
(
/*

		Remark: 
		exec [spq].[GetDocumentLstByRefRID]
		    N'<DataSet> <Record RefRID = "1000010053"/><Record RefRID = "1000048718"/><Record RefRID = "1000049608"/></DataSet>','AGENT','ID', 'O', 20,1

*/

	@pXML				XML,
	@pCategory			VARCHAR(20),
	@pType				VARCHAR(20),
	@pSizeType          VARCHAR(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
	@sDocHandle			INT
 
	/*for demo  
	 DECLARE @sRtn AS TABLE(
		 RowID bigint, wCompNo int, wCageCodeIn varchar(14), wRefTable varchar(50), wRefRID bigint 
		, wFileDataStreamID UniqueIdentifier, wFileData varbinary 
		, wDocName nvarchar(200), wDocExt varchar(5), wType varchar(20), wCategory varchar(20),
		 wDesc nvarchar(200), wStatus char(1), wUpdBy bigint ,wUpdDt datetime2, wSysRemark nvarchar(400)		
	 )
	  SELECT * FROM @sRtn RETURN;	
	

	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, '' as wUpdByCName 
	FROM RollsMary_Doc.dbo.eDocument doc
	WHERE 1 = 0

	return;
	--*/
	/*DBML*/
	--SELECT doc.RowID,doc.CompNo,doc.CageCodeIn,doc.RefTable,doc.RefRID,doc.FileDataStreamID,doc.FileData,doc.DocName,
	--	doc.DocExt,doc.DocType,doc.Category,doc.DocDesc,doc.RecStatus,doc.UpdBy,doc.UpdDt,doc.SysRemark,doc.UUID,doc.SizeType, UpdByCName = s.wCName 
	--FROM SUNERP_Doc.dbo.Document doc
 --   LEFT JOIN
 --   	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
	--WHERE 1 = 0

	--RETURN
		/*DBML*/

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RefRID), 
	    *
	INTO
	    #sRefTable
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RefRID BIGINT)


	SELECT @sDbName = DB_NAME();
    
	SET @sSql = '
	DECLARE @wCategory VARCHAR(20) = '''+ CAST (ISNULL(@pCategory,0) AS VARCHAR(100))+''',
	        @wType     VARCHAR(20) = '''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+''',
			@wSizeType VARCHAR(1) = ''' + @pSizeType + ''',
			@offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			@pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			@wStatus varchar(1) = ''A'',
			@empty varchar(1) = '''';

	SELECT doc.RowID,doc.CompNo,doc.CageCodeIn,doc.RefTable,doc.RefRID,doc.FileDataStreamID,doc.FileData,doc.DocName,
		doc.DocExt,doc.DocType,doc.Category,doc.DocDesc,doc.RecStatus,doc.UpdBy,doc.UpdDt,doc.SysRemark,doc.UUID,doc.SizeType, UpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.Document doc
	INNER JOIN
		#sRefTable AS data ON data.RefRID = doc.RefRID
    LEFT JOIN
    	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
    WHERE
		doc.Category = @wCategory AND
		doc.DocType = @wType
	AND
    	doc.RecStatus = @wStatus
	AND 
		(doc.SizeType = @wSizeType OR doc.UUID= @empty OR doc.UUID is null )
    ORDER BY
    	doc.UpdDt DESC
	OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 


	--SELECT @sSql AS '@sSql_s';

	EXECUTE(@sSql) 

	IF OBJECT_ID('tempdb..#sRefTable') IS NOT NULL
		DROP TABLE #sRefTable

END





GO
