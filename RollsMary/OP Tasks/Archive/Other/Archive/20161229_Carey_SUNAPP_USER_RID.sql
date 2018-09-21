IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'SUNAPP_USER_RID') = 0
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
    'SUNAPP_USER_RID', -- wItemCode - varchar
    N'SUNAPP USER RID', -- wDesc - nvarchar
    N'1000000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END
