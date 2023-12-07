SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTran_TryRun]
AS
SELECT
	  sttr.RowID,
      sttr.wCompNo,
      sttr.wCageCodeIn,
      sttr.wSettleTranNo,
      sttr.wYearMth,
      sttr.wDate,
      sttr.wCurDateTime,
      sttr.wShift,
      sttr.wSettleType,
      sttr.wAgentCodeIn,
      sttr.wCurrCode,
      sttr.wC_Roll,
      sttr.wC_Comm,
      sttr.wC_Drink,
      sttr.wS_Roll,
      sttr.wS_Comm,
      sttr.wS_Drink,
      sttr.wI_Roll,
      sttr.wI_Comm,
      sttr.wI_Drink,
      sttr.wCI_Roll,
      sttr.wCI_Comm,
      sttr.wCI_Drink,
      sttr.wBFDrink,
      sttr.wBFDrinkDeduct,
      sttr.wBFExp,
      sttr.wBFExpDeduct,
      sttr.wPenalty,
      sttr.wPenaltyDeduct,
      sttr.wCurTotComm,
      sttr.wCurTotDrink,
      sttr.wCurTotExp,
      sttr.wCurTotExp_Card,
      sttr.wDrinkToNextMonth,
      sttr.wDrinkToCash,
      sttr.wDrinkRemain,
      sttr.wExpRemain,
      sttr.wCommission,
      sttr.wCommissionCutoff,
      sttr.wStatus,
      sttr.wPaidCompNo,
      sttr.wPaidDate,
      sttr.wPaidShift,
      sttr.wPaidBy,
      sttr.wPaidDt,
      sttr.wUpdBy,
      sttr.wUpdDt,
      sttr.wSettleLineGrp,
      sttr.wCurTotDrinkRemain,
      sttr.wRecBy,
      sttr.wRemark,
      sttr.wRemarkCancel,
      sttr.wDrinkToCashRate,
      sttr.wLocationGrp,
      sttr.wCurTotExp_Org,
      sttr.wCurTotExp_CardOrg,
      sttr.wCurTotExpFxRate,
      sttr.wGlobalPoint_InHKD,
      sttr.wGlobalPointUse_InHKD,
      sttr.wGlobalPointUse_InForeignCurr,
      sttr.wGlobalPointFxRateToLocal,
      sttr.wCommissionCutoffHKD,
      sttr.wCentralUpdBy,
      sttr.wAuthBy,
      sttr.wIVRAuthBy,
      sttr.wIVRAuthDt,
      sttr.wExpRemainFinal_Normal,
      sttr.wExpRemainFinal_Card,
      sttr.wCustomerRid,
      sttr.wDrinkShareExpirePeriod,
      sttr.wDrinkNonShareExpirePeriod,
      sttr.wGuid,
      sttr.wGuidSettle,
      sttr.wGuidSettleVoid,
      sttr.wBFExpRemain,
      sttr.wBFExpRemainFinal_Normal,
      sttr.wBFExpRemainFinal_Card,
      sttr.wNeedGen,
      sttr.wMI_Roll,
      sttr.wMI_Comm,
      sttr.wMI_Drink
FROM [RollsMary].[dbo].[eSettleTran_TryRun] AS sttr
WHERE 1 = 0;









GO
