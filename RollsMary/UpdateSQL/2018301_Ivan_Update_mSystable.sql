IF Not Exists(Select * FROM mSysTable Where wItemCode = 'MAKER_IVR_IS_MD_TEL' AND wValue = N'市場部::+853-6300 9911')
BEGIN
	INSERT INTO mSysTable (wItemCode, wDesc, wValue, wType, wCompNo,wIsEditByUser, wLocationGrp) Values
	('MAKER_IVR_IS_MD_TEL', N'市場部線的第三層出碼時爆額/過期額大於股本月息相加需打市場部', N'市場部::+853-6300 9911',
	 'SYS', 0 ,0, ''
	)
END

IF Not Exists(Select * FROM mSysTable Where wItemCode = 'MAKER_IVR_NOT_MD_TEL' AND wValue = N'信貸部:LESLIE:+852-62539191')
BEGIN
	INSERT INTO mSysTable (wItemCode, wDesc, wValue, wType, wCompNo,wIsEditByUser, wLocationGrp) Values
	('MAKER_IVR_NOT_MD_TEL', N'非市場部線的第三層出碼時爆額/過期額大於股本月息相加需打給信貸部', N'信貸部:LESLIE:+852-62539191',
	 'SYS', 0 ,0, ''
	)
END

IF Not Exists(Select * FROM mSysTable Where wItemCode = 'MAKER_IVR_NOT_MD_TEL' AND wValue = N'信貸部:WINNIE:+852-62777555')
BEGIN
	INSERT INTO mSysTable (wItemCode, wDesc, wValue, wType, wCompNo,wIsEditByUser, wLocationGrp) Values
	('MAKER_IVR_NOT_MD_TEL', N'非市場部線的第三層出碼時爆額/過期額大於股本月息相加需打給信貸部', N'信貸部:WINNIE:+852-62777555',
	 'SYS', 0 ,0, ''
	)
END

IF Not Exists(Select * FROM mSysTable Where wItemCode = 'IS_NOT_ENABLE_RATE_TYPE_LOCATION' )
BEGIN
	INSERT INTO mSysTable (wItemCode, wDesc, wValue, wType, wCompNo,wIsEditByUser, wLocationGrp) Values
	('IS_NOT_ENABLE_RATE_TYPE_LOCATION', N'地點不可以用公司匯率', N'macau, philippines, manila, vietnam, cambodia',
	 'SYS', 0 ,0, ''
	)
END



