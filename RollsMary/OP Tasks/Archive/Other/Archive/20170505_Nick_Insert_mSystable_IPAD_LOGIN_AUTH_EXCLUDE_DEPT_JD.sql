if (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IPAD_LOGIN_AUTH_EXCLUDE_DEPT_JD') = 0
BEGIN
	INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
	SELECT 'IPAD_LOGIN_AUTH_EXCLUDE_DEPT_JD', 'Ipad login and authoize department', '|CLIENT|', 'SYS', 0, 1, ''
END