-- Live
IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'CentralCreditGroup_Mail') = 0
BEGIN 
	INSERT INTO dbo.mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	VALUES  
	('CentralCreditGroup_Mail', N'信貸監控跟進事項Email', N'CentralCredit@suncity-group.com', 'EMAIL', 0, 0, '')
END 


IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SMTP_Mail_ID') = 0
BEGIN 
	INSERT INTO dbo.mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	VALUES  
	('SMTP_Mail_ID', N'Smtp username', N'', 'EMAIL', 0, 0, '')
END 


IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SMTP_Mail_PW') = 0
BEGIN 
	INSERT INTO dbo.mSysTable (wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
	VALUES  
	('SMTP_Mail_PW', N'Smtp user passward', N'', 'EMAIL', 0, 0, '')
END