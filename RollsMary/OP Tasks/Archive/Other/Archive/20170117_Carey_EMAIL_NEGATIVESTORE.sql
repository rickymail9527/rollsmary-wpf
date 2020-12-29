IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'EMAIL_NEGATIVESTORE') = 0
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
    'EMAIL_NEGATIVESTORE', -- wItemCode - varchar
    N'更改可負數時send email to management', -- wDesc - nvarchar
    N'carey.chan@acsdev.net', -- wValue - nvarchar
    'EMAIL', -- wType - varchar
    0, -- wCompNo - int
    1, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'EMAIL_NEGATIVESTORE_SUBJECT') = 0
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
    'EMAIL_NEGATIVESTORE_SUBJECT', -- wItemCode - varchar
    N'更改可負數時send email to management - Subject', -- wDesc - nvarchar
    N'可負數更改通知', -- wValue - nvarchar
    'EMAIL', -- wType - varchar
    0, -- wCompNo - int
    1, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'EMAIL_NEGATIVESTORE_BODY') = 0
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
    'EMAIL_NEGATIVESTORE_BODY', -- wItemCode - varchar
    N'更改可負數時send email to management - Body', -- wDesc - nvarchar
    N'戶口: <wAgentCode>
名稱: <wAgentCName>
變動前: <wStoreNegativeAmt_Orign> 
變動後: <wStoreNegativeAmt>  
經手人: <wUpdByCName>  
授權人: <wAuthByCName>', -- wValue - nvarchar
    'EMAIL', -- wType - varchar
    0, -- wCompNo - int
    1, -- wIsEditByUser - smallint
    '' -- wLocationGrp - varchar
)
END