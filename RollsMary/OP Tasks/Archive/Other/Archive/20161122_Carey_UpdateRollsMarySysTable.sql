IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'UPDATE_ALL_ROLLSMARY') < 1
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
	    'UPDATE_ALL_ROLLSMARY', -- wItemCode - varchar
	    N'Update all Rollsmary', -- wDesc - nvarchar
	    N'N', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END

IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'UPDATE_ALL_TOOLS') < 1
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
	    'UPDATE_ALL_TOOLS', -- wItemCode - varchar
	    N'Update all Tools', -- wDesc - nvarchar
	    N'N', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END