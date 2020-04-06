SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnStripCharacters] (
/*
  2019-09-17 11:47:54 用於剝離字符 ***s***
*/
@pString NVARCHAR(MAX),
@pMatchExpression VARCHAR(255))
RETURNS NVARCHAR(MAX)
AS
BEGIN
	SET @pMatchExpression = '%' + @pMatchExpression + '%'

	WHILE PATINDEX(@pMatchExpression, @pString) > 0
	SET @pString = STUFF(@pString, PATINDEX(@pMatchExpression, @pString), 1, '')

	RETURN @pString

END

GO
