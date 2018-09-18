if not exists (select * from mSysTable where wItemCode ='SC_API_ONETIMEPASS_RESET_MAX_RETRY')
begin
	insert into mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
		Select 'SC_API_ONETIMEPASS_RESET_MAX_RETRY', 'One Time Pass Reset Max Retry', 5,'SYS', 0, 0,''
end