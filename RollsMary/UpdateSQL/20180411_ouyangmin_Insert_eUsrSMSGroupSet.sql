IF (SELECT count(1) FROM RollsMary.dbo.eUsrSMSGroupSet eus WHERE eus.wSMSGrp = 'SMS_CRM_GRP_MDFOLLOW_SP' AND eus.wOutputType='SUNPEOPLE') < 1
BEGIN
	INSERT INTO RollsMary.dbo.eUsrSMSGroupSet( wSMSGrp,wAgentCodeIn,wCustomerRid,wOutputType,wStatus) 
	Values ('SMS_CRM_GRP_MDFOLLOW_SP', NULL, NULL,'SUNPEOPLE','A')
END
