SELECT * 
--UPDATE mus SET mus.wDesc = N'綜合SMS',mus.wSeq = 5
FROM mUsrSMSGroup mus
WHERE mus.wSMSGrp = 'SMS_GRP_STORE' AND mus.wSMSType = 'SMS_TRANSFER_CENTRE'