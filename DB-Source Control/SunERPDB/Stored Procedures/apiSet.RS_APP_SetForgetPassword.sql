SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetForgetPassword]
	
	@pAction VARCHAR(26),
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pPassWord NCHAR(16),
	@pErrCode INT OUTPUT
		
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE 
			@pStatus CHAR(1),
			@pUpdDT DATETIME2

	SET @pUpdDT = (SELECT dbo.fnUTC8Now())

	IF @pAction NOT IN ('PreResetPassword', 'ForgetPassword')
		BEGIN
		    SET @pErrCode = 1003 --1003.ACTION的參數不對
			SELECT @pErrCode AS ErrCode
			RETURN;
		END

	IF NOT EXISTS(SELECT aau.Tel FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L'))
		BEGIN
			SET @pErrCode = 1010 --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			SELECT @pErrCode AS ErrCode
			RETURN;
		END

	-- 確認該帳號目前是否為鎖定狀態
	SELECT @pStatus = aau.Status FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L')
		IF @pStatus = 'A'
			BEGIN
				-- Update password
				IF @pAction IN ('ForgetPassword')
					BEGIN
						UPDATE [dbo].[AgentAppUser]
						SET [Password] = @pPassWord ,[UpdDT] = @pUpdDT WHERE DialCode = @pDialCode AND Tel =  @pTel
					END												
					SET @pErrCode = 0							    
			END
		ELSE
			BEGIN
				SET @pErrCode = 1011 --1011.ERR_TEL_IS_LOCKED 目前帳號鎖定中。
END							
	-- return data
	SELECT @pErrCode AS ErrCode
END


--EXEC [apiSet].[RS_APP_SetAgnetLoginPassword] @pAction ='Register', @pDialCode ='853', @pTel = '741852', @pPassWord ='123456'
GO
