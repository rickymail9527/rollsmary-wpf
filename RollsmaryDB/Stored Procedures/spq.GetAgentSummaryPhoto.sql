SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--USE RollsMary
CREATE PROCEDURE [spq].[GetAgentSummaryPhoto]
(
	@pRefRID			BIGINT,
	@pSizeType varchar(1) = 'O'
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();
    
	set @sSql = '
	DECLARE
		@pRefRID	BIGINT = ' + CAST(ISNULL(@pRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pSizeType	VARCHAR(1) = '''+ ISNULL(@pSizeType, 'O') + '''; ' + '
	
	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
	AND 
		doc.wCategory = ''AGENT'' 
	AND
		doc.wType IN (''ID'', ''PASSPORT'',''PHOTO'',''APPLICATION'', ''SIGNATURE'')
	AND
    	doc.wStatus = ''A''
	AND 
		(doc.wSizeType = @pSizeType OR ISNULL(doc.wGuid,'''') = '''')
    ORDER BY
    	doc.wUpdDt DESC'

	EXECUTE(@sSql) 

	    --doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		--doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType

 --   SELECT 
		--doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		--doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pRefRID
 --   AND 
	--	doc.wCategory = @pCategory
	--AND
	--	doc.wType = @pType
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END



GO
