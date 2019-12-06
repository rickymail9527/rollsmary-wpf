IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IS_CREDITDESCVIEW_NEWLAYOUT') = 0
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
    'IS_CREDITDESCVIEW_NEWLAYOUT', -- wItemCode - varchar
    N'積分餘額使用新版面', -- wDesc - nvarchar
    N'N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END