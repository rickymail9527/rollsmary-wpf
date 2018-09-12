if not exists (Select * from mSysTable where wItemCode ='IS_ENABLE_INSTANT_V2')
begin
	insert into mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
		Select 'IS_ENABLE_INSTANT_V2', N'§Y¥X V2','Y','SYS',	0, 	0, ''
end		