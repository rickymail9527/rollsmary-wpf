SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAppSIPTelInfoBySIPNumber] (
	/*
		備註：OP#21393,加入網絡撥號功能及APPS狀態

		EXEC [spq].[GetAppSIPTelInfoBySIPNumber] '1111122222'
	*/
	@pSIPNumber AS VARCHAR(25)
)
AS
BEGIN
    SET NOCOUNT ON;		
	
	SELECT mas.wTel, mas.wDialCode, mas.wAppCode
	FROM dbo.mAppSIP mas WITH(NOLOCK)
	WHERE mas.wSIPNumber = @pSIPNumber
END
 
GO
