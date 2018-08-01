SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMRptLang]
(
	/*
		exec spq.GetMRptLang 'ENG',''
	*/
	@pLangCode  varchar(5)='',
	@pType varchar(30)
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON
	SELECT 
		wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize
	FROM 
		mRptLang with (nolock)
	where 
			(wLang  = @pLangCode or @pLangCode ='') 
		and 
			(wType ='GLOBAL' or wType =@pType)
END




GO
