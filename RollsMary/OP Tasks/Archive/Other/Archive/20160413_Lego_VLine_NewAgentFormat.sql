-----------------------------------------------------------------------------------------------------------------------------------------
  insert into mLookup (wType,	wCode,	wSeqNo, wTitle,	wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
    select 	'CHK_AGENTCODE' as wType,	
			'V' as wCode,	
			0 as wSeqN, 	
			N'核對(鉅星)戶口格式' as wTitle,	
			'' as wDescr,
			'N' as wActive,
			1 as wUpdBy,
			sysdatetime() as wUpdDt,
			'' as wUserLineGrp,
			null as wParentCode,
			'N' as wCanEdit,
			'Y' as wCanSelect

  update mLookUp set wActive ='Y' where wType='CHK_AGENTCODE' and wCode='V'
-----------------------------------------------------------	 


insert into 
	mSysTable 
		(wItemCode,	wDesc,	wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp)
	Select 'AGENTCODE_FORMAT_DISPLAY_V' as wItemCode,	
			N'AgentCode Format for Display (eg.(VV) 001V1)' as wDesc,	
			wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp
	from 
		mSysTable 
	WHERE wItemCode = 'AGENTCODE_FORMAT_DISPLAY'

---------------------------------------------------------------------------
insert into mSysTable 
		(wItemCode,	wDesc,	wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp)
	Select 'IS_ENABLE_AGENT_GROUPNO_V' as wItemCode,	
			N'Whether enable Agent Group No V line' as wDesc,	
			wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp
	from mSysTable where wItemCode='IS_ENABLE_AGENT_GROUPNO'
----------------------------------------------------------------
insert into mSysTable 
		(wItemCode,	wDesc,	wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp)
	Select 'AGENTCODE_FORMAT_GROUP_V' as wItemCode,	
			N'AgentCode Format for Group (eg.001V1)' as wDesc,	
			N'<wGroupNo><wAgentNo>' as wValue,	wType,	wCompNo,wIsEditByUser,	wLocationGrp
	from mSysTable where wItemCode='AGENTCODE_FORMAT_GROUP'
