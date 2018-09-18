IF (SELECT count(1) FROM RollsMary.dbo.mUsrSMSGroup mus WHERE mus.wSMSGrp = 'SMS_CRM_GRP_MDFOLLOW_SP' AND mus.wSMSType='SMS_CRM_MDFOLLOW_SUNPEOPLE' AND wType='MANAGE') < 1
BEGIN
	INSERT INTO RollsMary.dbo.mUsrSMSGroup( wCompNo,wSMSGrp,wSMSType,wType,wDesc,wSeq) 
	Values (0, 'SMS_CRM_GRP_MDFOLLOW_SP', 'SMS_CRM_MDFOLLOW_SUNPEOPLE', 'MANAGE',N'CRM MD 轉介',1)
END


IF (SELECT count(1) FROM RollsMary.dbo.mUsrSMSGroup mus WHERE mus.wSMSGrp = 'SMS_GRP_EXPENSE' AND mus.wSMSType='SMS_CRM_INVENTORY_PURCHASE' AND wType='AGENT') < 1
BEGIN
	INSERT INTO RollsMary.dbo.mUsrSMSGroup( wCompNo,wSMSGrp,wSMSType,wType,wDesc,wSeq) 
	Values (0, 'SMS_GRP_EXPENSE', 'SMS_CRM_INVENTORY_PURCHASEC', 'AGENT',N'倉庫 - 購物消費',6)
END
