SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaAgentChangePassword]
(
	@pAgentCodeIn AS varchar(14),
	@pOldPwd AS varchar(64),
	@pNewPwd AS varchar(64),
	@pMsg AS varchar(100) OUTPUT
)
AS
BEGIN
	DECLARE @wPwd varchar(64),
			@wStatus varchar(2)

	SELECT @wPwd = wWebPassword,@wStatus = wStatus
	FROM dbo.mAgent
	WHERE wAgentCodeIn = @pAgentCodeIn

	IF @wPwd IS NULL
		SET @pMsg = 'USR_NOT_FOUND';
	ELSE
		IF @wPwd = @pOldPwd
		BEGIN
			UPDATE dbo.mAgent
			SET wWebPassword = @pNewPwd
			WHERE wAgentCodeIn  = @pAgentCodeIn

			SET @pMsg = 'OK'
		END
		ELSE
			SET @pMsg = 'OLDPWD_NOT_MATCH'

	


END




GO
