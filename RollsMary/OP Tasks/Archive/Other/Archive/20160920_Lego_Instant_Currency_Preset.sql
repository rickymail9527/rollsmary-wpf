

-- 如Live 時, update 最新Fxrate
;with cteKey as (
	select wCurrCode, wToCurrCode, max(wUpdDt) as wKey
	from mCurrencyPeriod
	where wType='DATE'
	group by wCurrCode, wToCurrCode
),
cteSrc as (
Select	m.wCurrCode, 
		m.wToCurrCode, 
		m.wFxRate, 
		m.wFxRateDivide		
from 
	mCurrencyPeriod m
inner join 
	cteKey k on k.wCurrCode =m.wCurrCode  and k.wToCurrCode=m.wToCurrCode and k.wKey=m.wUpdDt
)
update e set
	e.wFxRate=s.wFxRate,
	e.wFxRateDivide=s.wFxRateDivide,
	e.wFxRateDaily=s.wFxRate,
	e.wFxRateDivideDaily=s.wFxRateDivide
--Select e.*, s. *  
from 
dbo.eMthEndFxRate e 
inner join 
	cteSrc s on s.wCurrCode =e.wCurrCode and s.wToCurrCode =e.wToCurrCode 
where 
wType='INSTANT_SETTLE'



-------------------------------------------------------------
-- 即出V2  Enable 's Flag 
update m  set wValue='Y'
--select *
from mSysTable  m 
where wItemCode ='IS_ENABLE_INSTANT_V2'