SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwSettleTranInstant]
AS
SELECT
	  sti.RowID,
      sti.wCompNo,
      sti.wCageCodeIn,
      sti.wSettleTranNo,
      sti.wYearMth,
      sti.wDate,
      sti.wCurDateTime,
      sti.wShift,
      sti.wSettleType,
      sti.wAgentCodeIn,
      sti.wCurrCode,
      sti.wC_Roll,
      sti.wC_Comm,
      sti.wC_Drink,
      sti.wS_Roll,
      sti.wS_Comm,
      sti.wS_Drink,
      sti.wI_Roll,
      sti.wI_Comm,
      sti.wI_Drink,
      sti.wCI_Roll,
      sti.wCI_Comm,
      sti.wCI_Drink,
      sti.wBFDrink,
      sti.wBFDrinkDeduct,
      sti.wBFExp,
      sti.wBFExpDeduct,
      sti.wPenalty,
      sti.wPenaltyDeduct,
      sti.wCurTotComm,
      sti.wCurTotDrink,
      sti.wCurTotExp,
      sti.wCurTotExp_Card,
      sti.wDrinkToNextMonth,
      sti.wDrinkToCash,
      sti.wDrinkRemain,
      sti.wExpRemain,
      sti.wCommission,
      sti.wCommissionCutoff,
      sti.wSettleCurrCode,
      sti.wSettleFxRate,
      sti.wSettleCommissionCutoff,
      sti.wStatus,
      sti.wPaidCompNo,
      sti.wPaidDate,
      sti.wPaidShift,
      sti.wPaidBy,
      sti.wPaidDt,
      sti.wUpdBy,
      sti.wUpdDt,
      sti.wSettleLineGrp,
      sti.wCurTotDrinkRemain,
      sti.wToAgentCodeIn,
      sti.wRemark,
      sti.wRefSettleTranNo,
      sti.wToExpCardCodeIn,
      sti.wType,
      sti.wVoidCompNo,
      sti.wVoidDate,
      sti.wVoidDateTime,
      sti.wVoidUpdBy,
      sti.wVoidUpdDt,
      sti.wVoidShift,
      sti.wReferRID,
      sti.wDeductExpOpt,
      sti.wToExpCard1CodeIn,
      sti.wToExpCard2CodeIn,
      sti.wToBFExpCardCodeIn,
      sti.wToDiffCardCodeIn,
      sti.wRefChipMoveTranNo,
      sti.wFxRate,
      sti.wPaidAtMacau,
      sti.wLocationGrp,
      sti.wGlobalPointFxRateToLocal,
      sti.wGlobalPoint_InHKD,
      sti.wGlobalPoint_InForeignCurr,
      sti.wCommissionHKD,
      sti.wCommissionCutoffHKD,
      sti.wCustomerRid,
      sti.wRemarkCancel,
      sti.wEliteMember,
      sti.wToBPlayAgentCodeIn,
      sti.wBPlayChipTranRid,
      sti.wBPlaySettleRidLst,
      sti.wC_Roll_A_Play,
      sti.wC_Comm_A_Play,
      sti.wC_Roll_B_Play,
      sti.wC_Comm_B_Play,
      sti.wC_Roll_BX_Play,
      sti.wC_Comm_BX_Play,
      sti.wC_Roll_B_BX_Play,
      sti.wC_Comm_B_BX_Play,
      sti.wMI_Roll,
      sti.wMI_Drink,
      sti.wMI_Comm,
      sti.wMI_Roll_A_Play,
      sti.wMI_Comm_A_Play,
      sti.wMI_Roll_B_Play,
      sti.wMI_Comm_B_Play,
      sti.wMI_Roll_BX_Play,
      sti.wMI_Comm_BX_Play,
      sti.wMI_Roll_B_BX_Play,
      sti.wMI_Comm_B_BX_Play,
      sti.wAuthBy,
      sti.wVoidAuthBy,
      sti.wUpLvlAgentCodeIn,
	  sti.wToEasyBetAgentCodeIn
FROM [RollsMary].[dbo].[eSettleTranInstant] AS sti
WHERE 1 = 0;










GO
