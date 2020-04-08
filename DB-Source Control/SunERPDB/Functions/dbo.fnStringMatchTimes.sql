SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnStringMatchTimes]
(
/*
 2019-09-17 11:47:38 用於Replace字符  ***s***
*/
	@pString NVARCHAR(MAX),
	@pMatchExpression NVARCHAR(MAX),
	@pMatchLenth INT 
)

RETURNS INT
BEGIN
	DECLARE @sIndex INT,
		  @sMatchTimes INT = 0;

	SET @pMatchExpression = '%'+@pMatchExpression+'%'

	-- Get starting point of pattern
	SET @sIndex = PATINDEX(@pMatchExpression, @pString);

	while @sIndex > 0
	BEGIN
		SELECT @sMatchTimes = @sMatchTimes + 1
		--replace matching charactger at index
		SET @pString = STUFF(@pString, PATINDEX(@pMatchExpression, @pString), @pMatchLenth, '');
		SET @sIndex = PATINDEX(@pMatchExpression, @pString);
	end

	RETURN @sMatchTimes;
END;
GO
