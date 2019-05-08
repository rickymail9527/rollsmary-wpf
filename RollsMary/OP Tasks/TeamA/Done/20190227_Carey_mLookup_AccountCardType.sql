		SELECT * FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'AGENT_ACCT_TYPE'
			AND mlu.wCode IN ('G01', 'G02', 'G03', 'N01', 'A01', 'A02', 'A03', 'S01', 'S02')

		SELECT * FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'AGENT_ACCT_CADE_TYPE'

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'AGENT_ACCT_CADE' AND ml.wCode = 'A') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_CADE','A', 1, N'尊盈卡', N'尊盈卡', 'Y',0, '2019-02-25',N'', '','N','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'AGENT_ACCT_CADE' AND ml.wCode = 'G') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_CADE','G', 2, N'尊悅卡', N'尊悅卡', 'Y',0, '2019-02-25',N'', '','N','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'AGENT_ACCT_CADE' AND ml.wCode = 'N') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_CADE','N', 3, N'尊華會卡', N'尊華會卡', 'Y',0, '2019-02-25',N'', '','N','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'AGENT_ACCT_CADE' AND ml.wCode = 'S') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('AGENT_ACCT_CADE','S', 4, N'尊皇卡', N'尊皇卡', 'Y',0, '2019-02-25',N'', '','N','Y')
END


