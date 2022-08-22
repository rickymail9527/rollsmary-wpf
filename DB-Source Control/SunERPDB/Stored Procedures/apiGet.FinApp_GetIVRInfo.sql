SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetIVRInfo]
(
    /*
	*/
    @pTel VARCHAR(20),
    @pDialCode VARCHAR(5),
    @pAgentCodeIn VARCHAR(14),
    @pAppsId VARCHAR(80),
    @pActionType VARCHAR(10)
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sNow			DATETIME2(7) = dbo.fnUTC8Now()
    SELECT TOP(1)
        RefGuid
    FROM [dbo].[FinAppIVRInfo]
    WHERE Tel = @pTel
    AND DialCode = @pDialCode
    AND AgentCodeIn = @pAgentCodeIn
    AND ActionType = @pActionType
    AND AppsId = @pAppsId
    AND DATEADD(MINUTE, 30,CrtTimestamp) >= @sNow
    ORDER BY CrtTimestamp DESC
END;


GO
