SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:          ACS
-- ALTER date: 
-- Description:     
-- =============================================
CREATE FUNCTION [fns].[ToString] 
(
     @p1 sql_variant
)
RETURNS nvarchar(max)
AS
BEGIN
     DECLARE @Result nvarchar(max)

     if @p1 is null
        set @result='null'
     
     else if SQL_VARIANT_PROPERTY(@p1, 'BaseType') = 'datetime'
		set @Result = convert(nvarchar, @p1, 120)
	 else
        set @result = cast(@p1 as nvarchar(max))


     RETURN @Result

END


GO
GRANT EXECUTE ON  [fns].[ToString] TO [acssupport]
GO
GRANT VIEW DEFINITION ON  [fns].[ToString] TO [acssupport]
GO
