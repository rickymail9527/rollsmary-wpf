if not exists(select * from dbo.mSysTable mst where mst.wItemCode = N'SUNCITYGRP_SUNAPP_URL' and wType = 'SYS')
BEGIN
insert into dbo.mSysTable values('SUNCITYGRP_SUNAPP_URL', N'APP SUN URL', N'http://10.201.102.36:8888/suncitygroup/apiSunApps/', 'SYS', 0, 0, '')
END
