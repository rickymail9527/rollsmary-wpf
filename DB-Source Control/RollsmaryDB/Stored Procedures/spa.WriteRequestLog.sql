SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteRequestLog]
	@pDBName		VARCHAR(50) = '',
	@pIISName		VARCHAR(50) = '',
	@pThreadID		INT,
	@pType			VARCHAR(10),
	@pModuleName	VARCHAR(100) = '',
	@pOperateName	VARCHAR(100) = '',
    @pParams		NVARCHAR(MAX)='', 
	@pDuration		BIGINT = 0,
	@pDataLength	BIGINT = 0,
	@pTimeSpent		TIME = '00:00:00',
	@pTraceID		VARCHAR(50) = '',
	@pIp			VARCHAR(50) = '',
	@pClientRtDt	DATETIME2 = '0001-01-01',
	@pTraceRemark   NVARCHAR(50) = ''

-- Example call:
-- EXEC [spa].[WriteRequestLog] 'TEST','TEST',1,'REQUEST','TEST','TEST','TEST', 0, 0, '00:00:00', 'TRACEID','IP', '2018-01-01 11:12:13.398764';
AS
Set Nocount On;

DECLARE
	@vNow		AS		DATETIME2,
	@sDbName	AS 		VARCHAR(100),
	@sTbName	AS 		VARCHAR(100),
    @sSql		AS		NVARCHAR(MAX),
	@sErrMsg	AS		NVARCHAR(MAX)
	    
SET @vNow = dbo.fnUTC8Now();
SET @sDbName = 'WcfLog';
SET @sTbName = 'eRequestLog' + FORMAT(GETDATE(),'yyyyMMdd');
SET @pParams = LTRIM(RTRIM(@pParams));

--IF CURRENT_USER IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') BEGIN
-- RETURN
--END
Begin TRY
	IF OBJECT_ID ('[' + @sDbName + '].[dbo].[' + @sTbName + ']', N'U') IS NULL
	BEGIN
		EXEC spa.CreateRequestLog
	END
	
	IF @pType = 'REQUEST' AND @pDuration = 0 BEGIN
		IF ISNULL(@pClientRtDt, '0001-01-01') != '0001-01-01' BEGIN
			SET @pDuration = DATEDIFF(millisecond, @pClientRtDt, @vNow);
		END
		ELSE BEGIN
			SET @pDuration = 0;
		END			
	END

    SET @sSql = 
    	'INSERT INTO ' + @sDbName + '.dbo.' + @sTbName + ' (wDBName, wDate, wCurDateTime, wIISName, wThreadID, wType, wModuleName, wOperateName, wParams, wDuration, wDataLength, wTimeSpent , wTraceID , wIP, wClientRtDt) 
    	VALUES (' + -- (wCurDateTime,wIISName,wThreadID,wType,wOperateName,wParams,wTimeSpent) 
			'''' + REPLACE(@pDBName, '''', '''''') + ''', ' +
			'GETDATE(), ' +
			'GETDATE(), ' +
        	'''' + @pIISName + ''', ' +
			CAST (ISNULL(@pThreadID,0) AS VARCHAR(100)) + ', ' +
			'''' + @pType + ''', ' +
			'''' + @pModuleName + ''', ' +	
			'''' + @pOperateName + ''', ' +			
			'N'+'''' + REPLACE(ISNULL(@pParams + char(13) + char(10),''),'''','''''') + ''', ' +
			CAST (ISNULL(@pDuration,0) AS VARCHAR(100)) + ', ' +
			CAST (ISNULL(@pDataLength,0) AS VARCHAR(100)) + ', ' +
            '''' + CAST (@pTimeSpent AS VARCHAR(100)) + ''', ' +
			'''' + REPLACE(ISNULL(@pTraceID, ''),'''','''''')  + ''', ' +
			'''' + REPLACE(ISNULL(@pIP, ''),'''','''''')  + ''', ' +
			'''' + FORMAT(@pClientRtDt, 'yyyy-MM-dd HH:mm:ss.ffffff')
            + ''')'

    EXECUTE(@sSql)

	/* QA Trace Log */
	BEGIN TRY
		IF (ISNULL(@pTraceID,'') !='' AND ISNULL(@pTraceRemark,'') != '' AND @pOperateName != 'SetQNData') BEGIN
			DECLARE @sSqlHdr AS NVARCHAR(MAX), @sRecordCount INT

			SET @sSqlHdr = N'SELECT @sRecCount = COUNT(*) FROM ' + @sDbName + '.dbo.eTraceRequest WHERE wTraceID='+ '''' + REPLACE(ISNULL(@pTraceID, ''),'''','''''')  + ''''
			EXEC sp_executesql @sSqlHdr, N'@sRecCount INT OUTPUT', @sRecordCount OUTPUT
			IF (@sRecordCount = 0) BEGIN						
				SET @sSqlHdr = 
    				'INSERT INTO ' + @sDbName + '.dbo.eTraceRequest (wTraceID , wIISName, wTraceRemark, wCrtDt) 
    				VALUES (' + 				
						'''' + REPLACE(ISNULL(@pTraceID, ''),'''','''''')  + ''', ' +
						'''' + @pIISName + ''', ' +
						'N''' + REPLACE(ISNULL(@pTraceRemark, ''),'''','''''')  + ''', ' +						
						'''' + FORMAT(@vNow, 'yyyy-MM-dd HH:mm:ss.ffffff')
						+ ''')'

				EXECUTE(@sSqlHdr)
			END

			SET @sSql = 
    			'INSERT INTO ' + @sDbName + '.dbo.eTraceRequestDtl (wDBName, wDate, wCurDateTime, wIISName, wThreadID, wType, wModuleName, wOperateName, wParams, wDuration, wDataLength, wTimeSpent , wTraceID , wIP, wClientRtDt) 
    			VALUES (' + 
					'''' + REPLACE(@pDBName, '''', '''''') + ''', ' +
					'GETDATE(), ' +
					'GETDATE(), ' +
        			'''' + @pIISName + ''', ' +
					CAST (ISNULL(@pThreadID,0) AS VARCHAR(100)) + ', ' +
					'''' + @pType + ''', ' +
					'''' + @pModuleName + ''', ' +	
					'''' + @pOperateName + ''', ' +			
					'N'+'''' + REPLACE(ISNULL(@pParams + char(13) + char(10),''),'''','''''') + ''', ' +
					CAST (ISNULL(@pDuration,0) AS VARCHAR(100)) + ', ' +
					CAST (ISNULL(@pDataLength,0) AS VARCHAR(100)) + ', ' +
					'''' + CAST (@pTimeSpent AS VARCHAR(100)) + ''', ' +
					'''' + REPLACE(ISNULL(@pTraceID, ''),'''','''''')  + ''', ' +
					'''' + REPLACE(ISNULL(@pIP, ''),'''','''''')  + ''', ' +
					'''' + FORMAT(@pClientRtDt, 'yyyy-MM-dd HH:mm:ss.ffffff')
					+ ''')'

			EXECUTE(@sSql)
			
		END	
	END TRY
	BEGIN CATCH
	END CATCH
	
	RETURN 0
     
End Try
Begin CATCH

	Set @sErrMsg =     '<ERR PROC: ' + error_procedure() +'>' + char(13) + char(10) 
				+ '<LINE:' + cast(error_line() as varchar(10)) + '>' + char(13) + char(10) 
				+ '<MSG:' + substring(error_message(), 0, 1500) + '>'

	PRINT @sErrMsg
	PRINT (@sSql)  

     RaisError(@sErrMsg, 10, 1) With NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch
GO
