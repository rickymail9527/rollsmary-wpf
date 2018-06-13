--select wType from mSettleInstantSet where wOtherValue is not null
--group by wType


select * from mSettleInstantSet

update m set wOtherValue =wValue
--select * 
from mSettleInstantSet m where wType in ('CommRate')


update m set wOtherValue =wOptValue
--select * 
from mSettleInstantSet m where wType in ('CommRateCaCaYan','CommRateManila') 


update m set wOtherValue =wOption
--select * 
from mSettleInstantSet m where wType in ('CardRate') 