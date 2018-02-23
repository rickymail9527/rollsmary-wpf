CREATE FUNCTION [dbo].[fnZeroThanOneElseValue] (
	@pValue		AS		NUMERIC(18, 4)
)
RETURNS NUMERIC(18, 4)
AS
BEGIN
	DECLARE @sRtn AS NUMERIC(18, 4)
	
    SELECT @sRtn = CASE WHEN isnull(@pValue,0) = 0 THEN 1 ELSE isnull(@pValue,0) END;
    
	RETURN @sRtn;
END