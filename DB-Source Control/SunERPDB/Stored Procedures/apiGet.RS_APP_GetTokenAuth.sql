SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[RS_APP_GetTokenAuth]
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pPassword NCHAR(16),
	@pAppId VARCHAR(80)
AS
BEGIN
	SET NOCOUNT ON;
		DECLARE @pIsAuth BIT,
			@pMsg INT = 0,
			@pUpdDT DATETIME2,
			@pNow DATETIME2,
			@status CHAR(1),
			@pFailcnt INT = 0

	SET @pUpdDT = dbo.fnUTC8Now()
	SET @pNow = dbo.fnUTC8Now()
	--check user exist
	IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.Status IN ('A', 'L'))
		BEGIN
			--check password
			IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.[Password]=@pPassword)
				BEGIN
					SELECT TOP(1) @status=aau.[Status], @pFailcnt = aau.LoginFailCount FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.[Password]=@pPassword AND aau.Status IN ('A', 'L') ORDER BY aau.UpdDT DESC
					--Correct password case
					IF(@status = 'A')
						BEGIN
							SET @pMsg = 0
							SET @pIsAuth = '1'
							--reset failcnt to 0
							IF(@pFailcnt > 0) 
								BEGIN
									UPDATE dbo.AgentAppUser SET LoginFailCount = 0, UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
								END
							--First login record
							IF NOT EXISTS(SELECT 1 FROM [SUNERP].[dbo].[AgentAppUserLoginDtl] aald WHERE aald.DialCode = @pDialCode AND aald.Tel = @pTel AND aald.AppId = @pAppId AND aald.ApiName = 'user_login')
								BEGIN
									INSERT INTO [dbo].[AgentAppUserLoginDtl] ([CrtTimestamp],[AppId],[DialCode],[Tel],[LoginStatus],[ApiName],[ApiRequestStr],[SysStatus],[ErrCode],[ErrMsg])
									VALUES (@pUpdDT, @pAppId, @pDialCode, @pTel, 'A', 'user_login','', '', 0, '')
								END
						END
					ELSE
						BEGIN
							IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.LoginFailCount = 100 AND DATEADD(MINUTE, 15 , aau.UpdDT ) > @pNow )
								BEGIN
									SET @pMsg = 0
									SET @pIsAuth = '1'
									--reset failcnt to 0
									UPDATE dbo.AgentAppUser SET LoginFailCount = 0, Status = 'A', UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
								END
							ELSE IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.LoginFailCount = 200 AND DATEADD(MINUTE, 60 , aau.UpdDT ) > @pNow )
								BEGIN
									SET @pMsg = 0
									SET @pIsAuth = '1'
									--reset failcnt to 0
									UPDATE dbo.AgentAppUser SET LoginFailCount = 0, Status = 'A', UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
								END
							ELSE IF EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.LoginFailCount >= 300 AND DATEADD(HOUR, 24 , aau.UpdDT ) > @pNow )
								BEGIN
									SET @pMsg = 0
									SET @pIsAuth = '1'
									--reset failcnt to 0
									UPDATE dbo.AgentAppUser SET LoginFailCount = 0, Status = 'A', UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
								END
							ELSE
								BEGIN
									SET @pMsg = 1011
									SET @pIsAuth = '0'
								END
						END
				END
			ELSE
				BEGIN
					-- password fail case
					SELECT TOP(1) @pFailcnt = aau.LoginFailCount FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel AND aau.Status IN ('A', 'L') ORDER BY aau.UpdDT DESC
					SET @pFailcnt = (@pFailcnt + 1)
					IF(@pFailcnt IN (100, 200, 300))
						BEGIN
							UPDATE dbo.AgentAppUser SET LoginFailCount = @pFailcnt, Status = 'L', UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
						END
					ELSE
						BEGIN
							UPDATE dbo.AgentAppUser SET LoginFailCount = @pFailcnt, UpdDT = @pUpdDT WHERE DialCode = @pDialCode AND Tel = @pTel AND Status IN ('A', 'L')
						END

					IF(@pFailcnt NOT IN (100, 200, 300) AND @pFailcnt > 1 AND @pFailcnt < 300)
						BEGIN
							SET @pMsg = 1007 --1007.因安全性考量，如輸入錯誤密碼超過3次，系統會自動將該帳號鎖住
							SET @pIsAuth = '0'
						END
					ELSE　IF(@pFailcnt IN (100, 200) OR @pFailcnt >= 300)
						BEGIN
						    SET @pMsg = 1011 --1011.密碼連續輸入錯誤超過3次，帳號已被鎖定，請稍後再試
							SET @pIsAuth = '0'
						END
					ELSE
						BEGIN
							SET @pMsg = 1006--1006.帳號密碼不正確
							SET @pIsAuth = '0'
						END	
				END
		END
	ELSE 
		BEGIN
			SET @pMsg = 1006--1006.帳號密碼不正確
			SET @pIsAuth = '0'
		END
	SELECT @pIsAuth AS IsAuth, @pMsg AS Msg
END
GO
