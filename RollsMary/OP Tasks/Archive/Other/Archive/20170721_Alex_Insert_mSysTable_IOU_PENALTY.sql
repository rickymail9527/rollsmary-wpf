IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IOU_PENALTY_OUTLINEGRP') = 0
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
    'IOU_PENALTY_OUTLINEGRP', -- wItemCode - varchar
    N'罰息設定表外團線', -- wDesc - nvarchar
    N'F,N,Q,R,S,U,V,舊N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IOU_PENALTY_ALLOWLINE') = 0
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
    'IOU_PENALTY_ALLOWLINE', -- wItemCode - varchar
    N'罰息設定表 股東組容許輸入線名', -- wDesc - nvarchar
    N'N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IOU_PENALTY_MUST_INPUT_AGENT') = 0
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
    'IOU_PENALTY_MUST_INPUT_AGENT', -- wItemCode - varchar
    N'罰息設定表 股東是否必須填寫', -- wDesc - nvarchar
    N'Y', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END
