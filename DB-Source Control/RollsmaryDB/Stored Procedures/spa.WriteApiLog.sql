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
    	@sTableName AS		VARCHAR(100) = 'eApiLog',
        @sActionDtStr AS	VARCHAR(100),
		@sQueryType AS VARCHAR(20),
		@sPriority AS INT = 5

	DECLARE @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

	--RollsMary.Queue https://redmine.acsdev.net/issues/11784
	IF @pApiName IN ('sms','SMS_MTHINT','sms_internal','sms_sunpeople','sms_sunsms','SMS_SUN_MTHINT','SMS_SC','AgentStatusChangeSMS','OpTeleBetMonitoringSMSToOpsMan') BEGIN
		IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'ON_TELB') = 'Y' BEGIN
				IF @pPostData LIKE N'%太陽城%' OR @pPostData LIKE N'%SUNCITY%'
						OR  @pPostData LIKE N'%聯盟E城%' OR @pPostData LIKE N'%E-city%'
						OR  @pPostData LIKE N'%好E投%' OR @pPostData LIKE N'%Easybet%'
						OR  @pPostData LIKE N'SCM%' OR @pPostData LIKE '%Scm888.com%' BEGIN
							SET @pQueryStr = '';
							EXEC spa.WriteErrorLog 99, 99, 'spa.WriteApiLog', @pPostData, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
				END
			END ELSE BEGIN
				IF @pPostData LIKE N'%環球貴賓會%' OR @pPostData LIKE N'%Universal Group%'
					OR  @pPostData LIKE N'%環球E城%' OR @pPostData LIKE N'UE%'
					OR  @pPostData LIKE N'%好運來%' OR @pPostData LIKE N'%Simplybet%'
					OR  @pPostData LIKE N'%Easywin%' OR @pPostData LIKE '%ue-888.com%' BEGIN
						SET @pQueryStr = '';
						EXEC spa.WriteErrorLog 99, 99, 'spa.WriteApiLog', @pPostData, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
				END
			END
	END

	IF @pApiName = 'sms' BEGIN
		SET @sQueryType = 'SMS_UO';
		SET @sPriority = 4;

		--IF (SELECT TOP 1 es.wType FROM dbo.eSMSDtl AS esd INNER JOIN dbo.eSMS AS es ON es.RowID = esd.wRefRowID WHERE esd.RowID = ISNULL(@pReferRID,-1)) = 'SMS_MONTHLYINT'
		--BEGIN
		--	SET @sQueryType = 'SMS_MTHINT';
		--END
	END
	--回贈
	ELSE IF @pApiName = 'SMS_MTHINT' BEGIN
		SET @sQueryType = 'SMS_MTHINT';
		--SET @sQueryType = 'SMS_UO';
		SET @sPriority = 4;
		SET @pApiName = 'sms'
	END
	ELSE IF @pApiName = 'sms_internal'
		SET @sQueryType = 'SMS_INTERNAL'
	ELSE IF @pApiName = 'sms_sunpeople'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName = 'sms_sunsms' BEGIN
		SET @sQueryType = 'SMS_SUNSMS'
	--ELSE IF @pSrc = 'CRM'
	END
	--回贈
	ELSE IF @pApiName = 'SMS_SUN_MTHINT' BEGIN
		SET @sQueryType = 'SMS_SUN_MTHINT';
		SET @pApiName = 'sms_sunsms';
	END
	ELSE IF @pApiName LIKE 'CRM_API_%'
		SET @sQueryType = 'CRM'
	ELSE IF @pApiName = 'SOFITEL_FXRATE'
		SET @sQueryType = 'SOFITEL_FXRATE'
	ELSE IF @pSrc LIKE 'UOApps%' OR @pApiName LIKE 'UOApp%'
		SET @sQueryType = 'UOAPP'
	ELSE IF @pApiName = 'SUNAppAgent_IMMEDIATE'
		SET @sQueryType = 'SUNAPP_IM'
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
	ELSE IF @pApiName = 'SUN_POKER'
		SET @sQueryType = 'SUN_POKER'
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
	ELSE IF @pApiName IN ('TeleBetMonitoringSMS','SCMv3_TeleBetMonitoringSMS')
		SET @sQueryType = 'SMS_V2ARTICLE'
	ELSE IF @pApiName = 'AgentStatusChangeSMS'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName = 'OpTeleBetMonitoringSMSToOpsMan'
		SET @sQueryType = 'SMS_SUNPEOPLE'
	ELSE IF @pApiName LIKE 'SUNERP_API%'
		SET @sQueryType = 'SUNERP_API'
	ELSE IF @pApiName IN ('SYNC_CREDIT_NOTICE', 'SetPitShiftCut','RemoveAgentFollow')
		SET @sQueryType = 'MARYOTHER'
	ELSE IF @pApiName = 'CRM_Api_SunPeopleAssistantMonitorSummary'
		SET @sQueryType = 'CRM'
	ELSE IF @pApiName LIKE 'SunFace%'
		SET @sQueryType = 'SUNFACE'
	ELSE IF @pApiName = 'SFAPPS_API_AgentMessage' --2020-09-15, SFApps Push notification
		SET @sQueryType = 'SMS_SFAPPS'
	ELSE IF @pApiName = 'SMS_SC' BEGIN
		SET @sQueryType = 'SMS_SC';
		--SET @sQueryType = 'SMS_UO';
		SELECT TOP 1 @pQueryStr = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SCSMS_URL'; 
		SET @pPostData = REPLACE(@pPostData,'"ref_id":'+CAST(@pReferRID AS VARCHAR(20)),'"ref_id":'+FORMAT(DATEADD(HOUR, 8, GETUTCDATE()), 'yyyyMMddHHmmssfff'))
		SET @sPriority = 1;
	END
	ELSE IF @pApiName LIKE 'NotifyUrl'
		SET @sQueryType = 'NOTIFYURL'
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

		IF (@pApiName = 'Main_SignalR_UpdateTelebetCount')
		BEGIN
    		SELECT @sTableName = 'eAPILogDoneSignalR';
		END 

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
	            'SYSDATETIME())'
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
