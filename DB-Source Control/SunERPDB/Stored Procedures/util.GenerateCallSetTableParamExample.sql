SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [util].[GenerateCallSetTableParamExample] 
(
/*
 GEN Call SET SP的Example(Json Format)
 2019-06-20
 exec  [util].[GenerateCallSetTableParamExample]  'AgentProfileOverdueMarkerSet'
*/
	@pTableName AS			VARCHAR(100)
)

AS
BEGIN
    DECLARE @rtn AS NVARCHAR(max) = '', @json NVARCHAR(max) = '' ;

    SELECT 
         @json = 
		   @json +             
         	CASE WHEN ISNULL(@json,'') = '' THEN '' ELSE ',' END  + char(10) +
          + '    "' +
            COLUMN_NAME + '": ' +
			CASE WHEN UPPER(COLUMN_NAME) = 'RECSTATUS' THEN + '"'  +'A'  + '"'
			 WHEN UPPER(COLUMN_NAME) = 'RowID' THEN +   +'0' 
			 WHEN UPPER(COLUMN_NAME) = 'AGENTCODEIN' THEN + '"'  +'1000010180'  + '"'
			  WHEN UPPER(COLUMN_NAME) = 'UpdBy' THEN +   +'0' 
			 WHEN UPPER(DATA_TYPE) = 'VARCHAR' AND  UPPER(LEFT(COLUMN_NAME,2)) = 'IS' AND CHARACTER_MAXIMUM_LENGTH = 1 THEN  '"'  +'Y'  + '"'
			 WHEN UPPER(DATA_TYPE) = 'DATETIME2' THEN '"' + convert(varchar(25), getdate(), 121) + '"'
			 WHEN UPPER(DATA_TYPE) IN('INT','NUMERIC','BIGINT') THEN '0' 
			 WHEN UPPER(DATA_TYPE) = 'VARCHAR' THEN '"'  + '"'
			ELSE '""' END      
    FROM   
      INFORMATION_SCHEMA.COLUMNS 
    WHERE   
      TABLE_NAME = @pTableName
    AND
      TABLE_SCHEMA = 'dbo'
    ORDER BY 
      ORDINAL_POSITION ASC; 

	SELECT @json = @json + ','+ char(10) + '   "RecordState":' + '"'  + 'I' + '"';
      

    SET @rtn = 'DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
DECLARE   @pErrCode INT = 0 ,
@pErrMsg NVARCHAR(200);'

	SELECT  @rtn = @rtn + '
EXEC  [spa].[Set' + @pTableName + ']' + ' ' + char(10) +
          'N' + '''' + 
		  '{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46"
	    }'''
		 +','+ + char(10) +
	     'N' +'''' + '{' +  @json +  '}' + '''' +
		 '
	,0' +','+ '''' +'Y'+ ''''+ ',@pErrCode OUTPUT, @pErrMsg OUTPUT'

	SELECT @rtn =  @rtn + char(10) +  'SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
SELECT * FROM dbo.'+ @pTableName +' WHERE UpdDT > @sNow'
        
		
 PRINT CAST(@rtn AS NTEXT);
END


GO
