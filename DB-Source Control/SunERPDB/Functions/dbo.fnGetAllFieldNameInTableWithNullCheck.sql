SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAllFieldNameInTableWithNullCheck]
(
    @pTableName AS VARCHAR(100),
    @pTableAlias AS VARCHAR(100),
    @pForJson AS CHAR(1) = 'N',
    @pWithDataType AS CHAR(1) = 'N',
    @pDeclareLocalVar AS CHAR(1) = 'N',
    @pForUpdate AS CHAR(1) = 'N',
    @pForUpdateAlias AS VARCHAR(100),
	@pForUpdateTableAlias AS VARCHAR(100)
)
RETURNS VARCHAR(8000)
AS
BEGIN
    DECLARE @rtn AS VARCHAR(8000);
    SET @rtn = '';

    SELECT @rtn = @rtn + CASE
                             WHEN ISNULL(@rtn, '') = '' THEN
                                 ''
                             ELSE
                                 ', ' + CHAR(13)+CHAR(10)
                         END + CASE
                                   WHEN ISNULL(@pTableAlias, '') = '' THEN
                                       ''
                                   ELSE
                                       @pTableAlias + '.'
                               END + CASE
                                         WHEN @pDeclareLocalVar = 'Y' THEN
                                             '@'
                                         ELSE
                                             ''
                                     END + COLUMN_NAME + CASE
                                                             WHEN @pWithDataType = 'Y' THEN
                                                                 SPACE(1) + UPPER(DATA_TYPE) + CASE 
																									WHEN DATA_TYPE IN('decimal', 'numeric') THEN
																										ISNULL('(' + CAST(NUMERIC_PRECISION AS VARCHAR(50)) + ', ' + CAST(NUMERIC_SCALE AS VARCHAR(50)) + ')', '')
																									ELSE
																										CASE CHARACTER_MAXIMUM_LENGTH 
																											WHEN -1 THEN
																												'(MAX)'
																											ELSE
																												ISNULL('(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(50)) + ')', '')
																											END
																								END
                                                             ELSE
                                                                 ''
                                                         END + CASE
                                                                   WHEN @pForJson = 'Y' THEN
                                                                       ' ''$.' + COLUMN_NAME + ''''
                                                                   ELSE
                                                                       ''
                                                               END + CASE
                                                                         WHEN @pForUpdate = 'Y' THEN
                                                                             ' = ISNULL(' + @pForUpdateAlias + '.' + COLUMN_NAME + ', ' + @pForUpdateTableAlias + '.' + COLUMN_NAME + ')' 
                                                                         ELSE
                                                                             ''
                                                                     END
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = @pTableName
          AND TABLE_SCHEMA = 'dbo'
    ORDER BY ORDINAL_POSITION ASC;

    RETURN @rtn;
END;

GO
