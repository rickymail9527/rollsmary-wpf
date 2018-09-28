IF (
		SELECT COUNT(1)
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'CUST_GUNNER_GROUP'
		) = 0
BEGIN
	INSERT INTO dbo.mSysTable (
		wItemCode,
		wDesc,
		wValue,
		wType,
		wCompNo,
		wIsEditByUser,
		wLocationGrp
		)
	VALUES (
		'CUST_GUNNER_GROUP', -- wItemCode - varchar(50)
		N'客人電投手權限組別', -- wDesc - nvarchar(100)
		N'', -- wValue - nvarchar(3000)
		'SYS', -- wType - varchar(10)
		0, -- wCompNo - int
		0, -- wIsEditByUser - smallint
		'' -- wLocationGrp - varchar(15)
		)
END
