IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'UPDATE_ENDPOINT') < 1
BEGIN
	INSERT INTO dbo.mSysTable
	(
	    --RowID - this column value is auto-generated
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(
	    -- RowID - int
	    'UPDATE_ENDPOINT', -- wItemCode - varchar
	    N'DEFAULT UPDATE ENDPOINT', -- wDesc - nvarchar
	    N'http://10.201.81.10:8899/Services/', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)

	INSERT INTO dbo.mSysTable
	(
	    --RowID - this column value is auto-generated
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(
	    -- RowID - int
	    'UPDATE_ENDPOINT', -- wItemCode - varchar
	    N'PHILIP UPDATE ENDPOINT', -- wDesc - nvarchar
	    N'http://10.160.200.30:8899/Services/', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    'philip01' -- wLocationGrp - varchar
	)

	INSERT INTO dbo.mSysTable
	(
	    --RowID - this column value is auto-generated
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(
	    -- RowID - int
	    'UPDATE_ENDPOINT', -- wItemCode - varchar
	    N'PHILIP UPDATE ENDPOINT', -- wDesc - nvarchar
	    N'http://10.160.200.30:8899/Services/', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    'philip02' -- wLocationGrp - varchar
	)

		INSERT INTO dbo.mSysTable
	(
	    --RowID - this column value is auto-generated
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(
	    -- RowID - int
	    'UPDATE_ENDPOINT', -- wItemCode - varchar
	    N'VIETNAM UPDATE ENDPOINT', -- wDesc - nvarchar
	    N'http://10.160.200.30:8899/Services/', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    'viet01' -- wLocationGrp - varchar
	)
END

