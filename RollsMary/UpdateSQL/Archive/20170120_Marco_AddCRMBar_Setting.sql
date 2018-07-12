Insert into mSysTable
		(wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	Select 'CRM_BAR_TOP_URL', N'查數易CRM top toolbar', 'http://intranet2.suncity-group.com/crm/home/profileUser', 'SYS', 0, 1, ''
	Union all
	Select 'CRM_BAR_RIGHT_URL', N'查數易CRM right toolbar', 'http://intranet2.suncity-group.com/crm/home/sidebar', 'SYS', 0, 1, ''