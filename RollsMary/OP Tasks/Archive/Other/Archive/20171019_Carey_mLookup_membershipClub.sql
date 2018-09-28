IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'PAVILION') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','PAVILION', 1, N'The Pavilion - 名人坊', N'The Pavilion - 名人坊', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'PRIVILEGE') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','PRIVILEGE', 2, N'Privilege club - 優越會', N'Privilege club - 優越會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'SIGNATURE') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','SIGNATURE', 3, N'Signature Club - 皇璽會', N'Signature Club - 皇璽會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'CITY') < 1 BEGIN
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
VALUES('MEMBERSHIP_CLUB','CITY', 4, N'City Club - 新濠會', N'City Club - 新濠會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'GOLDEN_LION') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','GOLDEN_LION', 5, N'Golden Lion Club - 美獅薈', N'Golden Lion Club - 美獅薈', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'REAL_REWARDS') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','REAL_REWARDS', 6, N'Real Rewards Club - 鴻京會', N'Real Rewards Club - 鴻京會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'RED_CARD') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','RED_CARD', 7, N'Red Card Club - 鴻利會', N'Red Card Club - 鴻利會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

--IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'DIAMOND') < 1 BEGIN
--	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
--	VALUES('MEMBERSHIP_CLUB','DIAMOND', 8, N'Diamond Club - 鴻利會', N'Diamond Club - 鴻利會', 'Y',0, '2017-09-08',N'', '','Y','Y')
--END

--IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'CHAIRMAN') < 1 BEGIN
--	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
--	VALUES('MEMBERSHIP_CLUB','CHAIRMAN', 9, N'Chairman Club - 鴻利會', N'Chairman Club - 鴻利會', 'Y',0, '2017-09-08',N'', '','Y','Y')
--END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'SANDS_REWARD') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','SANDS_REWARD', 10, N'Sands Reward Club - 金沙會', N'Sands Reward Club - 金沙會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'PAIZA') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','PAIZA', 11, N'Paiza Club - 御匾會', N'Paiza Club - 御匾會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'JINMEN') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','JINMEN', 8, N'JINMEN Premium Club - 金門尊尚', N'JINMEN Premium Club - 金門尊尚', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

IF(SELECT count(1) FROM dbo.mLookUp ml WHERE ml.wType = 'MEMBERSHIP_CLUB' AND ml.wCode = 'Wild') < 1 BEGIN
	INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('MEMBERSHIP_CLUB','Wild', 9, N'Wild Club 非凡會', N'Wild Club 非凡會', 'Y',0, '2017-09-08',N'', '','Y','Y')
END

select * from mlookup where wType = 'MEMBERSHIP_CLUB'


