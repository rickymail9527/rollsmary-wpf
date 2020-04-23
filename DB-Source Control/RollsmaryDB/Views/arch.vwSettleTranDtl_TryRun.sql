SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwSettleTranDtl_TryRun]
AS
SELECT        RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, 
                         wFxRateDivideCurrToLocal, wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_CommOrg, wC_DrinkOrg, wC_Comm, wC_Drink, wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_CommOrg, wS_DrinkOrg, 
                         wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_CommOrg, wI_DrinkOrg, wI_Comm, wI_Drink, wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_CommOrg, wCI_DrinkOrg, wCI_Comm, 
                         wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, 
                         wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, wDrinkToCashRate, wLocationGrp, wTableType, 
                         wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
                         wCommissionCutoffHKD, wExpRemainFinal_Normal, wExpRemainFinal_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wPlayType, wChipCode, wShowType, wCustType, wBFExpRemain, 
                         wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_CommOrg, wMI_DrinkOrg, wMI_Comm, wMI_Drink, wIsLocalCapital, wSettleCageCodeIn, wIsTelbRolling, 
                         wIsSCGunner, wPointSettleType, wIsRewards, wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle, wI_CommRateIOUSpecial, wI_RollOrgIOUSpecial, 
                         wI_RollOrgHoldIOUSpecial, wI_RollIOUSpecial, wI_RollHoldIOUSpecial, wI_CommOrgIOUSpecial, wI_CommOrgHoldIOUSpecial, wI_CommIOUSpecial, wI_CommHoldIOUSpecial, wCI_CommRateIOUSpecial, 
                         wCI_RollOrgIOUSpecial, wCI_RollOrgHoldIOUSpecial, wCI_RollIOUSpecial, wCI_RollHoldIOUSpecial, wCI_CommOrgIOUSpecial, wCI_CommOrgHoldIOUSpecial, wCI_CommIOUSpecial, wCI_CommHoldIOUSpecial, 
                         wS_CommRateIOUSpecial, wS_RollOrgIOUSpecial, wS_RollOrgHoldIOUSpecial, wS_RollIOUSpecial, wS_RollHoldIOUSpecial, wS_CommOrgIOUSpecial, wS_CommOrgHoldIOUSpecial, wS_CommIOUSpecial, 
                         wS_CommHoldIOUSpecial, wI_RollOrgExpireIOUSpecial, wI_RollExpireIOUSpecial, wI_CommOrgExpireIOUSpecial, wI_CommExpireIOUSpecial, wCI_RollOrgExpireIOUSpecial, wCI_RollExpireIOUSpecial, 
                         wCI_CommOrgExpireIOUSpecial, wCI_CommExpireIOUSpecial, wS_RollOrgExpireIOUSpecial, wS_RollExpireIOUSpecial, wS_CommOrgExpireIOUSpecial, wS_CommExpireIOUSpecial, wI_CommOrgBFIOUSpecial, 
                         wI_CommBFIOUSpecial, wCI_CommOrgBFIOUSpecial, wCI_CommBFIOUSpecial, wS_CommOrgBFIOUSpecial, wS_CommBFIOUSpecial
FROM            dbo.eSettleTranDtl_TryRun AS stdtr
WHERE        (1 = 0)
GO
