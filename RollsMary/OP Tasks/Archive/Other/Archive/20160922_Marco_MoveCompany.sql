-- OP#4070 
-- (28) 金沙城, 金沙城太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=28
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (28)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX5', N'XX5224')
	/*
		Update a Set wAgentCode=N'金1', wCName=N'金沙城太陽城過數咭', wGroupNo=N'', wAgentNo=N'金1', wAgentCode_Src=N'金1', wAgentCode_Old=N'金1', wAgentCode_Display=N'金1',
					wSort1=N'金', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=28
		----
		Update c Set wLineGrpCompCName=N'金沙城太陽城',wLineGrpCompEName=N'Sands Cotai Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (28) And wLineGrp=''
		Update c Set wLineGrpCompCName=N'金沙城太陽城-永昌團',wLineGrpCompEName=N'Sands Cotai Suncity-永昌團'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (28) And wLineGrp='S'
		---
		Update a Set wCName=N'金沙城太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX5')
		Update a Set wCName=N'金沙城太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX5224')
	*/
-- (50) 威尼斯, 威尼斯人太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=50
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (50)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX1')
	/*
		Update a Set wAgentCode=N'威1', wCName=N'威尼斯人太陽城過數咭', wGroupNo=N'', wAgentNo=N'威1', wAgentCode_Src=N'威1', wAgentCode_Old=N'威1', wAgentCode_Display=N'威1',
					wSort1=N'威', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=50
		----
		Update c Set wLineGrpCompCName=N'威尼斯人太陽城',wLineGrpCompEName=N'Venetian Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (50) And wLineGrp=''		
		---
		Update a Set wCName=N'威尼斯人太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX1')
	*/
-- (85) 新濠鋒, 新濠鋒太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=85
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (85)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'ZZ4', N'ZZ40224')
	/*
		Update a Set wAgentCode=N'鋒1', wCName=N'新濠鋒太陽城過數咭', wGroupNo=N'', wAgentNo=N'鋒1', wAgentCode_Src=N'鋒1', wAgentCode_Old=N'鋒1', wAgentCode_Display=N'鋒1',
					wSort1=N'鋒', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=85
		----
		Update c Set wLineGrpCompCName=N'新濠鋒太陽城',wLineGrpCompEName=N'Altira Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (85) And wLineGrp=''	
		---
		Update a Set wCName=N'新濠鋒太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ4')
		Update a Set wCName=N'新濠鋒太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ40224')
	*/
-- (40) 新葡京, 新葡京太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=40
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (40)
	/*
		Update a Set wAgentCode=N'葡1', wCName=N'新葡京太陽城過數咭', wGroupNo=N'', wAgentNo=N'葡1', wAgentCode_Src=N'葡1', wAgentCode_Old=N'葡1', wAgentCode_Display=N'葡1',
					wSort1=N'葡', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=40
		----
		Update c Set wLineGrpCompCName=N'新葡京太陽城',wLineGrpCompEName=N'Grand Lisboa Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (40) And wLineGrp=''	
		Update c Set wLineGrpCompCName=N'新葡京太陽城ZN',wLineGrpCompEName=N'Grand Lisboa Suncity ZN'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (40) And wLineGrp='ZN'
	*/
-- (60) 永利1, 永利1太陽城 > 永利多1, 永利多1太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=60
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=60
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=60
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (60)	
	/*
		Update a Set wCName=N'永利多1', wEName=N'Wynn 多1', wShortName=N'永多1' from mCompany a Where wCompNo=60
		Update c Set wCName=N'永利多1', wEName=N'Wynn 多1' FROM dbo.mCage c WHERE c.wCompNo=60
		Update a Set wAgentCode=N'多1', wCName=N'永利多1太陽城過數咭', wGroupNo=N'', wAgentNo=N'多1', wAgentCode_Src=N'多1', wAgentCode_Old=N'多1', wAgentCode_Display=N'多1',
						wSort1=N'多', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=60
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=60 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=60 And c.wLineGrp='N'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'永利多1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'永利多1太陽城' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=60 And c.wLineGrp=''
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'永利多1太陽城-偉利會' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'永利多1太陽城-偉利會' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=60 And c.wLineGrp='N'
	*/
-- (61) 永利, 永利太陽城 > 永利1, 永利1太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=61
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=61
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=61
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (61)		
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'ZZ7', N'ZZ70224')
	/*
		Update a Set wCName=N'永利1', wEName=N'Wynn 1', wShortName=N'永1' from mCompany a Where wCompNo=61
		Update c Set wCName=N'永利1', wEName=N'Wynn 1' FROM dbo.mCage c WHERE c.wCompNo=61
		Update a Set wAgentCode=N'永1', wCName=N'永利1太陽城過數咭', wGroupNo=N'', wAgentNo=N'永1', wAgentCode_Src=N'永1', wAgentCode_Old=N'永1', wAgentCode_Display=N'永1',
						wSort1=N'永', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=61
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=61 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'永利1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Wynn 1 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=61 And c.wLineGrp=''
		---
		Update a Set wCName=N'永利1太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ7')
		Update a Set wCName=N'永利1太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ70224')
	*/
-- (70) 永利皇宮, 永利皇宮太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=70
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (70)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'ZZ9', N'ZZ9224')
	/*
		Update a Set wAgentCode=N'宮1', wCName=N'永利皇宮太陽城過數咭', wGroupNo=N'', wAgentNo=N'宮1', wAgentCode_Src=N'宮1', wAgentCode_Old=N'宮1', wAgentCode_Display=N'宮1',
					wSort1=N'宮', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=70
		----
		Update c Set wLineGrpCompCName=N'永利皇宮太陽城',wLineGrpCompEName=N'Wynn Palace Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (70) And wLineGrp=''	
		---
		Update a Set wCName=N'永利皇宮太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ9')
		Update a Set wCName=N'永利皇宮太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ9224')
	*/
-- (18) 永利3, 永利吉利太陽城 > 永利2, 永利2太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=18
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=18
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=18
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (18)		
	/*
		Update a Set wCName=N'永利2', wEName=N'Wynn 2', wShortName=N'永2' from mCompany a Where wCompNo=18
		Update c Set wCName=N'永利2', wEName=N'Wynn 2' FROM dbo.mCage c WHERE c.wCompNo=18
		Update a Set wAgentCode=N'永2', wCName=N'永利2太陽城過數咭', wGroupNo=N'', wAgentNo=N'永2', wAgentCode_Src=N'永2', wAgentCode_Old=N'永2', wAgentCode_Display=N'永2',
						wSort1=N'永', wSort2=N'0000000002', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=18
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=18 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'永利2太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Wynn 2 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=18 And c.wLineGrp=''
	*/
-- (16) MGM, MGM太陽城 > MGM1, MGM1太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=16
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=16
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=16
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (16)		
	/*
		Update a Set wCName=N'MGM1', wEName=N'MGM 1', wShortName=N'MGM1' from mCompany a Where wCompNo=16
		Update c Set wCName=N'MGM1', wEName=N'MGM 1' FROM dbo.mCage c WHERE c.wCompNo=16
		Update a Set wAgentCode=N'MGM1', wCName=N'MGM1太陽城過數咭', wGroupNo=N'', wAgentNo=N'MGM1', wAgentCode_Src=N'MGM1', wAgentCode_Old=N'MGM1', wAgentCode_Display=N'MGM1',
						wSort1=N'MGM', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=16
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=16 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=16 And c.wLineGrp='V'
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=16 And c.wLineGrp='P'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'MGM1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'MGM 1 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=16 And c.wLineGrp=''
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'MGM1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'MGM 1 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=16 And c.wLineGrp='V'
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'MGM1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'MGM 1 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=16 And c.wLineGrp='P'
	*/
-- (86) MGM2, MGM金星太陽城 > MGM2, MGM2太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=86
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=86
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=86
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (86)
	/*
		Update a Set wCName=N'MGM2', wEName=N'MGM 2', wShortName=N'MGM2' from mCompany a Where wCompNo=86
		Update c Set wCName=N'MGM2', wEName=N'MGM 2' FROM dbo.mCage c WHERE c.wCompNo=86
		Update a Set wAgentCode=N'MGM2', wCName=N'MGM2太陽城過數咭', wGroupNo=N'', wAgentNo=N'MGM2', wAgentCode_Src=N'MGM2', wAgentCode_Old=N'MGM2', wAgentCode_Display=N'MGM2',
						wSort1=N'MGM', wSort2=N'0000000002', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=86
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=86 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'MGM2太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'MGM 2 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=86 And c.wLineGrp=''	
	*/
-- (26) 凱旋門1, 凱旋門1太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=26
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (26)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX6', N'XX6224')
	/*
		Update a Set wAgentCode=N'凱1', wCName=N'凱旋門1太陽城過數咭', wGroupNo=N'', wAgentNo=N'凱1', wAgentCode_Src=N'凱1', wAgentCode_Old=N'凱1', wAgentCode_Display=N'凱1',
					wSort1=N'凱', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=26
		----
		Update c Set wLineGrpCompCName=N'凱旋門1太陽城',wLineGrpCompEName=N'L''Arc 1 Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (26) And wLineGrp=''	
		---
		Update a Set wCName=N'凱旋門太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX6')
		Update a Set wCName=N'凱旋門太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX6224')
	*/
-- (25) 凱旋門2, 凱旋門2勵揚太陽城 > 凱旋門2, 凱旋門2太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=25
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=25
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=25
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (25)		
	/*
		Update a Set wCName=N'凱旋門2', wEName=N'L''Arc 2', wShortName=N'凱2' from mCompany a Where wCompNo=25
		Update c Set wCName=N'凱旋門2', wEName=N'L''Arc 2' FROM dbo.mCage c WHERE c.wCompNo=25
		Update a Set wAgentCode=N'凱2', wCName=N'凱旋門2太陽城過數咭', wGroupNo=N'', wAgentNo=N'凱2', wAgentCode_Src=N'凱2', wAgentCode_Old=N'凱2', wAgentCode_Display=N'凱2',
						wSort1=N'凱', wSort2=N'0000000002', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=25
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=25 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=25 And c.wLineGrp='F'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'凱旋門2太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'L''Arc 2 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=25 And c.wLineGrp=''			
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'凱旋門2勵揚會' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'L''Arc 2 勵揚會' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=25 And c.wLineGrp='F'
	*/
-- (80) 巴黎人, 巴黎人太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=80
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (80)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX2', N'XX2224')
	/*
		Update a Set wAgentCode=N'巴1', wCName=N'巴黎人太陽城過數咭', wGroupNo=N'', wAgentNo=N'巴1', wAgentCode_Src=N'巴1', wAgentCode_Old=N'巴1', wAgentCode_Display=N'巴1',
					wSort1=N'巴', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=80
		----
		Update c Set wLineGrpCompCName=N'巴黎人太陽城',wLineGrpCompEName=N'Parisian Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (80) And wLineGrp=''	
		---
		Update a Set wCName=N'巴黎人太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX2')
		Update a Set wCName=N'巴黎人太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX2224')
	*/
-- (21) 銀河, 銀河太陽城 > 銀河1, 銀河1太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=21
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=21
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=21
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (21)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX8', N'XX8224')
	/*
		Update a Set wCName=N'銀河1', wEName=N'Galaxy 1', wShortName=N'銀1' from mCompany a Where wCompNo=21
		Update c Set wCName=N'銀河1', wEName=N'Galaxy 1' FROM dbo.mCage c WHERE c.wCompNo=21
		Update a Set wAgentCode=N'銀1', wCName=N'銀河1太陽城過數咭', wGroupNo=N'', wAgentNo=N'銀1', wAgentCode_Src=N'銀1', wAgentCode_Old=N'銀1', wAgentCode_Display=N'銀1',
						wSort1=N'銀', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=21
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=21 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=21 And c.wLineGrp='N'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'銀河1太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Galaxy 1 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=21 And c.wLineGrp=''			
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'銀河1太陽城-偉利會' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Galaxy 1 Suncity-偉利會' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=21 And c.wLineGrp='N'
		---
		Update a Set wCName=N'銀河1太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX8')
		Update a Set wCName=N'銀河1太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX8224')
	*/
-- (24) 新濠影匯, 新濠影匯太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (24)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'ZZ2', N'ZZ2224')
	/*
		Update a Set wAgentCode=N'影1', wCName=N'新濠影匯太陽城過數咭', wGroupNo=N'', wAgentNo=N'影1', wAgentCode_Src=N'影1', wAgentCode_Old=N'影1', wAgentCode_Display=N'影1',
					wSort1=N'影', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
		----
		Update c Set wLineGrpCompCName=N'新濠影匯太陽城',wLineGrpCompEName=N'Studio City Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (24) And wLineGrp=''	
		---
		Update a Set wCName=N'新濠影匯太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ2')
		Update a Set wCName=N'新濠影匯太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ2224')
	*/
-- (29) 銀河3, 銀河二期,金星太陽城 > 銀河2, 銀河2太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=29
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=29
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=29
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (29)		
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX9', N'XX90224')
	/*
		Update a Set wCName=N'銀河2', wEName=N'Galaxy 2', wShortName=N'銀2' from mCompany a Where wCompNo=29
		Update c Set wCName=N'銀河2', wEName=N'Galaxy 2' FROM dbo.mCage c WHERE c.wCompNo=29
		Update a Set wAgentCode=N'銀2', wCName=N'銀河2太陽城過數咭', wGroupNo=N'', wAgentNo=N'銀2', wAgentCode_Src=N'銀2', wAgentCode_Old=N'銀2', wAgentCode_Display=N'銀2',
						wSort1=N'銀', wSort2=N'0000000002', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=29
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=29 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=29 And c.wLineGrp='R'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'銀河2太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Galaxy 2 Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=29 And c.wLineGrp=''			
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'銀河2無名會' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Galaxy 2 Suncity 無名會' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=29 And c.wLineGrp='R'
		---
		Update a Set wCName=N'銀河2太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX9')
		Update a Set wCName=N'銀河2太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX90224')
	*/
-- (23) 四季, 四季太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=23
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (23)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX7', N'XX7224')
	/*
		Update a Set wAgentCode=N'四1', wCName=N'四季太陽城過數咭', wGroupNo=N'', wAgentNo=N'四1', wAgentCode_Src=N'四1', wAgentCode_Old=N'四1', wAgentCode_Display=N'四1',
					wSort1=N'四', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=23
		----
		Update c Set wLineGrpCompCName=N'四季太陽城',wLineGrpCompEName=N'FourSeason Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (23) And wLineGrp=''	
		---
		Update a Set wCName=N'四季太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX7')
		Update a Set wCName=N'四季太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX7224')
	*/
-- (90) 皇冠, 皇冠太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=90
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (90)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX3', N'XX9224')
	/*
		Update a Set wAgentCode=N'皇1', wCName=N'皇冠太陽城過數咭', wGroupNo=N'', wAgentNo=N'皇1', wAgentCode_Src=N'皇1', wAgentCode_Old=N'皇1', wAgentCode_Display=N'皇1',
					wSort1=N'皇', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=90
		----
		Update c Set wLineGrpCompCName=N'皇冠太陽城',wLineGrpCompEName=N'Crown Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (90) And wLineGrp=''	
		---
		Update a Set wCName=N'皇冠太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX3')
		Update a Set wCName=N'皇冠太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX9224')
	*/
-- (10) 星際, 星際太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=10
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (10)
	/*
		Update a Set wAgentCode=N'星1', wCName=N'星際太陽城過數咭', wGroupNo=N'', wAgentNo=N'星1', wAgentCode_Src=N'星1', wAgentCode_Old=N'星1', wAgentCode_Display=N'星1',
					wSort1=N'星', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=10
		----
		Update c Set wLineGrpCompCName=N'星際太陽城',wLineGrpCompEName=N'StarWorld Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (10) And wLineGrp=''	
	*/
-- (31) 墨爾本, 墨爾本皇冠太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=31
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (31)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'EO1', N'EO224')
	/*
		Update a Set wAgentCode=N'墨爾本皇冠', wCName=N'墨爾本皇冠太陽城過數咭', wGroupNo=N'', wAgentNo=N'墨爾本皇冠', wAgentCode_Src=N'墨爾本皇冠', wAgentCode_Old=N'墨爾本皇冠', wAgentCode_Display=N'墨爾本皇冠',
					wSort1=N'墨爾本皇冠', wSort2=N'', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=31
		----
		Update c Set wLineGrpCompCName=N'墨爾本皇冠太陽城',wLineGrpCompEName=N'Crown Melbourne Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (31) And wLineGrp=''	
		---
		Update a Set wCName=N'墨爾本皇冠太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO1')
		Update a Set wCName=N'墨爾本皇冠太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO224')
	*/
-- (35) 韓國華克, 韓國華克太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=35
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (35)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'EO2', N'EO2224')
	/*
		Update a Set wAgentCode=N'韓國華克', wCName=N'韓國華克太陽城過數咭', wGroupNo=N'', wAgentNo=N'韓國華克', wAgentCode_Src=N'韓國華克', wAgentCode_Old=N'韓國華克', wAgentCode_Display=N'韓國華克',
					wSort1=N'韓國華克', wSort2=N'', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=35
		----
		Update c Set wLineGrpCompCName=N'韓國華克太陽城',wLineGrpCompEName=N'Korea Walkerhill Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (35) And wLineGrp=''	
		---
		Update a Set wCName=N'韓國華克太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO2')
		Update a Set wCName=N'韓國華克太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO2224')
	*/
-- (30) 卡卡灣, 卡卡灣太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=30
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (30)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'EO3', N'EO3224')
	/*
		Update a Set wAgentCode=N'卡卡', wCName=N'卡卡灣太陽城過數咭', wGroupNo=N'', wAgentNo=N'卡卡', wAgentCode_Src=N'卡卡', wAgentCode_Old=N'卡卡', wAgentCode_Display=N'卡卡',
					wSort1=N'卡卡', wSort2=N'', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=30
		----
		Update c Set wLineGrpCompCName=N'卡卡灣太陽城',wLineGrpCompEName=N'Cagayan Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (30) And wLineGrp=''	
		---
		Update a Set wCName=N'卡卡灣太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO3')
		Update a Set wCName=N'卡卡灣太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'EO3224')
	*/
-- (33) 晨麗1, 晨麗1太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=33
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (33)
	/*
		Update a Set wAgentCode=N'晨1', wCName=N'晨麗1太陽城過數咭', wGroupNo=N'', wAgentNo=N'晨1', wAgentCode_Src=N'晨1', wAgentCode_Old=N'晨1', wAgentCode_Display=N'晨1',
					wSort1=N'晨', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=33
		----
		Update c Set wLineGrpCompCName=N'晨麗1太陽城',wLineGrpCompEName=N'Solaire 1 Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (33) And wLineGrp=''	
		Update c Set wLineGrpCompCName=N'晨麗1太陽城JO',wLineGrpCompEName=N'Solaire 1 Suncity JO'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (33) And wLineGrp='JO'	
	*/
-- (34) 晨麗2, 晨麗2太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=34
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (34)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'JJ2', N'JJ2224')
	/*
		Update a Set wAgentCode=N'晨2', wCName=N'晨麗2太陽城過數咭', wGroupNo=N'', wAgentNo=N'晨2', wAgentCode_Src=N'晨2', wAgentCode_Old=N'晨2', wAgentCode_Display=N'晨2',
					wSort1=N'晨', wSort2=N'0000000002', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=34
		----
		Update c Set wLineGrpCompCName=N'晨麗2太陽城',wLineGrpCompEName=N'Solaire 2 Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (34) And wLineGrp=''
		---
		Update a Set wCName=N'馬尼拉晨麗太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'JJ2')
		Update a Set wCName=N'馬尼拉晨麗太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'JJ2224')
	*/
-- (36) COD1, COD1太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=36
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (36)
	/*
		Update a Set wAgentCode=N'新1', wCName=N'COD1太陽城過數咭', wGroupNo=N'', wAgentNo=N'新1', wAgentCode_Src=N'新1', wAgentCode_Old=N'新1', wAgentCode_Display=N'新1',
					wSort1=N'新', wSort2=N'0000000001', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=36
		----
		Update c Set wLineGrpCompCName=N'COD1太陽城',wLineGrpCompEName=N'COD 1 Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (36) And wLineGrp=''
	*/
-- (37) COD2, COD2太陽城
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=37
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (37)
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'JJ1', N'JJ1224')
	/*
		Update a Set wAgentCode=N'新2', wCName=N'COD2太陽城過數咭', wGroupNo=N'', wAgentNo=N'新2', wAgentCode_Src=N'新2', wAgentCode_Old=N'新2', wAgentCode_Display=N'新2',
					wSort1=N'新', wSort2=N'0000000002', wSort3=N''
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=37
		----
		Update c Set wLineGrpCompCName=N'COD2太陽城',wLineGrpCompEName=N'COD 2 Suncity'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (37) And wLineGrp=''
		---
		Update a Set wCName=N'馬尼拉新濠太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'JJ1')
		Update a Set wCName=N'馬尼拉新濠太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'JJ1224')
	*/
-- (95) 中央賬房, 中央賬房太陽城
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=95
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=95
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=95
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (95)		
	/*
		Update a Set wCName=N'中央賬房', wEName=N'Macau Centre', wShortName=N'中央賬房' from mCompany a Where wCompNo=95
		Update c Set wCName=N'中央賬房', wEName=N'Macau Centre' FROM dbo.mCage c WHERE c.wCompNo=95
		Update a Set wAgentCode=N'中央1', wCName=N'太陽城中央賬房過數咭', wGroupNo=N'', wAgentNo=N'中央1', wAgentCode_Src=N'中央1', wAgentCode_Old=N'中央1', wAgentCode_Display=N'中央1',
						wSort1=N'中央', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=95
		----
		Update c Set wLineGrpCompCName=N'太陽城中央賬房',wLineGrpCompEName=N'Suncity Macau Centre'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (95) And wLineGrp=''	
	*/
-- (96) 菲律賓中央賬房太陽城, 菲律賓太陽城中央賬房
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=96
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=96
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=96
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (96)		
	/*
		Update a Set wCName=N'菲律賓中央', wEName=N'philippines Centre', wShortName=N'菲律賓中央' from mCompany a Where wCompNo=96
		Update c Set wCName=N'菲律賓中央', wEName=N'philippines Centre' FROM dbo.mCage c WHERE c.wCompNo=96
		Update a Set wAgentCode=N'菲中央1', wCName=N'菲律賓太陽城中央賬房過數咭', wGroupNo=N'', wAgentNo=N'菲中央1', wAgentCode_Src=N'菲中央1', wAgentCode_Old=N'菲中央1', wAgentCode_Display=N'菲中央1',
						wSort1=N'菲中央', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=96
		----
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=96 And c.wLineGrp='R'
		Update c Set wLineGrpCompCName=N'菲律賓太陽城中央賬房',wLineGrpCompEName=N'Suncity Manlia Centre'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (96) And wLineGrp=''	
	*/
-- (38) 晨麗撲克王, 晨麗撲克王
	SELECT a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=38
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=38
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=38
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (38)		
	/*		
		Update a Set wCName=N'晨麗撲克王', wEName=N'Solaire Poker King', wShortName=N'晨麗撲克王' from mCompany a Where wCompNo=38
		Update c Set wCName=N'晨麗撲克王', wEName=N'Solaire Poker King' FROM dbo.mCage c WHERE c.wCompNo=38
		Update a Set wAgentCode=N'晨撲', wCName=N'晨麗撲克王過數咭', wGroupNo=N'', wAgentNo=N'晨撲', wAgentCode_Src=N'晨撲', wAgentCode_Old=N'晨撲', wAgentCode_Display=N'晨撲',
					wSort1=N'晨撲', wSort2=N'', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=38
		----
		Update c Set wLineGrpCompCName=N'晨麗撲克王',wLineGrpCompEName=N'Solaire Poker King'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (38) And wLineGrp=''
	*/
-- (62) 澳門撲克王, 澳門撲克王
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=62
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=62
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=62
	SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (62)		
	/*
		Update a Set wCName=N'撲克王', wEName=N'Poker King', wShortName=N'撲克王' from mCompany a Where wCompNo=62
		Update c Set wCName=N'撲克王', wEName=N'Poker King' FROM dbo.mCage c WHERE c.wCompNo=62
		Update a Set wAgentCode=N'撲', wCName=N'撲克王過數咭', wGroupNo=N'', wAgentNo=N'撲', wAgentCode_Src=N'撲', wAgentCode_Old=N'撲', wAgentCode_Display=N'撲',
					wSort1=N'撲', wSort2=N'', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=62
		----
		Update c Set wLineGrpCompCName=N'撲克王',wLineGrpCompEName=N'Poker King'
			from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (62) And wLineGrp=''
	*/