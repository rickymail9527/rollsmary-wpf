-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--- Add New Other Line [ViewGrp] (eg. ZCD line for 星際)
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Select * from mAgent Where wShareGrp='ZCD'
-- mCompanyLineGrp
	select * from mCompanyLineGrp where wLineGrp In ('ZU','ZCD')
	/* Other Line
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
				wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
			Select 10, 'ZCD', '201610', '' as wExpireYearMth, '', '', wInstantComm, -1, '', -1 as wSwitchSiteTo, N'星際太陽城 ZCD' as wLineGrpCompCName, N'' as wPlaceExcludeLineGrp, 
					N'StarWorld Suncity ZCＤ' as wLineGrpCompEName, wIsTelbSite
				From mCompanyLineGrp  Where wExpireYearMth='' And wLineGrp='ZU' And wCompNo=85   
	*/
-----------------------------------------------------------------------
-- mLookup
	Select * from mLookUp Where wType ='DEPT' AND wCode='IT' And wUserLineGrp In ('ZU','ZCD')
	/*
		Insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
			Select wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, 'ZCD', null
				From mLookUp Where wType ='DEPT' And wUserLineGrp In ('ZU')	AND wCode='IT'
	*/

-----------------------------------------------------------------------
-- mDepartment
	Select * from mDepartment Where wUserLineGrp In ('ZU','ZCD')
	/*
		Insert into mDepartment (wCode, wCName, wEName, wDescr, wCreateDate, wActive, wUpdBy, wUpdDt, wUserLineGrp, wSeqNo)
			Select wCode, wCName, wEName, wDescr, wCreateDate, wActive, 1000000000 as wUpdBy, getdate(), N'ZCD' as wUserLineGrp, wSeqNo
				From mDepartment Where wUserLineGrp In ('ZU') AND wCode='IT'
	*/

-----------------------------------------------------------------------
-- mRole
	Select * from mRole Where wLineGrp In ('ZU','ZCD')
	/* Other Line
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
		EXEC spa.GetRowID_Mut 10, 'mRole',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into mRole 
				(RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
				10, (convert(bigint, 10) * 100000000)+1, replace(wRoleCd, 'ZU', 'ZCD'), replace(wTitle, 'ZU', 'ZCD'), 'ZCD', wCrtBy, wCrtDt, 1000000001, getdate()
				From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
	*/	
	Select * from mRole Where wRoleCd In ('AdminZU', 'AdminZCD')		
	Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
		Where r.wLineGrp In ('ZU') And r.wRoleCd In ('AdminZU') Order by r.wLineGrp
	Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
		Where r.wLineGrp In ('ZCD') And r.wRoleCd In ('AdminZCD') Order by r.wLineGrp		
	/* Other Line
		Insert into mRoleProg
				(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select 10000000010035, 10, (convert(bigint, 10) * 100000000)+1, 'AdminZCD', rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 
					0, null, 1000000001, getdate()
				From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp='ZU' And r.wRoleCd='AdminZU'	
	*/
-----------------------------------------------------------------------
-- mUsr
	Select * from mUsr Where wLineGrp In ('ZU', 'ZCD') And wUsrId In ('adminzu','adminzcd')
	/* Other Line
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
		EXEC spa.GetRowID_Mut 10, 'mUsr',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into mUsr 
				(RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, 
					wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
					10, (convert(bigint, 10) * 100000000)+1, replace(wUsrId, 'zu', 'zcd'), 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 
					'AdminZCD', wTitle, 'adminzcd', wName, wEmail, 'ZCD', wStatus, null, null, 0, wCrtBy, wCrtDt, 1000000001, getdate(), 
					null, 'sfloBqXBGUUnYfZgAhP/EQ==', wDept
				From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
	*/	
	-- delete from mUsr where rowid=1000002533
-----------------------------------------------------------------------
-- mAgent
	Select * from mAgent Where wShareGrp='ZCD' and wtype ='agent' and wAgentLevel=2
	Select wAgentCode_Display, wViewGrp, a.wLineGrp, a.wShareGrp, a.wStatus, * from magent a
		Where wAgentCodeIn In 
		(select wAgentCodeIn from magentlevel where wExpireYearMth='' and (wLvlAgentCodeIn In ('4000029817', '9500026671'))) 
	Order by a.wLineGrp, a.wShareGrp
	/*
		update a set wViewGrp='ZCD' from magent a
			Where wAgentCodeIn In 
			(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500026671'))
	*/
-----------------------------------------------------------------------
-- mSysTable
	select * from msystable where witemCode='SUPER_ROLE'
	/*
		Update s set wValue=wValue+'AdminZCD|' from msystable s where witemCode='SUPER_ROLE'
	*/
