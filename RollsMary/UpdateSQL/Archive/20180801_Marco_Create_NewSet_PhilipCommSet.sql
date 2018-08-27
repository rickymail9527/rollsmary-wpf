/***** 
	OP#20932 批量設定佣金條件未確認
	8月1日, 菲律賓區轉用新佣金Rate, 所以要copy 一set new commission setting if effect year mth <= 201808
	(create 佣金setting and effect year mth start at 201808)
******/


/*
	truncate table test.eSettleItemSet_180801_SourceFr

	;With cteCommList as (
		select distinct s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wRollTypeCode, isnull(s.wChipCode,'') as wChipCode, isnull(s.wCurrCode,'') as wCurrCode, 
				isnull(s.wPlayType,'') as wPlayType, s.wEffectYearMth, s.wExpireYearMth
		from eSettleItemSet s with (nolock)
			inner join mCompany cp on s.wCompNo=cp.wCompNo
			where cp.wLocationGrp in ('philip01', 'philip02')
				And s.wCurrCode In ('HKD','CNY','PHP')
				And s.wEffectYearMth>='201808' 
	)
	insert into test.eSettleItemSet_180801_SourceFr
		(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, 
							 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, 
							 wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, 
							 wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, 
							 wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, 
							 wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		)
	select s.RowID, s.wItemSetCodeIn, s.wCompNo, s.wPeriodCodeIn, s.wChipCode, s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04,
							 s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, s.wRollTypeCode, s.wCompCommRate, s.wCommRate01,
							 s.wCommRate02, s.wCommRate03, s.wCommRate04, s.wCommRate05, s.wCommRate06, s.wCommRate07, s.wCommRate08, s.wCommRate09, s.wCommRate10, s.wIntroCommRate01, s.wIntroCommRate02, s.wCompDrinkRate,
							 s.wDrinkRate01, s.wDrinkRate02, s.wDrinkRate03, s.wDrinkRate04, s.wDrinkRate05, s.wDrinkRate06, s.wDrinkRate07, s.wDrinkRate08, wDrinkRate09, s.wDrinkRate10, wIntroDrinkRate01, s.wIntroDrinkRate02, s.wStatus, s.wUpdBy,
							 s.wUpdDt, s.wDrinkToCashRate, s.wDrinkPeriod, s.wDrinkStatus, s.wUpdBy_Drink, s.wUpdDt_Drink, s.wEffectYearMth, s.wExpireYearMth, s.wDrinkToCashRate_Share, s.wLineGrp, s.wAgentLevel01, s.wAgentLevel02, s.wAgentLevel03,
							 s.wAgentLevel04, s.wAgentLevel05, s.wAgentLevel06, s.wAgentLevel07, s.wAgentLevel08, s.wAgentLevel09, s.wAgentLevel10, s.wCurrCode, s.wFxRate, wSettleCurrCode, s.wRemark, s.wPlayType, s.wCageCodeIn,
							 s.wRewardsCodeIn01, s.wRewardsCommRate01, s.wRewardsDrinkRate01
	from eSettleItemSet s with (nolock)
		inner join mCompany cp with (nolock) on s.wCompNo=cp.wCompNo
		left join cteCommList comm on s.wCompNo=comm.wCompNo and s.wCageCodeIn=comm.wCageCodeIn and s.wAgentCodeIn=comm.wAgentCodeIn and s.wRollTypeCode=comm.wRollTypeCode 
				and isnull(s.wChipCode,'')=comm.wChipCode and isnull(s.wCurrCode,'')=comm.wCurrCode and isnull(s.wPlayType,'')=comm.wPlayType
		where cp.wLocationGrp in ('philip01', 'philip02')
			And s.wCurrCode In ('HKD','CNY','PHP')
			And s.wExpireYearMth=''
			And comm.wCompNo is null
*/

/*
	select *
	-- update s Set wExpireYearMth='201807'
	from eSettleItemSet s with (nolock)
	inner join test.eSettleItemSet_180801_SourceFr sf on s.RowID=sf.RowID
*/

/*
	/*
		select * from test.eSettleItemSet_180801_SourceFr
		select * from test.eSettleItemSet_180801_SourceTo
	*/
	truncate table test.eSettleItemSet_180801_SourceTo

	DECLARE @pCreateCompNo INT = 97
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Select @sRecCount = count(*)+1 
		from test.eSettleItemSet_180801_SourceFr s
	EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
	SET @sStartRID = @sRID - (@sRecCount)

	insert into
		test.eSettleItemSet_180801_SourceTo
		(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, 
							 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, 
							 wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, 
							 wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, 
							 wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, 
							 wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		)
		select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
			s.wCompNo, ISNULL(s.wPeriodCodeIn, (CAST(s.wCompNo as varchar(2))+'_201808_00')), s.wChipCode, s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04,
			s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, s.wRollTypeCode, s.wCompCommRate, s.wCommRate01,
			s.wCommRate02, s.wCommRate03, s.wCommRate04, s.wCommRate05, s.wCommRate06, s.wCommRate07, s.wCommRate08, s.wCommRate09, s.wCommRate10, s.wIntroCommRate01, s.wIntroCommRate02, s.wCompDrinkRate,
			s.wDrinkRate01, s.wDrinkRate02, s.wDrinkRate03, s.wDrinkRate04, s.wDrinkRate05, s.wDrinkRate06, s.wDrinkRate07, s.wDrinkRate08, wDrinkRate09, s.wDrinkRate10, wIntroDrinkRate01, s.wIntroDrinkRate02, 'O' as wStatus, 1000000001 as wUpdBy,
			getdate() as wUpdDt, s.wDrinkToCashRate, s.wDrinkPeriod, s.wDrinkStatus, 1000000001 as wUpdBy_Drink, getdate() as wUpdDt_Drink, '201808', '', s.wDrinkToCashRate_Share, s.wLineGrp, s.wAgentLevel01, s.wAgentLevel02, s.wAgentLevel03,
			s.wAgentLevel04, s.wAgentLevel05, s.wAgentLevel06, s.wAgentLevel07, s.wAgentLevel08, s.wAgentLevel09, s.wAgentLevel10, s.wCurrCode, s.wFxRate, wSettleCurrCode, s.wRemark, s.wPlayType, s.wCageCodeIn,
			s.wRewardsCodeIn01, s.wRewardsCommRate01, s.wRewardsDrinkRate01
		from test.eSettleItemSet_180801_SourceFr s with (nolock)
*/
	
/*
	insert into eSettleItemSet
			(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, 
							 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, 
							 wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, 
							 wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, 
							 wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, 
							 wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		)
	select 
			RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, 
			wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, 
			wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
			wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, 
			wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, 
			wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, 
			wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		from test.eSettleItemSet_180801_SourceTo s with (nolock)
*/