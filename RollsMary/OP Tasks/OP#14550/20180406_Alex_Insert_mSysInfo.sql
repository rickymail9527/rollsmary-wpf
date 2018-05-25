IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IS_MONTHLYINTEREST_DEDUCTBFEXP') = 0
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
    'IS_MONTHLYINTEREST_DEDUCTBFEXP', -- wItemCode - varchar
    N'月息戶口派息時自動扣除累欠消費', -- wDesc - nvarchar
    N'N', -- wValue - nvarchar
    'SYS', -- wType - varchar
    0, -- wCompNo - int
    0, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END