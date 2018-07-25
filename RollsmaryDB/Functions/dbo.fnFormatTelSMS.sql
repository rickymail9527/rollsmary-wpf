SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnFormatTelSMS] (
	-- EXAMPLE: SELECT dbo.fnFormatTelSMS('+85293142598,+85366663300,+86134568745')
	@pTelSMS		AS VARCHAR(MAX)
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE
    	@sRtn		AS VARCHAR(MAX) = ''
	
    IF ISNULL(@pTelSMS, '') = '' RETURN '';
    IF REPLACE(REPLACE(@pTelSMS, '+', ''), ',', '') LIKE '%[^0-9]%' RETURN @pTelSMS;
    
    SET @pTelSMS = REPLACE(@pTelSMS, '-', '');
    
	SELECT
    	@sRtn = @sRtn +
        	CASE 
            	WHEN c.wDialCode IS NOT NULL THEN CONCAT('+', c.wDialCode, '-', SUBSTRING(item, 5, LEN(item) - 4))
            	WHEN c2.wDialCode IS NOT NULL THEN CONCAT('+', c2.wDialCode, '-', SUBSTRING(item, 4, LEN(item) - 3))
                ELSE item
            END + ','
	FROM
		dbo.fnSplit(@pTelSMS, ',') s
    LEFT JOIN
    	mCountry c ON CASE WHEN LEN(s.item) >= 4 THEN SUBSTRING(s.item, 2, 3) ELSE '' END = CAST(c.wDialCode AS VARCHAR(10))
    LEFT JOIN
    	mCountry c2 ON CASE WHEN LEN(s.item) >= 3 THEN SUBSTRING(s.item, 2, 2) ELSE '' END = CAST(c2.wDialCode AS VARCHAR(10))
    
    IF RIGHT(@sRtn, 1) = ',' BEGIN
    	SET @sRtn = LEFT(@sRtn, LEN(@sRtn) - 1);
    END
    
    RETURN @sRtn;
END


GO
