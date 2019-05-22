-------------------------------------------------------------------------------
declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info	

select e.wStoreOutOneTimeLimit, e.wStoreOutOneTimeLimitAmt, e.wStoreOutPeriodLimit, e.wStoreOutPeriodLimitAmt, a.wType, a.* 
 --Update e set wStoreOutOneTimeLimit='Y', wStoreOutOneTimeLimitAmt=50000000, wStoreOutPeriodLimit='Y', wStoreOutPeriodLimitAmt=100000000
	from magent a
	Left join mAgentExt e on a.wAgentCodeIn=e.wAgentCodeIn	
where a.wtype in ('AGENT', 'STORE')
	--and (isnull(wStoreOutPeriodLimitAmt,0)=0 or isnull(wStoreOutOneTimeLimitAmt,0) =0)
	