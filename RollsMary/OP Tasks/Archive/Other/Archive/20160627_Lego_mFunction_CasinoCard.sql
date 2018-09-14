-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'CASINOCARDLST' ,'CRM',	'CRM.Master.View.CasinoCardLstView',			'MENU'	,	'A',	'CRM.Master.dll',	105,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'CASINOCARDLST'	,'CRM',	'CRM.Master.View.CasinoCardLstView',			'INSERT',	'A',	'CRM.Master.dll',	105,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'CASINOCARDLST'	,'CRM',	'CRM.Master.View.CasinoCardLstView',			'RESET'	,	'A',	'CRM.Master.dll',	105,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'CASINOCARDLST'	,'CRM',	'CRM.Master.View.CasinoCardLstView',			'SEARCH',	'A',	'CRM.Master.dll',	105,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'CASINOCARDDTL'	,'CASINOCARDLST',	'CRM.Master.View.CasinoCardDtlView',	'DELETE',	'A',	'CRM.Master.dll',	105,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'CASINOCARDDTL'	,'CASINOCARDLST',	'CRM.Master.View.CasinoCardDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	105,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	

	--select * from mfunction where wParentCD='CRM' order by wSort