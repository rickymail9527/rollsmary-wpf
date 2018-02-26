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
    'IS_CHECK_OPERATE_FOLLOWER', -- wItemCode - varchar
    N'OPERATE FOLLOWER ON/OFF', -- wDesc - nvarchar
    N'N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)