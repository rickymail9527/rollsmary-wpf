SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByRefRid_MDD]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pSizeType varchar(1) = 'O',
	@pPageNum			int,
	@pPageSize			int,
	@pConditionXML		XML
)
AS
BEGIN
	SET NOCOUNT ON
	
	/*For DBML
		Declare @result table(
				RowID bigInt,
				wCompNo int,
				wCageCodeIn varchar(14),
				wRefTable varchar(50),
				wRefRID bigint,
				wFileDataStreamID uniqueidentifier,
				wFileData varbinary(MAX),
				wDocName nvarchar(100), 
				wDocExt varchar(5),
				wType varchar(20),
				wCategory varchar(20),
				wDesc nvarchar(100),
				wStatus char(1),
				wUpdBy bigint,
				wUpdDt datetime2,
				wSysRemark nvarchar(200),
				wUpdByCName nvarchar(30),
				wGuid varchar(30),
				wSizeType char(1),
				wRecordCount int			
			)
			select * from @result
			return; 	  
	--*/

	/***********************************Search Condition***********************************/
	SELECT * INTO #sCon FROM [dbo].[fnGetSearchCondition](@pConditionXML) AS fgsc;
	DECLARE
			@cType				VARCHAR(20),
			@cDesc				NVARCHAR(100),
			@cUpdDt				DATETIME2,
			@cUpdDtTo			DATETIME2,
			@cUpdByCName		NVARCHAR(30)

	DECLARE
			@cTypeCon				VARCHAR(20),
			@cDescCon				VARCHAR(20),
			@cUpdByCNameCon			VARCHAR(20),
			@cUpdDtCon				VARCHAR(20)

	SELECT @cType = CAST(sc.wValue AS VARCHAR(20)), @cTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wType';
	SELECT @cDesc = CAST(sc.wValue AS NVARCHAR(100)), @cDescCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wDesc';
	SELECT @cUpdByCName = CAST(sc.wValue AS NVARCHAR(30)), @cUpdByCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wUpdByCName';		
	SELECT @cUpdDt = CAST(sc.wValue AS DATETIME2), @cUpdDtTo = CAST(sc.wValue_TO AS DATETIME2), @cUpdDtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wUpdDt';
		
	----------------------------------------------------------------------------------------------------------------------------------------------------

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
	@sFilter AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();

	SET @sFilter = CASE WHEN (@cType IS NULL) THEN '' ELSE CASE WHEN (@cType = 'OTHER') 
					THEN ' AND doc.wType NOT IN (''APPLICATION'',''ID'',''PASSPORT'',''PHOTO'',''ID'',''PHOTO'',''WeChat'',''SIGNATURE'',''RECORD'')' 
					ELSE  (' AND doc.wType = ''' + @cType + '''') END END
	SET @sFilter += CASE WHEN (@cDesc IS NULL) THEN '' ELSE CASE WHEN (@cDescCon = 'EQUAL') THEN (' AND doc.wDesc = ''' + @cDesc + '''') ELSE  (' AND doc.wDesc LIKE ''' + '%' +@cDesc + '%''') END END
	SET @sFilter += CASE WHEN (@cUpdDt IS NULL) THEN '' ELSE (' AND doc.wUpdDt > ''' + CAST(@cUpdDt AS VARCHAR(100)) + '''') END
	SET @sFilter += CASE WHEN (@cUpdDtTo IS NULL) THEN '' ELSE (' AND doc.wUpdDt <= ''' + CAST(@cUpdDtTo AS VARCHAR(100)) + '''') END
	SET @sFilter += CASE WHEN (@cUpdByCName IS NULL) THEN '' ELSE CASE WHEN (@cUpdByCNameCon = 'EQUAL') THEN (' AND s.wCName = ''' + @cUpdByCName + '''') ELSE  (' AND s.wCName LIKE ''' + '%' +@cUpdByCName + '%''') END END 

	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@pRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pCategory			VARCHAR(20) = '''+ CAST(ISNULL(@pCategory,0) AS VARCHAR(100)) + ''', ' + '
		@pSizeType VARCHAR(1) = '''+ ISNULL(@pSizeType, 'O') + '''; ' + '

	;WITH cteDoc AS (SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.wCategory = @pCategory
	AND doc.wStatus = ''A''
	AND doc.wType NOT IN (''CC_DOC'',''ASSET'',''CONTRACT'',''RECORD'')
	AND (doc.wSizeType = @pSizeType OR ISNULL(doc.wGuid,'''') = '''')'
	+ @sFilter + '
	),cteCnt
		AS (
		    SELECT count(cd.RowId) AS wRecordCount 
		    FROM cteDoc cd			
		)
	Select doc.*, cc.wRecordCount
	FROM cteDoc doc
		,cteCnt cc
    ORDER BY
    	doc.wUpdDt DESC OFFSET ' + CAST(@pPageSize AS VARCHAR(100)) + ' * (' + CAST(@pPageNum AS VARCHAR(100))  + ' - 1) ROWS

		FETCH NEXT ' + CAST(@pPageSize AS VARCHAR(100))  + ' ROWS ONLY'

	EXECUTE(@sSql) 
END
GO
