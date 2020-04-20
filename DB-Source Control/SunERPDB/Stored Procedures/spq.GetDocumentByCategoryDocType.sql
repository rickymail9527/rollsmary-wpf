SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocumentByCategoryDocType]
(

/*
	exec [spq].[GetDocumentByCategoryDocType] 99000000010003, 'TELEBET_REQ_ACCOUNT', '','', 20, 1
*/
	@pRefRID			BIGINT,
	@pCategory			VARCHAR(20),
	@pDocType			VARCHAR(20),
	@pSizeType			VARCHAR(1) = 'O',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

    SELECT 
    	doc.*, 
      '' AS  wUpdByCName 
    FROM 
    	SUNERP_Doc.dbo.Document doc
   -- LEFT JOIN
    	--mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.RefRID = @pRefRID
    AND 
		doc.Category = @pCategory
	AND
		(ISNULL(@pDocType,'') = '' OR  doc.DocType = @pDocType )
	AND (ISNULL(@pSizeType,'') = '' OR doc.SizeType = @pSizeType)
	AND
    	doc.RecStatus = 'A'
    ORDER BY
    	doc.UpdDT DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
