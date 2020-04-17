IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SMS_SCSMS_URL') < 1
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
	    'SMS_SCSMS_URL', -- wItemCode - varchar
	    N'SC SMS ??????', -- wDesc - nvarchar
	    --N'http://10.50.0.20/sunSMS/api/sms/send', -- wValue - nvarchar Live
		N'', -- UAT
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END