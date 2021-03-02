SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAddYearMth] (
	@sYearMth		AS VARCHAR(6),
    @sNumberToAdd	AS INT
)
RETURNS VARCHAR(6)
AS
BEGIN
	DECLARE 
    	@sTemp	DATETIME,
        @sRtn	VARCHAR(6)
    IF LEN(@sYearMth) = 6 BEGIN
	    SET @sTemp = DATEADD(MONTH, @sNumberToAdd, @sYearMth + '01');
	    SET @sRtn = LEFT(CONVERT(varchar(12), CONVERT(datetime,@sTemp,111),112),6)
    END
    
    RETURN @sRtn;
END
GO
GRANT EXECUTE ON  [dbo].[fnAddYearMth] TO [ITUserSU]
GO
