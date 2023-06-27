SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedSMSHistory_LIMO]
(@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
	
    SELECT 'LIMO' AS DBName,
           '' AS AgentCodeIn,
           om.sentToDist + '-' + om.sentToPhone AS Tel,
           om.dateDelivered AS SendDateTime,
           'LIMO_SMS' AS SMSType,
           9993 AS CompNo,
           om.msgId AS MessageId,
           om.msg AS Message,
           'I' AS RecordState
	--==================================================================
	--uncomment the following script to deploy in production environment
	--==================================================================
    --FROM LSLimo.limoDb.limo.OrderMsg om
	FROM limoDb.limo.OrderMsg om
    WHERE om.success = 1
          AND om.dateDelivered > @pLatestUpdateTime;
END;
GO
