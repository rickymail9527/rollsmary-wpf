-- 麻煩先把下面SMS枱頭［永利1太陽城］改回［永利太陽城］以及［永利2太陽城］改回［永利吉利太陽城］。
select * from mCompany where wcompno In (61,18)
--select * from mCompanyLineGrp where wExpireYearMth='' And wLineGrpCompCName In (N'永利1太陽城', N'永利2太陽城')
select * from mCompanyLineGrp where wExpireYearMth='' And wcompno In (61,18)

select * 
-- update c Set wLineGrpCompCName=N'永利太陽城', wLineGrpCompEName=N'Wynn Suncity'
from mCompanyLineGrp c where wExpireYearMth='' And wLineGrpCompCName In (N'永利1太陽城')

select * 
-- update c Set wLineGrpCompCName=N'永利吉利太陽城', wLineGrpCompEName=N'Wynn Joli Suncity'
from mCompanyLineGrp c where wExpireYearMth='' And wLineGrpCompCName In (N'永利2太陽城')