IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IPAD3BO_URL') = 0 BEGIN
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES 
	( 'IPAD3BO_URL', N'Ipad ¤TÄ_ URL', N'', 'SYS', 0, 0, '')
END

IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_IPAD3BO_APP_AUTH') = 0 BEGIN
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES 
	( 'IS_IPAD3BO_APP_AUTH', N'Is IPAD3BO App Auth On/Off', N'N', 'SYS', 0, 0, '')
END


