SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTran]
AS
SELECT
	  st.RowID,
      st.wCompNo,
      st.wCageCodeIn,
      st.wSettleTranNo,
      st.wYearMth,
      st.wDate,
      st.wCurDateTime,
      st.wShift,
      st.wSettleType,
      st.wAgentCodeIn,
      st.wCurrCode,
      st.wC_Roll,
      st.wC_Comm,
      st.wC_Drink,
      st.wS_Roll,
      st.wS_Comm,
      st.wS_Drink,
      st.wI_Roll,
      st.wI_Comm,
      st.wI_Drink,
      st.wCI_Roll,
      st.wCI_Comm,
      st.wCI_Drink,
      st.wBFDrink,
      st.wBFDrinkDeduct,
      st.wBFExp,
      st.wBFExpDeduct,
      st.wPenalty,
      st.wPenaltyDeduct,
      st.wCurTotComm,
      st.wCurTotDrink,
      st.wCurTotExp,
      st.wCurTotExp_Card,
      st.wDrinkToNextMonth,
      st.wDrinkToCash,
      st.wDrinkRemain,
      st.wExpRemain,
      st.wCommission,
      st.wCommissionCutoff,
      st.wStatus,
      st.wPaidCompNo,
      st.wPaidDate,
      st.wPaidShift,
      st.wPaidBy,
      st.wPaidDt,
      st.wUpdBy,
      st.wUpdDt,
      st.wSettleLineGrp,
      st.wCurTotDrinkRemain,
      st.wRecBy,
      st.wRemark,
      st.wRemarkCancel,
      st.wDrinkToCashRate,
      st.wLocationGrp,
      st.wCurTotExp_Org,
      st.wCurTotExp_CardOrg,
      st.wCurTotExpFxRate,
      st.wGlobalPoint_InHKD,
      st.wGlobalPointUse_InHKD,
      st.wGlobalPointUse_InForeignCurr,
      st.wGlobalPointFxRateToLocal,
      st.wCommissionCutoffHKD,
      st.wCentralUpdBy,
      st.wAuthBy,
      st.wIVRAuthBy,
      st.wIVRAuthDt,
      st.wExpRemainFinal_Normal,
      st.wExpRemainFinal_Card,
      st.wCustomerRid,
      st.wGuid,
      st.wGuidSettle,
      st.wGuidSettleVoid,
      st.wBFExpRemain,
      st.wBFExpRemainFinal_Normal,
      st.wBFExpRemainFinal_Card,
      st.wMI_Roll,
      st.wMI_Comm,
      st.wMI_Drink,
      st.wPaidCageCodeIn
FROM [RollsMary].[dbo].[eSettleTran] AS st
WHERE 1 = 0;









GO
