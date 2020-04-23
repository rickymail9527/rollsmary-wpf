SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateSettleItemSetDtl]
(
	--@pYearMth varchar(6),
	@pPreview varchar(1),
	@pRtn int output
)
AS
	SET NOCOUNT ON 
	DECLARE @sRateList Table
    (
    	wCompNo int,
    	wEffectYearMth varchar(6),
    	wExpireYearMth varchar(6),
    	wChipCode varchar(10),
    	wSettleType varchar(10),
    	wType varchar(5),
    	wRollTypeCode varchar(5),
    	wAgentLevel int,
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,4) default 0,
		wDrinkRate NUMERIC(18,4) default 0
    );	
	----------------------------------------------------------------------------------------
	Insert into @sRateList
	-- Level 1
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 1,
				wAgentCodeIn, wAgentCodeIn01, wCommRate01, wDrinkRate01
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 3
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 3,
				wAgentCodeIn, wAgentCodeIn02, wCommRate02, wDrinkRate02
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 4
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel03 is null THEN wAgentLevel02+1 ELSE wAgentLevel03 END),
				wAgentCodeIn, wAgentCodeIn03, wCommRate03, wDrinkRate03
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 5
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode,
				(CASE WHEN wAgentLevel04 is null THEN wAgentLevel03+1 ELSE wAgentLevel04 END),
				wAgentCodeIn, wAgentCodeIn04, wCommRate04, wDrinkRate04
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 6
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel05 is null THEN wAgentLevel04+1 ELSE wAgentLevel05 END),
				wAgentCodeIn, wAgentCodeIn05, wCommRate05, wDrinkRate05
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 7
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode,
				(CASE WHEN wAgentLevel06 is null THEN wAgentLevel05+1 ELSE wAgentLevel06 END),
				wAgentCodeIn, wAgentCodeIn06, wCommRate06, wDrinkRate06
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 8
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel07 is null THEN wAgentLevel06+1 ELSE wAgentLevel07 END),
				wAgentCodeIn, wAgentCodeIn07, wCommRate07, wDrinkRate07
			From eSettleItemSet s 
	-- Level 9
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel08 is null THEN wAgentLevel07+1 ELSE wAgentLevel08 END),
				wAgentCodeIn, wAgentCodeIn08, wCommRate08, wDrinkRate08
			From eSettleItemSet s 
	-- Level 10
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel09 is null THEN wAgentLevel08+1 ELSE wAgentLevel09 END),
				wAgentCodeIn, wAgentCodeIn09, wCommRate09, wDrinkRate09
			From eSettleItemSet s 
	-- Level 11
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, 
				(CASE WHEN wAgentLevel10 is null THEN wAgentLevel09+1 ELSE wAgentLevel10 END),
				wAgentCodeIn, wAgentCodeIn10, wCommRate10, wDrinkRate10
			From eSettleItemSet s 
	-- Introducer 01
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, '99',
				wAgentCodeIn, wIntroducerCodeIn01, wIntroCommRate01, wIntroDrinkRate01
			From eSettleItemSet s 
			--here s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Introducer 02
		union all
		select wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, '99',
				wAgentCodeIn, wIntroducerCodeIn02, wIntroCommRate02, wIntroDrinkRate02
			From eSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	------------------------------------------------------------------------------------------------------
	IF (@pPreview = 'Y')
	BEGIN
		Select * from @sRateList
	END





GO
