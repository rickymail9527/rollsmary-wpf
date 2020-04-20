SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[CreateRequestLog]

AS

DECLARE
	@sDbName		AS 		VARCHAR(100),
	@sTbName		AS 		VARCHAR(100),
	@sDropTbName	AS		VARCHAR(100),
    @sSql			AS		NVARCHAR(MAX),
	@sErrMsg		AS		NVARCHAR(MAX)
    
--SELECT @sDbName = db_name();
-- EXEC [Rollsmary].[spa].[CreateRequestLog]
SELECT @sDbName = 'WcfLog';
SET @sTbName = 'eRequestLog' + FORMAT(GETDATE(),'yyyyMMdd')
SET @sDropTbName = 'eRequestLog' + FORMAT(DATEADD(DAY,-8,GETDATE()),'yyyyMMdd')

BEGIN TRY
	SET NOCOUNT ON;

	IF OBJECT_ID ('[' + @sDbName + '].[dbo].[' + @sDropTbName + ']', N'U') IS NOT NULL 
	BEGIN
		SET @sSql = ''
		SET @sSql = 'DROP TABLE [' + @sDbName + '].[dbo].[' + @sDropTbName + ']'	
		
		IF	@sSql != ''
		BEGIN	
			--PRINT (@sSql)		 
			EXECUTE(@sSql)
		END	
	END

	-- 因為加左 column, 如果舊structure 已存在, 就rename, 下面再起過個新 table
	IF OBJECT_ID ('[' + @sDbName + '].[dbo].[' + @sTbName + ']', N'U') IS NOT NULL BEGIN
		IF NOT EXISTS(SELECT 1 FROM WcfLog.sys.columns WHERE Name = N'wDBName' AND Object_ID = Object_ID(N'WcfLog.dbo.' + @sTbName)) BEGIN
			DECLARE
				@vChangeFromName VARCHAR(100),
				@vChangeToName VARCHAR(100),
				@vChangeFromIdx VARCHAR(100),
				@vChangeToIdx VARCHAR(100);

			SET @vChangeFromName = '[dbo].' + @sTbName;
			SET @vChangeToName = @sTbName + '_Old';
			SET @vChangeFromIdx = 'PK_' + @sTbName;
			SET @vChangeToIdx = 'PK_' + @sTbName + '_Old';
			SET @sSql = N'USE ' + @sDbName + '; 
			EXEC sp_rename ''' + @vChangeFromName + ''', ''' + @vChangeToName + '''; 
			ALTER TABLE [WcfLog].[dbo].[' + @vChangeToName + '] DROP CONSTRAINT ' + @vChangeFromIdx + ';
			ALTER TABLE [WcfLog].[dbo].[' + @vChangeToName + '] ADD CONSTRAINT ' + @vChangeToIdx + ' PRIMARY KEY CLUSTERED (RowID);
			USE Rollsmary;';

			--PRINT (@sSql);
			EXECUTE(@sSql);
		END
	END

	IF OBJECT_ID ('[' + @sDbName + '].[dbo].[' + @sTbName + ']', N'U') IS NULL
	BEGIN
		SET @sSql = ''

		SET @sSql = 'CREATE TABLE [' + @sDbName + '].[dbo].[' + @sTbName + '](
			[RowID] [bigint] IDENTITY(1,1) NOT NULL,
			[wDBName] [varchar](50) NOT NULL DEFAULT '''',
			[wDate] [date] NOT NULL DEFAULT GETDATE(),
			[wCurDateTime] [datetime2](7) NOT NULL DEFAULT GETDATE(),
			[wIISName] [varchar](50) NOT NULL DEFAULT '''',
			[wThreadID] [int] NOT NULL DEFAULT -1,
			[wType] [varchar](10) NOT NULL DEFAULT '''',
			[wModuleName] [varchar](100) NOT NULL DEFAULT '''',
			[wOperateName] [varchar](100) NOT NULL DEFAULT '''',
			[wParams] [nvarchar](max) NOT NULL DEFAULT '''',
			[wDuration] [bigint] NOT NULL DEFAULT 0,
			[wDataLength] [bigint] NOT NULL DEFAULT 0,
			[wTimeSpent] [time](7) NOT NULL,
			[wTraceID] [varchar](50) NOT NULL DEFAULT '''',
			[wIP] [varchar](50) NOT NULL DEFAULT '''',
			[wClientRtDt] [DATETIME2]
		 CONSTRAINT [PK_' + @sTbName + '] PRIMARY KEY CLUSTERED 
		(
			[RowID] ASC
		))';
			 
		IF	@sSql != ''
		BEGIN	
			PRINT (@sSql)		 
			EXECUTE(@sSql)
		END
	END
	
	
	RETURN 0
     
End Try
Begin CATCH

	Set @sErrMsg =     '<ERR PROC: ' + error_procedure() +'>' + char(13) + char(10) 
				+ '<LINE:' + cast(error_line() as varchar(10)) + '>' + char(13) + char(10) 
				+ '<MSG:' + substring(error_message(), 0, 1500) + '>'

     RaisError(@sErrMsg, 10, 1) With NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch



GO
