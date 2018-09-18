IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IS_CAL_AGENTTYPE_V2') = 0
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
    'IS_CAL_AGENTTYPE_V2', -- wItemCode - varchar
    N'IS CAL AGENT TYPE V2', -- wDesc - nvarchar
    N'Y', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END