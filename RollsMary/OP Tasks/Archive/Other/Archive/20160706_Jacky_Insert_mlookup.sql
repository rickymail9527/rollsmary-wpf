IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'HASIVRPWD') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENTLABEL','HASIVRPWD','1',N'未設密碼',N'代理標籤','Y','0',dbo.fnUTC8Now(),'',NULL,'N','N')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'INACTIVE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENTLABEL','INACTIVE','2',N'不活躍',N'代理標籤','Y','0',dbo.fnUTC8Now(),'',NULL,'N','N')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'STOPSETTLETRAN') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENTLABEL','STOPSETTLETRAN','3',N'停佣',N'代理標籤','Y','0',dbo.fnUTC8Now(),'',NULL,'N','N')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'DIRECTCREDITACC') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENTLABEL','DIRECTCREDITACC','4',N'直接授信',N'代理標籤','Y','0',dbo.fnUTC8Now(),'',NULL,'N','N')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'MARKERHOLDCOMM') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENTLABEL','MARKERHOLDCOMM','5',N'HOLD佣出M',N'代理標籤','Y','0',dbo.fnUTC8Now(),'',NULL,'N','N')
END
