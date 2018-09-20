IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'SMS_SUNSMS_URL') = 0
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
    'SMS_SUNSMS_URL', -- wItemCode - varchar
    N'SUN SMS API URL', -- wDesc - nvarchar
    N'http://10.201.102.36:8888/suncitygroup/sms/sync', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END