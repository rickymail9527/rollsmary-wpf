/*
	因原來由「舊銀2」轉去「新濠影匯」出現問題：卡利存款、Marker出現在太陽城銀頭。所以煩請將現時「新濠影匯」轉回為「銀河卡利」，再將「新濠30」轉為「新濠影匯。詳細安排如下：

	1. 將 新濠影匯 改返做銀河卡利, 需改動如下
	場館名 ---------- 新濠影匯 -->銀河卡利
	SMS枱頭-------- 新濠影匯太陽城 -->銀河卡利太陽城
	轉碼飛仔 --------新濠影匯太陽城 -->銀河卡利太陽城
	過數咭---------- 影1 -->銀卡
	街客線ZZ2 ------新濠影匯太陽城 --> 銀河卡利太陽城
	即出咭ZZ2224--新濠影匯太陽城即出咭-->銀河卡利太陽城即出咭

	2. 系統場館：「新濠天地30」→「新濠影匯」
	3. 過數咭：「濠30」→「影1」
	4. SMS/轉碼飛抬頭：新濠影匯太陽城
	5. XX4：「新濠30太陽城」→「新濠影匯太陽城」
	6. XX4224：「新濠30市場部客即出」→「新濠影匯太陽城即出咭」

	煩請於11月4日前完成上UAT供測試用, 新濠影匯11月8號開張
*/

--「新濠影匯」轉回為「銀河卡利」
	SELECT * from mCompany WHERE wCompNo=24
	SELECT * from mCage WHERE wCompNo=24
	SELECT * from dbo.mCompanyLineGrp WHERE wCompNo=24 AND wExpireYearMth=''	
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'ZZ2', N'ZZ2224')
	/*
		Update c Set wCName=N'銀河卡利', wEName=N'Galaxy Cali', wShortName=N'銀河卡利' 	From mCompany c Where c.wCompNo=24
		Update c Set wCName=N'銀河卡利', wEName=N'Galaxy Cali' From mCage c Where c.wCompNo=24
		Update c Set wLineGrpCompCName=N'銀河卡利太陽城',wLineGrpCompEName=N'Galaxy Cali Suncity'
				from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (24) And wLineGrp=''	
		----
		Update a Set wAgentCode=N'銀卡', wCName=N'銀河卡利太陽城過數咭', wGroupNo=N'', wAgentNo=N'銀卡', wAgentCode_Src=N'銀卡', wAgentCode_Old=N'銀卡', wAgentCode_Display=N'銀卡',
					wSort1=N'銀卡', wSort2=N'', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=24
		---
		Update a Set wCName=N'銀河卡利太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ2')
		Update a Set wCName=N'銀河卡利太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'ZZ2224')
	*/


-- 系統場館：「新濠天地30」→「新濠影匯」
	SELECT * from mCompany WHERE wCompNo=27
	SELECT * from mCage WHERE wCompNo=27
	SELECT * from dbo.mCompanyLineGrp WHERE wCompNo=27 AND wExpireYearMth=''	
	Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 
		from mAgent a Where a.wtype ='STOREC' and a.wCompNo=27
	SELECT wAgentCode_Old, wType, wStatus, * FROM dbo.mAgent WHERE wStatus='A' And wAgentCode_Old IN (N'XX4', N'XX4224')
	/*
		Update c Set wCName=N'新濠影匯', wEName=N'Studio City', wShortName=N'影1' 	From mCompany c Where c.wCompNo=27
		Update c Set wCName=N'新濠影匯', wEName=N'Studio City' From mCage c Where c.wCompNo=27
		----
		Update c Set wExpireYearMth='201610'
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='' And wlinegrp='' And c.wCompNo=27
		----
		Insert into mCompanyLineGrp
			(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
			wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
		Select wCompNo, wLineGrp, '201611' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
				N'' as wCounterExcludeLineGrp, wSwitchSiteTo, N'新濠影匯太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Studio City Suncity' as wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp c 
			Where c.wExpireYearMth='201610' And wlinegrp='' And c.wCompNo=27	
		----
		Update a Set wAgentCode=N'影1', wCName=N'新濠影匯太陽城過數咭', wGroupNo=N'', wAgentNo=N'影1', wAgentCode_Src=N'影1', wAgentCode_Old=N'影1', wAgentCode_Display=N'影1',
					wSort1=N'影', wSort2=N'0000000001', wSort3=N''
			from mAgent a Where a.wtype ='STOREC' and a.wCompNo=27
		---
		Update a Set wCName=N'新濠影匯太陽城' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX4')
		Update a Set wCName=N'新濠影匯太陽城即出咭' from mAgent a Where a.wStatus='A' And a.wAgentCode_Old In (N'XX4224')
	
	*/

	SELECT * FROM dbo.mChip WHERE wcompno=51
	SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='viet01' ORDER BY wChipCode, wPlayType

	/*
		--DELETE FROM dbo.mChip WHERE wcompno=51 AND wChipCode='CNYB'
		--UPDATE c SET wChipCode=N'HKDCNYB', wCName=N'港/人B', wEName=N'HKD/CNY B Chip', c.wCurrCodeRelate=N'HKD,CNY'
		--	FROM dbo.mChip c WHERE wcompno=51 AND wChipCode='HKDB'
		-----
		--UPDATE c SET wChipCode='HKDCNYB', wCounterChipCode=N'HKDCNYB', wRollCombo='HKDCNYB|CNY', wRollComboCName=N'港/人B賭人民幣', wRollComboEName=N'HKD/CNY B Chip Play RMB' 
		--	FROM dbo.mRollCombo c WHERE wLocationGrp='viet01' And wChipCode In ('CNYB')
		--UPDATE c SET wChipCode='HKDCNYB',  wCounterChipCode=N'HKDCNYB', wRollCombo='HKDCNYB|HKD', wRollComboCName=N'港/人B賭港幣', wRollComboEName=N'HKD/CNY B Chip Play Hong Kong Dollar'  
		--	FROM dbo.mRollCombo c WHERE wLocationGrp='viet01' And wChipCode In ('HKDB')
	*/

