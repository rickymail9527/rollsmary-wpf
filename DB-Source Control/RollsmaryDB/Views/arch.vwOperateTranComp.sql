SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranComp]
AS
SELECT
	  otc.RowID,
      otc.wOperateTranRID,
      otc.wOperateCompRID,
      otc.wRatio,
      otc.wUpdBy,
      otc.wUpdDt,
      otc.wCommRate,
      otc.wFromApp,
      otc.wAgentCodeInBid,
      otc.wLock
FROM [RollsMary].[dbo].[eOperateTranComp] AS otc
WHERE 1 = 0;









GO
