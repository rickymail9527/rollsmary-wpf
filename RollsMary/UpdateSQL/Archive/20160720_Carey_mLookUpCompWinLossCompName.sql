IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'ACCT_WL_COMP' AND wCode = 'SUNCITY') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(
	    --RowID - this column value is auto-generated
	    wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect
	)
	VALUES(
		'ACCT_WL_COMP','SUNCITY',1,N'太陽城','','Y',1000000000,'2016-06-18 20:00:00','',NULL,'Y','Y'
	)
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'ACCT_WL_COMP' AND wCode = 'DORE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(
	    --RowID - this column value is auto-generated
	    wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect
	)
	VALUES(
		'ACCT_WL_COMP','DORE',4,N'多金','','Y',1000000000,'2016-06-18 20:00:00','',NULL,'Y','Y'
	)
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'ACCT_WL_COMP' AND wCode = 'PRESTIGE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(
	    --RowID - this column value is auto-generated
	    wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect
	)
	VALUES(
		'ACCT_WL_COMP','PRESTIGE',5,N'精英','','Y',1000000000,'2016-06-18 20:00:00','',NULL,'Y','Y'
	)
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'ACCT_WL_COMP' AND wCode = 'CALI') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(
	    --RowID - this column value is auto-generated
	    wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect
	)
	VALUES(
		'ACCT_WL_COMP','CALI',2,N'卡利',N'','Y',1000000000,'2016-06-18 20:00:00',N'',NULL,'Y','Y'
	)
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'ACCT_WL_COMP' AND wCode = 'NONAME') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(
	    --RowID - this column value is auto-generated
	    wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect
	)
	VALUES(
		'ACCT_WL_COMP','NONAME',3,N'無名會',N'','Y',1000000000,'2016-06-18 20:00:00',N'',NULL,'Y','Y'
	)
END
