IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'COMP_EXCLUDE_FOLLOWER') < 1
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
	    'COMP_EXCLUDE_FOLLOWER', -- wItemCode - varchar
	    N'Company Exclude Follower', -- wDesc - nvarchar
	    N'18', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END