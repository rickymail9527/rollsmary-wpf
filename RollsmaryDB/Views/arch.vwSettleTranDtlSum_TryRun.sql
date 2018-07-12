SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranDtlSum_TryRun]
AS
SELECT
	  stdstr.RowID,
      stdstr.wSettleTranNo,
      stdstr.wAgentCodeIn,
      stdstr.wTranType,
      stdstr.wSettleCompNo,
      stdstr.wRollType,
      stdstr.wPlayType,
      stdstr.wChipCode,
      stdstr.wCurrCode,
      stdstr.wShowType,
      stdstr.wRolling,
      stdstr.wComm,
      stdstr.wPoint,
      stdstr.wSettleCurrCode,
      stdstr.wFxRate,
      stdstr.wCustType,
      stdstr.wRemark,
      stdstr.wCurDateTime,
      stdstr.wGuid,
      stdstr.wRelateSettleTranNo,
      stdstr.wFxRateType,
      stdstr.wExpense,
      stdstr.wDrinkGrp,
      stdstr.wProcessType,
      stdstr.wRelateKey,
      stdstr.wSettleCageCodeIn
FROM [RollsMary].[dbo].[eSettleTranDtlSum_TryRun] AS stdstr
WHERE 1 = 0;









GO
