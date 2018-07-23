SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleAdjTran]
AS
SELECT
	  sat.RowID,
      sat.wCompNo,
      sat.wCageCodeIn,
      sat.wTranNo,
      sat.wPeriodCodeIn,
      sat.wToCompNo,
      sat.wItemCode,
      sat.wFrAgentCodeIn,
      sat.wToAgentCodeIn,
      sat.wCurrCode,
      sat.wAmount,
      sat.wSettleTranNo,
      sat.wUpdBy,
      sat.wUpdDt
FROM [RollsMary].[dbo].[eSettleAdjTran] AS sat
WHERE 1 = 0;









GO
