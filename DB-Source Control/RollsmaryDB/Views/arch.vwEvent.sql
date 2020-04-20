SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwEvent]
AS
SELECT
    ee.RowID,
    ee.wName,
    ee.wCurDateTime,
    ee.wDeptRid,
    ee.wStartDate,
    ee.wEndDate,
    ee.wGiftExpireDt,
    ee.wStatus,
    ee.wUpdBy,
    ee.wUpdDt
FROM [RollsMary].[dbo].eEvent AS ee
WHERE 1 = 0;








GO
