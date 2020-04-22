SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlaySettleItemSet]
AS
SELECT
    ebpsis.RowID,
    ebpsis.wCompNo,
    ebpsis.wCageCodeIn,
    ebpsis.wAgentCodeIn,
    ebpsis.wLineGrp,
    ebpsis.wRatio,
    ebpsis.wType,
    ebpsis.wCurrCode,
    ebpsis.wChipCode,
    ebpsis.wPlayType,
    ebpsis.wCustType,
    ebpsis.wCapitalType,
    ebpsis.wStatus,
    ebpsis.wEffectYearMth,
    ebpsis.wExpireYearMth,
    ebpsis.wSettleCurrCode,
    ebpsis.wCompCodeIn,
    ebpsis.wAgentCodeIn01,
    ebpsis.wAgentCodeIn02,
    ebpsis.wAgentCodeIn03,
    ebpsis.wAgentCodeIn04,
    ebpsis.wAgentCodeIn05,
    ebpsis.wAgentCodeIn06,
    ebpsis.wAgentCodeIn07,
    ebpsis.wAgentCodeIn08,
    ebpsis.wAgentCodeIn09,
    ebpsis.wAgentCodeIn10,
    ebpsis.wIntroducerCodeIn01,
    ebpsis.wIntroducerCodeIn02,
    ebpsis.wCompCommRate,
    ebpsis.wCommRate01,
    ebpsis.wCommRate02,
    ebpsis.wCommRate03,
    ebpsis.wCommRate04,
    ebpsis.wCommRate05,
    ebpsis.wCommRate06,
    ebpsis.wCommRate07,
    ebpsis.wCommRate08,
    ebpsis.wCommRate09,
    ebpsis.wCommRate10,
    ebpsis.wIntroCommRate01,
    ebpsis.wIntroCommRate02,
    ebpsis.wCompDrinkRate,
    ebpsis.wDrinkRate01,
    ebpsis.wDrinkRate02,
    ebpsis.wDrinkRate03,
    ebpsis.wDrinkRate04,
    ebpsis.wDrinkRate05,
    ebpsis.wDrinkRate06,
    ebpsis.wDrinkRate07,
    ebpsis.wDrinkRate08,
    ebpsis.wDrinkRate09,
    ebpsis.wDrinkRate10,
    ebpsis.wIntroDrinkRate01,
    ebpsis.wIntroDrinkRate02,
    ebpsis.wDrinkToCashRate,
    ebpsis.wDrinkToCashRate_Share,
    ebpsis.wAgentLevel01,
    ebpsis.wAgentLevel02,
    ebpsis.wAgentLevel03,
    ebpsis.wAgentLevel04,
    ebpsis.wAgentLevel05,
    ebpsis.wAgentLevel06,
    ebpsis.wAgentLevel07,
    ebpsis.wAgentLevel08,
    ebpsis.wAgentLevel09,
    ebpsis.wAgentLevel10,
    ebpsis.wUpdBy,
    ebpsis.wUpdDt,
    ebpsis.wRemark
FROM [RollsMary].[dbo].eBPlaySettleItemSet AS ebpsis
WHERE 1 = 0;








GO
