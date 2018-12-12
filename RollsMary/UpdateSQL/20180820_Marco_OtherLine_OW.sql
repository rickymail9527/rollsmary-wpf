-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--- Add New Other Line [ViewGrp] (eg. OW line 王冠 at MGM Cotai [金光大道MGM, 未有lee個場])
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- use compno 86 MGM2 for temporary UAT Test

-- Create 外OW 線 (agentlevel 1)
	Select * 
	From mAgent Where wType ='agent' and wAgentLevel=1 and wAgentCode=N'外OW'

	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Select @sRecCount = count(*)+1 From mAgent Where wType ='agent' and wAgentLevel=1 and wAgentCode='N'
	EXEC spa.GetRowID_Mut 10, 'mAgent',@sRecCount, @pReturnRID = @sRID output;
	SET @sStartRID = @sRID - (@sRecCount-1)
	Insert into mAgent 
		(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, 
			wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, 
			wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, 
			wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, 
			wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, 
			wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, 
			wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, 
			wCrtby, wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, 
			wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, 
			wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, 
			wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, 
			wExpireDatetime, wEliteMember, wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo, wLineGrp_CompCName, wGroupID
		)
		Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
				wCompNo, wCageCodeIn, N'外OW' as wAgentCode, wSubCode, convert(nvarchar(20), @sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))) as wAgentCodeIn, 
				N'王冠' as wCName, N'Wangguan' as wEName, wNickName, wSex, wBirthDate, wAddress, wTel, '' as wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, 
				wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, 
				N'|' + convert(nvarchar(20), @sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))) + N'|' as wAllLevelAgentCodeIn, 
				wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, GETDATE() as wCreateDate, wTerminateDate, 
				N'外OW' as wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, 1000000000 as wUpdBy, GETDATE() as wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, 
				N'外OW' as wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, 
				wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark, wGroupNo, N'外OW' as wAgentNo, N'外OW' AS wAgentCode_Src, N'外OW' as wAgentCode_Old, wShareGrp, 
				N'外OW' as wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, 
				wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, 
				wCrtby, wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, 
				wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, 
				wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, 
				wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, 
				wExpireDatetime, wEliteMember, wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo, wLineGrp_CompCName, wGroupID
			From mAgent Where wType ='agent' and wAgentLevel=1 and wAgentCode='N'

-- Create OW線 below O線 at Rollex, update the format to 外線format (can't use group no)
	Select wLineGrp, wViewGrp, wType, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wShareGrp, wGroupNo, wAgentNo, wSort1, wSort2, wSort3, wShareLevel, wAgentLevel
		/*
			Update a Set 
				wViewGrp=null,
				wAgentCode=wAgentCode_Old,
				wAgentCode_Display=wAgentCode_Old,
				wAgentCode_Src=wAgentCode_Old,
				wAgentNo=wAgentCode_Old,
				WGroupNo=N'',
				wUpdBy=1000000000,
				wUpdDt=GETDATE(),
				wCName=N'王冠'
		*/
		From mAgent a
		Where a.wAgentCodeIn in (select wAgentCodeIn from magent where wShareGrp=N'OW' and wAgentLevel='2')

	Select wLineGrp, wViewGrp, wType, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wShareGrp, wGroupNo, wAgentNo, wSort1, wSort2, wSort3, wShareLevel, wAgentLevel
		/*
			Update a Set 
				wViewGrp=null,
				wAgentCode=wAgentCode_Old,
				wAgentCode_Display=wAgentCode_Old,				
				WGroupNo=N'',
				wAgentNo=wAgentCode_Old,
				wSort1=N'OW',
				wUpdBy=1000000000,
				wUpdDt=GETDATE()
		*/
		From mAgent a
		Where a.wAgentCodeIn in (select wAgentCodeIn from magent where wShareGrp=N'OW' and wAgentLevel='3')

--  OW 轉線to LineGrp to '外OW'
	/* test OW1
	Select v.*, a.wStatus, a.wAgentCode, a.wCName, a.wAgentCode_Old, a1.wAgentCode, a1.wAgentCode_Old, ae.wAgentCodeIn_CompRelate, ar.wAgentCode
		From mAgentLevel v
		inner join mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
		inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
		left join mAgentExt ae on ae.wAgentCodeIn=v.wLvlAgentCodeIn
		left join mAgent ar on ar.wAgentCodeIn=ae.wAgentCodeIn_CompRelate
		Where v.wAgentCodeIn in (select wAgentCodeIn from magent where wAgentCode_Old=N'OW1') and v.wExpireYearMth=''
		Order by v.wAgentLevel	  
	*/

	/*
	DECLARE	@return_value int,
	@pRtn int,
	@pErrMessage nvarchar(2000)
	EXEC	@return_value = [util].[spzChangeAgentLine_All]
			@pAgentCode = N'OW',
			@pPrefixOld = N'OW',
			@pPrefixNew = N'OW',
			@pChgUpperTo = N'外OW',
			@pEffYearMth = N'201809',
			@pIsExcludeLineGrp = N'N',
			@pIsExcludeCurrent = N'N',
			@pPreview = N'N',
			@pBatchRid = null,
			@pRtn = @pRtn OUTPUT,
			@pErrMessage = @pErrMessage OUTPUT

	---
	SELECT	@pRtn as N'@pRtn',
			@pErrMessage as N'@pErrMessage'
	SELECT	'Return Value' = @return_value
	*/

-- mCompanyLineGrp
	select * from mCompanyLineGrp where wLineGrp In ('ZU', N'外OW')	
	select * from mCompanyLineGrp where wLineGrp='' And wExpireYearMth=''
	/* Other Line
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
					wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp)
			Select 86, N'外OW', '201809', '' as wExpireYearMth, '' as wSettleExcludeLineGrp, '' as wSettleSetCopyTo, wInstantComm, 1 as HaveCounter, '' as wCounterExcludeLineGrp, -1 as wSwitchSiteTo, 
					N'王冠' as wLineGrpCompCName, N'' as wPlaceExcludeLineGrp, N'Wangguan' as wLineGrpCompEName, 'N' as wIsTelbSite, N'王冠' as wCompCName_IOU,
					'8600000001' as wCageCodeIn, N'王冠' as wCompCName_Agent, 'N' as wIsExternalLineGrp
				From mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='ZU' And wCompNo=85				
	
		select * 
			-- update cp Set wCounterExcludeLineGrp=N'外OW', wPlaceExcludeLineGrp=N'外OW'
			From mCompanyLineGrp cp where wLineGrp='' And wExpireYearMth='' And wCompNo=86
	*/
	/* SunCity 
		---
		Select *
			-- Update cp Set wSettleExcludeLineGrp=wSettleExcludeLineGrp+N',OJ,外OW'
			from mCompanyLineGrp cp
			Where wExpireYearMth='' And wLineGrp='' And wEffectYearMth >= '201809'
		
		----
		Select *		
		INTO #sCompLineList
			from mCompanyLineGrp cp
			Where wExpireYearMth='' And wLineGrp='' And wEffectYearMth < '201809'
				
		---
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
					wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp)
			Select wCompNo, wLineGrp, '201809' as wEffectYearMth, '' as wExpireYearMth, wSettleExcludeLineGrp+N',OJ,外OW' as wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, 
                         wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
				From mCompanyLineGrp cp				
				Where RowID In (Select RowID From #sCompLineList)		
		
		---
		--Select *
			Update cp Set wExpireYearMth='201808'
			from mCompanyLineGrp cp
			Where RowID In (Select RowID From #sCompLineList)
		
		---
		IF OBJECT_ID('tempdb..#sCompLineList') IS NOT NULL
			DROP TABLE #sCompLineList;
	*/
-----------------------------------------------------------------------
-- mLookup
	Select * from mLookUp Where wUserLineGrp In ('ZU',N'外OW') order by wUserLineGrp, wSeqNo
	/*
		Insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
			Select wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, N'外OW', null
				From mLookUp Where wType ='DEPT' And wUserLineGrp In ('ZU')	AND wCode='IT'

		Insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
			Select wType, 'CAGE' as wCode, 2 as wSeqNo, N'賬房' as wTitle, wDescr, wActive, wUpdBy, wUpdDt, N'外OW', null
				From mLookUp Where wType ='DEPT' And wUserLineGrp In ('ZU')	AND wCode='IT'
	*/

-----------------------------------------------------------------------
-- mDepartment
	Select * from mDepartment Where wUserLineGrp In ('ZU',N'外OW') order by wUserLineGrp, wSeqNo
	/*
		Insert into mDepartment (wCode, wCName, wEName, wDescr, wCreateDate, wActive, wUpdBy, wUpdDt, wUserLineGrp, wSeqNo)
			Select wCode, wCName, wEName, wDescr, wCreateDate, wActive, 1000000000 as wUpdBy, getdate(), N'外OW' as wUserLineGrp, wSeqNo
				From mDepartment Where wUserLineGrp In ('ZU') AND wCode='IT'

		Insert into mDepartment (wCode, wCName, wEName, wDescr, wCreateDate, wActive, wUpdBy, wUpdDt, wUserLineGrp, wSeqNo)
			Select 'CAGE' as wCode, N'賬房' as wCName, wEName, wDescr, wCreateDate, wActive, 1000000000 as wUpdBy, getdate(), N'外OW' as wUserLineGrp, 2 as wSeqNo
				From mDepartment Where wUserLineGrp In ('ZU') AND wCode='IT'
	*/

-----------------------------------------------------------------------
-- mRole
	Select * from mRole Where wLineGrp In ('ZU',N'外OW')
	/* Other Line
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
		EXEC spa.GetRowID_Mut 86, 'mRole',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into mRole 
				(RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
				86, (convert(bigint, 86) * 100000000)+1, replace(wRoleCd, 'ZU', 'OW'), replace(wTitle, 'ZU', 'OW'), N'外OW', wCrtBy, wCrtDt, 1000000001, getdate()
				From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
	*/	
	Select * from mRole Where wRoleCd In ('AdminZU', 'AdminOW')		
	Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
		Where r.wLineGrp In ('ZU') And r.wRoleCd In ('AdminZU') Order by r.wLineGrp
	Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
		Where r.wLineGrp In (N'外OW') And r.wRoleCd In ('AdminOW') Order by r.wLineGrp		
	/* Other Line
		Insert into mRoleProg
				(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select 86000000010002, 86, (convert(bigint, 86) * 100000000)+1, 'AdminOW', rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 
					0, null, 1000000001, getdate()
				From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp='ZU' And r.wRoleCd='AdminZU'	
	*/
-----------------------------------------------------------------------
-- mUsr (acs853, lq20)
	Select * from mUsr Where wLineGrp In ('V', N'外OW') And wUsrId In ('adminv10','adminow')
	/* Other Line
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mUsr Where wLineGrp In ('V') And wUsrId In ('adminv10')
		EXEC spa.GetRowID_Mut 86, 'mUsr',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into mUsr 
				(RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, 
					wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
					86, (convert(bigint, 86) * 100000000)+1, 'adminow' as wUsrId, 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 
					'AdminOW', wTitle, 'adminow', 'adminow' as wName, wEmail, N'外OW', 'ACTIVE' as wStatus, null, null, 0, wCrtBy, wCrtDt, 1000000001, getdate(), 
					null, 'Ux38hItnvvdJJ8BXaCseGQ==', 'IT' as wDept
				From mUsr Where wLineGrp In ('V') And wUsrId In ('adminv10')
	*/	
	-- delete from mUsr where rowid=1000002533
-----------------------------------------------------------------------conv
-- mAgent
	Select * from mAgent Where wShareGrp='OW' and wtype ='agent' and wAgentLevel=2
	Select wAgentCode_Display, wViewGrp, a.wLineGrp, a.wShareGrp, a.wStatus, * from magent a
		Where wAgentCodeIn In 
		(select wAgentCodeIn from magentlevel where wExpireYearMth='' and (wLvlAgentCodeIn In (Select wAgentCodeIn from mAgent Where wShareGrp='OW' and wtype ='agent' and wAgentLevel=2))) 
	Order by a.wLineGrp, a.wShareGrp
	--/*
	--	update a set wViewGrp='ZCD' from magent a
	--		Where wAgentCodeIn In 
	--		(select wAgentCodeIn from magentlevel where wExpireYearMth='' and (wLvlAgentCodeIn In (Select wAgentCodeIn from mAgent Where wShareGrp='OW' and wtype ='agent' and wAgentLevel=2))) 
	--*/
-----------------------------------------------------------------------
-- mSysTable
	select * from msystable where witemCode='SUPER_ROLE'
	/*
		Update s set wValue=wValue+'AdminOW|' from msystable s where witemCode='SUPER_ROLE'
	*/
	
-----------------------------------------------------------------------
-- mAgentGroup
	Select * 
	From mAgent Where wType ='agent' and wAgentLevel=1 and wAgentCode=N'外OW'

	SELECT a1.wAgentCode_Display, a2.wAgentCode_Display, g.* 
	FROM mAgentGroup g
	LEFT join magent a1 on a1.wagentcodein = g.wAgentCodeIn_Grp
	LEFT join magent a2 on a2.wagentcodein = g.wAgentCodeIn
	
	/*
		INSERT into mAgentGroup (wAgentCodeIn_Grp, wAgentCodeIn)
			SELECT 10000000010010, 10000000010010
	*/
