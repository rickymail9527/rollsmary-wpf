-- V線 create counter at 巴黎人 (only for agent amend) and suncity include V Lin at counter
SELECT * from mCompany where wcompno=80
select * from mCompanyLineGrp where wcompno=80 and wExpireYearMth=''
select * From mCompanyLineGrp c Where c.wExpireYearMth='' And wlinegrp='V'
/*
	Insert into mCompanyLineGrp
		(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
		wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
	Select 80, wLineGrp, '201610' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
		wCounterExcludeLineGrp, wSwitchSiteTo, N'巴黎人太陽城' as wLineGrpCompCName, wPlaceExcludeLineGrp, N'Parisian Suncity' as wLineGrpCompEName, wIsTelbSite
	From mCompanyLineGrp c 
	Where c.wExpireYearMth='' And wlinegrp='V' And c.wCompNo=16

*/	

-- V線 remove from MGM and V線 return Suncity Counter
SELECT * from mCompany where wcompno=16
select * from mCompanyLineGrp where wcompno=16 and wExpireYearMth=''
/*
	---
	Update c Set wExpireYearMth='201609'
	From mCompanyLineGrp c 
	Where c.wExpireYearMth='' And wlinegrp='' And c.wCompNo=16
	----
	Insert into mCompanyLineGrp
		(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
		wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
	Select wCompNo, wLineGrp, '201610' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
		N'' as wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
	From mCompanyLineGrp c 
	Where c.wExpireYearMth='201609' And wlinegrp='' And c.wCompNo=16	
	---
	Update c Set wExpireYearMth='201609'
	From mCompanyLineGrp c 
	Where c.wExpireYearMth='' And wlinegrp='V' And c.wCompNo=16
	----
	Insert into mCompanyLineGrp
		(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, '-1' as wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
		wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
	Select wCompNo, wLineGrp, '201610' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, 
		wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
	From mCompanyLineGrp c 
	Where c.wExpireYearMth='201609' And wlinegrp='V' And c.wCompNo=16	
*/

