IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'SMS_SUNPEOPLE_URL') = 0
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
    'SMS_SUNPEOPLE_URL', -- wItemCode - varchar
    N'SUN PEOPLE API URL', -- wDesc - nvarchar
    N'http://sunpeopleapp.suncity-group.com/api/rtm/message', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END