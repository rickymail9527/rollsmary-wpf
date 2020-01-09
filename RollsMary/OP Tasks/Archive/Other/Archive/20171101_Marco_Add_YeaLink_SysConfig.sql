select * from mSysTable where wItemCode In ('STAFF_URL_GET_CALLER_INFO', 'YEALINK_LICENSE_KEY')

IF (SELECT count(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'YEALINK_LICENSE_KEY') = 0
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
	    'YEALINK_LICENSE_KEY', -- wItemCode - varchar
	    N'YEALINK License Key (for YEALINK API)', -- wDesc - nvarchar
	    N'007h934ad8-0df32-0g47-ab093trfd7564', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END

IF (SELECT count(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'STAFF_URL_GET_CALLER_INFO') = 0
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
	    'STAFF_URL_GET_CALLER_INFO', -- wItemCode - varchar
	    N'Internal API get Staff Info base on Tel No', -- wDesc - nvarchar
	    N'http://intranet.suncity-group.com/InternalDirectoryAPI/api/Contact', -- wValue - nvarchar local testing
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END