SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

/****85- eSMSDtl ****/
CREATE PROCEDURE [spa].[SetSMSDtl]
(
	@pRefRowID        BIGINT,
	@pAgentCodeIn     VARCHAR(14),
	@pTel             VARCHAR(500),
	@pSendDateTime    DATETIME2,
	@pStatus          VARCHAR(5),
	@pTranID          VARCHAR(1000),
	@pReportDateTime  DATETIME2,
	@pDoneDateTime    DATETIME2,
	@pLang            VARCHAR(5),
	@pSeqNo           VARCHAR(20),
	@pAppsID          VARCHAR(50),
	@pAppsStatus      CHAR(1),
	@pAppReadStatus   CHAR(1),
	@pSendSMS         VARCHAR(1),
	@pOutputFlag	  VARCHAR(1),		--- 0 -SMS, 1 - Push, 2 - SMS+Push
	@pSMSProvider     VARCHAR(10),
	@pSender		  VARCHAR(50) = '',
	@pIsExpiredSMS    CHAR(1) = 'N',
	@pExtraPostData	  NVARCHAR(MAX) = '',

	@pMainCompNo	  INT,
	@pResend		  VARCHAR(1) = 'N',
	@pErrCode		  INT = 0 OUTPUT,
	@pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'SMSDtl', -- For RowID
	    @sBeginTranCount		INT = 0,	     
	    @sRowID					BIGINT = 0,
		@sUseJsonForSunppl		CHAR(1) = 'Y';

	--Declare @pOutputFlag varchar(1)='2'
	-- For edmx
	--SELECT @sRowID AS RowId;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @lWrittenLang varchar(50) = '', @lRefRowID bigint, @lRoomId smallint, @lRtn bigint, @lSendYear int, @lSnedMth int, @lSeqNoMessage nvarchar(MAX) = '',
			@lMessage	  nvarchar(MAX), @lGunterInfo varchar(1000) = '', @lAppsCnt int = 0, @lPushType varchar(100) = 'PUSH_', @lJson nvarchar(max) = '',
			@lTel		  nvarchar(500),  @lOutputFlag varchar(1), 
			@smsProvider  varchar(100), @smsProviderUrl varchar(500),@smsSunPeopleUrl varchar(500),@smsSunSMSUrl varchar(500),@smsSCSMSUrl varchar(500), @smsSFAppsUrl VARCHAR(500),
			@smsid nvarchar(100), @smspw nvarchar(500), @smsFrom nvarchar(500),
			@dRowId		  bigint, @dSendDateTime datetime2, @dType varchar(50), @dRoomId smallint, @dMessage nvarchar(MAX), @dReferRid bigint, 
			@dCompNo int,  @dCompCName nvarchar(30), @dActionDt datetime2,
			@cRegId		  varchar(500), @cAgentCodeIn varchar(14), @articleV2SunPeopleUrl varchar(500),
			@sBubbleColor	VARCHAR(7) = '';

	DECLARE @sSunPeopleSender varchar(50) = ''

	DECLARE @sDial nvarchar(10), @sPhoneNo nvarchar(500)

								DECLARE @slenghtDial int
								DECLARE @sIndexOfPlus int

	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

	--SELECT @lWrittenLang = wWrittenLang FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
	SELECT TOP 1 @dRowId = s.RowID, @dSendDateTime = s.SendDateTime, @dType = s.Type, @dRoomId = ISNULL(s.RoomId,40), @dMessage = Message, 
    	@dReferRid = s.ReferRid, @dCompNo = ISNULL(s.CompNo,95) ,@dActionDt = s.ActionDt, @dCompCName = mc.wCName
		FROM dbo.SMS s 
		LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = ISNULL(s.CompNo,95)
		WHERE s.RowID = @pRefRowID;

	IF @dType = 'DAILY_COMP_IOU_NOTICE' BEGIN
		SET @dActionDt = (DATEADD(HOUR,8,CAST(CAST(dbo.fnUTC8Now() AS DATE) AS DATETIME2(7))))
	END

	--SET @lWrittenLang = CASE WHEN @dType LIKE 'SMS_TELB_%' THEN '' ELSE @pLang END;
	--SET @pLang = CASE WHEN @lWrittenLang = '' THEN 'HKG' ELSE @lWrittenLang END;

	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END
	BEGIN TRY
		IF @dRowId IS NOT NULL
		BEGIN
			SELECT TOP 1 @smsProvider = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PROVIDER';
			SELECT TOP 1 @smsProviderUrl = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PROVIDER_URL';
			SELECT TOP 1 @smsSunPeopleUrl = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNPEOPLE_JSON_URL';
			SELECT TOP 1 @smsSunSMSUrl = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNSMS_URL';
			SELECT TOP 1 @articleV2SunPeopleUrl = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'ARTICLE_V2_SUNPEOPLE_URL';
			SELECT TOP 1 @smsSFAppsUrl = ItemValue FROM SUNERP.dbo.SysTable WHERE ItemType IN ('SYS','COMP_CTRL') AND ItemCode = 'SFBO_API_URL';

			SELECT TOP 1 @smsid = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_ID';
			SELECT TOP 1 @smspw = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PW';
			SELECT TOP 1 @smsFrom = wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_FROM';
			SET @lTel = RollsMary.dbo.fnTrim(@pTel);
			SET @lOutputFlag = @pOutputFlag;

			IF @smsProvider = 'UO'
			BEGIN
				SET @lRoomId = ISNULL(@dRoomId, 100);				
				--IF @dType NOT LIKE 'SMS_OPERATE_%'
				--BEGIN
				--	IF ISNULL(@pSeqNo, '') = ''
				--	BEGIN
				--		SELECT @lSendYear = YEAR(@dSendDateTime), @lSnedMth = MONTH(@dSendDateTime);
				--		EXEC RollsMary.spa.GetSmsSeqNo
				--		--(
				--			@pYear 			= @lSendYear,
				--			@pMonth 		= @lSnedMth,
				--			@pRoomId 		= @lRoomId,
				--			@pTel 			= @pTel,
				--			@rtn 			= @lRtn OUTPUT
				--		--)

				--		SET @pSeqNo = (CASE WHEN @lRoomId = 100 THEN '' ELSE CAST(@lRoomId AS VARCHAR(10)) + '-' END) + CONVERT(VARCHAR(7), @dSendDateTime, 120)
				--					  + CAST(@lRtn AS VARCHAR(20));
				--	END
				--END

				-- Show the Sequense on the message top
                -- 100 - need not show site name
				--IF (SELECT TOP 1 wValue FROM RollsMary.dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SHOW_SMS_SEQNO') = 'Y' 
				--BEGIN
				--	IF (SELECT TOP 1 wValue FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'ON_TELB') = 'Y' BEGIN
				--	-- Tranditional Chinese to Simplified Chinese
				--		IF @pLang = 'CHN'
				--			SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'会计' WHEN 102 THEN N'環球貴賓會户口理财' END + CHAR(13)+CHAR(10);
				--		ELSE
				--			SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'會計' WHEN 102 THEN N'環球貴賓會戶口理財' END + CHAR(13)+CHAR(10);
				--	END ELSE BEGIN
				--		IF @pLang = 'CHN'
				--			SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'会计' WHEN 102 THEN N'太阳城户口理财' END + CHAR(13)+CHAR(10);
				--		ELSE
				--			SET @lSeqNoMessage = CASE @lRoomId WHEN 15 THEN N'會計' WHEN 102 THEN N'太陽城戶口理財' END + CHAR(13)+CHAR(10);
				--	END
				--END

				SET @lMessage = @dMessage;
				IF (SELECT TOP 1 wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_MULTLANG') = 'Y' AND @dType NOT IN ('SMS_ROLLDAILY', 'SMS_IOUWARN')
					SELECT TOP 1 @lMessage = Message FROM dbo.SMSMessage WHERE RefRowID = @pRefRowID AND Lang = @pLang;

				SET @lSeqNoMessage = CONCAT(ISNULL(@lSeqNoMessage, ''), ISNULL(@lMessage, ''));

				IF @pResend = 'Y' BEGIN
					SET @lSeqNoMessage = (CASE @pLang WHEN 'HKG' THEN N'[手動重發] ' WHEN 'CHN' THEN N'[手动重发] ' ELSE N'[Manual Resend] ' END) + @lSeqNoMessage
				END
				-- USE APP NOTIFICATION
				/*
				IF ISNULL(@pAppsID, '') <> ''
				BEGIN
					SET @pSMSProvider = 'GCM';
					SELECT @lAppsCnt = COUNT(1) FROM RollsMary.dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S');
					IF @lAppsCnt > 0 AND @dRowId IS NOT NULL
					BEGIN
						SELECT @lGunterInfo = ',"wGunterLogin":"' + ISNULL(wGunterLogin, '') +'","wGunterPassword":"' + ISNULL(wGunterPassword, '') +'"'
							FROM RollsMary.dbo.eOperateTranDtl AS otd 
								 INNER JOIN RollsMary.dbo.eOperateTranComp AS otc ON otd.wOperateTranRID = otc.wOperateTranRID 
								 INNER JOIN RollsMary.dbo.mOperateComp AS oc ON otc.wOperateCompRID = oc.RowID 
							WHERE oc.wMain = 1 AND otd.RowID = @dReferRid;
					END

					SET @lPushType = @lPushType + @dType;

					DECLARE curOpApps CURSOR FOR 
					SELECT wRegistrationID FROM RollsMary.dbo.eAppsRegistrationInfo WHERE wAgentCodeIn = @pAgentCodeIn AND wAppsID = @pAppsID AND wStatus IN ('A','S')
					OPEN curOpApps 
					FETCH NEXT FROM curOpApps INTO @cRegId
					WHILE @@FETCH_STATUS = 0 BEGIN
						SET @lJson = ''
						SET @lJson = @lJson + '{"wMessage":"'+ ISNULL(@lSeqNoMessage,'') + '","wType":"' + ISNULL(@lPushType,'') + '","wSmsDtlRID":"' + CAST(@sRowID AS VARCHAR(20)) + '"' + @lGunterInfo +'}';
						EXEC spa.WriteApiLog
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

						INSERT INTO RollsMary.dbo.eAppsPushNotificationDtl (wAppsID, wDate, wCurDateTime, wAgentCodeIn, wRegistrationID, wType, wMessage, wPushData, wStatus)
							VALUES ('RollexOperate', CAST(GETDATE() AS DATE), GETDATE(), @pAgentCodeIn, @cRegId, @lPushType, @lSeqNoMessage, @lJson, 'C1');

    					FETCH NEXT FROM curOpApps INTO @cRegId
					END 
					CLOSE curOpApps
					DEALLOCATE curOpApps
				END*/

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

					-- SunSupreme OTP 改為AWS 發送
					--IF @dType IN ('SFV2_ONETIME_PASSWORD') AND @lTel = '+853-66121545'
					--BEGIN
					--	SET @pSMSProvider = 'SMS_SS_AWS'
					--END

					-- Sender from SMSFlowSet
					IF ISNULL(@pSender, '') <> ''
					BEGIN
					    SET @sSunPeopleSender = @pSender;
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
							SET @sBubbleColor = ''

							---------------- OP#39492 客人入場/加彩/離場SMS按條件加入底色 ----------------
							IF @dType IN ('PITTRAN_CHECKIN', 'PITTRAN_CHECKOUT') AND EXISTS (
								SELECT 1
								FROM dbo.UsrSMSTel t
								INNER JOIN dbo.UsrSMSGroup g ON t.SMSGrp = g.SMSGrp
								WHERE g.SMSType = 'PITTRAN' 
									AND g.CompNo IN (21, 80, 90, 61, 23, 50, 29, 26, 70, 16, 27, 40, 10, 86, 25, 85)
									AND @pTel LIKE CONCAT('%', t.Tel, '%'))
							BEGIN
								IF (
									SELECT COUNT(1)
									FROM RollsMary.dbo.mAgentFollow f
									INNER JOIN Rollsmary.dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = f.wOrgRID AND mafd.wStatus = f.wStatus AND mafd.wYearMth = f.wYearMth
									INNER JOIN Rollsmary.dbo.mDepartment AS md ON md.RowID = f.wDeptRid
									INNER JOIN RollsMary.dbo.mTeam mt ON mt.RowID = f.wTeamRid
									WHERE f.wStatus <> 'T' AND f.wAgentCodeIn = @pAgentCodeIn AND mt.wName <> N'客戶推廣-C' AND f.wYearMth = ''
								) = 0
								BEGIN 
									SET @sBubbleColor = '#FEF6E6'
								END 
								ELSE BEGIN
									SET @sBubbleColor = ''
								END 
							END
							--------------------------------------------------------------------------------

							IF (@sUseJsonForSunppl = 'Y')
							BEGIN
								SET @lJson = (
									SELECT 
											ISNULL(@lSeqNoMessage,'') AS [text],
											ISNULL(@lTel, '') AS group_id,
											'4f022cc8c8b0cb221f4082b7cb2d750a' AS token,
											'rollsmary_message' AS subtype,
											IIF(ISNULL(@sSunPeopleSender, '') <> '', @sSunPeopleSender, NULL) AS sender,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#FFE9E9', @sBubbleColor) AS bubble_color,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#D55C5C', NULL) AS text_color,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#D55C5C', NULL) AS ts_color
									FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
								);

								IF (ISNULL(@pExtraPostData, '') <> '')
								BEGIN
									SET @lJson = dbo.fnSimpleMerge2Json(@lJson, @pExtraPostData);				    
								END
							END
							ELSE
							BEGIN
							    SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ ISNULL(@lTel, '') +'&token=4f022cc8c8b0cb221f4082b7cb2d750a&subtype=rollsmary_message';
								IF (@sSunPeopleSender <> '') BEGIN
									SET @lJson = @lJson + '&sender='+@sSunPeopleSender;
								END

								IF (ISNULL(@pIsExpiredSMS, 'N') = 'Y')
								BEGIN
									SET @lJson = @lJson + '&bubble_color=' + @sBubbleColor + '&text_color=#D55C5C&ts_color=#D55C5C';
								END
							END

							--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
							--SET @lJson = dbo.fn_UrlEncode(@lJson);

							DECLARE @sIsHoldSend char(1) = 'N';
							DECLARE @sTableName varchar(50), @sTableRowID bigint;

							IF @dType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT','SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2')
								AND (SELECT COUNT(1) FROM RollsMary.dbo.eUsrSMSTel eus WHERE eus.wSMSGrp IN (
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
								FROM dbo.PitTran ecwlt
								INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = ecwlt.RollTranNo
								INNER JOIN RollsMary.dbo.mAgentFollow maf ON ert.wAgentCodeIn = maf.wAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''
								INNER JOIN RollsMary.dbo.mDepartment md ON maf.wDeptRid = md.RowID AND md.wCode = 'DEVELOP'
								LEFT JOIN RollsMary.dbo.eMDContactNotes emn ON emn.wRollTranNo = ecwlt.RollTranNo
								WHERE ecwlt.RowID = @dReferRid AND ecwlt.PlayType <> 'TEL' AND ecwlt.PlayType <> 'TEL_RM' AND GETDATE() > '2018-07-01 11:00'
							END

							IF @sIsHoldSend = 'Y' BEGIN
								--HOLD SMS OP#20025 MD戶口入場SUNPEOPLE SMS 優化
								EXEC spa.WriteSMSHoldLog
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
								EXEC spa.WriteApiLog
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

							IF (@sUseJsonForSunppl = 'Y')
							BEGIN
							    SET @lJson = (
									SELECT 
											ISNULL(@lSeqNoMessage,'') AS [text],
											'' AS group_id,
											ISNULL(@lTel, '') AS names,
											'007f6c988553e05a49e129099e969a90' AS token,
											'rollsmary_message' AS subtype,
											IIF(ISNULL(@sSunPeopleSender, '') <> '', @sSunPeopleSender, NULL) AS sender,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#FFE9E9', NULL) AS bubble_color,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#D55C5C', NULL) AS text_color,
											IIF(ISNULL(@pIsExpiredSMS, 'N') = 'Y', '#D55C5C', NULL) AS ts_color
									FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
								);

								IF (ISNULL(@pExtraPostData, '') <> '')
								BEGIN
									SET @lJson = dbo.fnSimpleMerge2Json(@lJson, @pExtraPostData);				    
								END
							END
							ELSE
								BEGIN
									SET @lJson = @lJson + 'text='+ ISNULL(@lSeqNoMessage,'') +'&group_id='+ '' +'&names=' + ISNULL(@lTel, '') + '&token=007f6c988553e05a49e129099e969a90&subtype=rollsmary_message';
								--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
								--SET @lJson = dbo.fn_UrlEncode(@lJson);
								IF (@sSunPeopleSender <> '') BEGIN
									SET @lJson = @lJson + '&sender='+@sSunPeopleSender;
								END

								IF (ISNULL(@pIsExpiredSMS, 'N') = 'Y')
								BEGIN
									SET @lJson = @lJson + '&bubble_color=#FFE9E9&text_color=#D55C5C&ts_color=#D55C5C';
								END
							END							

							EXEC spa.WriteApiLog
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
						ELSE IF @pSMSProvider IN ('ARTICLE_V2', 'ARTICLE_V2_ID') 
						BEGIN
							SET @pStatus = 'O';
							SET @lJson =
							(
								SELECT '007f6c988553e05a49e129099e969a90'                                                        AS token,
									   IIF(ISNULL(@sSunPeopleSender, '') <> '', @sSunPeopleSender, NULL)                         AS sender,
									   IIF(@pSMSProvider = 'ARTICLE_V2_ID', ISNULL(@lTel, ''), '')                               AS names,
									   IIF(@pSMSProvider = 'ARTICLE_V2', ISNULL(@lTel, ''), '')                                  AS group_id,
									   base.title                                                                                AS title,
									   base.title_font_color                                                                     AS title_font_color,
									   base.title_bg_color                                                                       AS title_bg_color,
									   FORMAT(SYSDATETIMEOFFSET() AT TIME ZONE 'Taipei Standard Time', 'yyyy-MM-dd hh:mm UTC+8') AS time,
									   (
										   SELECT article.title              AS title,
												  article.title_font_color   AS title_font_color,
												  article.title_bg_color     AS title_bg_color,
												  article.image_url          AS image_url,
												  ISNULL(@lSeqNoMessage, '') AS preview,
												  ISNULL(@lSeqNoMessage, '') AS body
										   FROM
											   OPENJSON(@pExtraPostData)
											   WITH
											   (
												   title NVARCHAR(MAX) '$._article.title',
												   title_font_color NVARCHAR(MAX) '$._article.title_font_color',
												   title_bg_color NVARCHAR(MAX) '$._article.title_bg_color',
												   image_url NVARCHAR(MAX) '$._article.image_url'
											   ) AS article
										   FOR JSON PATH, INCLUDE_NULL_VALUES
									   )                                                                                         AS articles
								FROM
									OPENJSON(@pExtraPostData)
									WITH
									(
										title NVARCHAR(MAX) '$._base.title',
										title_font_color NVARCHAR(MAX) '$._base.title_font_color',
										title_bg_color NVARCHAR(MAX) '$._base.title_bg_color'
									) AS base
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
							);

							IF (ISNULL(@lJson, '') = '')
							BEGIN
								SET @pErrMsg = 'Json is empty. @pExtraPostData must be set correctly when using ARTICLE_V2 API';
								SET @pErrCode = 999;
							    RAISERROR(@pErrMsg, 16, 1);
							END

							EXEC spa.WriteApiLog
							--(
								@pCompNo = @pMainCompNo,
								@pApiName = 'sms_v2article',
								@pQueryStr = @articleV2SunPeopleUrl,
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
						END;
						ELSE IF @pSMSProvider = 'SUNSMS'
						BEGIN
							--IF @dType <> 'SMS_ONETIME_PW' BEGIN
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
								----2021-03-02 OP#43046 暫停同步查數易APPS API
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
								--EXEC spa.WriteApiLog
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
								----)
								--END
								--ELSE BEGIN 
								--	SET @pSendSMS = 'N'
								--END
								-----------------------------------
								-- SunFinance V2 Insert Unread Messge Record 
								DECLARE @SMSJson nvarchar(max) = '';

								SELECT @SMSJson = (
									SELECT
											ISNULL(@sDial, '') AS wDialCode,
											ISNULL(@sPhoneNo, '') AS wTel,
											ISNULL(@pAgentCodeIn, '') AS wAgentCodeIn, 
											ISNULL(@pMainCompNo, 95) AS wCompNo,
											CAST(@pRefRowID AS VARCHAR(30)) AS wMessageId,
											--@sMessageID AS wMessageId,
											ISNULL(@dType,'') AS wSMSType
									FOR JSON PATH, WITHOUT_ARRAY_WRAPPER 
								);

								EXEC [SUNERP].[spa].[SetProcessFinanceAppsSMS] 'SET_SMS_RECORD', @SMSJson,'INTERNATIONAL', @pErrCode, @pErrMsg, 0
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

										EXEC Rollsmary.spa.WriteApiLog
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

							--END
						END
						ELSE IF @pSMSProvider = 'SMS_SC'
						BEGIN

								SET @lSeqNoMessage = @sMaskMessage;
							--IF @dType <> 'SMS_ONETIME_PW' BEGIN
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
												'SMS_WELCOME') BEGIN
								EXEC [spa].[WriteApiLog]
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
								--)
								END
								ELSE BEGIN 
									SET @pSendSMS = 'N'
								END
							--END
						END
						ELSE IF @pSMSProvider = 'SMS_SS_AWS' -- SunSupreme OTP
						BEGIN
							SET @lSeqNoMessage = @sMaskMessage;
							IF ((@lSeqNoMessage LIKE N'%V%') OR (@lSeqNoMessage LIKE N'%赖%')) AND @lTel LIKE '%+86%' BEGIN
								SET @dRoomId = IIF(@dRoomId = 301, 503, @dRoomId + 400)
							END

							SET @lJson = ''
							SET @lJson = @lJson + '&type=1&returnMode=1&username='+ ISNULL(@smsid,'') + '&password='+ ISNULL(@smspw,'') +'&company=3&number='+ ISNULL(@lTel, '') +'&content='+ ISNULL(@lSeqNoMessage,'')
								+ '&roomId='+ CAST(@dRoomId AS varchar(10)) + '&FromSQL=1&flag='+ISNULL(@lOutputFlag,'2') + '&uuid=' + CAST(@sRowID AS VARCHAR(20)); --+ '&content='+ ISNULL(@lSeqNoMessage,'');
							-- SET @lJson = dbo.fn_UrlEncode(@lJson);

 							EXEC spa.WriteApiLog
								@pCompNo = @pMainCompNo,
								@pApiName = 'SMS_SS_AWS',
								@pQueryStr = @smsProviderUrl,
								@pPostData = @lJson,
								@pTranType = 'O',
								@pSrc = 'SS',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRowID,
								@pStatus = 'O',
								@pActionDt = @dActionDt,
								@pType = '',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT;
					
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
								--					'SMS_WELCOME') 
								IF @dType IN (
									'SMS_STORE',
									--'SMS_ROLLING_CASH_RTN',
									'SMS_ROLLING_CASH',
									'SMS_TRANSFER_CENTRE',
									'SMS_AGENTUPD',
									'SMS_IOU',
									--'SMS_CHIPI',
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
									'AGENT_NEW_AUTH',　-- OP#530 新增授權人
									'IOUWARN_V2' -- OP#530 欠M信息
								)
								BEGIN

									--SMS
									--EXEC spa.WriteApiLog
									----(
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

									EXEC RollsMary.spa.SetQueProcs @pProcsType = 'FCM',             -- varchar(50)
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
							ELSE 
							BEGIN 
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
			-- OTP no need insert smsDtl
			IF (@pSMSProvider = 'SUNSMS' AND @dType NOT IN ('SMS_ONETIME_PW', 'SFV2_ONETIME_PASSWORD')) OR  @pSMSProvider <> 'SUNSMS' 
			BEGIN 
				INSERT INTO dbo.SMSDtl (RowID, RefRowID, AgentCodeIn,Tel, SendDateTime, RecStatus, TranID, ReportDateTime, DoneDateTime, Lang, SeqNo, AppsID, AppsStatus
				,AppReadStatus, SendSMS, SMSProvider)
				VALUES (@sRowID, @pRefRowID, @pAgentCodeIn, @pTel, @pSendDateTime, @pStatus, @pTranID, @pReportDateTime, @pDoneDateTime, @pLang, @pSeqNo, @pAppsID, @pAppsStatus
					,@pAppReadStatus, @pSendSMS, @pSMSProvider);
			END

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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END











GO
