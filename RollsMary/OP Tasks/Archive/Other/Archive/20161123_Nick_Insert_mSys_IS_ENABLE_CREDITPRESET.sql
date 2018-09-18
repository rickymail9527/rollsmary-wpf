IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_ENABLE_CREDITPRESET') = 0
BEGIN 
	INSERT INTO dbo.mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	VALUES  
	('IS_ENABLE_CREDITPRESET', N'Á{®É§åÃB On/Off', N'Y', 'SYS', 0, 0, '')
END 