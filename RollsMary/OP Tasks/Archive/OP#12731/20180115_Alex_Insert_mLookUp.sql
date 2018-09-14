--------------------------------------------------------------------------------
-- 玩家

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'G01') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','G01','1',N'待激活',N'戶口級別, 玩家 - 待激活','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'G02') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','G02','2',N'基本',N'戶口級別, 玩家 - 基本','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'G03') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','G03','3',N'星級',N'戶口級別, 玩家 - 星級','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'G04') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','G04','4',N'明星',N'戶口級別, 玩家 - 明星','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END
-----------------------------------------------------------------------------------
-- 代理
IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'A01') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','A01','1',N'太陽',N'戶口級別, 代理 - 太陽','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'A02') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','A02','2',N'卓越',N'戶口級別, 代理 - 卓越','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'A03') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','A03','3',N'至尊',N'戶口級別, 代理 - 至尊','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END
-----------------------------------------------------------------------------------
-- 股東
IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'S01') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','S01','1',N'股東',N'戶口級別, 股東','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AGENT_ACCT_TYPE' AND wCode = 'S02') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_TYPE','S02','2',N'非凡股東',N'戶口級別, 非凡股東','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END
-----------------------------------------------------------------------------------