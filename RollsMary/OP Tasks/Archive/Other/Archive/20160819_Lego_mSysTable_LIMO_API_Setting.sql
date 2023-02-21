if not exists (Select * from mSysTable where wItemCode ='IS_ENABLE_IMPORTLIMOEXP_AFTERMTHEND')
begin
	insert into mSysTable (wItemCode, wDesc, wValue, wType, wCompNo ,	wIsEditByUser,	wLocationGrp)
		Select 'IS_ENABLE_IMPORTLIMOEXP_AFTERMTHEND', 'Allow Import LIMO Expense after Month End', 'N', 'SYS',	0,	1, ''	
end