SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_CheckIVRPwd]
	--@pDialCode VARCHAR(5),
	--@pTel VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pIVRPwd	  VARCHAR(64),
	@pErrCode    INT = 0 OUTPUT ,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sFailOrError                 VARCHAR(2) = 'E' -- E = Error | IF = IVR Fail | OF = OneTime Password Fail

		IF @pErrCode = 0 AND ISNULL(@pIVRPwd,'') = '' BEGIN
			SET @sFailOrError = 'IF' -- IVR Fail
			SET @pErrCode = 9012;
			SET @pErrMsg = N'請輸入IVR密碼';
		END

		IF @pErrCode = 0 AND NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wIVRPwd = @pIVRPwd) BEGIN
			SET @sFailOrError = 'IF' -- IVR Fail
			SET @pErrCode = 9014;
			SET @pErrMsg = N'IVR密碼驗證失敗';
		END
END
GO
