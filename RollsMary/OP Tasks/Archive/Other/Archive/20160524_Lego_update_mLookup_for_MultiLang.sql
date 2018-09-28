update m set 
	 wDescr ='Australia'
from mLookup m 
where wType ='country' and wCode='australia'

update m set 
	 wDescr ='Australia (HKD)'
from mLookup m 
where wType ='country' and wCode='australia_hkd'

update m set 
	wDescr ='Korea'
from mLookup m 
where wType ='country' and wCode='korea'

update m set 
	m.wDescr ='Macau'
from mLookup m 
where wType ='country' and wCode='macau'


update m set 
	 wDescr ='Manila'
from mLookup m 
where wType ='country' and wCode='manila'


update m set 
	wDescr ='Philippines'
from mLookup m 
where wType ='country' and wCode='philippines'
