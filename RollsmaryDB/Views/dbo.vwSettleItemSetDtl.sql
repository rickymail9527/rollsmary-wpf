SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [dbo].[vwSettleItemSetDtl]
AS
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'COMP' AS wSetType, wAgentCodeIn, wCompCodeIn AS wLvlAgentCodeIn, 
	wCompCommRate AS wCommRate, wCompDrinkRate AS wDrinkRate, wEffectYearMth AS wEffectYearMth, wExpireYearMth AS wExpireYearMth FROM eSettleItemSet WHERE wCompCodeIn != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn01, wCommRate01, 
	wDrinkRate01, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn01 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn02, wCommRate02, 
	wDrinkRate02, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn02 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn03, wCommRate03, 
	wDrinkRate03, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn03 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn04, wCommRate04, 
	wDrinkRate04, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn04 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn05, wCommRate05, 
	wDrinkRate05, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn05 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn06, wCommRate06, 
	wDrinkRate06, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn06 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn07, wCommRate07, 
	wDrinkRate07, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn07 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn08, wCommRate08, 
	wDrinkRate08, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn08 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn09, wCommRate09, 
	wDrinkRate09, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn09 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn10, wCommRate10, 
	wDrinkRate10, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wAgentCodeIn10 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'INTRO', wAgentCodeIn, wIntroducerCodeIn01, wIntroCommRate01, 
	wIntroDrinkRate01, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wIntroducerCodeIn01 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'INTRO',wAgentCodeIn, wIntroducerCodeIn02, wIntroCommRate02, 
	wIntroDrinkRate02, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wIntroducerCodeIn02 != ''
UNION ALL
SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'REWARD',wAgentCodeIn, wRewardsCodeIn01, wRewardsCommRate01, 
	wRewardsDrinkRate01, wEffectYearMth, wExpireYearMth FROM eSettleItemSet WHERE wRewardsCodeIn01 != ''








GO
