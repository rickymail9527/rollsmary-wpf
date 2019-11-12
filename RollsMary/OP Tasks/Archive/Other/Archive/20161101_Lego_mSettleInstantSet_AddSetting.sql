--select Top 1 * from mSettleInstantSet where wSettleType='MA' and wItemCode='SYS'
if not exists (select * from mSettleInstantSet where wType='CommRateVietnam' and wItemCode ='SYS')
 begin
	insert into  mSettleInstantSet (wCompNo,wType,	wItemCode,	wDesc,	wValue,	wOption,	wOptType,	wLvlAgentCodeIn,	wIsEditByUser,	wOptValue,	wSettleType,	wUpdBy,	wUpdDt,	wOtherValue)
	Select 0 as wCompNo, 
		'CommRateVietnam' as wType, 
		'SYS' as wItemCode, 
		'Vietnam Rate Setting' as wDesc, 
		wPlayType as wValue,
		wCounterChipCode as wOption,
		wCurrCode as wOptType,
		'' as wLvlAgentCodeIn,
		0 as wIsEditByUser,
		900 as wOpValue,
		'VN' as wSettleType,
		'1000000251' as wUpdBy,
		getdate() as wUpdDt,
		900 as wOtherValue
	from 
		mRollCombo 
	where 
		wLocationGrp='viet01'
	group by 
		wPlayType, wCounterChipCode, wCurrCode
end

-- Individual Setting
 if not exists (select * from mSettleInstantSet where wType='CommRateVietnam' and wItemCode ='I')
 begin
	insert into  mSettleInstantSet (wCompNo, wType,	wItemCode,	wDesc,	wValue,	wOption,	wOptType,	wLvlAgentCodeIn,	wIsEditByUser,	wOptValue,	wSettleType,	wUpdBy,	wUpdDt,	wOtherValue)

	select wCompNo, wType,	'I' as wItemCode,	N'Vietnam Rate Setting for AA844戶口(AA840小李哥下線' as wDesc,	wValue,	(m.wOption+', '+ m.wOptType) as wOption, '' as wOptType, 
	'9000013335' as wLvlAgentCodeIn,	wIsEditByUser,	wOptValue,	wSettleType,	wUpdBy,	wUpdDt,	wOtherValue
	 from 
		dbo.mSettleInstantSet m 
	 where 
		wType='CommRateVietnam' and wItemCode ='SYS'

end
	