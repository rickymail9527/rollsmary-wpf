SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [audit].[ActionSuspendUser] (
/*
	
*/
	@pUsrId VARCHAR(15),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT

	)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pErrCode = 0
	SET @pErrMsg = ''
	IF (
		SELECT COUNT(1) 
		FROM dbo.mUsr mu
		WHERE mu.wUsrId = @pUsrId
			AND mu.wLineGrp = ''
			AND mu.wStatus = 'ACTIVE'
	) = 0
	BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = 'User not found.'
	END
	ELSE
	BEGIN
		UPDATE mu
		SET mu.wStatus = 'SUSPEND'
		--SELECT * 
		FROM dbo.mUsr mu
		WHERE mu.wUsrId = @pUsrId
			AND mu.wLineGrp = ''
			AND mu.wStatus = 'ACTIVE'
	END
END

GO
