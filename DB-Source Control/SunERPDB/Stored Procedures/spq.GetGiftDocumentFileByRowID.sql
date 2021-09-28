SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftDocumentFileByRowID]
(
	@pRowID			BIGINT			-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	SELECT
		    FileData = doc.FileData
		  , [FileName] = doc.DocName
		  , FileExt = doc.DocExt	
	FROM SUNERP_Doc.dbo.Document doc
	WHERE doc.RowID = @pRowID
	AND doc.RecStatus = 'A'


END
GO
