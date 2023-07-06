SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetAgentPassword]
	
	@pAction VARCHAR(26),
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pPassWord NCHAR(16),
	--@pAgentCode NVARCHAR(20),　--register 才用到
	@pAppId VARCHAR(80),
	@pErrCode INT OUTPUT
		
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE 
			@pStatus CHAR(1),
			@pOldpassword NCHAR(16),
			@pUpdDT DATETIME2,
			@sAgentCodeIn VARCHAR(14)

	SET @pUpdDT = (SELECT dbo.fnUTC8Now())

	
	IF @pAction NOT IN ('Register')
		BEGIN
		    SET @pErrCode = 1003 --1003.ACTION的參數不對
			SELECT @pErrCode AS ErrCode
			RETURN;
		END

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
					SET @pErrCode = 1009 --ERR_TEL_IS_EXISTS 電話號碼已存在。
				END
			ELSE
				BEGIN
					-- Insert into new Agnet data
					INSERT INTO [dbo].[AgentAppUser] ([DialCode] ,[Tel] ,[Password],[Status],[LoginFailCount],[UpdDT],[CrtTimestamp])
						VALUES	( @pDialCode, @pTel, @pPassword, 'A', 0, @pUpdDT ,@pUpdDT)						
					SET @pErrCode = 0
					INSERT INTO [dbo].[AgentAppUserLoginDtl] ([CrtTimestamp],[AppId],[DialCode],[Tel],[LoginStatus],[ApiName],[ApiRequestStr],[SysStatus],[ErrCode],[ErrMsg])
						VALUES (@pUpdDT, @pAppId, @pDialCode, @pTel, 'A', 'register_agent','', '', 0, '')
				END					
			END
	ELSE
		BEGIN
			SET @pErrCode = 1017　--ERR_AGENT_NO_PERMISSION
		END

	-- return data
	SELECT @pErrCode AS ErrCode

END

--EXEC [apiSet].[RS_APP_SetAgnetLoginPassword] @pAction ='Register', @pDialCode ='853', @pTel = '741852', @pPassWord ='123456'
GO
