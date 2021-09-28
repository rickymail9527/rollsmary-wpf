SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSFinanceAppsOneTimePassword] (
	/*
		Remark: R88,OP#36912,[UE]一次性密碼
		exec [spq].[GetSMSSCMv3OneTimePassword]  99000000010005
	*/
	@pRequestId BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT DialCode, Tel, OneTimePassword, PasswordType
	FROM dbo.FinanceAppsApiAuthTran
	WHERE RowID = @pRequestId
END




GO
