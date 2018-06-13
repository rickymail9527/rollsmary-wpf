SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwCalendarInfo]
AS
SELECT
    eci.RowID,
    eci.wReferRid,
    eci.wAgentCodeIn,
    eci.wTitle,
    eci.wType,
    eci.wLocation,
    eci.wDate,
    eci.wStartTime,
    eci.wEndTime,
    eci.wRemark,
    eci.wUpdby,
    eci.wUpdDt
FROM [RollsMary].[dbo].eCalendarInfo AS eci
WHERE 1 = 0;









GO
