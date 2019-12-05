IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENT_TYPE_RATIO') < 1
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
    'AGENT_TYPE_RATIO', -- wItemCode - varchar
    N'CAST AGENT TYPE RATIO', -- wDesc - nvarchar
    N'70', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END