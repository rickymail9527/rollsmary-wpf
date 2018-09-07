select * from mSysTable WHERE wItemCode='CISCO_CLICK_TO_CALL_URL'
SELECT * FROM dbo.mCompany WHERE wLocationGrp='viet01'
EXEC spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 15
EXEC spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 42
EXEC spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 1111
exec spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 34
exec spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 51
exec spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 31
exec spq.GetSysTable_IVR 'CISCO_API_KEY', 0

/*
	SELECT * 
		-- DELETE s
		FROM mSysTable s WHERE wItemCode='CISCO_CLICK_TO_CALL_URL' AND wCompNo=0 AND wLocationGrp = ''
	-----------------
	-- OSEA: Áú°ê, ¿D¬w 
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://Voipsrv-mo.suncity-group.com:8888', 'SYS', 0, 0, 'aust01' UNION ALL 
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://Voipsrv-mo.suncity-group.com:8888', 'SYS', 0, 0, 'aust02' UNION ALL
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://Voipsrv-mo.suncity-group.com:8888', 'SYS', 0, 0, 'kor01'
	-- MO: ¿Dªù 
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://Voipsrv-mo.suncity-group.com:8888', 'SYS', 0, 0, 'mac01'
	-- MNL:  µá«ß»«, °¨¥§©Ô
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://voipsrv-mnl.suncity-group.com:8888', 'SYS', 0, 0, 'philip01' UNION ALL 
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://voipsrv-mnl.suncity-group.com:8888', 'SYS', 0, 0, 'philip02'
	-- OSSA: ¶V«n, ¬Z®H¹ë
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
		SELECT 'CISCO_CLICK_TO_CALL_URL', 'CISCO click to dial URL', 'http://Voipsrv-mo.suncity-group.com:8888', 'SYS', 0, 0, 'viet01'
	-----------------
	-- ¶V«n (use New Format)
	SELECT * 
		-- UPDATE s SET wLocationGrp = '[PREFIX]84', wValue='http://Voipsrv-ossa.suncity-group.com:8888'
		FROM mSysTable s WHERE wItemCode='CISCO_CLICK_TO_CALL_URL' AND wCompNo=51
*/

