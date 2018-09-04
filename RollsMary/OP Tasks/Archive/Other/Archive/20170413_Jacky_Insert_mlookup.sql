

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'CASHSECRETPLAY') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AGENTLABEL', N'CASHSECRETPLAY', 7, N'偷食現金', N'代理標籤', N'Y', 0, N'2016-09-19 15:41:50.911', N'', NULL, N'N', N'N' )
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'CREDITSECRETPLAY') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AGENTLABEL', N'CREDITSECRETPLAY', 7, N'偷食批額', N'代理標籤', N'Y', 0, N'2016-09-19 15:41:50.911', N'', NULL, N'N', N'N' )
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'SECRETPLAY') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AGENTLABEL', N'SECRETPLAY', 7, N'兩者皆偷食', N'代理標籤', N'Y', 0, N'2016-09-19 15:41:50.911', N'', NULL, N'N', N'N' )
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'FREEMARGIN_UP') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AGENTLABEL', N'FREEMARGIN_UP', 7, N'免保證金', N'代理標籤', N'Y', 0, N'2016-09-19 15:41:50.911', N'', NULL, N'N', N'N' )
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENTLABEL' AND wCode = 'FREEMARGIN_DN') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AGENTLABEL', N'FREEMARGIN_DN', 7, N'免保證金', N'代理標籤', N'Y', 0, N'2016-09-19 15:41:50.911', N'', NULL, N'N', N'N' )
END
