SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAllFieldNameInTable_Json] 
(
/*2019-07-24 14:31:50 NUMERIC/DECIMAL--NUMERIC/DECIMAL(18,4)
 select  [dbo].[fnGetAllFieldNameInTable] ('AgentProfileExt','','Y','N','N','','N')
  select  [dbo].[fnGetAllFieldNameInTable_Json] ('PitTranRequest_Api','','N','N','N','','Y')
*/
	@pTableName AS			VARCHAR(100),
    @pTableAlias AS			VARCHAR(100),
    @pWithDataType AS 		CHAR(1) = 'N',
    @pDeclareLocalVar AS	CHAR(1) = 'N',
    @pForUpdate	AS			CHAR(1) = 'N',
    @pForUpdateAlias AS		VARCHAR(100),
	@pForJsonInsert AS		CHAR(1) = 'Y'
)
RETURNS VARCHAR(8000)
AS
BEGIN

--DECLARE
--	@pTableName AS			VARCHAR(100) = 'PitTranRequest_Api',
--    @pTableAlias AS			VARCHAR(100) = '',
--    @pWithDataType AS 		CHAR(1) = 'N',
--    @pDeclareLocalVar AS	CHAR(1) = 'N',
--    @pForUpdate	AS			CHAR(1) = 'N',
--    @pForUpdateAlias AS		VARCHAR(100) = '',
--	@pForJsonInsert AS		CHAR(1) = 'Y'

/*
EG:
DECLARE @sTable VARCHAR(50) = 'CreditStageSnapshot'

-- Temp Table
SELECT dbo.fnGetAllFieldNameInTable_Json(@sTable,'','Y','N','N','', 'N') 

-- Json Table
SELECT dbo.fnGetAllFieldNameInTable_Json(@sTable,'','N','N','N','', 'Y') 

-- Update
SELECT dbo.fnGetAllFieldNameInTable_Json(@sTable,'css','N','N','Y','tmp', 'N')


*/

    DECLARE @rtn AS VARCHAR(8000) 
    SET @rtn = ''

    SELECT 
         @rtn = 
            @rtn + 
         	CASE WHEN ISNULL(@rtn,'') = '' THEN '' ELSE ', ' END + 
         	CASE WHEN ISNULL(@pTableAlias,'') = '' 
            	THEN '' 
                ELSE @pTableAlias + '.' END + 
            CASE WHEN @pDeclareLocalVar = 'Y' THEN '@' ELSE '' END + 
            COLUMN_NAME + 
            CASE WHEN @pWithDataType = 'Y' 
				THEN space(1) + UPPER(DATA_TYPE) + 
				CASE WHEN UPPER(DATA_TYPE) = 'DATETIME2' THEN ISNULL('(' + CAST(DATETIME_PRECISION AS VARCHAR(50)) + ')','') 
				     WHEN UPPER(DATA_TYPE) IN('DECIMAL','NUMERIC') THEN ISNULL('(' + CONCAT(NUMERIC_PRECISION,',',NUMERIC_SCALE) + ')','') 
				ELSE ISNULL('(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(50)) + ')','') END
            	-- THEN CHAR(9) + UPPER(DATA_TYPE) + ISNULL('(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(50)) + ')','') 
                ELSE '' END + 
            CASE WHEN @pForUpdate = 'Y'
            	THEN ' = ' + @pForUpdateAlias + '.' + COLUMN_NAME
                ELSE ''
            END +
			CASE WHEN @pForJsonInsert = 'Y'
				THEN space(1) +  UPPER(DATA_TYPE) + 				
				CASE WHEN UPPER(DATA_TYPE) = 'DATETIME2' THEN ISNULL('(' + CAST(DATETIME_PRECISION AS VARCHAR(50)) + ')','') 
				     WHEN UPPER(DATA_TYPE) IN('DECIMAL','NUMERIC') THEN ISNULL('(' + CONCAT(NUMERIC_PRECISION,',',NUMERIC_SCALE) + ')','') 
				ELSE ISNULL('(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(50)) + ')','') END 
				+' ''$.' + COLUMN_NAME + ''''
				ELSE ''			 
            END
    FROM   
      INFORMATION_SCHEMA.COLUMNS 
    WHERE   
      TABLE_NAME = @pTableName
    AND
      TABLE_SCHEMA = 'dbo'
    ORDER BY 
      ORDINAL_POSITION ASC; 
      

    RETURN @rtn
END



GO
