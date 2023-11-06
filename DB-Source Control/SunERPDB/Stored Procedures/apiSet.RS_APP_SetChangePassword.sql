SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetChangePassword]
	
	@pAction VARCHAR(26),
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pOldPassWord NCHAR(16),
	@pPassWord NCHAR(16),
	@pErrCode INT OUTPUT
		
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE 
			@pStatus CHAR(1),
			@pCurrentPassWord NCHAR(16),
			@pUpdDT DATETIME2

	SET @pUpdDT = (SELECT dbo.fnUTC8Now())

	IF @pAction NOT IN ('PreResetPassword', 'ResetPassword')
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
	SELECT @pStatus = aau.Status, @pCurrentPassWord = aau.Password FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel= @pTel AND aau.Status IN ('A', 'L')
		IF @pStatus = 'A'
			BEGIN
				--判斷新舊密碼是否相同
				IF @pOldPassWord <> @pCurrentPassWord
					BEGIN
						SET @pErrCode = 1023
						SELECT @pErrCode AS ErrCode
						RETURN;
					END
				IF @pOldPassWord <> @pPassWord
					BEGIN
					-- Update password
						IF @pAction IN ('ResetPassword')
						BEGIN
							UPDATE [dbo].[AgentAppUser]
							SET      
							[Password] = @pPassWord ,[UpdDT] = @pUpdDT      
							WHERE DialCode = @pDialCode AND Tel =  @pTel
						END												
						SET @pErrCode = 0
					END
				ELSE
					BEGIN
						SET @pErrCode = 1008 -- 1008.ERR_OLD_NEW_PASSWORD_CAN_NOT_BE_THE_SAME
					END								    
			END
		ELSE
			BEGIN
				SET @pErrCode = 1011 --1011.ERR_TEL_IS_LOCKED 
END							
	-- return data
	SELECT @pErrCode AS ErrCode
END


--EXEC [apiSet].[RS_APP_SetAgnetLoginPassword] @pAction ='Register', @pDialCode ='853', @pTel = '741852', @pPassWord ='123456'
GO
