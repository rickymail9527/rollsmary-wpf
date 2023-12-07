SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetVerifyAllPassV2] 
	
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppId VARCHAR(80),
	@pProcessType VARCHAR(50),
	@pOtpPwd VARCHAR(8),
	@pRequestId BIGINT

AS
BEGIN
	
	SET NOCOUNT ON;
	
	DECLARE
		@sIsValid BIT, 	
		@sMsg INT,
		@sFailCnt INT,
		@sNow DATETIME2,
		@sUpdateTime DATETIME2,
		@sInvalidSecond int = 300, -- 有效秒數 300秒
		@sJsonStr NVARCHAR(MAX);

	SET @sNow = (SELECT dbo.fnUTC8Now())
	SET　@sUpdateTime = (SELECT dbo.fnUTC8Now())

	--IF(@pOtpPwd = '9999')
	--	BEGIN
	--		SET @sIsValid = 1
	--		SET @sMsg = 0
	--		IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode  AND aaat.Tel = @pTel AND aaat.Status = 'O')
	--			BEGIN
	--				SELECT @sJsonStr = aaat.JsonStr FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.ProcessType = @pProcessType AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
	--				UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'C',	[UpdDT] = @sUpdateTime WHERE DialCode = @pDialCode AND Tel = @pTel AND Status = 'O'
	--			END
	--		-- Return
	--		SELECT @sIsValid AS IsValid, @sMsg AS ErrCode, @sJsonStr AS JsonStr
	--		RETURN;
	--	END
	-- check user exist
	IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel)
		BEGIN
			-- find target vaild otp
			IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow)
				BEGIN
					SELECT @sFailCnt = aaat.FailCnt FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId
					IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd AND aaat.ProcessType = @pProcessType AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow)
						BEGIN
							-- checked otp and update
							SELECT @sJsonStr = aaat.JsonStr FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd AND aaat.ProcessType = @pProcessType AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
							
							UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'C',	[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId
							SET @sIsValid = 1
							SET @sMsg = 0
						END
					ELSE
						BEGIN
							-- wrong otp
							UPDATE [dbo].[AgentAppAuthTran] SET [FailCnt] = @sFailCnt + 1 ,[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId	
							SET @sIsValid = 0
							SET @sMsg = 1013 --1013.OTP密碼驗證失敗			 
						END
				END
			ELSE
				BEGIN
				-- find invalid otp to update
					IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) < @sNow)
						BEGIN
							-- timeouted otp update as fail record
							UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'F' ,[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId AND DialCode = @pDialCode AND Tel = @pTel AND OneTimePassword = @pOtpPwd
							SET @sIsValid = 0
							SET @sMsg = 1014 --1014.OTP已過期 ERR_OTP_TIMEOUT
						END
					ELSE
						BEGIN
						-- no otp record found
							SET @sIsValid = 0
							SET @sMsg = 1013 --1013 ERR_OTP_VERIFY_FAILED
						END
				END
		END
	ELSE IF EXISTS(SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.Status = 'O')
		BEGIN
			-- find target vaild otp
			IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow)
				BEGIN
					IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd AND aaat.ProcessType = @pProcessType AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow)
						BEGIN
							SELECT @sFailCnt = aaat.FailCnt FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId
							-- checked otp and update
							SELECT @sJsonStr = aaat.JsonStr FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd AND aaat.ProcessType = @pProcessType AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
							
							UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'C',	[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId
							SET @sIsValid = 1
							SET @sMsg = 0
						END
					ELSE
						BEGIN
							-- wrong otp
							SELECT @sFailCnt = aaat.FailCnt FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId
							UPDATE [dbo].[AgentAppAuthTran] SET [FailCnt] = @sFailCnt + 1 ,[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId	
							SET @sIsValid = 0
							SET @sMsg = 1013 --1013.OTP密碼驗證失敗			 
						END
				END
			ELSE
				BEGIN
				-- find invalid otp to update
					IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.RowID = @pRequestId AND aaat.Status = 'O' AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) < @sNow)
						BEGIN
							-- timeouted otp update as fail record
							UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'F' ,[UpdDT] = @sUpdateTime WHERE RowID = @pRequestId AND DialCode = @pDialCode AND Tel = @pTel AND OneTimePassword = @pOtpPwd
							SET @sIsValid = 0
							SET @sMsg = 1014 --1014.OTP已過期 ERR_OTP_TIMEOUT
						END
					ELSE
						BEGIN
						-- no otp record found
							SET @sIsValid = 0
							SET @sMsg = 1013 --1013 ERR_OTP_VERIFY_FAILED
						END
				END
		END
	ELSE
		BEGIN
		    SET @sIsValid = 0
			SET @sMsg = 1006 --1000.ERR_INPUT_DATA_IS_NULL_OR_EMPTY
		END	

	-- update auth tran detail
	INSERT INTO [dbo].[AgentAppAuthTranDtl] ([AuthTranId],[Msg],[StartDateTime]) VALUES (@pRequestId, @sMsg, @sUpdateTime)
	SELECT @sIsValid AS IsValid, @sMsg AS ErrCode, @sJsonStr AS JsonStr
END
GO
