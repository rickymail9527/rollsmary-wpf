SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBonusPoints]
AS
SELECT
    ebp.RowID,
    ebp.wYearMth,
    ebp.wCurDateTime,
    ebp.wCompNo,
    ebp.wLineGrp,
    ebp.wAgentCodeIn,
    ebp.wLineRolling,
    ebp.wPoints,
    ebp.wExpired,
    ebp.wRemark,
    ebp.wUpdBy,
    ebp.wUpdDt,
    ebp.wSettlePoints
FROM [RollsMary].[dbo].eBonusPoints AS ebp
WHERE 1 = 0;








GO
