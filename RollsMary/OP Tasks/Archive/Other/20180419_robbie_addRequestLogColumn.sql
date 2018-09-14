
DECLARE
	@sDbName		AS 		VARCHAR(100),
	@sTbName		AS 		VARCHAR(100),
    @sSql			AS		NVARCHAR(MAX)

SELECT @sDbName = 'WcfLog';
SET @sTbName = 'eRequestLog' + FORMAT(GETDATE(),'yyyyMMdd')

SET @sSQL = 'ALTER TABLE [' + @sDbName + '].[dbo].[' + @sTbName + '] ADD [wTraceID] [varchar](50) NOT NULL;' +  '
			 ALTER TABLE [' + @sDbName + '].[dbo].[' + @sTbName + '] ADD [wIP] [varchar](50) NOT NULL;'

IF	@sSql != ''
		BEGIN	
			EXECUTE(@sSql)
		END
		
			