SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO











CREATE VIEW [arch].[vwSettleTranDtl_TryRun]
AS
SELECT stdtr.RowID ,
       stdtr.wCompNo ,
       stdtr.wCageCodeIn ,
       stdtr.wSettleTranNo ,
       stdtr.wYearMth ,
       stdtr.wDate ,
       stdtr.wCurDateTime ,
       stdtr.wShift ,
       stdtr.wSettleType ,
       stdtr.wSettleCompNo ,
       stdtr.wAgentCodeIn ,
       stdtr.wDnAgentCodeIn ,
       stdtr.wCurrCode ,
       stdtr.wCurrCodeLocal ,
       stdtr.wFxRateCurrToLocal ,
       stdtr.wFxRateDivideCurrToLocal ,
       stdtr.wC_RollOrg ,
       stdtr.wC_Roll ,
       stdtr.wC_CommRate ,
       stdtr.wC_DrinkRate ,
       stdtr.wC_CommOrg ,
       stdtr.wC_DrinkOrg ,
       stdtr.wC_Comm ,
       stdtr.wC_Drink ,
       stdtr.wS_RollOrg ,
       stdtr.wS_Roll ,
       stdtr.wS_CommRate ,
       stdtr.wS_DrinkRate ,
       stdtr.wS_CommOrg ,
       stdtr.wS_DrinkOrg ,
       stdtr.wS_Comm ,
       stdtr.wS_Drink ,
       stdtr.wI_RollOrg ,
       stdtr.wI_Roll ,
       stdtr.wI_CommRate ,
       stdtr.wI_DrinkRate ,
       stdtr.wI_CommOrg ,
       stdtr.wI_DrinkOrg ,
       stdtr.wI_Comm ,
       stdtr.wI_Drink ,
       stdtr.wCI_RollOrg ,
       stdtr.wCI_Roll ,
       stdtr.wCI_CommRate ,
       stdtr.wCI_DrinkRate ,
       stdtr.wCI_CommOrg ,
       stdtr.wCI_DrinkOrg ,
       stdtr.wCI_Comm ,
       stdtr.wCI_Drink ,
       stdtr.wBFDrink ,
       stdtr.wBFDrinkDeduct ,
       stdtr.wBFExp ,
       stdtr.wBFExpDeduct ,
       stdtr.wPenalty ,
       stdtr.wPenaltyDeduct ,
       stdtr.wCurTotComm ,
       stdtr.wCurTotDrink ,
       stdtr.wCurTotExp ,
       stdtr.wDrinkToNextMonth ,
       stdtr.wDrinkToCash ,
       stdtr.wDrinkRemain ,
       stdtr.wExpRemain ,
       stdtr.wCommission ,
       stdtr.wCommissionCutoff ,
       stdtr.wTranType ,
       stdtr.wStatus ,
       stdtr.wUpdBy ,
       stdtr.wUpdDt ,
       stdtr.wCurTotExp_Card ,
       stdtr.wDrinkGrp ,
       stdtr.wSettleLevel ,
       stdtr.wSettleLineGrp ,
       stdtr.wBonusType ,
       stdtr.wCondition ,
       stdtr.wCurTotDrinkRemain ,
       stdtr.wDrinkToCashRate ,
       stdtr.wLocationGrp ,
       stdtr.wTableType ,
       stdtr.wCurTotExp_Org ,
       stdtr.wCurTotExp_CardOrg ,
       stdtr.wCurTotExpFxRate ,
       stdtr.wGlobalPoint_InHKD ,
       stdtr.wGlobalPointUse_InHKD ,
       stdtr.wGlobalPointUse_InForeignCurr ,
       stdtr.wGlobalPointFxRateToLocal ,
       stdtr.wFxRateCurrToHKD ,
       stdtr.wFxRateDivideCurrToHKD ,
       stdtr.wCommissionCutoffHKD ,
       stdtr.wExpRemainFinal_Normal ,
       stdtr.wExpRemainFinal_Card ,
       stdtr.wDrinkShareExpirePeriod ,
       stdtr.wDrinkNonShareExpirePeriod ,
       stdtr.wPlayType ,
       stdtr.wChipCode ,
       stdtr.wShowType ,
       stdtr.wCustType ,
       stdtr.wBFExpRemain ,
       stdtr.wBFExpRemainFinal_Normal ,
       stdtr.wBFExpRemainFinal_Card ,
       stdtr.wMI_RollOrg ,
       stdtr.wMI_Roll ,
       stdtr.wMI_CommRate ,
       stdtr.wMI_DrinkRate ,
       stdtr.wMI_CommOrg ,
       stdtr.wMI_DrinkOrg ,
       stdtr.wMI_Comm ,
       stdtr.wMI_Drink ,
       stdtr.wIsLocalCapital ,
       stdtr.wSettleCageCodeIn ,
       stdtr.wIsTelbRolling ,
       stdtr.wIsSCGunner ,
       stdtr.wPointSettleType ,
       stdtr.wIsRewards,
	   stdtr.wCommSettleCurrCode,
	   stdtr.wC_CommSettle,
	   stdtr.wS_CommSettle,
	   stdtr.wI_CommSettle,
	   stdtr.wCI_CommSettle,
	   stdtr.wMI_CommSettle
FROM [RollsMary].[dbo].[eSettleTranDtl_TryRun] AS stdtr
WHERE 1 = 0;











GO
