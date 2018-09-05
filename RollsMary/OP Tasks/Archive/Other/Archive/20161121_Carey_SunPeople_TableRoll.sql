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
SELECT wCompNo,
'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(mc.wCompNo AS varchar(3)),
'SMS_TABLEROLL',
'MANAGE',
N'轉碼及上下數',
1
FROM dbo.mCompany mc


