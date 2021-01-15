SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranBPointPay]
AS
SELECT
	  stbp.RowID,
      stbp.wCurDateTime,
      stbp.wYearMth,
      stbp.wFromAgentCodeIn,
      stbp.wToAgentCodeIn,
      stbp.wCurrCode,
      stbp.wAmount,
      stbp.wStatus,
      stbp.wIsVoid,
      stbp.wGuid,
      stbp.wSettleTranNo,
      stbp.wUpdBy,
      stbp.wUpdDt
FROM [RollsMary].[dbo].[eSettleTranBPointPay] AS stbp
WHERE 1 = 0;









GO
