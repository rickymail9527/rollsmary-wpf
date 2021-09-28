SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlaySettleItemSetLevel]
AS
SELECT
    ebpsisl.RowID,
    ebpsisl.wAgentCodeIn,
    ebpsisl.wLvlAgentCodeIn,
    ebpsisl.wAgentLevel,
    ebpsisl.wType,
    ebpsisl.wEffectYearMth,
    ebpsisl.wExpireYearMth,
    ebpsisl.wIsShareGrp,
    ebpsisl.wShareLevel
FROM [RollsMary].[dbo].eBPlaySettleItemSetLevel AS ebpsisl
WHERE 1 = 0;








GO
