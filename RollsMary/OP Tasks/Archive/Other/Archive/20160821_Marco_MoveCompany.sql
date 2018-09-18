-- 「永利皇宮」會由舊場館「永利2」改名
	/*
		1.「永利皇宮」會由舊場館「永利2」改名，改名截數時間為：2016年8月22日上午8:00，則截數前資料屬「永利2」，截數後資料屬「永利皇宮」
			過數咭：永2→宮1
			佣金setting: 永利皇宮 跟 永1
			市場部線：ZZ9    公司(永利2)→永利皇宮太陽城
			市場部客即出戶口：ZZ9224    公司即出→永利皇宮市場部客即出			
	*/
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=70
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=70
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=70
	Select * from mCompanyLineGrp c Where c.wCompNo In (70,60) AND c.wExpireYearMth='' 
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from magent a Where a.wAgentCode_Old In (N'ZZ9', N'ZZ9224')
	/*
		Update a Set wCName=N'永利皇宮', wEName=N'Wynn Palace', wShortName=N'宮1' from mCompany a Where wCompNo=70
		Update c Set wCName=N'永利皇宮', wEName=N'Wynn Palace' FROM dbo.mCage c WHERE c.wCompNo=70
		Update a Set wAgentCode=N'宮1', wCName=N'永利皇宮', wGroupNo=N'', wAgentNo=N'宮1', wAgentCode_Src=N'宮1', wAgentCode_Old=N'宮1', wAgentCode_Display=N'宮1',
						wSort1=N'宮', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=70
		---
		Update c Set wExpireYearMth='201607' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=70
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201608' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				wCounterExcludeLineGrp, wSwitchSiteTo, N'永利皇宮' as wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201607' And c.wCompNo=70
		---
		Update a Set wCName=N'永利皇宮太陽城' from mAgent a Where a.wAgentCode_Old In (N'ZZ9')
		Update a Set wCName=N'永利皇宮市場部客即出' from mAgent a Where a.wAgentCode_Old In (N'ZZ9224')
	*/

-- 「新濠影匯」會由「銀河2」改名
	/*
		1. 「新濠影匯」會由「銀河2」改名，改名截數時間為：2016年8月28日上午8:00，則截數前資料屬「銀河2」，截數後資料屬「新濠影匯」
		2. 過數咭：銀2→影1
		3. 佣金setting: 新濠影匯 跟 ? (文偉覆等會計出)
			佣金setting: 新濠影匯 跟 星際
		4. 市場部線：ZZ2    銀河2太陽城    改名為    ZZ2    新濠影匯太陽城
		5. 市場部客即出戶口：ZZ2224    銀河2市場部客即出    改名為     ZZ2224    新濠影匯市場部客即出
		6. 新濠影匯轉碼紙改抬頭 新濠影匯太陽城
		7. 新濠影匯SMS改抬頭 新濠影匯太陽城
	*/
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=24
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=24
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
	Select * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (24,10)
	select a.wType, a.* from mAgent a Where wAgentCode_Old='ZZ2' And wStatus='A'
	SELECT a.wType, a.* from mAgent a Where wAgentCode_Old='ZZ2224' And wStatus='A'

	/*
		Update a Set wCName=N'新濠影匯', wEName=N'Studio City', wShortName=N'影1' from mCompany a Where wCompNo=24
		Update c Set wCName=N'新濠影匯', wEName=N'Studio City' FROM dbo.mCage c WHERE c.wCompNo=24
		Update a Set wAgentCode=N'影1', wCName=N'新濠影匯過數咭', wGroupNo=N'', wAgentNo=N'影1', wAgentCode_Src=N'影1', wAgentCode_Old=N'影1', wAgentCode_Display=N'影1',
						wSort1=N'影', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
		---
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=24 And c.wLineGrp=''
		Update c Set wExpireYearMth='201608' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=24 And c.wLineGrp='Q'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201609' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'新濠影匯太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Studio City Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201608' And c.wCompNo=24 And c.wLineGrp=''
		---
		Update a Set wCName=N'新濠影匯太陽城'
			From mAgent a Where wAgentCode_Old='ZZ2' And wStatus='A'
		Update a Set wCName=N'新濠影匯市場部客即出'
			From mAgent a Where wAgentCode_Old='ZZ2224' And wStatus='A'
	*/

-- 「巴黎人」會由「金沙」改名
	/*
		3. 「巴黎人」會由「金沙」改名，改名截數時間為：2016年9月13日上午8:00，則截數前資料屬「金沙」，截數後資料屬「巴黎人」
			過數咭：沙1→巴1
			佣金setting: 巴黎人 跟 星際
	*/
	Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=80
	SELECT * FROM dbo.mCage c WHERE c.wCompNo=80
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=80
	Select * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (80,85,10)	
	/*
		Update a Set wCName=N'巴黎人', wEName=N'Parisian', wShortName=N'巴1' from mCompany a Where wCompNo=80
		Update c Set wCName=N'巴黎人', wEName=N'Parisian' FROM dbo.mCage c WHERE c.wCompNo=80
		Update a Set wAgentCode=N'巴1', wCName=N'巴黎人', wGroupNo=N'', wAgentNo=N'巴1', wAgentCode_Src=N'巴1', wAgentCode_Old=N'巴1', wAgentCode_Display=N'巴1',
						wSort1=N'巴', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=80
		---
		Update c Set wExpireYearMth='201607' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=80 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201608' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'巴黎人太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'巴黎人太陽城' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201607' And c.wCompNo=80 And c.wLineGrp=''
		---
		Update c Set wExpireYearMth='201607' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=85 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201608' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, '' as wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201607' And c.wCompNo=85 And c.wLineGrp=''
		---
		Update c Set wExpireYearMth='201607' from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo=10 And c.wLineGrp=''
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
				wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select wCompNo, wLineGrp, '201608' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, N'16,19,21,27,28,50,90,23,24,86,62,29,80' as wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				'' as wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201607' And c.wCompNo=10 And c.wLineGrp=''
	*/

