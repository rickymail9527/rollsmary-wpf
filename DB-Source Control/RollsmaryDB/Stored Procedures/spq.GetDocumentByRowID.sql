SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByRowID]
(
	@pAgentCodeIn		VARCHAR(14),
	@pRowID				bigint,
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
--EXEC  [spq].[GetDocumentByRowID] '10',10003,20, 1
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();

	SET @sSql = '
	DECLARE @wRefRID VARCHAR(14)  =  '''+CAST (ISNULL(@pAgentCodeIn,0) AS VARCHAR(100))+''',
	        @RowID   BIGINT  =  '+CAST (ISNULL(@pRowID,0) AS VARCHAR(100))+',
			@offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			@pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			@wStatus varchar(1) = ''A'';

	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, 
        wUpdByCName = s.wCName
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID =  @wRefRID
    AND 
		doc.RowID = @RowID
	AND
    	doc.wStatus = @wStatus
    ORDER BY
    	doc.wUpdDt DESC OFFSET @offsetRow ROWS 
	FETCH NEXT @pageSize ROWS ONLY' 

	EXECUTE(@sSql)
    
 --   SELECT 
 --   	doc.*, 
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pAgentCodeIn
 --   AND 
	--	doc.RowID = @pRowID
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END


GO
