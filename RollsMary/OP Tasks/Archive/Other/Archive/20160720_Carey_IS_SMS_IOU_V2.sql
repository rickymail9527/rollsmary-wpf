IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IS_SMS_IOU_V2') = 0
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
    'IS_SMS_IOU_V2', -- wItemCode - varchar
    N'IS SMS IOU V2 ON/OFF', -- wDesc - nvarchar
    N'N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END