




CREATE View [dbo].[vwSettleItemSetDtl]
AS
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'COMP' as wSetType, wAgentCodeIn, wCompCodeIn as wLvlAgentCodeIn, 
	wCompCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wEffectYearMth as wEffectYearMth, wExpireYearMth as wExpireYearMth From eSettleItemSet Where wCompCodeIn != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn01, wCommRate01, 
	wDrinkRate01, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn01 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn02, wCommRate02, 
	wDrinkRate02, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn02 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn03, wCommRate03, 
	wDrinkRate03, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn03 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn04, wCommRate04, 
	wDrinkRate04, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn04 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn05, wCommRate05, 
	wDrinkRate05, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn05 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn06, wCommRate06, 
	wDrinkRate06, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn06 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn07, wCommRate07, 
	wDrinkRate07, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn07 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn08, wCommRate08, 
	wDrinkRate08, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn08 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn09, wCommRate09, 
	wDrinkRate09, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn09 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'AGENT', wAgentCodeIn, wAgentCodeIn10, wCommRate10, 
	wDrinkRate10, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wAgentCodeIn10 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'INTRO', wAgentCodeIn, wIntroducerCodeIn01, wIntroCommRate01, 
	wIntroDrinkRate01, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wIntroducerCodeIn01 != ''
union all
select RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode,wCurrCode,wFxRate, wRollTypeCode, wSettleType, wType, 'INTRO',wAgentCodeIn, wIntroducerCodeIn02, wIntroCommRate02, 
	wIntroDrinkRate02, wEffectYearMth, wExpireYearMth from eSettleItemSet Where wIntroducerCodeIn02 != ''