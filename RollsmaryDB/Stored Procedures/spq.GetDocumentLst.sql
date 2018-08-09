SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentLst]
(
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

	SET @sWhere = ' WHERE doc.wType = ''RollingMonitor'' AND doc.wRefTable = ''eDocument'' AND doc.wStatus = ''A''';
	IF ISNULL(@pCompNo,0) <> 0
		SET @sWhere = @sWhere + ' AND doc.wSysRemark LIKE ''%'+ CAST(ISNULL(@pCompNo,0) AS VARCHAR(100)) + '%''';

	--查找record Count
	SET @sSql = 'SELECT @sRowCount = COUNT(1) FROM ' + @sDbName + '_Doc.dbo.eDocument doc ' + @sWhere;
	exec sp_executesql @sSql, N'@sRowCount AS INT OUTPUT',@sRowCount = @sRowCount OUTPUT

	SET @sSql = 'SELECT 
    	doc.*,
		wCName = m.wCName, 
        wUpdByCName = s.wCName,'+ CAST(@sRowCount AS VARCHAR(20)) +' AS wCnt
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	dbo.mUsr s ON doc.wUpdBy = s.RowID
	LEFT JOIN
		dbo.mCompany m ON doc.wCompNo = m.wCompNo'+ @sWhere +'   
	ORDER BY
    	doc.wUpdDt DESC OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY'; 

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
