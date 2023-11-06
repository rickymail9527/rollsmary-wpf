SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

/****85- eSMSDtl ****/
CREATE PROCEDURE [spa].[SetSMSDtl]
(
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
	@pResend		  varchar(1) = 'N',
	@pErrCode		  INT = 0 OUTPUT,
	@pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSMSDtl', -- For RowID
	    @sBeginTranCount		INT = 0,	     
	    @sRowID					BIGINT = 0;

	--Declare @pOutputFlag varchar(1)='2'
	-- For edmx
	--SELECT @sRowID AS RowId;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @lWrittenLang varchar(50) = '', @lRefRowID bigint, @lRoomId smallint, @lRtn bigint, @lSendYear int, @lSnedMth int, @lSeqNoMessage nvarchar(4000) = '',
			@lMessage	  nvarchar(4000), @lGunterInfo varchar(1000) = '', @lAppsCnt int = 0, @lPushType varchar(100) = 'PUSH_', @lJson nvarchar(max) = '',
			@lTel		  nvarchar(500),  @lOutputFlag varchar(1), 
			@smsProvider  varchar(100), @smsProviderUrl varchar(500),@smsSunPeopleUrl varchar(500),@smsSunSMSUrl varchar(500),@smsSCSMSUrl varchar(500), @smsSFAppsUrl VARCHAR(500),
			@smsid nvarchar(100), @smspw nvarchar(500), @smsFrom nvarchar(500),
			@dRowId		  bigint, @dSendDateTime datetime2, @dType varchar(50), @dRoomId smallint, @dMessage nvarchar(4000), @dReferRid bigint, 
			@dCompNo int,  @dCompCName nvarchar(30), @dActionDt datetime2,
			@cRegId		  varchar(500), @cAgentCodeIn varchar(14);

	DECLARE @sSunPeopleSender varchar(50) = ''

	DECLARE @sDial nvarchar(10), @sPhoneNo nvarchar(500)
	
								DECLARE @slenghtDial int
								DECLARE @sIndexOfPlus int

	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

	--SELECT @lWrittenLang = wWrittenLang FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
	SELECT TOP 1 @dRowId = s.RowID, @dSendDateTime = s.wSendDateTime, @dType = s.wType, @dRoomId = ISNULL(s.wRoomId,40), @dMessage = wMessage, 
    	@dReferRid = s.wReferRid, @dCompNo = ISNULL(s.wCompNo,95) ,@dActionDt = s.wActionDt, @dCompCName = mc.wCName
		FROM dbo.eSMS s 
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = ISNULL(s.wCompNo,95)
		WHERE s.RowID = @pRefRowID;

	--SET @lWrittenLang = CASE WHEN @dType LIKE 'SMS_TELB_%' THEN '' ELSE @pLang END;
	--SET @pLang = CASE WHEN @lWrittenLang = '' THEN 'HKG' ELSE @lWrittenLang END;

	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
	BEGIN TRY
		IF @dRowId IS NOT NULL
		BEGIN
			SELECT TOP 1 @smsProvider = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PROVIDER';
			SELECT TOP 1 @smsProviderUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PROVIDER_URL';
			SELECT TOP 1 @smsSunPeopleUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNPEOPLE_URL';
			SELECT TOP 1 @smsSunSMSUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNSMS_URL';
			SELECT TOP 1 @smsSCSMSUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SCSMS_URL'; 
			SELECT TOP 1 @smsSFAppsUrl = ItemValue FROM SUNERP.dbo.SysTable WHERE ItemType IN ('SYS','COMP_CTRL') AND ItemCode = 'SFBO_API_URL';

			SELECT TOP 1 @smsid = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_ID';
			SELECT TOP 1 @smspw = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PW';
			SELECT TOP 1 @smsFrom = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_FROM';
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
						/*
						EXEC [spa].[GetSmsSeqNo]
						--(
							@pYear 			= @lSendYear,
							@pMonth 		= @lSnedMth,
							@pRoomId 		= @lRoomId,
							@pTel 			= @pTel,
							@rtn 			= @lRtn OUTPUT
						--)
						*/
						SET @pSeqNo = (CASE WHEN @lRoomId = 100 THEN '' ELSE CAST(@lRoomId AS varchar(10)) + '-' END) + CONVERT(VARCHAR(7), @dSendDateTime, 120)
									  + CAST(@lRtn AS varchar(20));
					END
				END

				-- Show the Sequense on the message top
                -- 100 - need not show site name
				--IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SHOW_SMS_SEQNO') = 'Y' 
				--BEGIN
				--	-- Tranditional Chinese to Simplified Chinese
				--	IF @pLang = 'CHN'
				--		SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'会计' WHEN 102 THEN N'太阳城户口理财' END + CHAR(13)+CHAR(10);
				--	ELSE
				--		SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'會計' WHEN 102 THEN N'太陽城戶口理財' END + CHAR(13)+CHAR(10);
				--END

				SET @lMessage = @dMessage;
				IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_MULTLANG') = 'Y' AND @dType NOT IN ('SMS_ROLLDAILY', 'SMS_IOUWARN')
					SELECT TOP 1 @lMessage = wMessage FROM dbo.eSMSMessage WHERE wRefRowID = @pRefRowID AND wLang = @pLang;

				SET @lSeqNoMessage = CONCAT(ISNULL(@lSeqNoMessage, ''), ISNULL(@lMessage, ''));

				IF @pResend = 'Y' BEGIN
					SET @lSeqNoMessage = (CASE @pLang WHEN 'HKG' THEN N'[手動重發] ' WHEN 'CHN' THEN N'[手动重发] ' ELSE N'[Manual Resend] ' END) + @lSeqNoMessage
				END
				-- USE APP NOTIFICATION
				IF ISNULL(@pAppsID, '') <> ''
				BEGIN
					SET @pSMSProvider = 'GCM';
					SELECT @lAppsCnt = COUNT(1) FROM dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S');
					IF @lAppsCnt > 0 AND @dRowId IS NOT NULL
					BEGIN
						SELECT @lGunterInfo = ',"wGunterLogin":"' + ISNULL(wGunterLogin, '') +'","wGunterPassword":"' + ISNULL(wGunterPassword, '') +'"'
							FROM dbo.eOperateTranDtl AS otd 
								 INNER JOIN dbo.eOperateTranComp AS otc ON otd.wOperateTranRID = otc.wOperateTranRID 
								 INNER JOIN dbo.mOperateComp AS oc ON otc.wOperateCompRID = oc.RowID 
							WHERE oc.wMain = 1 AND otd.RowID = @dReferRid;
					END

					SET @lPushType = @lPushType + @dType;

					DECLARE curOpApps CURSOR FOR 
					SELECT wRegistrationID FROM dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S')
					OPEN curOpApps 
					FETCH NEXT FROM curOpApps INTO @cRegId
					WHILE @@FETCH_STATUS = 0 BEGIN
						SET @lJson = ''
						SET @lJson = @lJson + '{"wMessage":"'+ ISNULL(@lSeqNoMessage,'') + '","wType":"' + ISNULL(@lPushType,'') + '","wSmsDtlRID":"' + CAST(@sRowID as varchar(20)) + '"' + @lGunterInfo +'}';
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
					IF @dType IN ('SMS_STORE','SMS_TRANSFER_CENTRE','SMS_MONTHLYINT',
							'SMS_IOU', 'SMS_IOURTN',
							'SMS_IOURTN_FOREIGN', 'SMS_IOURTN_OPERATE',
							'SMS_IOU_FOREIGN','SMS_IOU_OPERATE',
							'SMS_CREDIT',
							'SMS_MONTH_END_SETTLE_COMPLEX','SMS_MONTH_END_SETTLE_CANCEL_COMPLEX',
							'SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') BEGIN
						SET @sSunPeopleSender = 'trade.sunpeople@suncity-group.com'
					END
					ELSE
					IF @dType = 'SMS_AGENTACCOUNTTYPE_G'
					BEGIN
						SET @sSunPeopleSender = 'membership.sunpeople@suncity-group.com'--2019-11-14 OP#35099,[新會籍] 每日轉碼 和 尊悅/盈/皇升降級SMS 新增Sunpeople 管理員發送
					END
					
					DECLARE @sIndexStartM INT
					DECLARE @sIndexEndM INT
					DECLARE @sIndexStartUM INT
					DECLARE @sIndexEndUM INT
					DECLARE @sMaskMessage NVARCHAR(max) = @lSeqNoMessage
					DECLARE @sUnMaskMessage NVARCHAR(max) = @lSeqNoMessage
					DECLARE @sMaskNameTag NVARCHAR(100)
					DECLARE @sMaskName NVARCHAR(100)
					DECLARE @sUnMaskNameTag NVARCHAR(100)
					DECLARE @sUnMaskName NVARCHAR(100)
					
					WHILE @sMaskMessage LIKE N'%&*&%' OR @sMaskMessage LIKE N'%&#&%' BEGIN
					
						SET @sMaskNameTag = ''
						SET @sMaskName = ''
						SET @sUnMaskNameTag = ''
						SET @sUnMaskName = ''
						
						IF @sMaskMessage LIKE N'%&*&%' BEGIN
						SET @sIndexStartM = CHARINDEX('&*&',@sMaskMessage)
						SET @sIndexEndM = CHARINDEX('&*&',@sMaskMessage, @sIndexStartM+3)
						SET @sMaskNameTag = SUBSTRING(@sMaskMessage,@sIndexStartM,((@sIndexEndM+3) - @sIndexStartM))
						SET @sMaskName = SUBSTRING(@sMaskMessage,@sIndexStartM+3,(@sIndexEndM - (@sIndexStartM+3)))
						END
						
						IF @sMaskMessage LIKE N'%&#&%' BEGIN
						SET @sIndexStartUM = CHARINDEX('&#&',@sUnMaskMessage)
						SET @sIndexEndUM = CHARINDEX('&#&',@sUnMaskMessage, @sIndexStartUM+3)
						SET @sUnMaskNameTag = SUBSTRING(@sUnMaskMessage,@sIndexStartUM,((@sIndexEndUM+3) - @sIndexStartUM))
						SET @sUnMaskName = SUBSTRING(@sUnMaskMessage,@sIndexStartUM+3,(@sIndexEndUM - (@sIndexStartUM+3)))
						END 
						
						SET @sMaskMessage = REPLACE(@sMaskMessage,@sMaskNameTag,@sMaskName)
						SET @sMaskMessage = REPLACE(@sMaskMessage,@sUnMaskNameTag,'')
						SET @sUnMaskMessage = REPLACE(@sUnMaskMessage,@sUnMaskNameTag,@sUnMaskName)
						SET @sUnMaskMessage = REPLACE(@sUnMaskMessage,@sMaskNameTag,'')
					
					
					END

					SET @lSeqNoMessage = @sUnMaskMessage;

					IF ISNULL(@lTel, '') <> ''
					BEGIN
						IF @pSMSProvider = 'INT' 
						BEGIN
							SET @pStatus = 'O';
						--	SET @lJson = ''
						--	SET @lJson = @lJson + 'message='+ ISNULL(@lSeqNoMessage,'') +'&phonelist='+ ISNULL(@lTel, '') +'&senderCompNo='+ CAST(@dCompNo AS varchar(20)) +'&messageType=' 
						--		+ ISNULL(@dType,'') +'&senderName=Rollex&senderRoomId='+ CAST(@dRoomId AS varchar(10)) + '&FromSQL=1&flag='+ISNULL(@lOutputFlag,'2') + '&uuid=' + CAST(@sRowID AS VARCHAR(20));
						--	--SET @lJson = dbo.fn_UrlEncode(@lJson);
						--	SELECT TOP 1 @smsProviderUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SUNCITY_SMS_API';

						--	EXEC [spa].[WriteApiLog]
						--	--(
						--		@pCompNo = @pMainCompNo,
						--		@pApiName = 'sms_internal',
						--		@pQueryStr = @smsProviderUrl,
						--		@pPostData = @lJson,
						--		@pTranType = 'O',
						--		@pSrc = 'MARY',
						--		@pResponse = '',
						--		@pFailCnt = 0,
						--		@pReferRID = @sRowID,
						--		@pStatus = 'O',
						--		@pActionDt = @dActionDt,
						--		@pType = '',
						--		@pRtnCode = @pErrCode OUTPUT,
						--		@pErrMsg = @pErrMsg OUTPUT;
						--	--)
						END
						/*
						ELSE 
						IF @pSMSProvider = 'SUNPPL' 
						BEGIN
							SET @pStatus = 'O';
							SET @lJson = ''
							SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ ISNULL(@lTel, '') +'&token=4f022cc8c8b0cb221f4082b7cb2d750a&subtype=rollsmary_message';
							IF (@sSunPeopleSender <> '') BEGIN
								SET @lJson = @lJson + '&sender='+@sSunPeopleSender;
							END
							--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
							--SET @lJson = dbo.fn_UrlEncode(@lJson);

							DECLARE @sIsHoldSend char(1) = 'N';
							DECLARE @sTableName varchar(50), @sTableRowID bigint;

							IF @dType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT','SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2')
								AND (SELECT COUNT(1) FROM dbo.eUsrSMSTel eus WHERE eus.wSMSGrp IN (
									'SMS_GRP_SUNPEOPLE_PLACE_CAMBODIA',
									'SMS_GRP_SUNPEOPLE_CUSTWINLOSS_GAMBLERS_TRIP_V2',
									'SMS_GRP_SUNPEOPLE_PLACE_KOREA',
									'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_FOREIGN_AGENT',
									'SMS_GRP_SUNPEOPLE_PLACE_AUSTRALIA',
									'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_GAMBLERS',
									'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_AGENT',
									'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_FOREIGN_GAMBLERS',
									'SMS_GRP_SUNPEOPLE_PLACE_VIETNAM'
								) AND @lTel = eus.wTel AND eus.wStatus <> 'T') > 0
							BEGIN
								SELECT TOP 1 @sTableName = 'eRollTran', @sTableRowID = ert.RowID, @sIsHoldSend = (CASE WHEN ISNULL(emn.RowID,0) = 0 THEN 'Y' ELSE 'N' END)
								FROM dbo.eCustWinLossTran ecwlt
								INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo
								INNER JOIN dbo.mAgentFollow maf ON ert.wAgentCodeIn = maf.wAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''
								INNER JOIN dbo.mDepartment md ON maf.wDeptRid = md.RowID AND md.wCode = 'DEVELOP'
								LEFT JOIN dbo.eMDContactNotes emn ON emn.wRollTranNo = ecwlt.wRollTranNo
								WHERE ecwlt.RowID = @dReferRid AND ecwlt.wPlayType <> 'TEL' AND ecwlt.wPlayType <> 'TEL_RM' AND GETDATE() > '2018-07-01 11:00'
							END

							IF @sIsHoldSend = 'Y' BEGIN
								--HOLD SMS OP#20025 MD戶口入場SUNPEOPLE SMS 優化
								EXEC [spa].[WriteSMSHoldLog]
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
									@pTableName = @sTableName,
									@pTableRowID = @sTableRowID,
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT;
								--)
							END
							ELSE BEGIN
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
						END
						ELSE IF @pSMSProvider = 'SUNPPL_ID' 
						BEGIN
							SET @pStatus = 'O';
							SET @lJson = ''
							SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ '' +'&names=' + ISNULL(@lTel, '') + '&token=007f6c988553e05a49e129099e969a90&subtype=rollsmary_message';
							--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
							--SET @lJson = dbo.fn_UrlEncode(@lJson);
							IF (@sSunPeopleSender <> '') BEGIN
								SET @lJson = @lJson + '&sender='+@sSunPeopleSender;
							END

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
						ELSE IF @pSMSProvider = 'SUNSMS'
						BEGIN
							IF @dType <> 'SMS_ONETIME_PW' BEGIN
								SET @pStatus = 'O';
								SET @lJson = ''
								
								SET @sIndexOfPlus = charIndex('+',@lTel,0)
								SET @slenghtDial = charIndex('-',@lTel,0)
								SET @sDial = SUBSTRING(@lTel,@sIndexOfPlus+1,@slenghtDial-1-@sIndexOfPlus)
								SET @sPhoneNo = SUBSTRING(@lTel,@slenghtDial+1,500)

								IF @dType = 'SMS_STORE' OR  @dType = 'SMS_TRANSFER_CENTRE' OR @dType = 'SMS_MONTHLYINT' BEGIN
									SET @dCompCName = N'戶口理財'
									SET @dCompNo = 9990
								END
								
								SELECT @sDial,@sPhoneNo
								--SET @lJson = @lJson + 'sms_message='+ ISNULL(@lSeqNoMessage,'') + '&dial_code='+ ISNULL(@sDial, '') + '&phone_no='+ISNULL(@sPhoneNo, '')+
								--	'&messageid='+CAST(@pRefRowID AS varchar(30))+'&agent_codein='+@pAgentCodeIn+'&datetime='+CAST(@dSendDateTime AS varchar(20))+'&sms_type='+ISNULL(@dType,'')+
								--	'&company_no='+CAST((CASE WHEN ISNULL(@dCompNo,0) = 0 THEN 95 ELSE @dCompNo END) AS varchar(10))+'&company_name='+
								--	(CASE WHEN ISNULL(@dCompCName,'') = '' THEN N'中央賬房' ELSE @dCompCName END) +'&sms_grp=';
								----+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
								----SET @lJson = dbo.fn_UrlEncode(@lJson);
								--IF @dType NOT IN (
								--				'SMS_CRM_AIRTICKETBOOKING_REMINDER',
								--				'SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER',
								--				'SMS_CRM_CHECKINBOOKING_REMINDER',
								--				'SMS_CRM_FERRYBOOKING_REMINDER',
								--				'SMS_CRM_HELIBOOKING_REMINDER',
								--				'SMS_CRM_LEADINGBOOKING_REMINDER',
								--				'SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER',
								--				'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER',
								--				'SMS_CRM_ROOMBOOKING_COLLECTKEY',
								--				'SMS_CRM_ROOMBOOKING_REMINDER',
								--				'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER',
								--				'SMS_CRM_SHOWBOOKING_REMIND',
								--				'SMS_CRM_SHOWBOOKING_REMINDER',
								--				'SMS_CRM_TOURGUIDEBOOKING_REMINDER',
								--				'SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER') BEGIN
								--EXEC [spa].[WriteApiLog]
								----(
								--	@pCompNo = @pMainCompNo,
								--	@pApiName = 'sms_sunsms',
								--	@pQueryStr = @smsSunSMSUrl,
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
								--END
								--ELSE BEGIN 
								--	SET @pSendSMS = 'N'
								--END
								--)
								
								-----------------------------------
								--  SunFinance V2 Insert Unread Messge Record 
								DECLARE @SMSJson nvarchar(max) = '';

								SELECT @SMSJson = (
									SELECT
											ISNULL(@sDial, '') AS wDialCode,
											ISNULL(@sPhoneNo, '') AS wTel,
											ISNULL(@pAgentCodeIn,'') AS wAgentCodeIn, 
											ISNULL(@pMainCompNo, 95) AS wCompNo,
											CAST(@pRefRowID AS VARCHAR(30)) AS wMessageId,
											--@sMessageID AS wMessageId,
											ISNULL(@dType,'') AS wSMSType
	
									FOR JSON PATH, WITHOUT_ARRAY_WRAPPER 
								);

								EXEC [SUNERP].[spa].[SetProcessFinanceAppsSMS] 'SET_SMS_RECORD', @SMSJson, @pErrCode, @pErrMsg, 0
								-----------------------------------

								-- SunFinance V2 Push notification
								DECLARE @sRunIndex INT = 1, @sRunCnt INT = 0
								IF	(SELECT COUNT(*) 
									 FROM SUNERP.dbo.FinAppRefreshToken fart 
									 WHERE (RIGHT(fart.AppsId, 4) = '|ios' OR RIGHT(fart.AppsId, 8) = '|android')
										AND fart.RecStatus = 'A'
										AND fart.DialCode = @sDial
										AND fart.Tel = @sPhoneNo
									) > 0 
								BEGIN
									SELECT ROW_NUMBER() OVER (ORDER BY fart.AppsId) AS RunID,
										fart.AppsId,
										fart.AppType
									INTO #sTokenList
									FROM SUNERP.dbo.FinAppRefreshToken fart 
									WHERE (RIGHT(fart.AppsId, 4) = '|ios' OR RIGHT(fart.AppsId, 8) = '|android')
										AND fart.RecStatus = 'A'
										AND fart.DialCode = @sDial
										AND fart.Tel = @sPhoneNo

									SELECT 
										@sRunIndex = 1 , 
										@sRunCnt = COUNT(*) 
									FROM #sTokenList

									WHILE @sRunIndex <= @sRunCnt
									BEGIN
										DECLARE @sAppsID VARCHAR(80) = ''
										DECLARE @sAppType VARCHAR(20) = ''

										SELECT @sAppsID = AppsId,
											@sAppType = AppType
										FROM #sTokenList
										WHERE RunID = @sRunIndex
										
										-- 20201229,setsmsdtl push 果下用sms type, get 一get 呢個table 如果係存在就先需要pass messageId
										DECLARE @sMessageID VARCHAR(30) = 0;
										IF (SELECT COUNT(*) FROM SUNERP.dbo.FinAppSMSPushNotification faspn WHERE wSMStype = @dType) > 0
										BEGIN
											SET @sMessageID = CAST(@pRefRowID AS VARCHAR(30))
										END

										SELECT @lJson = (
											SELECT @sAppsID AS appsId,
													--CAST(@pRefRowID AS VARCHAR(30)) AS messageId,
													@sMessageID AS messageId,
													ISNULL(@pLang, 'HKG') AS languageCd,
													@pAgentCodeIn AS agentExternalId,
													ISNULL(@sDial, '') AS countryDialingCd,
													ISNULL(@sPhoneNo, '') AS phoneNo,
													'SMS' AS actionType,
													'' AS extra,
													ISNULL(@dType,'') AS typeCd,
													@sAppType AS appType
											FOR JSON PATH, WITHOUT_ARRAY_WRAPPER 
										);

										EXEC spa.WriteApiLog
										--(
											@pCompNo = @pMainCompNo,
											@pApiName = 'SFAPPS_API_AgentMessage',
											@pQueryStr = @smsSFAppsUrl,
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

										SET @sRunIndex = @sRunIndex + 1
									END
								END
								
								
							END
						END
						ELSE IF @pSMSProvider = 'SMS_SC'
						BEGIN
							--IF @dType <> 'SMS_ONETIME_PW' BEGIN
								SET @lSeqNoMessage = @sMaskMessage;
								SET @pStatus = 'O';
								SET @lJson = ''

								SET @sIndexOfPlus = charIndex('+',@lTel,0)
								SET @slenghtDial = charIndex('-',@lTel,0)
								SET @sDial = SUBSTRING(@lTel,@sIndexOfPlus+1,@slenghtDial-1-@sIndexOfPlus)
								SET @sPhoneNo = SUBSTRING(@lTel,@slenghtDial+1,500)
								
								SET @lJson = '{"prefix":"'+ ISNULL(@sDial, '') + '",' + 
										'"number":"' + ISNULL(@sPhoneNo, '') + '",' +
										'"service":"rollsmary",' +
										'"ref_id":"' + CAST(ISNULL(@sRowID,0) AS VARCHAR(20))+ '",' +
										'"ref_system":"rollsmary",' +
										'"ref_group":"' + @dType+ '",' +
										'"content":{"sms_type":"SMS",
											"message":"' +ISNULL(@lSeqNoMessage,'')+ '"}
										}'
								--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
								--SET @lJson = dbo.fn_UrlEncode(@lJson);
								IF @dType NOT IN ('ACCOUNTTYPE_KEEP',
												'ACCOUNTTYPE_UP',
												'ROLLINGDAILY_V3',
												'ACCOUNTTYPE_REMIND',
												'SMS_CRM_PURCHASE_REMINDER',
												'SMS_CRM_AIRTICKETBOOKING_REMINDER',
												'SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER',
												'SMS_CRM_CHECKINBOOKING_REMINDER',
												'SMS_CRM_FERRYBOOKING_REMINDER',
												'SMS_CRM_HELIBOOKING_REMINDER',
												'SMS_CRM_LEADINGBOOKING_REMINDER',
												'SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER',
												'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER',
												'SMS_CRM_ROOMBOOKING_COLLECTKEY',
												'SMS_CRM_ROOMBOOKING_REMINDER',
												'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER',
												'SMS_CRM_SHOWBOOKING_REMIND',
												'SMS_CRM_SHOWBOOKING_REMINDER',
												'SMS_CRM_TOURGUIDEBOOKING_REMINDER',
												'SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER',
												'SMS_WELCOME_UPAGENT_NOTICE',
												'SMS_WELCOME',
												'SMS_EXPDAILY_V3') BEGIN
								EXEC RollsMary.[spa].[WriteApiLog]
								--(
									@pCompNo = @pMainCompNo,
									@pApiName = 'SMS_SC',
									@pQueryStr = @smsSCSMSUrl,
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
								END
								ELSE BEGIN 
									SET @pSendSMS = 'N'
								END
								--)
							--END
						END*/
						ELSE --UO
						BEGIN
							SET @lSeqNoMessage = @sMaskMessage;

							--IF ((@lSeqNoMessage LIKE N'%V%') OR (@lSeqNoMessage LIKE N'%赖%')) AND @lTel LIKE '%+86%' BEGIN
							--	SET @dRoomId = IIF(@dRoomId = 301, 503, @dRoomId + 400)
							--END

							-- 只發送 +63 電話號碼
							--IF (@dType IN ('SMS_MANUAL'))
							IF (1 = 1)
							BEGIN
								SET @lJson = ''
								SET @lJson = @lJson + '&type=1&returnMode=1&username='+ ISNULL(@smsid,'') + '&password='+ ISNULL(@smspw,'') +'&company=3&number='+ ISNULL(@lTel, '') +'&content='+ ISNULL(@lSeqNoMessage,'')
									+ '&roomId='+ CAST(@dRoomId AS varchar(10)) + '&FromSQL=1&flag='+ISNULL(@lOutputFlag,'2') + '&uuid=' + CAST(@sRowID AS VARCHAR(20)); --+ '&content='+ ISNULL(@lSeqNoMessage,'');
								-- SET @lJson = dbo.fn_UrlEncode(@lJson);
                            
								-- Temp Fix for encoding issue
								-- SET @lJson = REPLACE(REPLACE(REPLACE(REPLACE(@lJson, '%3d', '='), '%26', '&'), '+', '%2B'), ' ', '+');
                            
								DECLARE @sApiName VARCHAR(50)

								SET @sApiName = (CASE WHEN @dType = 'SMS_MONTHLYINT' THEN 'SMS_MTHINT' ELSE 'sms' END)

								--IF @dType NOT IN ('ACCOUNTTYPE_KEEP',
								--					'ACCOUNTTYPE_UP',
								--					'ROLLINGDAILY_V3',
								--					'ACCOUNTTYPE_REMIND',
								--					'SMS_CRM_PURCHASE_REMINDER',
								--					'SMS_CRM_AIRTICKETBOOKING_REMINDER',
								--					'SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER',
								--					'SMS_CRM_CHECKINBOOKING_REMINDER',
								--					'SMS_CRM_FERRYBOOKING_REMINDER',
								--					'SMS_CRM_HELIBOOKING_REMINDER',
								--					'SMS_CRM_LEADINGBOOKING_REMINDER',
								--					'SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER',
								--					'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER',
								--					'SMS_CRM_ROOMBOOKING_COLLECTKEY',
								--					'SMS_CRM_ROOMBOOKING_REMINDER',
								--					'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER',
								--					'SMS_CRM_SHOWBOOKING_REMIND',
								--					'SMS_CRM_SHOWBOOKING_REMINDER',
								--					'SMS_CRM_TOURGUIDEBOOKING_REMINDER',
								--					'SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER',
								--					'SMS_WELCOME_UPAGENT_NOTICE',
								--					'SMS_WELCOME',
								--					'SMS_EXPDAILY_V3') 
								IF @dType IN (
									'SMS_STORE',
									'SMS_ROLLING_CASH_RTN',
									'SMS_ROLLING_CASH',
									'SMS_TRANSFER_CENTRE',
									'SMS_AGENTUPD',
									'SMS_IOU',
									'SMS_CHIPI',
									'SMS_IOURTN',
									'SMS_CREDIT',
									'SMS_WELCOME_UPAGENT_NOTICE',
									'SMS_WELCOME',
									
									'TABLEROLL',
									'PITTRAN_TABLEROLL',

									'MTB_TELB_AGENT_WEBPW',
									'MTB_TELB_AGENT_RESET_WEBPW',
									'MTB_TELB_WALLET',
									'MTB_TELB_NEWCUSTOMER',
									'MTB_TELB_RESENDPW',
									'MTB_TELB_RESETPW',
									'MTB_TELB_WALLET_AGENT_ASSIGN_POINT',
									'MTB_TELB_WALLET_CUST_FUND_OUT',
									'MTB_TELB_STARTBET',
									
									'SMS_MANUAL',
									'SMS_SETTLE_TRAN_INSTANT', --OP#530 即出訊息
									'SMS_MONTH_END_SETTLE_COMPLEX' -- OP#530 綜合出佣訊息
								)
								BEGIN
									--EXEC [spa].[WriteApiLog]
									--	@pCompNo = @pMainCompNo,
									--	@pApiName = @sApiName,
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

									--SMS
									--EXEC [SUNERP].[spa].[WriteApiLog]
									--	@pCompNo = @pMainCompNo,
									--	@pApiName = 'sms_access_you',
									--	@pQueryStr = 'https://basic.accessyou-api.com/sms/sendsms-utf8-senderid.php',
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

									--Apps
									DECLARE @vXML XML

									SELECT @vXML=
									(SELECT @lTel		AS Tel,
											@pLang		AS Lang
									FOR XML RAW('Record'), ROOT('DataSet'))

									EXEC spa.SetQueProcs @pProcsType = 'FCM',             -- varchar(50)
														 @pSpParamXML = @vXML,          -- xml
														 @pErrCode = @pErrCode OUTPUT, -- int
														 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
								END
								ELSE BEGIN 
									SET @pSendSMS = 'N'
								END
								--)
								SET @pSMSProvider = 'UO';
							END
							ELSE BEGIN 
								SET @pSendSMS = 'N'
							END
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
			--IF (@pSMSProvider = 'SUNSMS' AND @dType <> 'SMS_ONETIME_PW') OR  @pSMSProvider <> 'SUNSMS' BEGIN

			INSERT INTO [dbo].[eSMSDtl] (RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang, wSeqNo, wAppsID, wAppsStatus
				,wAppReadStatus, wSendSMS, wSMSProvider)
				VALUES (@sRowID, @pRefRowID, @pAgentCodeIn, @pTel, @pSendDateTime, @pStatus, @pTranID, @pReportDateTime, @pDoneDateTime, @pLang, @pSeqNo, @pAppsID, @pAppsStatus
					,@pAppReadStatus, @pSendSMS, @pSMSProvider);
			--END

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

	IF OBJECT_ID('tempdb..#sTokenList') IS NOT NULL
	DROP TABLE #sTokenList
END








GO
