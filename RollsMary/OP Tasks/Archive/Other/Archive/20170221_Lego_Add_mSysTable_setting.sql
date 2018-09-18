if not exists (select * from mSysTable where wItemCode ='SC_API_MAX_PWD_CONTINUE_FAIL')
begin
	insert into mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
		Select 'SC_API_MAX_PWD_CONTINUE_FAIL', 'Max Password continue failed times', 5,'SYS', 0, 0,''
end

if not exists (select * from mSysTable where wItemCode ='SC_API_PWD_CONTINUE_FAIL_IN_TIME')
begin
	insert into mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
		Select 'SC_API_PWD_CONTINUE_FAIL_IN_TIME', 'Password continue failed In Time', 10,'SYS', 0, 0,''
end

