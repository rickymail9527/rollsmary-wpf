SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[UO_GetCodeDict]
(	

	@pType	VARCHAR(50),		-- Type
	@pLang	VARCHAR(10)			-- Lang
)
AS
BEGIN
	SET NOCOUNT ON

	Select wType ,wCode ,wLang , wTitle
	from mLookUpLang 
	where wType = @pType and wLang = @pLang
	
END

GO
