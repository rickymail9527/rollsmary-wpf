SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetBioLoginAuth]
	
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppId VARCHAR(80)
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
	@pIsAuth	BIT,
	@pPubKey VARCHAR(max),
	@pHashPwd VARCHAR(20),
	@pMsg nvarchar(80)

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status = 'A')
		BEGIN
			SET @pIsAuth = 0
			SET @pMsg = N'1010' --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			SELECT @pIsAuth AS IsAuth, @pMsg AS Msg
			RETURN;
		END

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppUserLoginDtl aauldt WHERE aauldt.DialCode = @pDialCode AND aauldt.Tel = @pTel AND aauldt.AppId = @pAppId)
		BEGIN
			SET @pIsAuth = 0
			SET @pMsg = N'1010' --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			SELECT @pIsAuth AS IsAuth, @pMsg AS Msg
			RETURN;
		END

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppBioAuthTran aabat WHERE aabat.DialCode = @pDialCode AND aabat.Tel = @pTel AND aabat.AppID = @pAppId)
		BEGIN
			SET @pIsAuth = 0
			SET @pMsg = N'1018' --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			SELECT @pIsAuth AS IsAuth, @pMsg AS Msg
			RETURN;
		END

	SELECT @pPubKey = aabat.PubKey FROM dbo.AgentAppBioAuthTran aabat  WHERE aabat.DialCode = @pDialCode AND aabat.Tel = @pTel AND aabat.AppID = @pAppId
	SELECT @pHashPwd = aau.Password FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel = @pTel
	SET @pIsAuth = 1;
	SET @pMsg = N'';

	SELECT @pIsAuth AS IsAuth, @pHashPwd AS HashPwd, @pMsg AS Msg, @pPubKey AS PubKey, @pTel AS Tel
END
GO
