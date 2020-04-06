SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE  [apiGet].[SUN_GetCodeDict]
(	
	/*
		exec apiGet.SUN_GetCodeDict 'TT_CURRENCY', 'zh-TW'
	*/
	@pType	VARCHAR(50),		-- Type	
	@pLang	VARCHAR(10)			-- Lang
)
AS
BEGIN
	SET NOCOUNT ON

	Select 
		wType ,wCode ,wLang , wTitle
	from 
		dbo.mLookUpLang with (nolock)
	where 
			wType = @pType 
		and 
			wLang = @pLang
	
END


GO
