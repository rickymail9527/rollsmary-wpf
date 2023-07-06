SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetResendRequestId]
	
	@pRequestID BIGINT,
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pOtpPwd VARCHAR(8),
	@pErrCode INT OUTPUT

		
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@sAaatRowId BIGINT = 0,
		@spostdata NVARCHAR(1000),
		@sNow DATETIME2 = dbo.fnUTC8Now()

	IF EXISTS(SELECT 1 FROM [dbo].[AgentAppAuthTran] aaat WHERE aaat.RowID = @pRequestID AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND DATEADD(SECOND, 30 , aaat.CrtdDT ) < @sNow)
		BEGIN
			INSERT INTO [dbo].[AgentAppAuthTran] ([DialCode],[Tel],[ProcessType],[OneTimePassword], [JsonStr],[Status], [CrtdDT], [UpdDT])
			SELECT aaat.DialCode, aaat.Tel, aaat.ProcessType, @pOtpPwd, aaat.JsonStr, 'O', @sNow, @sNow FROM [dbo].[AgentAppAuthTran] aaat
			WHERE aaat.RowID = @pRequestID AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel

			SELECT @sAaatRowId = aaat.RowID FROM dbo.AgentAppAuthTran aaat 
				WHERE aaat.DialCode = @pDialCode AND 
					  aaat.Tel = @pTel AND 
					  aaat.OneTimePassword = @pOtpPwd AND 
					  aaat.CrtdDT = @sNow

			IF (@sAaatRowId IS NOT NULL)
				BEGIN
					SET @pErrCode = 0
				END
			ELSE
				BEGIN
				    SET @pErrCode = 1012
				END

		END
	ELSE
		BEGIN
			SET @pErrCode = 1014
		END

	IF(@pErrCode = 0)
		BEGIN
			/*Write success, Send SMS*/
			SET @spostdata = CONCAT('sms_message= OTP: ', @pOtpPwd, N' 五分鐘內有效'); -- OTP內容
			EXEC [SUNERP].[spa].[WriteApiLog]
							@pCompNo = 10,
							@pApiName = 'sms_access_you',
							@pQueryStr = 'https://basic.accessyou-api.com/sms/sendsms-utf8-senderid.php',
							@pPostData = @spostdata,
							@pTranType = 'O',
							@pSrc = 'MARY',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @sAaatRowId,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '';
			
		END
	SELECT @sAaatRowId AS requestID, @pErrCode AS ErrCode
END

GO
