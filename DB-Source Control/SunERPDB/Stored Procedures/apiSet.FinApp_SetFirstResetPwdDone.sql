SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetFirstResetPwdDone]
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pErrCode    INT = 0 OUTPUT ,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
		IF EXISTS(SELECT 1 FROM SUNERP.dbo.FinAppFirstLoginResetPwdInfo flrp WHERE flrp.DialCode = @pDialCode AND flrp.Tel = @pTel AND flrp.Status = 'Y') 
		BEGIN
		UPDATE SUNERP.dbo.FinAppFirstLoginResetPwdInfo SET Status = 'N' WHERE DialCode = @pDialCode AND Tel = @pTel AND Status = 'Y'
		END
		ELSE BEGIN
		SET @pErrCode = 1006;
		SET @pErrMsg = N'記錄不存在';
		END
END
GO
