/*------------------------------------------------------------------------
	1. Move wSMSType = 'SMS_MONTHLYINT' to new Group
	2. Rearrange Seq as new Group is inserted
---------------------------------------------------------------------------*/

BEGIN TRAN

--------------------------------------
/* 1 Move to new Group */
SELECT * 
--UPDATE musg SET musg.wSMSGrp ='SMS_GRP_MTHINT'
FROM dbo.mUsrSMSGroup AS musg WHERE musg.wType = 'AGENT' AND musg.wSMSType = 'SMS_MONTHLYINT'

INSERT INTO dbo.mUsrSMSGroup
(
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
SELECT wCompNo,
    wSMSGrp,
    'SMS_MTH_INTER_WORK',
    wType,
    wDesc,
    wSeq
FROM dbo.mUsrSMSGroup AS musg WHERE musg.wType = 'AGENT' AND musg.wSMSType = 'SMS_MONTHLYINT'

--------------------------------
/* 2 Rearrange Seq */
SELECT * 
--UPDATE musg SET musg.wSeq = 10
FROM dbo.mUsrSMSGroup AS musg 
WHERE musg.wType = 'AGENT' AND musg.wSMSGrp = 'SMS_GRP_MTHINT'

SELECT * 
--UPDATE musg SET musg.wSeq = 20
FROM dbo.mUsrSMSGroup AS musg 
WHERE musg.wType = 'AGENT' AND musg.wSMSGrp = 'SMS_GRP_EXPENSE'

SELECT * 
--UPDATE musg SET musg.wSeq = 30
FROM dbo.mUsrSMSGroup AS musg 
WHERE musg.wType = 'AGENT' AND musg.wSMSGrp = 'SMS_GRP_TELEBET'

SELECT * 
--UPDATE musg SET musg.wSeq = 40
FROM dbo.mUsrSMSGroup AS musg 
WHERE musg.wType = 'AGENT' AND musg.wSMSGrp = 'SMS_GRP_PROMO'

SELECT * 
--UPDATE musg SET musg.wSeq = 50
FROM dbo.mUsrSMSGroup AS musg 
WHERE musg.wType = 'AGENT' AND musg.wSMSGrp = 'SMS_GRP_OTHER'

COMMIT

