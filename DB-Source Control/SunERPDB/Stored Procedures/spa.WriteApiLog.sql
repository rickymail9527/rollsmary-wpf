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
    	@sTableName AS		VARCHAR(100) = 'ApiLog',
        @sActionDtStr AS	VARCHAR(100),
		@sQueryType AS VARCHAR(20),
		@sPriority AS INT = 5

	DECLARE @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

	--RollsMary.Queue https://redmine.acsdev.net/issues/11784
	IF @pApiName IN ('sms','SMS_MTHINT','sms_internal','sms_sunpeople','sms_sunsms','SMS_SUN_MTHINT','SMS_SC','AgentStatusChangeSMS','OpTeleBetMonitoringSMSToOpsMan') BEGIN
		IF (SELECT TOP 1 wValue FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'ON_TELB') = 'Y' BEGIN
				IF @pPostData LIKE N'%太陽城%' OR @pPostData LIKE N'%SUNCITY%'
						OR  @pPostData LIKE N'%聯盟E城%' OR @pPostData LIKE N'%E-city%'
						OR  @pPostData LIKE N'%好E投%' OR @pPostData LIKE N'%Easybet%'
						OR  @pPostData LIKE N'SCM%' OR @pPostData LIKE '%Scm888.com%' BEGIN
							SET @pQueryStr = '';
							EXEC spa.WriteErrorLog 99, 99,'DB','SMS', 'spa.WriteApiLog', @pPostData, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
				END
			END ELSE BEGIN
				IF @pPostData LIKE N'%環球貴賓會%' OR @pPostData LIKE N'%Universal Group%'
					OR  @pPostData LIKE N'%環球E城%' OR @pPostData LIKE N'UE%'
					OR  @pPostData LIKE N'%好運來%' OR @pPostData LIKE N'%Simplybet%'
					OR  @pPostData LIKE N'%Easywin%' OR @pPostData LIKE '%ue-888.com%' BEGIN
						SET @pQueryStr = '';
						EXEC spa.WriteErrorLog 99, 99,'DB','SMS', 'spa.WriteApiLog', @pPostData, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
				END
			END
	END

	IF @pApiName = 'sms' BEGIN
		SET @sQueryType = 'SMS_UO';
		SET @sPriority = 4;
	END
	ELSE IF @pApiName = 'sms_internal'
		SET @sQueryType = 'SMS_INTERNAL'
	ELSE IF @pApiName = 'sms_sunpeople'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName = 'sms_sunsms'
		SET @sQueryType = 'SMS_SUNSMS'
	--ELSE IF @pSrc = 'CRM'
	ELSE IF @pApiName LIKE 'CRM_API_%'
		SET @sQueryType = 'CRM'
	ELSE IF @pApiName = 'SOFITEL_FXRATE'
		SET @sQueryType = 'SOFITEL_FXRATE'
	ELSE IF @pSrc LIKE 'UOApps%' OR @pApiName LIKE 'UOApp%'
		SET @sQueryType = 'UOAPP'
	ELSE IF @pSrc LIKE 'SUNApps%' OR @pApiName LIKE 'SUNApp%'
		SET @sQueryType = 'SUNAPP'
	ELSE IF @pSrc LIKE 'BTM%'
		SET @sQueryType = 'BTM'
	ELSE IF @pSrc = 'BNU_VISA'
		SET @sQueryType = 'BNU_VISA'
	ELSE IF @pSrc = 'LUCKY'
		SET @sQueryType = 'LUCKY_DRAW'
	ELSE IF @pSrc = 'SUNPBX'
		SET @sQueryType = 'SUNPBX'
	ELSE IF @pSrc = 'DBJOB'	-- Cancel CRM2011 Old API 20160323
		SET @sQueryType = 'APILOG_DBJOB'
	ELSE IF @pApiName LIKE 'CALI_API_%'
		SET @sQueryType = 'CALI_API'
	ELSE IF @pApiName = 'qCustomerPhoto'
		SET @sQueryType = 'CALI_API'
	ELSE IF @pApiName LIKE 'SMART_API_%'
		SET @sQueryType = 'SMARTAPI'
	ELSE IF (@pApiName LIKE 'V%/issue_marker' 
    		OR @pApiName LIKE 'V%/settle_marker' 
            OR @pApiName LIKE 'V%/daily_marker_audit'
            OR @pApiName LIKE 'V%/resync_marker_detail'
            )
		SET @sQueryType = 'CENTROID'
	ELSE IF @pSrc = 'SunCity'
		SET @sQueryType = 'SUNCITY'
	ELSE IF @pApiName = 'sms_TelbRequest'
		SET @sQueryType = 'TELEBET'
	ELSE IF @pApiName LIKE 'RollsMary_to_OP%'
		SET @sQueryType='RollsMary_to_OP'
	ELSE IF @pApiName LIKE 'OP_to_RollsMary%'
		SET @sQueryType='OP_to_RollsMary'
	ELSE IF @pApiName LIKE 'TG_API_%'
		SET @sQueryType = 'TG'
	ELSE IF @pApiName IN ('TeleBetMonitoringSMS','sms_v2article')
		SET @sQueryType = 'SMS_V2ARTICLE'
	ELSE IF @pApiName = 'AgentStatusChangeSMS'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName = 'OpTeleBetMonitoringSMSToOpsMan'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName = 'SFAPPS_API_AgentMessage' --2020-09-15, SFApps Push notification
		SET @sQueryType = 'SMS_SFAPPS'
	ELSE IF @pApiName = 'SMS_SC' BEGIN
		SET @sQueryType = 'SMS_SC';
		--SET @sQueryType = 'SMS_UO';
		SELECT TOP 1 @pQueryStr = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SCSMS_URL'; 
		SET @sPriority = 1;
	END
	ELSE IF @pApiName = 'SMS_SS_AWS' --2021-0609 SunSupreme OTP
	BEGIN
		SET @sQueryType = 'SMS_SS_AWS'
		SET @sPriority = 1;
	END
	ELSE IF @pApiName = 'sms_Vonage'
		SET @sQueryType = 'SMS_VONAGE'
	ELSE IF @pApiName = 'sms_access_you'
		SET @sQueryType = 'SMS_ACCESS_YOU'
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
    	SELECT @sTableName = 'ApiLogDone' + CASE WHEN @pSrc = 'V' THEN 'VLine' ELSE '' END;

		IF (@pApiName = 'Main_SignalR_UpdateTelebetCount')
		BEGIN
    		SELECT @sTableName = 'APILogDoneSignalR';
		END 

    	SET @sSql = 
   			'INSERT INTO ' + 'SUNERP' + '_SyncLog.dbo.' + @sTableName + ' (ApiName, CurDateTime, FailCnt, PostData, QueryStr, ReferRID, Response, Src, RecStatus, TranType, Type, ActionDT, QueueType, Priority, UpdDT) 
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
	            'SYSDATETIME())'
         --PRINT @sSql;
    END	
    ELSE BEGIN
   		DECLARE @sRowID AS			BIGINT;

	    SET @sTableName = 'ApiLog';
--    	EXEC spaGetRowID @pCompNo, 'eApiLog', 1, @sRowID OUTPUT
        EXEC spa.GetRowID @pCompNo, @sTableName, @sRowID OUTPUT
    	SET @sSql = 
   			'INSERT INTO ' + 'SUNERP' + '_SyncLog.dbo.' + @sTableName + ' (RowID, ApiName, CurDateTime, FailCnt, PostData, QueryStr, ReferRID, Response, Src, RecStatus, TranType, Type, ActionDT, QueueType, Priority, UpdDT) 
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
	            'SYSDATETIME())'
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
