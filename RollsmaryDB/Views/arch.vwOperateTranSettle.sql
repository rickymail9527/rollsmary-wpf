SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranSettle]
AS
SELECT
	  ots.RowID,
      ots.wOperateTranRID,
      ots.wCompNo,
      ots.wCurDateTime,
      ots.wDate,
      ots.wShift,
      ots.wOperateCompRID,
      ots.wOperateCompDtlRID,
      ots.wAgentCodeIn,
      ots.wShare,
      ots.wCommRate,
      ots.wRatio,
      ots.wCapitalCurrCode,
      ots.wCapitalCommission,
      ots.wCapitalRealWinLoss_Org,
      ots.wCapitalRealWinLoss,
      ots.wCustCurrCode,
      ots.wCustCommission,
      ots.wCustRealWinLoss,
      ots.wCommissionHKD,
      ots.wRealWinLossHKD,
      ots.wRealWinLossDiffHKD,
      ots.wCommissionDiffHKD,
      ots.wExchangeDiffHKD,
      ots.wProfitRatio,
      ots.wSettleDateTime,
      ots.wType,
      ots.wUpdBy,
      ots.wUpdDt,
      ots.wSettleCurrCode,
      ots.wSettleCommission,
      ots.wSettleRealWinLoss,
      ots.wSettleRealWinLossDiff,
      ots.wSettleCommissionDiff,
      ots.wSettleExchangeDiff
FROM [RollsMary].[dbo].[eOperateTranSettle] AS ots
WHERE 1 = 0;









GO
