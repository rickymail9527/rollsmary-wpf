SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptLang]
	@pLang			VARCHAR (5),
	@pType			VARCHAR (30)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  [RowID],[wType],[wLang],[wFieldName],[wItemDesc],[wValue],[wFontName],[wFontSize]
	FROM dbo.mRptLang
	WHERE (ISNULL(@pLang,'') = '' OR wLang = @pLang) AND
		  (wType IN ('GLOBAL',@pType))
END
GO
