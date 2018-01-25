if (not exists (Select * from mSysTable where wItemCode ='SYNC_TG_URL') )
begin 
	insert into mSysTable (wItemCode,	wDesc,	wValue,	wType,	wCompNo,	wIsEditByUser,	wLocationGrp)
		select 'SYNC_TG_URL', N'URL to call TG API (OneTimePass)', 'http://wallet.soonest.cc', 'SYS',	0,	0	,''
		union all
		select 'SYNC_TG_PREFIX', N'Prefix of Signature', 'SCtest', 'SYS',	0,	0	,''
		union all
		select 'SYNC_TG_TOKEN', N'Token of Signature', 'dewDJmiafqb7VeSxOKtE1L3r2tMy6FA55UVMofxl6G5rBrL8mlahU', 'SYS',	0,	0	,''
end