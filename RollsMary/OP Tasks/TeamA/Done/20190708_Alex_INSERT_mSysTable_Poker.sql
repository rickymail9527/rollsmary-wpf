
IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='SMS_API_URL')=0 BEGIN
INSERT INTO dbo.mSysTable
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
(   'SMS_API_URL',  -- wItemCode - varchar(50)
    N'SunERP SMS API URL', -- wDesc - nvarchar(100)
    N'http://10.201.80.11:8930', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )

END


