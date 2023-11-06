SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetVerifyAllPass] 
	
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	--@pProcessType VARCHAR(50),
	@pOtpPwd VARCHAR(8)
	
AS
BEGIN
	
	SET NOCOUNT ON;
	
	DECLARE
		@sAuthTranId BIGINT = NULL,		
		@sIsSuccess BIT, 	
		@sMsg NVARCHAR(80),
		@sFailCnt INT,
		@sNow DATETIME2,
		@sUpdateTime DATETIME2,
		@sInvalidSecond int = 300 -- 有效秒數 300秒

	SET @sNow = (SELECT dbo.fnUTC8Now())
	SET　@sUpdateTime = (SELECT dbo.fnUTC8Now())


	IF(@pOtpPwd = '9999')
		BEGIN
			SET @sIsSuccess = 1
			SET @sMsg = N''
			IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode  AND aaat.Tel = @pTel AND aaat.Status = 'O')
				BEGIN
					UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'C',	[UpdDT] = @sUpdateTime WHERE DialCode = @pDialCode AND Tel = @pTel AND Status = 'O'
				END
			-- Return
			SELECT @sIsSuccess AS IsSuccess, @sMsg AS Msg
			RETURN;
		END

	-- 確認有無此電話號碼
	IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel)
		BEGIN
			-- 檢查有沒有該筆紀錄
			IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd AND aaat.Status = 'O')
				BEGIN
					--先確認時間內有沒有資料，有資料代表OTP沒過期
					SELECT TOP(1) @sAuthTranId = aaat.RowID, @sFailCnt = aaat.FailCnt 
						FROM dbo.AgentAppAuthTran aaat				
						WHERE 
							aaat.DialCode = @pDialCode AND 
							aaat.Tel = @pTel AND						
							aaat.OneTimePassword = @pOtpPwd AND
							aaat.Status = 'O' AND
							DATEADD(SECOND, @sInvalidSecond, aaat.CrtdDT) > @sNow -- 檢查建立時間欄位						
						ORDER BY aaat.CrtdDT DESC
					--　
					IF (@sAuthTranId IS NOT NULL)
						BEGIN
							IF EXISTS (SELECT 1 FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode  AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd)
								BEGIN
									-- 驗證成功後要更新Status，代表該組OTP已失效
									UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'C',	[UpdDT] = @sUpdateTime WHERE RowID = @sAuthTranId
									SET @sIsSuccess = 1
									SET @sMsg = N''
								END
							ELSE
								BEGIN
									-- 密碼驗證失敗
									UPDATE [dbo].[AgentAppAuthTran] SET [FailCnt] = @sFailCnt + 1 ,[UpdDT] = @sUpdateTime WHERE RowID =@sAuthTranId	
									SET @sIsSuccess = 0
									SET @sMsg = N'1013' --1013.OTP密碼驗證失敗			 
								END
						END
					ELSE
						BEGIN
							--過期，找出該筆
							SELECT @sAuthTranId = aaat.RowID FROM dbo.AgentAppAuthTran aaat WHERE aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.OneTimePassword = @pOtpPwd											
							-- 更新資料 dbo.AgentAppAuthTran
							UPDATE [dbo].[AgentAppAuthTran] SET [Status] = 'F' ,[UpdDT] = @sUpdateTime WHERE DialCode = @pDialCode AND Tel = @pTel AND OneTimePassword = @pOtpPwd
							SET @sIsSuccess = 0
							SET @sMsg = N'1014' --1014.OTP已過期 ERR_OTP_TIMEOUT
						END
					-- 更新資料庫 dbo.AgentAppAuthTranDtl
					INSERT INTO [dbo].[AgentAppAuthTranDtl] ([AuthTranId],[Msg],[StartDateTime]) VALUES (@sAuthTranId, @sMsg, @sUpdateTime)
				END
			ELSE
				BEGIN
				    SET @sIsSuccess = 0
					SET @sMsg = N'1013' --1013 ERR_OTP_VERIFY_FAILED
				END	
		END
	ELSE
		BEGIN
		    SET @sIsSuccess = 0
			SET @sMsg = N'1000' --1000.ERR_INPUT_DATA_IS_NULL_OR_EMPTY
		END	

							
	-- Return
	SELECT @sIsSuccess AS IsSuccess, @sMsg AS Msg

END
GO
