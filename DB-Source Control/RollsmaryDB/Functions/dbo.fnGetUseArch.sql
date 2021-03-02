SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetUseArch] (
	--Y = Load Arch View
	--N = SKIP Arch View
	@pDateTime VARCHAR(20)
)
RETURNS varchar(1)
AS
BEGIN
	DECLARE	@sRtn varchar(1) = 'Y'
	DECLARE @sDateTime DATETIME2 

	--Check Input value
	IF (ISDATE(@pDateTime) = 1)
	BEGIN
		SET @sDateTime = @pDateTime
	END

	IF ISNULL(@sDateTime,'') != ''
	BEGIN
		SET @sRtn = CASE WHEN @sDateTime > '2015-01-01' THEN 'N' ELSE 'Y' END 
	END	
	
	RETURN @sRtn;
END
GO
GRANT EXECUTE ON  [dbo].[fnGetUseArch] TO [ITUserSU]
GO
