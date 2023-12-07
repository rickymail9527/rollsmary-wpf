SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetAgentLoginPassword]
	
	@pAction VARCHAR(26),
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pPassWord NCHAR(16),
	--@pAgentCode NVARCHAR(20),　--register 才用到
	@pAppId VARCHAR(80)
		
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE 
			@pStatus CHAR(1),
			@pOldpassword NCHAR(16),
			@pIsSuccess BIT , 	
			@pMsg NVARCHAR(80),
			@pUpdDT DATETIME2,
			@sAgentCodeIn VARCHAR(14)

	SET @pUpdDT = (SELECT dbo.fnUTC8Now())

	-- 檢查Action是否為PreResetPassword or ResetPassword or Register
	IF @pAction IN ('PreResetPassword', 'ResetPassword', 'Register')
		BEGIN
			IF @pAction IN ('PreResetPassword', 'ResetPassword') -- 變更密碼
				BEGIN
					-- 檢查帳戶是否存在
					IF EXISTS(SELECT aau.Tel FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L'))
						BEGIN
							-- 確認該帳號目前是否為鎖定狀態
							SELECT @pStatus = aau.Status, @pOldpassword = aau.Password FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L')
							IF @pStatus = 'A'
								BEGIN
									--判斷新舊密碼是否相同
									IF @pOldpassword <> @pPassWord
										BEGIN
											-- Update password
											IF @pAction IN ('ResetPassword')
											BEGIN
												UPDATE [dbo].[AgentAppUser]
											    SET      
												  [Password] = @pPassWord ,[UpdDT] = @pUpdDT      
												 WHERE DialCode = @pDialCode AND Tel =  @pTel
											END												

											SET @pIsSuccess = 1
											SET @pMsg = N''
										END
									ELSE
										BEGIN
											SET @pIsSuccess = 0
											SET @pMsg = N'1008' -- 1008.ERR_OLD_NEW_PASSWORD_CAN_NOT_BE_THE_SAME 新舊密碼不能相同。
										END								    
								END
							ELSE
								BEGIN
								    SET @pIsSuccess = 0 
									SET @pMsg = N'1011' --1011.ERR_TEL_IS_LOCKED 目前帳號鎖定中。
								END							
						END
					ELSE
						BEGIN
							SET @pIsSuccess = 0
							SET @pMsg = N'1010' --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
						END
				END

			ELSE
				BEGIN
					-- 檢查有無權限
					SELECT @sAgentCodeIn = eust.wAgentCodeIn FROM Rollsmary.dbo.eUsrSMSTel eust
						INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
						WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
						eust.wDialCode = @pDialCode AND
						eust.wTel = @pTel AND
						eust.wStatus = 'A' AND
						--ma.wAgentCode = @pAgentCode AND
						ma.wStatus IN ('A', 'I') AND
						ma.wType IN ('AGENT','AUTH')

					IF(@sAgentCodeIn IS NOT NULL)
						BEGIN							
							-- 檢查帳戶是否存在
							IF EXISTS(SELECT aau.Tel FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L'))
							BEGIN
								SET @pIsSuccess = 0
								SET @pMsg = N'1009' --ERR_TEL_IS_EXISTS 電話號碼已存在。
							END
						ELSE
							BEGIN
								-- Insert into new Agnet data
								INSERT INTO [dbo].[AgentAppUser] ([DialCode] ,[Tel] ,[Password],[Status],[LoginFailCount],[UpdDT],[CrtTimestamp])
									 VALUES	( @pDialCode, @pTel, @pPassword, 'A', 0, @pUpdDT ,@pUpdDT)						
								SET @pIsSuccess = 1
								SET @pMsg = N''
								INSERT INTO [dbo].[AgentAppUserLoginDtl] ([CrtTimestamp],[AppId],[DialCode],[Tel],[LoginStatus],[ApiName],[ApiRequestStr],[SysStatus],[ErrCode],[ErrMsg])
									VALUES (@pUpdDT, @pAppId, @pDialCode, @pTel, 'A', 'register_agent','', '', 0, '')
							END					
						END
					ELSE
							BEGIN
								SET @pIsSuccess = 0
								SET @pMsg = N'1017'　--ERR_AGENT_NO_PERMISSION
							END
				END		  				
		END
	ELSE
		BEGIN
			SET @pIsSuccess = 0
		    SET @pMsg = N'1003' --1003.ACTION的參數不對
		END
	-- return data
	SELECT @pIsSuccess AS IsSuccess, @pMsg AS Msg




	
		

END








--EXEC [apiSet].[RS_APP_SetAgnetLoginPassword] @pAction ='Register', @pDialCode ='853', @pTel = '741852', @pPassWord ='123456'
GO
