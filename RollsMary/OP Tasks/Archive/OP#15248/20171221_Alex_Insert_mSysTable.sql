IF (SELECT COUNT(mst.RowID) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_MTHEND_BPLAYCOMMRPT_NEWLAYOUT') = 0
BEGIN
	INSERT INTO dbo.mSysTable
		( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	VALUES
		( 'IS_MTHEND_BPLAYCOMMRPT_NEWLAYOUT', N'綜合糧單使用新B數出佣明細報表', N'Y', 'SYS', 0, 0, '')
END