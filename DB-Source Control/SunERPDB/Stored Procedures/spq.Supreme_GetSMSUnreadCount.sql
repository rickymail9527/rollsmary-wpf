SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[Supreme_GetSMSUnreadCount] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS RecCount,           
		   fas.AgentCodeIn,
		   fas.SMSType,
		   fas.MessageId,
		   CONVERT(VARCHAR(100), CONVERT(VARBINARY(50), REVERSE(fas.Tel + fas.DialCode))) AS RoutingKeySuffix,
           MAX(fas.UpdDt) AS UpdDt
    FROM dbo.FinanceAppsSMS fas WITH (NOLOCK)
    WHERE fas.UpdDt > @pLatestUpdateTime
    GROUP BY fas.DialCode,
             fas.Tel,
             fas.AgentCodeIn,
             fas.SMSType,
             fas.MessageId
END;
GO
