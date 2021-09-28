SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByRefRid]
(
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pSizeType varchar(1) = 'O'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	/*
	SELECT doc.RowID,doc.CompNo,doc.CageCodeIn,doc.RefTable,doc.RefRID,doc.FileDataStreamID,doc.FileData,doc.DocName,
		doc.DocExt,doc.DocType,doc.Category,doc.DocDesc,doc.RecStatus,doc.UpdBy,doc.UpdDt,doc.SysRemark,doc.UUID,doc.SizeType, UpdByCName = s.wCName 
	FROM SUNERP_Doc.dbo.Document doc
    LEFT JOIN
    	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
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
		@empty varchar(1) = '''',
		@wType1 varchar(20) = ''CC_DOC'',
		@wType2 varchar(20) = ''ASSET'',
		@wType3 varchar(20) = ''CONTRACT'',
		@wType4 varchar(20) = ''RECORD'';


	SELECT doc.RowID,doc.CompNo,doc.CageCodeIn,doc.RefTable,doc.RefRID,doc.FileDataStreamID,doc.FileData,doc.DocName,
		doc.DocExt,doc.DocType,doc.Category,doc.DocDesc,doc.RecStatus,doc.UpdBy,doc.UpdDt,doc.SysRemark,doc.UUID,doc.SizeType, UpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.Document doc
    LEFT JOIN
    	RollsMary.dbo.mUsr s ON doc.UpdBy = s.RowID
    WHERE
    	doc.RefRID = @pRefRID
	AND 
		doc.Category = @pCategory
	AND
    	doc.RecStatus = @wStatus 
	AND doc.DocType NOT IN (@wType1,@wType2,@wType3,@wType4)
	AND (doc.SizeType = @pSizeType OR doc.UUID = @empty OR doc.UUID is null)
    ORDER BY
    	doc.UpdDt DESC'

	EXECUTE(@sSql) 
END
GO
