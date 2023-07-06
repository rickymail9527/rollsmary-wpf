SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetDisableBioLogin]
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppId VARCHAR(80),
	@pErrCode INT OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status = 'A')
		BEGIN
			SET @pErrCode = 1010 --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			RETURN @pErrCode;
		END

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppUserLoginDtl aauldt WHERE aauldt.DialCode = @pDialCode AND aauldt.Tel = @pTel AND aauldt.AppId = @pAppId)
		BEGIN
			SET @pErrCode = 1010 --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			RETURN @pErrCode;
		END

	IF NOT EXISTS(SELECT 1 FROM dbo.AgentAppBioAuthTran WHERE DialCode = @pDialCode AND Tel = @pTel AND AppID = @pAppId)
		BEGIN
			SET @pErrCode = 1019 --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
			RETURN @pErrCode;
		END

	DELETE FROM dbo.AgentAppBioAuthTran WHERE DialCode = @pDialCode AND Tel = @pTel AND AppId = @pAppId

	SELECT @pErrCode AS ErrCode
END
GO
