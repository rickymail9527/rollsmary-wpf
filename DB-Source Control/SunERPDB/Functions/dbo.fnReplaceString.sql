SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnReplaceString]
(
/*
 2019-09-17 11:47:22  用於Replace字符  ***s***
*/
	@pString NVARCHAR(MAX),
	@pMatchExpression NVARCHAR(MAX),
	@pReplaceString NVARCHAR(MAX)
)

RETURNS NVARCHAR(MAX)
BEGIN
	DECLARE @Index INT;
	SET @pMatchExpression = '%'+@pMatchExpression+'%'

	-- Get starting point of pattern
	SET @Index = PATINDEX(@pMatchExpression, @pString);

	while @Index > 0
	begin
		--replace matching charactger at index
		SET @pString = STUFF(@pString, PATINDEX(@pMatchExpression, @pString), 1, @pReplaceString);
		SET @Index = PATINDEX(@pMatchExpression, @pString);
	end

	RETURN @pString;
END;
GO
