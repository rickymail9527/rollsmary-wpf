SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetImageByKey] ( 
	/*
		SunFinance Apps API
		14.3 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
		
		exec [apiGet].[Finance_GetImageByKey] '100000021696'
		exec [apiGet].[Finance_GetImageByKey] '10000000010373'
	*/
	@pImageKey	BIGINT
)
AS
BEGIN

	SELECT ed.wRefRID, 
			ed.wFileData,
			ed.wDocExt
	FROM RollsMary_Doc.dbo.eDocument ed 
	WHERE ed.RowID = @pImageKey

END


GO
