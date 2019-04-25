SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwSettleItemSet]
AS
SELECT
	  sis.RowID ,
      sis.wItemSetCodeIn ,
      sis.wCompNo ,
      sis.wPeriodCodeIn ,
      sis.wChipCode ,
      sis.wSettleType ,
      sis.wType ,
      sis.wAgentCodeIn ,
      sis.wCompCodeIn ,
      sis.wAgentCodeIn01 ,
      sis.wAgentCodeIn02 ,
      sis.wAgentCodeIn03 ,
      sis.wAgentCodeIn04 ,
      sis.wAgentCodeIn05 ,
      sis.wAgentCodeIn06 ,
      sis.wAgentCodeIn07 ,
      sis.wAgentCodeIn08 ,
      sis.wAgentCodeIn09 ,
      sis.wAgentCodeIn10 ,
      sis.wIntroducerCodeIn01 ,
      sis.wIntroducerCodeIn02 ,
      sis.wRollTypeCode ,
      sis.wCompCommRate ,
      sis.wCommRate01 ,
      sis.wCommRate02 ,
      sis.wCommRate03 ,
      sis.wCommRate04 ,
      sis.wCommRate05 ,
      sis.wCommRate06 ,
      sis.wCommRate07 ,
      sis.wCommRate08 ,
      sis.wCommRate09 ,
      sis.wCommRate10 ,
      sis.wIntroCommRate01 ,
      sis.wIntroCommRate02 ,
      sis.wCompDrinkRate ,
      sis.wDrinkRate01 ,
      sis.wDrinkRate02 ,
      sis.wDrinkRate03 ,
      sis.wDrinkRate04 ,
      sis.wDrinkRate05 ,
      sis.wDrinkRate06 ,
      sis.wDrinkRate07 ,
      sis.wDrinkRate08 ,
      sis.wDrinkRate09 ,
      sis.wDrinkRate10 ,
      sis.wIntroDrinkRate01 ,
      sis.wIntroDrinkRate02 ,
      sis.wStatus ,
      sis.wUpdBy ,
      sis.wUpdDt ,
      sis.wDrinkToCashRate ,
      sis.wDrinkPeriod ,
      sis.wDrinkStatus ,
      sis.wUpdBy_Drink ,
      sis.wUpdDt_Drink ,
      sis.wEffectYearMth ,
      sis.wExpireYearMth ,
      sis.wDrinkToCashRate_Share ,
      sis.wLineGrp ,
      sis.wAgentLevel01 ,
      sis.wAgentLevel02 ,
      sis.wAgentLevel03 ,
      sis.wAgentLevel04 ,
      sis.wAgentLevel05 ,
      sis.wAgentLevel06 ,
      sis.wAgentLevel07 ,
      sis.wAgentLevel08 ,
      sis.wAgentLevel09 ,
      sis.wAgentLevel10 ,
      sis.wCurrCode ,
      sis.wFxRate ,
      sis.wSettleCurrCode ,
      sis.wRemark ,
      sis.wPlayType ,
      sis.wCageCodeIn ,
      sis.wRewardsCodeIn01 ,
      sis.wRewardsCommRate01 ,
      sis.wRewardsDrinkRate01
FROM [RollsMary].[dbo].[eSettleItemSet] AS sis
WHERE 1 = 0;










GO
