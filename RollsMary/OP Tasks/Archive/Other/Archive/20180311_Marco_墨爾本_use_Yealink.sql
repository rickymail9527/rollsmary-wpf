	SELECT *
	FROM dbo.mSysTable
	WHERE
		wItemCode In ('IS_USE_IVR_QUEUE', 'CISCO_CLICK_TO_CALL_URL', 'ALLOW_CISCO_IVR')
		and (wcompno in (31,53) or wLocationGrp='aust01')
	ORDER BY wItemCode DESC, wCompNo


	Select *
	-- update s set wValue='T'
	from msysTable s
	where wItemCode='IS_USE_IVR_QUEUE' and wcompno=31

	/*
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )			
		SELECT 'CISCO_CLICK_TO_CALL_URL', N'CISCO click to dial URL', N'http://Voipsrv-osea.suncity-group.com:8888', 'SYS', 31, 1, '[PREFIX]61'
	*/

	select *
	-- update s set wValue='Y'
	from msysTable s
	where wItemCode='ALLOW_CISCO_IVR' and wcompno=31

	--update  s set wIsEditByUser=0 from mSysTable s where rowid=1952
	