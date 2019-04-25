SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBFTranTransfer]
AS
SELECT
    ebtt.RowID,
    ebtt.wGuid,
    ebtt.wLocation,
    ebtt.wLocationGrp,
    ebtt.wFrAgentCodeIn,
    ebtt.wToAgentCodeIn,
    ebtt.wTotalAmt,
    ebtt.wPeriodCodeIn,
    ebtt.wCurrCode,
    ebtt.wIsShare,
    ebtt.wPointType,
    ebtt.wRemark,
    ebtt.wCurDateTime,
    ebtt.wUpdBy,
    ebtt.wUpdDt
FROM [RollsMary].[dbo].eBFTranTransfer AS ebtt
WHERE 1 = 0;








GO
