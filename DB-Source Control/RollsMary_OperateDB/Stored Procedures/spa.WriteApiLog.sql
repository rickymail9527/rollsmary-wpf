SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteApiLog]
	/*Example
	EXEC [spa].[WriteApiLog]
		@pCompNo = 10,
		@pApiName = 'sms',
		@pQueryStr = 'http://202.175.81.208:28083/ssms/send',
		@pPostData = 'type=1&returnMode=1&username=test&password=test66&FromSQL=1&company=3&number=%2b852-93142598&content=%e6%b8%ac%e8%a9%a6123&roomId=102',
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = '',
		@pFailCnt = 0,
		@pReferRID = 10000000000,
		@pStatus = 'O',
		@pActionDt = NULL,
		@pType = '',
		@pRtnCode = 0,
		@pErrMsg = ''
		--@pRtnCode = @pRtnCode OUTPUT,
		--@pErrMsg = @pErrMsg OUTPUT
		----------
		select top 100 * from Rollex_Sync.dbo.eApiLog order by wCurDateTime desc
		exec spa.WriteApiLog 10, 'test',N'測試1',N'測試2','O', N'Rollex',N'測試3',0,0,'O',null,'', 0, ''

		2020-06-19 OP#38774,營運SMS - 客上2倍SMS報數
    */
	@pCompNo		INT,
   	@pApiName 		VARCHAR(50), 
    @pQueryStr 		NVARCHAR(MAX), 
    @pPostData 		NVARCHAR(MAX), 
    @pTranType 		VARCHAR(1), 
    @pSrc 			VARCHAR(10), 
    @pResponse 		NVARCHAR(MAX), 
    @pFailCnt 		INT, 
    @pReferRID 		BIGINT, 
    @pStatus 		VARCHAR(1),
    @pActionDt		DATETIME2 = NULL,
    @pType			VARCHAR(10) = '',
    @pRtnCode int = 0 output,
    @pErrMsg nvarchar(2000) = '' Output
AS
BEGIN
	SET NOCOUNT ON;
	-- Add this at 2015/02/18 Marco, this API call from CRM, 1個月 2百幾萬次call, 所以唔 keep log
	IF (@pApiName = 'Latest3MonthsRolling') BEGIN
		SET @pRtnCode = 0; 
		GOTO ExitWrite
	END
	IF @pApiName = 'TelebetExtNo' BEGIN
		DECLARE @sHostName NVARCHAR(50)
		SELECT @sHostName = RTRIM(hostname) FROM sys.sysprocesses WHERE spid = @@SPID
		
		SET @pResponse = CONCAT(@sHostName, @pResponse)
	END

	DECLARE
		@sDbName AS 		VARCHAR(100),
	    @sSql AS			NVARCHAR(MAX),
    	@sTableName AS		VARCHAR(100) = 'eApiLog',
        @sActionDtStr AS	VARCHAR(100),
		@sQueryType AS VARCHAR(20),
		@sPriority AS INT = 5

	--RollsMary.Queue https://redmine.acsdev.net/issues/11784
	IF @pApiName = 'sms'
		SET @sQueryType = 'SMS_UO'
	ELSE IF @pApiName = 'sms_internal'
		SET @sQueryType = 'SMS_INTERNAL'
	ELSE IF @pApiName = 'sms_sunpeople'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	--ELSE IF @pSrc = 'CRM'
	ELSE IF @pApiName LIKE 'CRM_API_%'
		SET @sQueryType = 'CRM'
	ELSE IF @pSrc LIKE 'UOApps%' OR @pApiName LIKE 'UOApp%'
		SET @sQueryType = 'UOAPP'
	ELSE IF @pSrc LIKE 'BTM%'
		SET @sQueryType = 'BTM'
	ELSE IF @pSrc = 'DBJOB'	-- Cancel CRM2011 Old API 20160323
		SET @sQueryType = 'APILOG_DBJOB'
	ELSE IF @pApiName LIKE 'CALI_API_%'
		SET @sQueryType = 'CALI_API'
	ELSE IF @pApiName = 'qCustomerPhoto'
		SET @sQueryType = 'CALI_API'
	ELSE IF @pApiName LIKE 'SMART_API_%'
		SET @sQueryType = 'SMARTAPI'
	ELSE IF @pApiName LIKE 'CENTROID%'
		SET @sQueryType = 'CENTROID'
	ELSE IF @pSrc = 'SunCity'
		SET @sQueryType = 'SUNCITY'
	ELSE IF @pApiName = 'sms_TelbRequest'
		SET @sQueryType = 'TELEBET'
	ELSE IF @pApiName LIKE 'RollsMary_to_OP%'
		SET @sQueryType='RollsMary_to_OP'
	ELSE IF @pApiName LIKE 'OP_to_RollsMary%'
		SET @sQueryType='OP_to_RollsMary'
	ELSE IF @pApiName = 'SyncOperateSettle'
		SET @sQueryType = 'SYNCOPSETTLE'
	ELSE IF @pApiName = 'OperateTableHisSMSToOpsMan'
		SET @sQueryType = 'SMS_OPSMAN'
	ELSE IF @pApiName IN ('OpsTotalWinLossRollingToOpsMan','OperateCustWinDoubleSMSToOpsMan')
		SET @sQueryType = 'SMS_SUNPEOPLE' 
	ELSE
		SET @sQueryType = 'OTHER'
    
    SELECT @sDbName = DB_NAME();
	SET @pCompNo = (CASE WHEN @pCompNo = -1 THEN 95 ELSE @pCompNo END)

        IF @pActionDt IS NULL BEGIN
        	SET @sActionDtStr = 'NULL';
        END
        ELSE
        	SET @sActionDtStr =  '''' + CONVERT(VARCHAR(100), @pActionDt, 121) + '''';

	IF (@pTranType = 'I' OR @pStatus = 'C') BEGIN
    	SELECT @sTableName = 'eApiLogDone' + CASE WHEN @pSrc = 'V' THEN 'VLine' ELSE '' END;

    	SET @sSql = 
   			'INSERT INTO ' + @sDbName + '_Sync.dbo.' + @sTableName + ' (wApiName, wCurDateTime, wFailCnt, wPostData, wQueryStr, wReferRID, wResponse, wSrc, wStatus, wTranType, wType, wActionDt,wQueueType,wPriority, wUpdDt) 
	   		VALUES (' + 
   	    	    'N''' + REPLACE(ISNULL(@pApiName,''), '''', '''''') + ''', ' +
       	    	'SYSDATETIME(), ' + 
	           	CAST (ISNULL(@pFailCnt,0) AS VARCHAR(100)) + ', ' +
    	        'N''' + REPLACE(ISNULL(@pPostData,''),'''','''''') + ''', ' + 
        	    'N''' + REPLACE(ISNULL(@pQueryStr,''),'''','''''') + ''', ' + 
            	CAST (ISNULL(@pReferRID,0) AS VARCHAR(100)) + ', ' +
	  	        'N''' + REPLACE(ISNULL(@pResponse,''),'''','''''') + ''', ' + 
    	   	    '''' + REPLACE(ISNULL(@pSrc,''),'''','''''') + ''', ' + 
        	   	'''' + REPLACE(ISNULL(@pStatus,''), '''', '''''') + ''', ' + 
            	'''' + REPLACE(ISNULL(@pTranType,''), '''', '''''') + ''', ' + 
            	'''' + REPLACE(ISNULL(@pType,''), '''', '''''') + ''', ' + 
                ISNULL(@sActionDtStr, '') + ', ' +
				'''' + REPLACE(ISNULL(@sQueryType,''), '''', '''''') + ''', ' + 
				CAST (ISNULL(@sPriority,0) AS VARCHAR(10)) + ', ' +
	            'NULL)' --2017-07-21 為了解決跑漏的情況
         --PRINT @sSql;
    END	
    ELSE BEGIN
   		DECLARE @sRowID AS			BIGINT;

	    SET @sTableName = 'eApiLog';
--    	EXEC spaGetRowID @pCompNo, 'eApiLog', 1, @sRowID OUTPUT
        EXEC spa.GetRowID @pCompNo, @sTableName, @sRowID OUTPUT
    	SET @sSql = 
   			'INSERT INTO ' + @sDbName + '_Sync.dbo.' + @sTableName + ' (RowID, wApiName, wCurDateTime, wFailCnt, wPostData, wQueryStr, wReferRID, wResponse, wSrc, wStatus, wTranType, wType, wActionDt, wQueueType, wPriority, wUpdDt) 
	   		VALUES (' + 
    	    	CAST (@sRowID AS VARCHAR(100)) + ', ' +
   	    	    'N''' + REPLACE(ISNULL(@pApiName,''), '''', '''''') + ''', ' +
       	    	'SYSDATETIME(), ' + 
	           	CAST (ISNULL(@pFailCnt,0) AS VARCHAR(100)) + ', ' +
    	        'N''' + REPLACE(ISNULL(@pPostData,''),'''','''''') + ''', ' + 
        	    'N''' + REPLACE(ISNULL(@pQueryStr,''),'''','''''') + ''', ' + 
            	CAST (ISNULL(@pReferRID,0) AS VARCHAR(100)) + ', ' +
	  	        'N''' + REPLACE(ISNULL(@pResponse,''),'''','''''') + ''', ' + 
    	   	    '''' + REPLACE(ISNULL(@pSrc,''),'''','''''') + ''', ' + 
        	   	'''' + REPLACE(ISNULL(@pStatus,''), '''', '''''') + ''', ' + 
            	'''' + REPLACE(ISNULL(@pTranType,''), '''', '''''') + ''', ' + 
            	'''' + REPLACE(ISNULL(@pType,''), '''', '''''') + ''', ' + 
                ISNULL(@sActionDtStr, '') + ', ' +
				'''' + REPLACE(ISNULL(@sQueryType,''), '''', '''''') + ''', ' + 
				CAST (ISNULL(@sPriority,0) AS VARCHAR(10)) + ', ' +
	            'NULL)' --2017-07-21 為了解決跑漏的情況
        --PRINT @sSql;

    END
	SET @pRtnCode = 0; 	
	BEGIN TRY
    	--EXEC spaGetRowID @pCompNo, 'eApiLog', 1, @sRowID OUTPUT
	    --PRINT CAST(@sRowID AS varchar(100))
		-----------------------------------------------------------------------------------------------------------	
		-- Insert statements for procedure here   

		--PRINT (@sSql)  
	    EXECUTE(@sSql)
		RETURN ISNULL(@@IDENTITY,0)
End Try
Begin Catch
     Set @pRtnCode = -1
     RaisError(@pErrMsg, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
	 /*
	 SELECT
			ERROR_NUMBER() AS ErrorNumber,
			ERROR_SEVERITY() AS ErrorSeverity,
			ERROR_STATE() AS ErrorState,
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_LINE() AS ErrorLine,
			ERROR_MESSAGE() AS ErrorMessage
	*/
End Catch
ExitWrite:
END


GO
