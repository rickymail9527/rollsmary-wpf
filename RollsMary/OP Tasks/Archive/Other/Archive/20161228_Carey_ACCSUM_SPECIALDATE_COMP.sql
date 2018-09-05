IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP') = 0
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
    'ACCSUM_SPECIALDATE_COMP', -- wItemCode - varchar
    N'Account Summary Report Special Date range compNo', -- wDesc - nvarchar
    N'40,90,25,26,27,85,33,34,36,37,51', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END