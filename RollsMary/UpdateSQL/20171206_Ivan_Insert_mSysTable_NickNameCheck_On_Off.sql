IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PlaceV2_NickName_Check_Switch') < 1
BEGIN
	Insert into mSysTable(wItemCode, wDesc,wValue,wType,wCompNo,wIsEditByUser,wLocationGrp) 
	Values ('PlaceV2_NickName_Check_Switch', N'Place Contact NickName On/Off', 'Y', 'SYS',0,1,'')
END
