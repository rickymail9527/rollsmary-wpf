SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetDocumentLstByRefRID]
(
/*
		#版面:  市場部->客人跟進及追踪-> 客戶旅程追踪右邊List
		Remark: 
		exec [spq].[GetDocumentLstByRefRID]
		    N'<DataSet> <Record wRefRID = "1000010053"/><Record wRefRID = "1000049467"/><Record wRefRID = "1000010209"/></DataSet>','AGENT','PHOTO',20,1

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
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wRefRID), 
	    *
	INTO
	    #sRefTable
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (wRefRID BIGINT)


	SELECT @sDbName = DB_NAME();
    
	SET @sSql = '
	DECLARE @wCategory VARCHAR(20) = '''+ CAST (ISNULL(@pCategory,0) AS VARCHAR(100))+''',
	        @wType     VARCHAR(20) = '''+CAST (ISNULL(@pType,0) AS VARCHAR(100))+''',
			@wSizeType VARCHAR(1) = ''' + @pSizeType + ''',
			@offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			@pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			@wStatus varchar(1) = ''A'',
			@empty varchar(1) = '''';
	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType,
		wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
	INNER JOIN
		#sRefTable AS data ON data.wRefRID = doc.wRefRID
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
		doc.wCategory = @wCategory AND
		doc.wType = @wType
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @wSizeType OR doc.wGuid= @empty OR doc.wGuid is null )
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 


	--SELECT @sSql AS '@sSql_s';

	EXECUTE(@sSql) 

	IF OBJECT_ID('tempdb..#sRefTable') IS NOT NULL
		DROP TABLE #sRefTable

END





GO
