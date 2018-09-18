IF not exists (Select * from mSysTable where wItemCode='IS_ENABLE_MTHPAID_SETTLE_EXP')
begin
insert into mSysTable (wItemCode,	wDesc,	wValue,	wType,	wCompNo,	wIsEditByUser,wLocationGrp)
	Select 'IS_ENABLE_MTHPAID_SETTLE_EXP',	N'綜合出糧 找本月消費 On/Off', 'N',	'SYS',	0,	0	,''
end