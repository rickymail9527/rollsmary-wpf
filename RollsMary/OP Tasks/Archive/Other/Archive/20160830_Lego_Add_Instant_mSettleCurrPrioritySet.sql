IF not exists (select * from dbo.mSettleCurrPrioritySet where wProcessName='INSTANT_SETTLE')
BEGIN
	insert into dbo.mSettleCurrPrioritySet (wProcessName,	wType,	wLocationGrp_Source,	wLocationGrp_Target,	wCurrCode,	wPriority)
		select 
			'INSTANT_SETTLE' AS wProcessName,	
			wType,	
			wLocationGrp_Source,	
			wLocationGrp_Target,	
			wCurrCode,	
			wPriority
		from 
			dbo.mSettleCurrPrioritySet 
		where 
			wProcessName='MTH_END_SETTLE'
END

