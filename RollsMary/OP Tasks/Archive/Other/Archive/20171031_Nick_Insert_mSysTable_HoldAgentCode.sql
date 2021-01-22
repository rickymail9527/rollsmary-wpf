IF (SELECT COUNT(mst.RowID) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AAAAG_HOLD') = 0
BEGIN
	INSERT INTO dbo.mSysTable
		( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES
		( 'IS_AAAAG_HOLD', N'AAAAG Hold¤á¤f¸¹½X', N'Y', 'SYS', 0, 1, '')
END


