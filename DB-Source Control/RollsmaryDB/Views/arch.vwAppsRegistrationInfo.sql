SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAppsRegistrationInfo]
AS
SELECT
    eari.RowID,
    eari.wAppsID,
    eari.wRegistrationID,
    eari.wAgentCodeIn,
    eari.wStatus
FROM [RollsMary].[dbo].eAppsRegistrationInfo AS eari
WHERE 1 = 0;








GO
