SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetTelRequest] ( 
	/*
		版面: 重設IVR認證密碼/修改交易認證密碼/密碼認證時，獲取電話請求
		EXEC [apiGet].[Finance_GetTelRequest] '4f976493-230e-41c0-9579-498bdfd67754'
	*/
	@pKey VARCHAR(200) 
)
AS
BEGIN
    SET NOCOUNT ON;
	
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT  etr.RowID,
			etr.wAgentCodeIn AS AgentCodeIn,
            etr.wTelExt_In AS TelExt_In
    FROM [Rollsmary].[dbo].[eTelRequest] etr
    WHERE etr.wKey = @pKey;

END

GO
