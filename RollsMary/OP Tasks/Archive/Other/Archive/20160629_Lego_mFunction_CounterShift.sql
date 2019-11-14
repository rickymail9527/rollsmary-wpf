-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'COUNTERSHIFTLST' ,'CRM',	'CRM.Master.View.CounterShiftLstView',			'MENU'	,	'A',	'CRM.Master.dll',	107,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'COUNTERSHIFTLST'	,'CRM',	'CRM.Master.View.CounterShiftLstView',			'INSERT',	'A',	'CRM.Master.dll',	107,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'COUNTERSHIFTLST'	,'CRM',	'CRM.Master.View.CounterShiftLstView',			'RESET'	,	'A',	'CRM.Master.dll',	107,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'COUNTERSHIFTLST'	,'CRM',	'CRM.Master.View.CounterShiftLstView',			'SEARCH',	'A',	'CRM.Master.dll',	107,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'COUNTERSHIFTDTL'	,'COUNTERSHIFTLST',	'CRM.Master.View.CounterShiftDtlView',	'DELETE',	'A',	'CRM.Master.dll',	107,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'COUNTERSHIFTDTL'	,'COUNTERSHIFTLST',	'CRM.Master.View.CounterShiftDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	107,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	

	--select * from mfunction where wParentCD='CRM' order by wSort