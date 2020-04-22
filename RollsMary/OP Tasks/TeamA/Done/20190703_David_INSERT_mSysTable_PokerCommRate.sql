IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mSysTable AS mst
    WHERE mst.wItemCode = 'POKER_CASH_COMMRATE'
)
BEGIN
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
    ('POKER_CASH_COMMRATE', N'POKER??????%', N'2', 'SYS', 0, 0, '');
END;

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.mSysTable AS mst
    WHERE mst.wItemCode = 'POKER_IOU_COMMRATE'
)
BEGIN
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
    ('POKER_IOU_COMMRATE', N'POKER??IOU??%', N'2', 'SYS', 0, 0, '');
END;