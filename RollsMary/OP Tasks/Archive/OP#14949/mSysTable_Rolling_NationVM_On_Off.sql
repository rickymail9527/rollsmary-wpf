IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'Rolling_NationVM_On_Off') = 0
BEGIN
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES
	( 'Rolling_NationVM_On_Off', N'帳房轉碼檢查省/縣/市 On/Off', N'Y', 'SYS', 0, 1, '')
END