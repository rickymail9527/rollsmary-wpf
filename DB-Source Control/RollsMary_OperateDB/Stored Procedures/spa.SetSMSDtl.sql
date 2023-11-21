SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--spa.SetSMSDtl 10000000010646,'',1000010237,'2016/7/20 11:18:00',0,'','','','','','',32,32,'Y','','',10,0,0
/****85- eSMSDtl ****/
CREATE PROCEDURE [spa].[SetSMSDtl]
/*
	版面:	SMS查詢(營運)
	Remark:  重發,		@OnResendSMS  function

	--2020-07-03 修改OPSMAN SUNPEOPLE的Token到mSysTable,因為uat和Live不同
*/
(
    @pKeyValueXML	  xml,
	@pRefRowID        bigint,
	@pAgentCodeIn     varchar(14),
	@pTel             varchar(500),
	@pSendDateTime    datetime2,
	@pStatus          varchar(5),
	@pTranID          varchar(1000),
	@pReportDateTime  datetime2,
	@pDoneDateTime    datetime2,
	@pLang            varchar(5),
	@pSeqNo           varchar(20),
	@pAppsID          varchar(50),
	@pAppsStatus      char(1),
	@pAppReadStatus   char(1),
	@pSendSMS         varchar(1),
	@pOutputFlag	  varchar(1),		--- 0 -SMS, 1 - Push, 2 - SMS+Push
	@pSMSProvider     varchar(10),

	@pMainCompNo	  INT,
	@pErrCode		  INT = 0 OUTPUT,
	@pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSMSDtl', -- For RowID
	    @sBeginTranCount		INT = 0,	     
	    @sRowID					BIGINT = 0,
		@sDocKeyValueHandle     INT;

	DECLARE  @dKeyValue TABLE(
		wKey	VARCHAR(100),
		wValue  NVARCHAR(3000)
	)

	EXEC sp_xml_preparedocument @sDocKeyValueHandle OUTPUT, @pKeyValueXML;

	--mSysTable
	INSERT INTO @dKeyValue(wKey, wValue)
		(SELECT wKey, wValue
			FROM OPENXML (@sDocKeyValueHandle, 'DataSet/Record', 1)
			WITH (wKey VARCHAR(100), wValue NVARCHAR(3000))
		);

	--Declare @pOutputFlag varchar(1)='2'
	-- For edmx
	--SELECT @sRowID AS RowId;

	DECLARE @lWrittenLang varchar(50) = '', @lRefRowID bigint, @lRoomId smallint, @lRtn bigint, @lSendYear int, @lSnedMth int, @lSeqNoMessage nvarchar(4000) = '',
			@lMessage	  nvarchar(4000), @lGunterInfo varchar(1000) = '', @lAppsCnt int = 0, @lPushType varchar(100) = 'PUSH_', @lJson nvarchar(max) = '',
			@lTel		  nvarchar(500),  @lOutputFlag varchar(1), @smsSunPeople_OpsMan_Url VARCHAR(500), @smsSunPeople_OpsMan_Token NVARCHAR(3000),
			@smsProvider  varchar(100), @smsProviderUrl varchar(500),@smsSunPeopleUrl varchar(500), @smsid nvarchar(100), @smspw nvarchar(500), @smsFrom nvarchar(500),
			@dRowId		  bigint, @dSendDateTime datetime2, @dType varchar(50), @dRoomId smallint, @dMessage nvarchar(4000), @dReferRid bigint, 
			@dCompNo int, @dActionDt datetime2,
			@cRegId		  varchar(500), @cAgentCodeIn varchar(14);

	
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

	--SELECT @lWrittenLang = wWrittenLang FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
	SELECT TOP 1 @dRowId = s.RowID, @dSendDateTime = s.wSendDateTime, @dType = s.wType, @dRoomId = s.wRoomId, @dMessage = wMessage, 
    	@dReferRid = s.wReferRid, @dCompNo = s.wCompNo ,@dActionDt = s.wActionDt
		FROM dbo.eSMS s WHERE RowID = @pRefRowID;

	--SET @lWrittenLang = CASE WHEN @dType LIKE 'SMS_TELB_%' THEN '' ELSE @pLang END;
	--SET @pLang = CASE WHEN @lWrittenLang = '' THEN 'HKG' ELSE @lWrittenLang END;

	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
	BEGIN TRY
		IF @dRowId IS NOT NULL
		BEGIN
			SELECT TOP 1 @smsProvider = wValue FROM @dKeyValue WHERE wKey = 'SMS_PROVIDER';
			SELECT TOP 1 @smsProviderUrl = wValue FROM @dKeyValue WHERE wKey = 'SMS_PROVIDER_URL';
			SELECT TOP 1 @smsid = wValue FROM @dKeyValue WHERE wKey = 'SMS_ID';
			SELECT TOP 1 @smspw = wValue FROM @dKeyValue WHERE wKey = 'SMS_PW';
			SELECT TOP 1 @smsFrom = wValue FROM @dKeyValue WHERE wKey = 'SMS_FROM';
			SELECT TOP 1 @smsSunPeople_OpsMan_Url = wValue FROM @dKeyValue WHERE wKey = 'SMS_SUNPEOPLE_OPSMAN_URL';
			SELECT TOP 1 @smsSunPeople_OpsMan_Token = wValue FROM @dKeyValue WHERE wKey = 'SMS_SUNPEOPLE_OPSMAN_TOKEN';

			SET @lTel = dbo.fnTrim(@pTel);
			SET @lOutputFlag = @pOutputFlag;

			IF @smsProvider = 'UO'
			BEGIN
				SET @lRoomId = ISNULL(@dRoomId, 100);				
				IF @dType NOT LIKE 'SMS_OPERATE_%'
				BEGIN
					IF ISNULL(@pSeqNo, '') = ''
					BEGIN
						SELECT @lSendYear = YEAR(@dSendDateTime), @lSnedMth = MONTH(@dSendDateTime);
						EXEC [spa].[GetSmsSeqNo]
						--(
							@pYear 			= @lSendYear,
							@pMonth 		= @lSnedMth,
							@pRoomId 		= @lRoomId,
							@pTel 			= @pTel,
							@rtn 			= @lRtn OUTPUT
						--)

						SET @pSeqNo = (CASE WHEN @lRoomId = 100 THEN '' ELSE CAST(@lRoomId AS varchar(10)) + '-' END) + CONVERT(VARCHAR(7), @dSendDateTime, 120)
									  + CAST(@lRtn AS varchar(20));
					END
				END

				-- Show the Sequense on the message top
                -- 100 - need not show site name
				IF (SELECT TOP 1 wValue FROM @dKeyValue WHERE wKey = 'SHOW_SMS_SEQNO') = 'Y' 
				BEGIN
					-- Tranditional Chinese to Simplified Chinese
					IF @pLang = 'CHN'
						SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'会计' WHEN 102 THEN N'太阳城户口理财' END + CHAR(13)+CHAR(10);
					ELSE
						SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'會計' WHEN 102 THEN N'太陽城戶口理財' END + CHAR(13)+CHAR(10);
				END

				SET @lMessage = @dMessage;
				IF (SELECT TOP 1 wValue FROM @dKeyValue WHERE wKey = 'IS_ENABLE_SMS_MULTLANG') = 'Y' AND @dType NOT IN ('SMS_ROLLDAILY', 'SMS_IOUWARN')
					SELECT TOP 1 @lMessage = wMessage FROM dbo.eSMSMessage WHERE wRefRowID = @pRefRowID AND wLang = @pLang;

				SET @lSeqNoMessage = CONCAT(ISNULL(@lSeqNoMessage, ''), ISNULL(@lMessage, ''));

				-- USE APP NOTIFICATION
				IF ISNULL(@pAppsID, '') <> ''
				BEGIN
					SET @pSMSProvider = 'GCM';
					SELECT @lAppsCnt = COUNT(1) FROM dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S');
					IF @lAppsCnt > 0 AND @dRowId IS NOT NULL
					BEGIN
					    --OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
						SELECT @lGunterInfo = ',"wGunterLogin":"' + ISNULL(wGunterLogin, '') +'","wGunterPassword":"' + ISNULL(wGunterPassword, '') +'"'
							FROM dbo.eOperateTranDtl AS otd 
								 INNER JOIN dbo.eOperateTranComp AS otc ON otd.wOperateTranRID = otc.wOperateTranRID AND otd.RowID = otc.wOperateTranDtlRID
								 INNER JOIN dbo.mOperateComp AS oc ON otc.wOperateCompRID = oc.RowID 
							WHERE oc.wMain = 1 AND otd.RowID = @dReferRid;
					END

					SET @lPushType = @lPushType + @dType;

					DECLARE curOpApps CURSOR FOR 
					SELECT wRegistrationID FROM dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S')
					OPEN curOpApps 
					FETCH NEXT FROM curOpApps INTO @cRegId
					WHILE @@FETCH_STATUS = 0 BEGIN
						SET @lJson = '{"wMessage":"'+ ISNULL(@lSeqNoMessage,'') + '","wType":"' + ISNULL(@lPushType,'') + '","wSmsDtlRID":"' + CAST(@sRowID as varchar(20)) + '"' + @lGunterInfo +'}';
						EXEC [spa].[WriteApiLog]
						--(
							@pCompNo = 0,
							@pApiName = 'OP_PUSH_NOTIFICATION',
							@pQueryStr = @cRegId,
							@pPostData = @lJson,
							@pTranType = 'O',
							@pSrc = 'MARY',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = 0,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT;
						--)

						SET @pStatus = 'A1';

						INSERT INTO [dbo].[eAppsPushNotificationDtl] (wAppsID, wDate, wCurDateTime, wAgentCodeIn, wRegistrationID, wType, wMessage, wPushData, wStatus)
							VALUES ('RollexOperate', CAST(GETDATE() AS date), GETDATE(), @pAgentCodeIn, @cRegId, @lPushType, @lSeqNoMessage, @lJson, 'C1');

    					FETCH NEXT FROM curOpApps INTO @cRegId
					END 
					CLOSE curOpApps
					DEALLOCATE curOpApps
				END

				-- USE SMS
				IF @pSendSMS = 'Y'
				BEGIN
					IF ISNULL(@lTel, '') <> ''
					BEGIN
						IF @pSMSProvider = 'INT' 
						BEGIN
							SET @pStatus = 'O';
							--SET @lJson = 'message='+ ISNULL(@lSeqNoMessage,'') +'&phonelist='+ ISNULL(@lTel, '') +'&senderCompNo='+ CAST(@dCompNo AS varchar(20)) +'&messageType=' 
							--	+ ISNULL(@dType,'') +'&senderName=Rollex&senderRoomId='+ CAST(@dRoomId AS varchar(10)) + '&FromSQL=1&flag='+ISNULL(@lOutputFlag,'2') + '&uuid=' + CAST(@sRowID AS VARCHAR(20));
							----SET @lJson = dbo.fn_UrlEncode(@lJson);
							--SELECT TOP 1 @smsProviderUrl = wValue FROM @dKeyValue WHERE wKey = 'SUNCITY_SMS_API';

							--EXEC [spa].[WriteApiLog]
							----(
							--	@pCompNo = @pMainCompNo,
							--	@pApiName = 'sms_internal',
							--	@pQueryStr = @smsProviderUrl,
							--	@pPostData = @lJson,
							--	@pTranType = 'O',
							--	@pSrc = 'MARY',
							--	@pResponse = '',
							--	@pFailCnt = 0,
							--	@pReferRID = @sRowID,
							--	@pStatus = 'O',
							--	@pActionDt = @dActionDt,
							--	@pType = '',
							--	@pRtnCode = @pErrCode OUTPUT,
							--	@pErrMsg = @pErrMsg OUTPUT;
							--)
						END
						ELSE IF @pSMSProvider = 'SUNPPL' 
						BEGIN
							SET @pStatus = 'O';
							SET @lJson = ''
							SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ ISNULL(@lTel, '') +'&token=4f022cc8c8b0cb221f4082b7cb2d750a';
							--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
							--SET @lJson = dbo.fn_UrlEncode(@lJson);
							SET @smsSunPeopleUrl = 'https://uat-sunpeopleapp.suncity-group.com/api/rtm/message'

							EXEC [spa].[WriteApiLog]
							--(
								@pCompNo = @pMainCompNo,
								@pApiName = 'sms_sunpeople',
								@pQueryStr = @smsSunPeopleUrl,
								@pPostData = @lJson,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRowID,
								@pStatus = 'O',
								@pActionDt = @dActionDt,
								@pType = '',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT;
							--)
						END
						ELSE IF @pSMSProvider = 'SUNPPL_OPS' 
						BEGIN
							SET @pStatus = 'O';
							SET @lJson = ''
							SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ ISNULL(@lTel, '') + '&token=' + ISNULL(@smsSunPeople_OpsMan_Token,'');

							EXEC [spa].[WriteApiLog]
							--(
								@pCompNo = @pMainCompNo,
								@pApiName = 'sms_sunpeople',
								@pQueryStr = @smsSunPeople_OpsMan_Url,
								@pPostData = @lJson,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRowID,
								@pStatus = 'O',
								@pActionDt = @dActionDt,
								@pType = '',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT;
							--)
						END
						ELSE --UO
						BEGIN
							SET @lJson = '&type=1&returnMode=1&username='+ ISNULL(@smsid,'') + '&password='+ ISNULL(@smspw,'') +'&company=3&number='+ ISNULL(@lTel, '') +'&content='+ ISNULL(@lSeqNoMessage,'')
								+ '&roomId='+ CAST(@dRoomId AS varchar(10)) + '&FromSQL=1&flag='+ISNULL(@lOutputFlag,'2') + '&uuid=' + CAST(@sRowID AS VARCHAR(20));
							-- SET @lJson = dbo.fn_UrlEncode(@lJson);
                            
                            -- Temp Fix for encoding issue
                            -- SET @lJson = REPLACE(REPLACE(REPLACE(REPLACE(@lJson, '%3d', '='), '%26', '&'), '+', '%2B'), ' ', '+');
                            
							EXEC [spa].[WriteApiLog]
							--(
								@pCompNo = @pMainCompNo,
								@pApiName = 'sms',
								@pQueryStr = @smsProviderUrl,
								@pPostData = @lJson,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRowID,
								@pStatus = 'O',
								@pActionDt = @dActionDt,
								@pType = '',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT;
							--)
							SET @pSMSProvider = 'UO';
						END
					END
					ELSE
						SET @pStatus = 'F';
				END
				ELSE BEGIN
					IF @pSMSProvider <> 'INT'
						SET @pSMSProvider = 'UO'
				END
			END
			/* ---  目前這個 version 不用處理此部分.. 2015-06-10..
			ELSE IF @smsProvider = 'MD'
			BEGIN
				SET @pSMSProvider = 'MD';
				SET @lJson = 'type=1&returnMode=1&username='+ @smsid + '&password='+ @smspw +'&originatingAddress='+ @smsFrom +'&destinatingAddress='
								+ REPLACE(REPLACE(@lTel, '+', ''), ' ', '') +'&expireDate='+ CONVERT(VARCHAR(20), DATEADD(n, 10, GETDATE()), 113) + '&SMS='+ @dMessage;
				SET @lJson = dbo.fn_UrlEncode(@lJson);
				EXEC [spa].[WriteApiLog]
				--(
					@pCompNo = @pMainCompNo,
					@pApiName = 'sms',
					@pQueryStr = @smsProviderUrl,
					@pPostData = @lJson,
					@pTranType = 'O',
					@pSrc = 'Rollex',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @sRowID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = '',
					@pRtnCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT;
				--)
			END
			--- end
			*/

			INSERT INTO [dbo].[eSMSDtl] (RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang, wSeqNo, wAppsID, wAppsStatus
				,wAppReadStatus, wSendSMS, wSMSProvider)
				VALUES (@sRowID, @pRefRowID, @pAgentCodeIn, @pTel, @pSendDateTime, @pStatus, @pTranID, @pReportDateTime, @pDoneDateTime, @pLang, @pSeqNo, @pAppsID, @pAppsStatus
					,@pAppReadStatus, @pSendSMS, @pSMSProvider);

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				COMMIT
			END
			SELECT @sRowID AS RowId;
		END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID) + 'FAIL_SMS_WCF'

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END

GO
