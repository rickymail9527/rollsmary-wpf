SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleItemSetLevel]
AS
SELECT
	  sisl.RowID,
      sisl.wAgentCodeIn,
      sisl.wLvlAgentCodeIn,
      sisl.wAgentLevel,
      sisl.wType,
      sisl.wEffectYearMth,
      sisl.wExpireYearMth,
      sisl.wIsShareGrp,
      sisl.wShareLevel
FROM [RollsMary].[dbo].[eSettleItemSetLevel] AS sisl
WHERE 1 = 0;









GO
