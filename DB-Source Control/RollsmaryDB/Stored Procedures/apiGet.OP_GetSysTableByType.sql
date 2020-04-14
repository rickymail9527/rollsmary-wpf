SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetSysTableByType](
	/*
	版面:	營運管理Dtl
	Remark:	營運管理Dtl->Save,  @ActionOperate出錯時Send sms取得Email信息

	EXEC [apiGet].[OP_GetSysTableByType] 'EMAIL'
	*/
	@pType          AS VARCHAR(10)
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT s.wItemCode, s.wValue
	FROM dbo.mSysTable s
	WHERE s.wType = @pType
END
GO
