if not exists (Select * from mLookUpLang where wType='TT_LOCATION' and wCode='vietnam')
begin
	insert into mLookUpLang (wType , wCode, wTitle ,wLang)
		select 'TT_LOCATION' as wType, 'vietnam' as wCode, N'¶V«n' as wTitle	, 'zh-TW' as wLang
		union all
		select 'TT_LOCATION' as wType, 'vietnam' as wCode, N'Vietnam' as wTitle	, 'en-US' as wLang
end