SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetRequestId]
	
	
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pProcessType VARCHAR(50),
	@pOtpPwd VARCHAR(8),
	@pJsonStr NTEXT,
	@pErrCode INT OUTPUT
	
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@sAaatRowId BIGINT = 0,
		@spostdata NVARCHAR(1000),
		@sNow DATETIME2(7),
		@sPhone VARCHAR(25) = CONCAT(@pDialCode, @pTel)


		SET @sNow = dbo.fnUTC8Now();

	-- Apple/Google 的 Testing Account 都用 9999 做 OTP
	IF(@sPhone IN ('85291234567'))
	BEGIN
	    SET @pOtpPwd = '9999';
	END
	
	--檢查電話是否存在
	IF EXISTS(SELECT aau.DialCode, aau.Tel FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel)
		BEGIN
			-- Deactive all otp
			UPDATE [dbo].[AgentAppAuthTran] SET Status = 'F' WHERE DialCode = @pDialCode AND Tel = @pTel AND Status = 'O'

			--寫入資料
			INSERT INTO [dbo].[AgentAppAuthTran]
				([DialCode],[Tel],[ProcessType],[OneTimePassword], [JsonStr], [Status], [CrtdDT], [UpdDT])
			VALUES
			    (@pDialCode, @pTel, @pProcessType,@pOtpPwd, @pJsonStr, 'O', @sNow, @sNow)

			
			-- 檢查是否有寫入成功
			SELECT @sAaatRowId = aaat.RowID FROM dbo.AgentAppAuthTran aaat 
						WHERE aaat.DialCode =@pDialCode AND 
								aaat.Tel = @pTel AND 
								aaat.OneTimePassword = @pOtpPwd AND 
								aaat.CrtdDT = @sNow AND 
								aaat.ProcessType = @pProcessType

			IF (@sAaatRowId IS NOT NULL)
				BEGIN
					SET @pErrCode = 0
				END
			ELSE
				BEGIN
					SET @pErrCode = 1012 -- ERR_OTP_INSERT_FAILED OTP寫入失敗
				END
		END		
	ELSE IF(@pProcessType = 'register_agent')
		BEGIN
		IF EXISTS(	SELECT 1 FROM Rollsmary.dbo.eUsrSMSTel eust INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wDialCode = @pDialCode AND eust.wTel = @pTel AND eust.wStatus <>'T' AND ma.wStatus IN ('A', 'I') AND ma.wType IN ('AGENT','AUTH'))
			BEGIN
				-- Deactive all otp
				UPDATE [dbo].[AgentAppAuthTran] SET Status = 'F' WHERE DialCode = @pDialCode AND Tel = @pTel AND Status = 'O'
				--寫入資料
				INSERT INTO [dbo].[AgentAppAuthTran]
					([DialCode],[Tel],[ProcessType],[OneTimePassword], [JsonStr],[Status], [CrtdDT], [UpdDT])
				VALUES
					(@pDialCode, @pTel, @pProcessType,@pOtpPwd, @pJsonStr, 'O', @sNow, @sNow)
				-- 檢查是否有寫入成功
				SELECT @sAaatRowId = aaat.RowID FROM dbo.AgentAppAuthTran aaat 
						WHERE aaat.DialCode =@pDialCode AND 
								aaat.Tel = @pTel AND 
								aaat.OneTimePassword = @pOtpPwd AND 
								aaat.CrtdDT = @sNow AND 
								aaat.ProcessType = @pProcessType

				IF (@sAaatRowId IS NOT NULL)
					BEGIN
						SET @pErrCode = 0
					END
				ELSE
					BEGIN
						SET @pErrCode = 1012 -- ERR_OTP_INSERT_FAILED OTP寫入失敗
					END
			END
		ELSE
			BEGIN		
				SET @pErrCode = 1010 -- ERR_TEL_NOT_EXISTS 
			END
		END
	ELSE
		BEGIN		
			SET @pErrCode = 1010 -- ERR_TEL_NOT_EXISTS 
		END
	
	IF(@pErrCode = 0)
		BEGIN
			DECLARE @sContent NVARCHAR(1000) = CONCAT(N'親愛的星匯會客戶，這是您的一次性密碼(OTP) ', @pOtpPwd, N'，五分鐘內有效，請勿透露他人。');

			-- SetProcessSMS
			BEGIN
				DECLARE @sSmsXML XML,
						@sSmsMsgXML XML,
						@sSmsTelDtlXML XML,
						@sPhone_SMS_Format VARCHAR(25) = CONCAT('+', @pDialCode, '-', @pTel),
						--@pErrCode INT,
						@pErrMsg NVARCHAR(200),
						@sSmsDtlRid BIGINT = 0

				DECLARE @sRtn TABLE
				(
					RowID BIGINT
				);

				-- Search an Agent
				SELECT TOP (1)
					   ma.*
				INTO #sTmpAgent
				FROM RollsMary.dbo.eUsrSMSTel eust
					INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = eust.wAgentCodeIn
				WHERE eust.wSMSGrp = 'TEL_GRP_APP'
					  AND eust.wDialCode = @pDialCode
					  AND eust.wTel = @pTel
					  AND eust.wStatus <> 'T'
					  AND ma.wStatus IN ( 'A', 'I' )
					  AND ma.wType IN ( 'AGENT', 'AUTH' )
				ORDER BY ma.wAgentLevel;

				SET @sSmsXML =
				(
					SELECT 0 AS RowID,
						   95 AS wCompNo,
						   '9500000001' AS wCageCodeIn,
						   @sNow AS wDate,
						   @sNow AS wCurDateTime,
						   1 AS wShift,
						   CONCAT(ma.wAgentCodeIn, ';') AS wSendGrp,
						   @sContent AS wMessage, -- TODO
						   @sNow AS wSendDateTime,
						   'RS_APP_OTP' AS wType,
						   ma.wLineGrp AS wLineGrp,
						   'Q' AS wStatus,
						   '1000000000' AS wUpdBy,
						   @sNow AS wUpdDt,
						   '' AS wRelatedAgentCodeIn,
						   'N' AS wIsSentUpLvl,
						   FORMAT(@sNow, 'yyyyMMddHHmmssfff') AS wBatchNo,
						   ma.wAgentLevel AS wAgentLevel,
						   @sAaatRowId AS wReferRid,
						   'AGENT' AS wSendType
					FROM #sTmpAgent ma
					ORDER BY ma.wAgentLevel
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				SET @sSmsMsgXML =
				(
					SELECT 0 AS wRefRowID,
						   IIF(ISNULL(sta.wWrittenLang, '') = '', 'HKG', sta.wWrittenLang) AS wLang,
						   @sContent AS wMessage
					FROM #sTmpAgent AS sta
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				SET @sSmsTelDtlXML =
				(
					SELECT IIF(ISNULL(sta.wWrittenLang, '') = '', 'HKG', sta.wWrittenLang) AS wLang,
						   @sPhone_SMS_Format AS wTelNo
					FROM #sTmpAgent AS sta
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				INSERT INTO @sRtn
				EXEC RollsMary.spa.SetProcessSMS @pSmsXML = @sSmsXML,             -- xml
									   @pSmsMsgXML = @sSmsMsgXML,       -- xml
									   @pSmsTelDtlXML = @sSmsTelDtlXML, -- xml
									   @pActionType = 'I',              -- char(1)
									   @pMainCompNo = 95,               -- int
									   @pNonceToken = '',               -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT,    -- int
									   @pErrMsg = @pErrMsg OUTPUT;      -- nvarchar(200)

				IF (@pErrCode <> 0) RAISERROR(@pErrMsg, 16, 1);

				SELECT @sSmsDtlRid = sr.RowID FROM @sRtn AS sr;

				DROP TABLE IF EXISTS #sTmpAgent;
			END
			/*Write success, Send SMS*/			
			--SET @spostdata = CONCAT('number=', @sPhone,'&content=OTP: ',@pOtpPwd,N' 五分鐘內有效');
			--SET @spostdata = CONCAT('number=', @sPhone,N'&content=', @sContent);
			--EXEC [SUNERP].[spa].[WriteApiLog]
			--				@pCompNo = 99,
			--				@pApiName = 'sms_Vonage',
			--				@pQueryStr = '',
			--				--@pPostData = @spostdata, --if send sms, uncomment here,pls.
			--				@pTranType = 'O',
			--				@pSrc = 'MARY',
			--				@pResponse = '',
			--				@pFailCnt = 0,
			--				@pReferRID = @sSmsDtlRid,
			--				@pStatus = 'O',
			--				@pActionDt = NULL,
			--				@pType = '';
			
		END

		/* Write data to SUNERP_SyncLog.dbo.ApiLog 
			SELECT *
			FROM SUNERP_SyncLog.dbo.ApiLog;
		*/
	-- Return 
	SELECT @sAaatRowId AS requestId, @pErrCode AS ErrCode

END


GO
