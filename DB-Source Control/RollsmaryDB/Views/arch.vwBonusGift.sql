SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBonusGift]
AS
SELECT
    ebg.RowID,
    ebg.wCompNo,
    ebg.wCurDateTime,
    ebg.wDate,
    ebg.wYearMth,
    ebg.wAgentCodeIn,
    ebg.wType,
    ebg.wChecked,
    ebg.wRemark,
    ebg.wUpdBy,
    ebg.wUpdDt,
    ebg.wRollingToday
FROM [RollsMary].[dbo].eBonusGift AS ebg
WHERE 1 = 0;








GO
