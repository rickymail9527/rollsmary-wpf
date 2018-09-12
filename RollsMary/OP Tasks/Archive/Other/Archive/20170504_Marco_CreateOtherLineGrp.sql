-----------------------------------------------------------------------
-- mCompanyLineGrp
	select * from mCompanyLineGrp where wLineGrp In ('ZU','JD')
	/* Other Line
		-- Delete from mCompanyLineGrp Where rowid='442'
		Insert into mCompanyLineGrp
				(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
				wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCageCodeIn)
			Select 37, 'JD', '201705', '' as wExpireYearMth, '', '', wInstantComm, -1, '', -1 as wSwitchSiteTo, N'皑ェ┰穝磊ぱ2び锭 JD' as wLineGrpCompCName, N'' as wPlaceExcludeLineGrp, 
					N'Manila COD2 Suncity JD' as wLineGrpCompEName, wIsTelbSite, '1000000001'
				From mCompanyLineGrp  Where wExpireYearMth='' And wLineGrp='ZU' And wCompNo=85   
	*/
-----------------------------------------------------------------------
-- mDepartment
	Select * from mDepartment Where wUserLineGrp In ('ZU','JD')
	/*
		Insert into mDepartment (wCode, wCName, wEName, wDescr, wCreateDate, wActive, wUpdBy, wUpdDt, wUserLineGrp, wSeqNo)
			Select wCode, wCName, wEName, wDescr, wCreateDate, wActive, 1000000000 as wUpdBy, getdate(), N'JD' as wUserLineGrp, wSeqNo
				From mDepartment Where wUserLineGrp In ('ZU') AND wCode='IT'
	*/
-----------------------------------------------------------------------
-- mRole
	Select * from mRole Where wLineGrp In ('ZU','JD')
	/* Other Line
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
		EXEC spa.GetRowID_Mut 10, 'mRole',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount)
		Insert into mRole 
				(RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
				10, (convert(bigint, 10) * 100000000)+1, replace(wRoleCd, 'ZU', 'JD'), replace(wTitle, 'ZU', 'JD'), 'JD', wCrtBy, wCrtDt, 1000000001, getdate()
				From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
	*/	
	Select * from mRole Where wRoleCd In ('AdminZU', 'AdminJD')			
	exec util.GetRoleFunctionList 'Administrator'
	SELECT * FROM dbo.mRoleFunction WHERE wRoleRid='1000000001' AND wFunctionCd IN (
		'SYSTEM'	-- ╰参
		,'PROFILE'	-- ╰参 > и姐め
		,'USRLST','USRDTL'	-- ╰参 > ノめ恨瞶 > ノめ恨瞶
		,'DEPARTMENTLST','DEPARTMENTDTL'	-- ╰参 > 场砞﹚ > 场砞﹚
		,'AGENT','AGENT_SUMMARY','COMPALLSTATUS','CREDITCONTROL','CREDITSTATUS','CREDITSTATUS_V2','CUSTOMER','LASTESTWINLOSS','AGENTDOC','AGENTREMARK'
		,'MEMBERCARD','EXPENDCARDINOROUTSIDE','POINTSSTATUS','ROLLINGAMT','SCMCUSTSTATUS'	--め > 琩计
		,'AGENTLST','AGENTDTL'	-- め > め > め癘魁
		,'ROLELST','ROLEDTL','ROLEACTIONITEM','ROLEFUNCTIONITEM' -- ╰参 > 舦恨瞶
		,'ENQUIRY','ROLLINGENQUIRY'	-- 琩高 > 锣絏琩高
		,'REPORT', 'REPORTSUMMARY', 'ROLLING_SYSRPT', 'ROLLINGRPT','ROLLING1RPT','ROLLING1RPT','ROLLING2RPT','RROLLINGDAILYRPT','RROLLINGLISTDTLRPT' -- 厨 > 锣絏╰参 > 锣絏厨
	)
	SELECT * FROM dbo.mRoleFunction WHERE wRoleRid IN ('2100001101','10000000010012')
	
	/* Other Line
		-- Delete from mroleFunction where wrolerid='10000000010012'
		Insert into mRoleFunction
				(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wFunctionCd, wActionType, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			Select 10000000010012, 10, (convert(bigint, 10) * 100000000)+1, 'AdminJD', rg.wFunctionCd, rg.wActionType, rg.wStatus, 1000000001, getdate(), null, null
				From mRoleFunction rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where rg.wRoleRid='1000000001'
					AND wFunctionCd IN (
						'SYSTEM'	-- ╰参
						,'PROFILE'	-- ╰参 > и姐め
						,'USRLST','USRDTL'	-- ╰参 > ノめ恨瞶 > ノめ恨瞶
						,'DEPARTMENTLST','DEPARTMENTDTL'	-- ╰参 > 场砞﹚ > 场砞﹚
						,'AGENT','AGENT_SUMMARY','COMPALLSTATUS','CREDITCONTROL','CREDITSTATUS','CREDITSTATUS_V2','CUSTOMER','LASTESTWINLOSS','AGENTDOC','AGENTREMARK'
						,'MEMBERCARD','EXPENDCARDINOROUTSIDE','POINTSSTATUS','ROLLINGAMT','SCMCUSTSTATUS'	--め > 琩计						
						,'AGENTLST','AGENTDTL'	-- め > め > め癘魁
						,'ROLELST','ROLEDTL','ROLEACTIONITEM','ROLEFUNCTIONITEM' -- ╰参 > 舦恨瞶
						,'ENQUIRY','ROLLINGENQUIRY'	-- 琩高 > 锣絏琩高
						,'REPORT', 'REPORTSUMMARY', 'ROLLING_SYSRPT', 'ROLLINGRPT','ROLLING1RPT','ROLLING1RPT','ROLLING2RPT','RROLLINGDAILYRPT','RROLLINGLISTDTLRPT' -- 厨 > 锣絏╰参 > 锣絏厨
					)
	*/
-----------------------------------------------------------------------
-- mUsr
	Select * from mUsr Where wLineGrp In ('ZU', 'JD') And wUsrId In ('adminzu','adminjd')
	/* Other Line
		-- Delete from mUsr Where
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
		EXEC spa.GetRowID_Mut 10, 'mUsr',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount)
		Insert into mUsr 
				(RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, 
					wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
					10, (convert(bigint, 10) * 100000000)+1, replace(wUsrId, 'zu', 'jd'), 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 
					'AdminJD', wTitle, 'adminjd', wName, wEmail, 'JD', wStatus, null, null, 0, wCrtBy, wCrtDt, 1000000001, getdate(), 
					null, 'sfloBqXBGUUnYfZgAhP/EQ==', wDept
				From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
	*/	

-----------------------------------------------------------------------
-- mAgent
	Select wStatus, wShareGrp, wAgentLevel, * from mAgent Where wAgentCode_Old='JD' and wtype ='agent' 
	Select wType, wAgentCode_Display, wViewGrp, a.wLineGrp, a.wShareGrp, a.wStatus, * from magent a
		Where wType='Agent' and wAgentCodeIn In 
		(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500027035')) 
	Order by a.wLineGrp, a.wShareGrp
	Select wType, wAgentCode_Display, wViewGrp, a.wLineGrp, a.wShareGrp, a.wStatus, * from magent a
		Where wType!='Agent' and  wUpLvlAgentCodeIn In 
		(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500027035')) 
	Order by a.wLineGrp, a.wShareGrp
	/*
		update a set wViewGrp='JD' 
		from magent a
		Where wType='Agent' and wAgentCodeIn In 
			(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500027035'))

		update a set wViewGrp='JD' 
		from magent a
		Where wType!='Agent' and  wUpLvlAgentCodeIn In 
			(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500027035')) 
	*/
-----------------------------------------------------------------------
-- mSysTable
	select * from msystable where witemCode='SUPER_ROLE'
	/*
		Update s set wValue=wValue+'AdminJD|' from msystable s where witemCode='SUPER_ROLE'
	*/