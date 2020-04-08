SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_UrlEncode]
(
	@pUrl nvarchar(max)
)
RETURNS varchar(max)
AS
BEGIN
	DECLARE @dHexStr VARCHAR(MAX);

    --Use system function to convert input string to hex string
    SET @dHexStr = master.dbo.fn_varbintohexstr(CONVERT(VARBINARY(MAX), @pUrl));

    --Remove the starting '0x'
    SET @dHexStr = RIGHT(@dHexStr, LEN(@dHexStr) - 2);

    --Declare required variables
    DECLARE @dTmp		AS INT, 
			@dLen		AS INT,
			@dOutput	AS VARCHAR(MAX), 
			@dS			AS CHAR(4), 
			@dC			AS CHAR(1),
			@dLoByte	AS TINYINT, 
			@dHiByte	AS TINYINT;

    --Get length
    SET @dLen = LEN(@dHexStr) / 4;

    --Start with first character
    SET @dTmp = 0;

    --Prepare the output string
    SET @dOutput = '';

    WHILE @dTmp < @dLen
    BEGIN
        SET @dS = SUBSTRING(@dHexStr, @dTmp * 4 + 1, 4);
        IF RIGHT(@dS, 2) = '00'
        BEGIN
            --Try to convert 2 hex digits to char
            SET @dLoByte = ASCII(SUBSTRING(@dS, 2, 1)) - 48;
            IF @dLoByte > 10 SET @dLoByte = @dLoByte - 39; --0x61'a'-> 10

            SET @dHiByte = ASCII(SUBSTRING(@dS, 1, 1)) - 48;
            IF @dHiByte > 10 SET @dHiByte = @dHiByte - 39;

            SET @dC = CHAR(@dLoByte + @dHiByte * 16);

            --If it's a reserved character, don't encode
            IF @dC LIKE '[A-Za-z0-9()''*-._! ]'
                SET @dOutput = @dOutput + @dC;
            ELSE
                SET @dOutput = @dOutput + '%' + LEFT(@dS, 2);
            END
        ELSE

        SET @dOutput = @dOutput + '%u' + RIGHT(@dS, 2) + LEFT(@dS, 2);

        --Move to next hex 
        SET @dTmp = @dTmp + 1;
	END

	RETURN @dOutput;
END

GO
