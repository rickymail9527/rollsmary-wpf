SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentLst]
(
/*
 EXEC [spq].[GetDocumentLst] 10,1,20
*/
	@pCompNo	INT,
	@pPageNum	INT = 1,
	@pPageSize	INT = 20

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
	@sWhere		AS		NVARCHAR(MAX),
	@sRowCount			INT

	SELECT @sDbName = db_name();

	    
	SET @sSql = '
	DECLARE
		@pSysRemark		VARCHAR(20) = '''+ CAST(ISNULL(@pCompNo,0) AS VARCHAR(100)) + '''; ' 

	SET @sWhere = ' WHERE doc.wType = ''RollingMonitor'' AND doc.wRefTable = ''eDocument'' AND doc.wStatus = ''A''';
	IF ISNULL(@pCompNo,0) <> 0
		SET @sWhere = @sWhere + ' AND doc.wSysRemark LIKE ''%''+ @pSysRemark + ''%''';

	--查找record Count
	SET @sSql = @sSql + 'SELECT @sRowCount = COUNT(1) FROM ' + @sDbName + '_Doc.dbo.eDocument doc ' + @sWhere;
	exec sp_executesql @sSql, N'@sRowCount AS INT OUTPUT',@sRowCount = @sRowCount OUTPUT

	SET @sSql = '
	DECLARE
		@sRowCount    INT = ' + CAST(ISNULL(@sRowCount,0) AS VARCHAR(100)) + ',' + '
		@pSysRemark		VARCHAR(20) = '''+ CAST(ISNULL(@pCompNo,0) AS VARCHAR(100)) + ''',
		@offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
		@pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+'; ' + '

	  SELECT 
    	doc.*,
		wCName = m.wCName, 
        wUpdByCName = s.wCName, @sRowCount  AS wCnt
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	dbo.mUsr s ON doc.wUpdBy = s.RowID
	LEFT JOIN
		dbo.mCompany m ON doc.wCompNo = m.wCompNo'+ @sWhere +'   
	ORDER BY
    	doc.wUpdDt DESC OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY'; 

	--PRINT(@sSql)
	exec sp_executeSql @sSql
	/*
	WITH cteData
	AS(
		SELECT 
			de.[RowID] AS RowID
		  ,de.[wCompNo] AS wCompNo
		  ,mc.wCName AS wCName
		  ,de.[wCageCodeIn] AS wCageCodeIn
		  ,de.[wRefTable]	AS wRefTable
		  ,de.[wRefRID] AS wRefRID
		  ,de.[wFileDataStreamID] AS wFileDataStreamID
		  ,de.[wFileData] AS wFileData
		  ,de.[wDocName] AS wDocName
		  ,de.[wDocExt] AS wDocExt
		  ,de.[wType] AS wType
		  ,de.[wCategory] AS wCategory
		  ,de.[wDesc] AS wDesc
		  ,de.[wStatus] AS wStatus
		  ,s.[wCName] AS wUpdByCName
		  ,de.[wUpdDt] AS wUpdDt
		  ,de.[wSysRemark] AS wSysRemark
		FROM [RollsMary_Doc].[dbo].[eDocument] de
		INNER JOIN dbo.mCompany mc
		ON	de.wCompNo = mc.wCompNo
		LEFT JOIN
    		mUsr s ON de.wUpdBy = s.RowID
		WHERE (ISNULL(@pCompNo,0) = 0 OR de.wSysRemark LIKE '%' + @pCompNo + '%') AND
			  (de.wRefTable = 'RollingMonitor' ) AND
			  (de.wType = 'RollingMonitor')
		),
	cteCnt AS
	(
		SELECT COUNT(*) AS wCnt FROM cteData
	)
	SELECT * FROM 
	cteData,cteCnt
	ORDER BY RowID
	OFFSET @pPageNum *@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
	*/
END
GO
