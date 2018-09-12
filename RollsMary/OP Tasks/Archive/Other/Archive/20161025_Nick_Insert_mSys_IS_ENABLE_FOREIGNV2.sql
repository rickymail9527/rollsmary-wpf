IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_ENABLE_FOREIGNV2') = 0
BEGIN 
	INSERT INTO dbo.mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	VALUES  
	('IS_ENABLE_FOREIGNV2', N'®ü¥~V2 On/Off', N'N', 'SYS', 0, 0, '')
END 