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
	WITH cteAllSettleItemSet AS (
	   SELECT
		  wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, wAgentCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03,
		  wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wAgentLevel01, wAgentLevel02,
		  wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wIntroducerCodeIn01,
		  wIntroducerCodeIn02, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,
		  wIntroCommRate01, wIntroCommRate02, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08,
		  wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
	   FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT
		  wCompNo, wEffectYearMth, wExpireYearMth, wChipCode, wSettleType, wType, wRollTypeCode, wAgentCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03,
		  wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wAgentLevel01, wAgentLevel02,
		  wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wIntroducerCodeIn01,
		  wIntroducerCodeIn02, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,
		  wIntroCommRate01, wIntroCommRate02, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08,
		  wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
	   FROM arch.vwSettleItemSet AS vsis
	)
	Insert into @sRateList
	-- Level 1
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 1,
				s.wAgentCodeIn, s.wAgentCodeIn01, s.wCommRate01, s.wDrinkRate01
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 3
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 3,
				s.wAgentCodeIn, s.wAgentCodeIn02, s.wCommRate02, s.wDrinkRate02
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 4
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel03 is null THEN s.wAgentLevel02+1 ELSE s.wAgentLevel03 END),
				s.wAgentCodeIn, s.wAgentCodeIn03, s.wCommRate03, s.wDrinkRate03
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )	
	-- Level 5
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode,
				(CASE WHEN s.wAgentLevel04 is null THEN s.wAgentLevel03+1 ELSE s.wAgentLevel04 END),
				s.wAgentCodeIn, s.wAgentCodeIn04, s.wCommRate04, s.wDrinkRate04
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 6
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel05 is null THEN s.wAgentLevel04+1 ELSE s.wAgentLevel05 END),
				s.wAgentCodeIn, s.wAgentCodeIn05, s.wCommRate05, s.wDrinkRate05
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 7
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode,
				(CASE WHEN s.wAgentLevel06 is null THEN s.wAgentLevel05+1 ELSE s.wAgentLevel06 END),
				s.wAgentCodeIn, s.wAgentCodeIn06, s.wCommRate06, s.wDrinkRate06
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Level 8
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel07 is null THEN s.wAgentLevel06+1 ELSE s.wAgentLevel07 END),
				s.wAgentCodeIn, s.wAgentCodeIn07, s.wCommRate07, s.wDrinkRate07
			From cteAllSettleItemSet s 
	-- Level 9
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel08 is null THEN s.wAgentLevel07+1 ELSE s.wAgentLevel08 END),
				s.wAgentCodeIn, s.wAgentCodeIn08, s.wCommRate08, s.wDrinkRate08
			From cteAllSettleItemSet s 
	-- Level 10
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel09 is null THEN s.wAgentLevel08+1 ELSE s.wAgentLevel09 END),
				s.wAgentCodeIn, s.wAgentCodeIn09, s.wCommRate09, s.wDrinkRate09
			From cteAllSettleItemSet s 
	-- Level 11
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, 
				(CASE WHEN s.wAgentLevel10 is null THEN s.wAgentLevel09+1 ELSE s.wAgentLevel10 END),
				s.wAgentCodeIn, s.wAgentCodeIn10, s.wCommRate10, s.wDrinkRate10
			From cteAllSettleItemSet s 
	-- Introducer 01
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, '99',
				s.wAgentCodeIn, s.wIntroducerCodeIn01, s.wIntroCommRate01, s.wIntroDrinkRate01
			From cteAllSettleItemSet s 
			--here s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	-- Introducer 02
		union all
		select s.wCompNo, s.wEffectYearMth, s.wExpireYearMth, s.wChipCode, s.wSettleType, s.wType, s.wRollTypeCode, '99',
				s.wAgentCodeIn, s.wIntroducerCodeIn02, s.wIntroCommRate02, s.wIntroDrinkRate02
			From cteAllSettleItemSet s 
			--Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth )
	------------------------------------------------------------------------------------------------------
	IF (@pPreview = 'Y')
	BEGIN
		Select * from @sRateList
	END





GO
