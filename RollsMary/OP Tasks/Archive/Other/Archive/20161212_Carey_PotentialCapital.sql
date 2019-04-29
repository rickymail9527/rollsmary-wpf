IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_HKD') = 0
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
    'Potential_Capital_HKD', -- wItemCode - varchar
    N'Potential Capital HKD', -- wDesc - nvarchar
    N'3000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_CNY') = 0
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
    'Potential_Capital_CNY', -- wItemCode - varchar
    N'Potential Capital CNY', -- wDesc - nvarchar
    N'3000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_AUD') = 0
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
    'Potential_Capital_AUD', -- wItemCode - varchar
    N'Potential Capital AUD', -- wDesc - nvarchar
    N'500000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_KRW') = 0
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
    'Potential_Capital_KRW', -- wItemCode - varchar
    N'Potential Capital KRW', -- wDesc - nvarchar
    N'3000000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_PHP') = 0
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
    'Potential_Capital_PHP', -- wItemCode - varchar
    N'Potential Capital PHP', -- wDesc - nvarchar
    N'19000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_VND') = 0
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
    'Potential_Capital_VND', -- wItemCode - varchar
    N'Potential Capital VND', -- wDesc - nvarchar
    N'9000000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'Potential_Capital_TWD') = 0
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
    'Potential_Capital_TWD', -- wItemCode - varchar
    N'Potential Capital TWD', -- wDesc - nvarchar
    N'12000000', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END