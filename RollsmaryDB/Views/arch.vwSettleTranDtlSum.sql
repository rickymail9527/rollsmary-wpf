SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranDtlSum]
AS
SELECT
	  stds.RowID,
      stds.wSettleTranNo,
      stds.wAgentCodeIn,
      stds.wTranType,
      stds.wSettleCompNo,
      stds.wRollType,
      stds.wPlayType,
      stds.wChipCode,
      stds.wCurrCode,
      stds.wShowType,
      stds.wRolling,
      stds.wComm,
      stds.wPoint,
      stds.wSettleCurrCode,
      stds.wFxRate,
      stds.wCustType,
      stds.wRemark,
      stds.wCurDateTime,
      stds.wGuid,
      stds.wRelateSettleTranNo,
      stds.wFxRateType,
      stds.wExpense,
      stds.wDrinkGrp,
      stds.wProcessType,
      stds.wRelateKey,
      stds.wSettleCageCodeIn
FROM [RollsMary].[dbo].[eSettleTranDtlSum] AS stds
WHERE 1 = 0;









GO
