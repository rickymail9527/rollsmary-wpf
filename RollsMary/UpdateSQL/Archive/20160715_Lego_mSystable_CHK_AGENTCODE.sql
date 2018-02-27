-- remove old Setting in Lookup
delete FROM dbo.mLookUp WHERE wType = 'CHK_AGENTCODE'

-- add to mSystable
if isnull((Select count(*) from mSysTable where wItemCode='CHK_AGENTCODE_V'),0)=0
begin
	insert into mSysTable ( wItemCode,	wDesc,	wValue,	wType,	wCompNo,	wIsEditByUser,	wLocationGrp)
			select	'CHK_AGENTCODE_V', N'核對(鉅星)戶口格式' as wDesc, 'Y' , 'SYS', 0, 0, ''
end
   

