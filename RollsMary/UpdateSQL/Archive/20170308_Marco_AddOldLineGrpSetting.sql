-- Add 'ÂÂR' line to mCompanyLineGrp
	INSERT into mCompanyLineGrp
			(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
								 wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCompCName_IOU)
		Select 95, N'ÂÂR', '201701', wExpireYearMth, wSettleExcludeLineGrp, '' as wSettleSetCopyTo, wInstantComm, '-2' as wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
							N'¤Ó¶§«°ÂÂR' as wLineGrpCompCName, wPlaceExcludeLineGrp, 'SunCity Old R Line' wLineGrpCompEName, wIsTelbSite, wCompCName_IOU
		From mCompanyLineGrp
		Where wLineGrp = N'ÂÂN'