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
     'SMS_GRP_TELEBET', -- wSMSGrp - varchar
     'SMS_EASYBET_FUNDIN', -- wSMSType - varchar
     'AGENT', -- wType - varchar
     N'好E投買賣點', -- wDesc - nvarchar
     1 -- wSeq - int
 )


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
     'SMS_GRP_TELEBET', -- wSMSGrp - varchar
     'SMS_EASYBET_AGENTDAILY', -- wSMSType - varchar
     'AGENT', -- wType - varchar
     N'好E投日結', -- wDesc - nvarchar
     1 -- wSeq - int
 )
