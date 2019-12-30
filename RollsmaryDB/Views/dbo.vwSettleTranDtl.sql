SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[vwSettleTranDtl] 
AS
SELECT
	st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
	st.wSettleType, st.wSettleCompNo, st.wAgentCodeIn, st.wDnAgentCodeIn, 
	st.wCurrCode, st.wCurrCodeLocal, st.wFxRateCurrToLocal, st.wFxRateDivideCurrToLocal, 
	st.wC_Roll, st.wC_CommRate, st.wC_DrinkRate, st.wC_Comm, st.wC_Drink, st.wS_Roll, st.wS_CommRate, st.wS_DrinkRate, st.wS_Comm, st.wS_Drink, 
	st.wI_Roll, st.wI_CommRate, st.wI_DrinkRate, st.wI_Comm, st.wI_Drink, st.wCI_CommRate, st.wCI_DrinkRate, 
	st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
	st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wDrinkToNextMonth, 
	st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, st.wCommissionCutoff, st.wTranType, 
	st.wStatus, st.wUpdBy, st.wUpdDt, st.wCurTotExp_Card, 
	st.wDrinkGrp, st.wSettleLevel, st.wSettleLineGrp, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
	st.wGlobalPointFxRateToLocal, st.wFxRateCurrToHKD, st.wFxRateDivideCurrToHKD,
    a.wAgentCode, a.wCName AS wAgentCName,
    st.wSettleLineGrp AS wLineGrp,
    iou.wIOUAmt
FROM
	eSettleTranDtl st
LEFT JOIN
	mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
LEFT JOIN
	(
    SELECT
    	wAgentCodeIn,
        SUM(CASE WHEN wTranType IN ('IO','SO','CIO','PO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
    FROM
    	eIOUTran
    GROUP BY
    	wAgentCodeIn
    ) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
















GO
