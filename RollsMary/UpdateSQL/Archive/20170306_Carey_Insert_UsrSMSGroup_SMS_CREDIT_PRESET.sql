INSERT INTO dbo.mUsrSMSGroup
(
    --RowID - this column value is auto-generated
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
VALUES
(
    -- RowID - bigint
    0, -- wCompNo - int
    'SMS_GRP_ACCOUNT', -- wSMSGrp - varchar
    'SMS_CREDIT_PRESET', -- wSMSType - varchar
    'AGENT', -- wType - varchar
    N'臨時批額', -- wDesc - nvarchar
    1 -- wSeq - int
)
SELECT * FROM dbo.mUsrSMSGroup mus
