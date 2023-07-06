SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[RS_APP_GetUserByUserIdAndPassword]
(						  
   @pDailCodeWithTelNo VARCHAR(25) ,
   @pPwd VARCHAR(200)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT aau.DialCode + '-' + aau.Tel AS RowID
	FROM dbo.AgentAppUser aau
	WHERE aau.DialCode + '-' + aau.Tel = @pDailCodeWithTelNo
	AND aau.Password = @pPwd
END
GO
