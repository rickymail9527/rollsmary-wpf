SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnGetAllFieldNameInTableV2]
(
    @pTableName       VARCHAR(100),
    @pTableAlias      VARCHAR(100),
    @pIncludeRowID    CHAR(1) = 'N',
    @pForJson         CHAR(1) = 'N',
    @pWithDataType    CHAR(1) = 'N',
    @pDeclareLocalVar CHAR(1) = 'N',
    @pForUpdate       CHAR(1) = 'N',
    @pForUpdateAlias  VARCHAR(100)
)
RETURNS VARCHAR(8000)
/*
	example :
	DECLARE @sFieldsString         varchar(max)
	SET @sFieldsString  =  SunTrip.[dbo].[fnGetAllFieldNameInTable]('Login', '', 'Y', 'Y', 'Y', 'N', 'N', '')
	SELECT @sFieldsString AS FieldsString

*/
AS
BEGIN
    DECLARE @rtn AS VARCHAR(8000);
    SET @rtn = ''

    SELECT @rtn += CASE WHEN ISNULL(@rtn, '') = '' THEN '' ELSE ', ' END + 
                   CASE WHEN ISNULL(@pTableAlias, '') = '' THEN '' ELSE @pTableAlias + '.' END + 
                   CASE WHEN @pDeclareLocalVar = 'Y' THEN '@' ELSE '' END + 
                   '[' + COLUMN_NAME + ']' +
                   CASE WHEN @pWithDataType = 'Y' THEN SPACE(1) + LOWER(DATA_TYPE) + 
                   CASE WHEN DATA_TYPE IN('decimal', 'numeric') THEN ISNULL('(' + CAST(NUMERIC_PRECISION AS VARCHAR(50)) + ', ' + CAST(NUMERIC_SCALE AS VARCHAR(50)) + ')', '')
				   											    ELSE CASE CHARACTER_MAXIMUM_LENGTH WHEN -1 THEN '(MAX)' ELSE ISNULL('(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(50)) + ')', '') END END
                                                                ELSE '' END + 
                   CASE WHEN @pForJson = 'Y' THEN ' ''$.' + COLUMN_NAME + '''' ELSE '' END + 
                   CASE WHEN @pForUpdate = 'Y' THEN ' = ' + @pForUpdateAlias + '.[' + COLUMN_NAME + ']' ELSE '' END
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = @pTableName
    AND TABLE_SCHEMA = 'dbo'
    AND COLUMN_NAME <> CASE WHEN @pIncludeRowID = 'Y' THEN '' ELSE 'RowID' END
    ORDER BY ORDINAL_POSITION ASC

    RETURN @rtn
END
GO
