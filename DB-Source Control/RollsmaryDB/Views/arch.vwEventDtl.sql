SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwEventDtl]
AS
SELECT
    eed.RowID,
    eed.wCurDateTime,
    eed.wEventRid,
    eed.wEventRuleRid,
    eed.wStatus,
    eed.wUpdBy,
    eed.wUpdDt
FROM [RollsMary].[dbo].eEventDtl AS eed
WHERE 1 = 0;








GO
