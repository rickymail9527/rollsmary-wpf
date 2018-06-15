SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAppsPushNotificationDtl]
AS
SELECT
    eapnd.RowID,
    eapnd.wAppsID,
    eapnd.wDate,
    eapnd.wCurDateTime,
    eapnd.wAgentCodeIn,
    eapnd.wRegistrationID,
    eapnd.wType,
    eapnd.wMessage,
    eapnd.wPushData,
    eapnd.wStatus
FROM [RollsMary].[dbo].eAppsPushNotificationDtl AS eapnd
WHERE 1 = 0;








GO
