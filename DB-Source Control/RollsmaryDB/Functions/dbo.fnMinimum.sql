SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnMinimum] (
	@Param1 NUMERIC(22, 6), 
	@Param2 NUMERIC(22, 6) = 0
)
RETURNS NUMERIC(22, 6) 
AS
BEGIN
	DECLARE @rtn NUMERIC(22, 6)
	IF (@Param1 < @Param2)
		SET @rtn = @Param1
	ELSE
		SET @rtn = @Param2
        
    RETURN @rtn;
END


GO
