
if (not exists (Select * from mSysTable where wItemCode='TG_API_ONETIMEPASS_MAX_RETRY'))
begin
	insert into mSysTable (wItemCode,	wDesc,	wValue,	wType,	wCompNo,	wIsEditByUser,	wLocationGrp)	
		Select 'TG_API_ONETIMEPASS_MAX_RETRY', 'One Time Pass Max Retry', '4', 'SYS', 0 ,0 ,''
		union all
		Select 'TG_API_ONETIMEPASS_TIMEOUT', 'One Time Pass Time-out in Sec.', '600', 'SYS', 0 ,0 ,''
end