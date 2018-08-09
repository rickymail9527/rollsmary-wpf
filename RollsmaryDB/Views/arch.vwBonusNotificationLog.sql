SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBonusNotificationLog]
AS
SELECT
    ebnl.RowID,
    ebnl.wAgentCodeIn,
    ebnl.wCompNo,
    ebnl.wCurDateTime,
    ebnl.wYearMth,
    ebnl.wDate,
    ebnl.wType,
    ebnl.wSoleRollingHKD,
    ebnl.wLineRollingHKD
FROM [RollsMary].[dbo].eBonusNotificationLog AS ebnl
WHERE 1 = 0;








GO
