SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_JsonEscape]
(
	@pValue nvarchar(max) 
)
RETURNS nvarchar(max)
AS 
BEGIN 
	IF (@pValue IS NULL) RETURN 'null';
	IF (TRY_PARSE( @pValue AS float) IS NOT NULL and
		case when @pValue like '0%' then 1 else 0 end = 0 AND
		case when @pValue like '[+]%' then 1 else 0 end = 0) RETURN @pValue;

	SET @pValue=REPLACE(@pValue,'\','\\');
	SET @pValue=REPLACE(@pValue,'"','\"');

	RETURN '"'+@pValue+'"';
END

GO
