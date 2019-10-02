IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYNC_BNU_URL') < 1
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
	    'SYNC_BNU_URL', -- wItemCode - varchar
	    N'BNU VISA CARD接收數據位置', -- wDesc - nvarchar
	    N'https://btm-visa.uovipcard.com:8200/rest.php', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END

IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYNC_BNU_TOKEN') < 1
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
	    'SYNC_BNU_TOKEN', -- wItemCode - varchar
	    N'BNU VISA CARD接收TOKEN', -- wDesc - nvarchar
	    N'42e1b32782cf58bc453499d5177c6c7d', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END