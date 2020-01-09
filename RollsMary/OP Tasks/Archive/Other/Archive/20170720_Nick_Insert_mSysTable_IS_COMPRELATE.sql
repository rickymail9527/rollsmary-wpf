IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_COMPRELATE') = 0 BEGIN
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES 
	( 'IS_COMPRELATE', N'IsCompRelate On/Off', N'N', 'SYS', 0, 0, '')
END