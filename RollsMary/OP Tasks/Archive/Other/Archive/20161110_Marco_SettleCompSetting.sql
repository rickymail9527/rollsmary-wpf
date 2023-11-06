select * from mCompanyLineGrp Where wExpireYearMth='' and wEffectYearMth='201611' And wLineGrp=''
	Order by wLineGrp
select * from mCompanyLineGrp Where wLineGrp='' And wExpireYearMth='201611'
select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' Order by wLineGrp
/*
	Update c Set wSettleExcludeLineGrp='V,Q,F,R'
		from mCompanyLineGrp c Where wExpireYearMth='' and wEffectYearMth='201611' And wLineGrp=''
	---
	Update c Set wExpireYearMth='999999'  From mCompanyLineGrp c Where wExpireYearMth='' and wEffectYearMth!='201611' And wLineGrp=''
	Insert into mCompanyLineGrp
			(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
			wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
		Select wCompNo, wLineGrp, '201611' as  wEffectYearMth, '' as wExpireYearMth, 'V,Q,F,R' as wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
				wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite
			From mCompanyLineGrp Where wExpireYearMth='999999' And wLineGrp=''
		Order by wLineGrp
	Update c Set wExpireYearMth='201610'  From mCompanyLineGrp c Where wExpireYearMth='999999' And wLineGrp=''
*/
