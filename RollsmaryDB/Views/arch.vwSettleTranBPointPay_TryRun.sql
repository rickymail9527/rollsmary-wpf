SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranBPointPay_TryRun]
AS
SELECT
	  stbptr.RowID,
      stbptr.wCurDateTime,
      stbptr.wYearMth,
      stbptr.wFromAgentCodeIn,
      stbptr.wToAgentCodeIn,
      stbptr.wCurrCode,
      stbptr.wAmount,
      stbptr.wStatus,
      stbptr.wIsVoid,
      stbptr.wGuid,
      stbptr.wSettleTranNo,
      stbptr.wUpdBy,
      stbptr.wUpdDt
FROM [RollsMary].[dbo].[eSettleTranBPointPay_TryRun] AS stbptr
WHERE 1 = 0;









GO
