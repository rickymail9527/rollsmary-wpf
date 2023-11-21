SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiSet].[RS_APP_SetTerminateAccount]
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pErrCode INT OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.eUsrSMSTel eust WHERE eust.wDialCode = @pDialCode AND eust.wTel = @pTel AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus IN ('A', 'I'))
	BEGIN
		SET @pErrCode = 1010 --1010 ERR_TEL_NOT_EXISTS 電話號碼不存在
		SELECT @pErrCode AS ErrorCode
		RETURN
	END

	UPDATE Rollsmary.dbo.eUsrSMSTel SET wStatus = 'T' WHERE wDialCode = @pDialCode AND wTel = @pTel AND wSMSGrp = 'TEL_GRP_APP' AND wStatus IN ('A', 'I')

	SELECT @pErrCode AS ErrorCode

END
GO
