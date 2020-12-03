IF (SELECT COUNT(1) FROM RollsMary.dbo.mSysTable WHERE wItemCode='MDREPORT_MASK_AGENTNAME')=0 BEGIN
	INSERT INTO RollsMary.dbo.mSysTable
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
	(   'MDREPORT_MASK_AGENTNAME',  -- wItemCode - varchar(50)
		N'MD Report Mask Agent Name flag', -- wDesc - nvarchar(100)
		N'Y', -- wValue - nvarchar(3000)
		'SYS',  -- wType - varchar(10)
		0,   -- wCompNo - int
		0,   -- wIsEditByUser - smallint
		''   -- wLocationGrp - varchar(15)
		)
END    