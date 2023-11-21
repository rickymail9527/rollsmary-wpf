CREATE FUNCTION [dbo].[fnGetAmountFromString]
(
	 @string VARCHAR(200)
)
RETURNS  NUMERIC(18,4)
AS
BEGIN
	IF ISNULL(@string,'') = ''
	BEGIN
		RETURN 0
	END

	RETURN (SELECT SUM(CAST(item AS NUMERIC(18,4))) FROM dbo.fnSplit(ISNULL(REPLACE(@string,',',''),0),'+'));

END