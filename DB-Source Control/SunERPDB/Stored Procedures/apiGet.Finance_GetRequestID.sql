SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetRequestID]
(
    /*
		SFApps: 以Tel No及Dial Code獲取FinanceAppsApiAuthTran RowID(RequestId)
		EXEC [apiGet].[Finance_GetRequestID] '12345678', '852', 'PBX_API', 'APPS_FORGOT_PASSWORD'
	*/
    @pTel VARCHAR(20),
    @pDailCode VARCHAR(20),
    @pRecType VARCHAR(20),
    @pProcessType VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT TOP 1
           RowID AS RequestId
    FROM [dbo].[FinanceAppsApiAuthTran]
    WHERE Tel = @pTel
          AND DialCode = @pDailCode
          AND RecStatus = 'O'
          AND RecType = @pRecType
          AND ProcessType = @pProcessType
    ORDER BY RowID DESC;
END;

GO
