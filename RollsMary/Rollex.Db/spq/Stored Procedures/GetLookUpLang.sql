
CREATE PROCEDURE [spq].[GetLookUpLang]
(	
	-- spq.GetLookUpLang '', '', ''
	@pType				as varchar(15),
	@pCode				as varchar(30),
	@pLang				as varchar(10)
)
AS
BEGIN	
	SET @pType = ISNULL(@pType,'');
	SET @pCode = ISNULL(@pCode,'');
	SET @pLang = ISNULL(@pLang,'');
	SELECT 
		wType, wCode, wTitle, wLang		
	FROM 
		mLookUpLang with (nolock)
	WHERE 
		(@pType = wType OR @pType = '')
			  AND (@pCode = wCode OR @pCode = '')
			  AND (@pLang = wLang OR @pLang = '');
END