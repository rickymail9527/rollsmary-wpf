SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_SetIVRInfo]
(
    /*
	*/
    @pTel VARCHAR(20),
    @pDialCode VARCHAR(5),
    @pAgentCodeIn VARCHAR(14),
    @pActionType VARCHAR(10),
    @pRefGuid NVARCHAR(256)
)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM dbo.FinAppRefreshToken WHERE DialCode = @pDialCode AND Tel = @pTel AND RecStatus = 'A')
    BEGIN
    	DECLARE 
		    @sNow			DATETIME2(7) = dbo.fnUTC8Now()
        INSERT INTO dbo.FinAppIVRInfo
        (
            DialCode,
            Tel,
            AgentCodeIn,
            AppsId,
            ActionType, 
            RefGuid, 
            CrtTimestamp
        )
        SELECT 
            @pDialCode,
            @pTel,
            @pAgentCodeIn,
            fart.AppsId,
            @pActionType,
            @pRefGuid,
            @sNow AS CrtTimestamp
        FROM dbo.FinAppRefreshToken fart
        WHERE DialCode = @pDialCode AND Tel = @pTel AND RecStatus = 'A'
    END
END;




GO
