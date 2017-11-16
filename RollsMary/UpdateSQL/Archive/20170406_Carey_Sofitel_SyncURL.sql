IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYNC_SOFITEL_FXRATE_URL') < 1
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
	    'SYNC_SOFITEL_FXRATE_URL', -- wItemCode - varchar
	    N'SOFITEL PHP FXRATE接收數據位置', -- wDesc - nvarchar
	    N'http://forex-sofitel.suncity-group.com/ExchangeRate/api/changeRate', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END

IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYNC_SOFITEL_FXRATEU_TOKEN') < 1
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
	    'SYNC_SOFITEL_FXRATEU_TOKEN', -- wItemCode - varchar
	    N'SOFITEL PHP FXRATE接收TOKEN', -- wDesc - nvarchar
	    N'2C6DB3AA-0FA0-4DDA-886B-079D970DC7AD', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END