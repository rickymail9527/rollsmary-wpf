SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByRefRid_Queue]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pSizeType varchar(1) = 'O'
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	/*
	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM RollsMary_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
	WHERE 1 = 0

	RETURN
	--*/

	SELECT @sDbName = db_name();
    
	SET @sSql = '
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@pRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pCategory			VARCHAR(20) = '''+ CAST(ISNULL(@pCategory,0) AS VARCHAR(100)) + ''', ' + '
		@pSizeType VARCHAR(1) = '''+ ISNULL(@pSizeType, 'O') + ''',
		@wStatus varchar(1) = ''A'',
		@empty varchar(1) = '''';

	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID = @pRefRID
    AND 
		doc.wCategory = @pCategory
	AND
    	doc.wStatus = @wStatus
	AND (doc.wSizeType = @pSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
    ORDER BY
    	doc.wUpdDt DESC'

	EXECUTE(@sSql) 

	COMMIT;
 --   SELECT 
 --   	doc.*, 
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
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
 
END
GO
