IF
(
	SELECT COUNT(*)
	FROM dbo.mSysTable AS mst
	WHERE mst.wItemCode = 'SMS_DISPLAYUSERIDONLY'
) = 0
BEGIN

	INSERT INTO dbo.mSysTable
	(
		wItemCode,
		wDesc,
		wValue,
		wType,
		wCompNo,
		wIsEditByUser,
		wLocationGrp
	)
	VALUES
	('SMS_DISPLAYUSERIDONLY', N'ON/OFF for only displaying the userId instead of CName', N'Y', 'SYS', 0, 0, '');

END;
ELSE
BEGIN
	PRINT 'Record exist';
END;