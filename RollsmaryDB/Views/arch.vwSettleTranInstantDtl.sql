SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranInstantDtl]
AS
SELECT
	  stid.RowID,
      stid.wCompNo,
      stid.wCageCodeIn,
      stid.wSettleTranNo,
      stid.wYearMth,
      stid.wDate,
      stid.wCurDateTime,
      stid.wShift,
      stid.wSettleType,
      stid.wSettleCompNo,
      stid.wAgentCodeIn,
      stid.wDnAgentCodeIn,
      stid.wCurrCode,
      stid.wC_Roll,
      stid.wC_CommRate,
      stid.wC_DrinkRate,
      stid.wC_Comm,
      stid.wC_Drink,
      stid.wS_Roll,
      stid.wS_CommRate,
      stid.wS_DrinkRate,
      stid.wS_Comm,
      stid.wS_Drink,
      stid.wI_Roll,
      stid.wI_CommRate,
      stid.wI_DrinkRate,
      stid.wI_Comm,
      stid.wI_Drink,
      stid.wCI_CommRate,
      stid.wCI_DrinkRate,
      stid.wCI_Roll,
      stid.wCI_Comm,
      stid.wCI_Drink,
      stid.wBFDrink,
      stid.wBFDrinkDeduct,
      stid.wBFExp,
      stid.wBFExpDeduct,
      stid.wPenalty,
      stid.wPenaltyDeduct,
      stid.wCurTotComm,
      stid.wCurTotDrink,
      stid.wCurTotExp,
      stid.wDrinkToNextMonth,
      stid.wDrinkToCash,
      stid.wDrinkRemain,
      stid.wExpRemain,
      stid.wCommission,
      stid.wCommissionCutoff,
      stid.wTranType,
      stid.wStatus,
      stid.wUpdBy,
      stid.wUpdDt,
      stid.wCurTotExp_Card,
      stid.wDrinkGrp,
      stid.wSettleLevel,
      stid.wSettleLineGrp,
      stid.wBonusType,
      stid.wCondition,
      stid.wCurTotDrinkRemain,
      stid.wRefRowID,
      stid.wFxRate,
      stid.wLocationGrp,
      stid.wGlobalPointFxRateToLocal,
      stid.wGlobalPoint_InHKD,
      stid.wGlobalPoint_InForeignCurr,
      stid.wTableType,
      stid.wCurrCodeLocal,
      stid.wFxRateCurrToLocal,
      stid.wFxRateDivideCurrToLocal,
      stid.wFxRateCurrToHKD,
      stid.wFxRateDivideCurrToHKD,
      stid.wCommissionHKD,
      stid.wCommissionCutoffHKD,
      stid.wCardCode,
      stid.wC_Roll_A_Play,
      stid.wC_Comm_A_Play,
      stid.wC_Roll_B_Play,
      stid.wC_Comm_B_Play,
      stid.wC_Roll_BX_Play,
      stid.wC_Comm_BX_Play,
      stid.wC_Roll_B_BX_Play,
      stid.wC_Comm_B_BX_Play,
      stid.wPlayType,
      stid.wIsMthInterestRoll,
      stid.wIsLocalCapital,
      stid.wRefNoBPlay,
      stid.wMI_Roll,
      stid.wMI_DrinkRate,
      stid.wMI_Drink,
      stid.wMI_CommRate,
      stid.wMI_Comm,
      stid.wMI_Roll_A_Play,
      stid.wMI_Comm_A_Play,
      stid.wMI_Roll_B_Play,
      stid.wMI_Comm_B_Play,
      stid.wMI_Roll_BX_Play,
      stid.wMI_Comm_BX_Play,
      stid.wMI_Roll_B_BX_Play,
      stid.wMI_Comm_B_BX_Play,
      stid.wTelbSessionID,
      stid.wFxRateChip
FROM [RollsMary].[dbo].[eSettleTranInstantDtl] AS stid
WHERE 1 = 0;









GO
