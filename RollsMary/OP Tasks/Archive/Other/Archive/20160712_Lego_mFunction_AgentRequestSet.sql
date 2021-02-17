-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'AGENTREQUESTSETLST' ,'CRMMARKETING', 'CRM.Marketing.View.AgentRequestSetLstView',			'MENU'	,	'A',	'CRM.Marketing.dll',	120,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTREQUESTSETLST'	,'CRMMARKETING',	'CRM.Marketing.View.AgentRequestSetLstView',			'INSERT',	'A',	'CRM.Marketing.dll',	120,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTREQUESTSETLST'	,'CRMMARKETING',	'CRM.Marketing.View.AgentRequestSetLstView',			'RESET'	,	'A',	'CRM.Marketing.dll',	120,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'AGENTREQUESTSETLST'	,'CRMMARKETING',	'CRM.Marketing.View.AgentRequestSetLstView',			'SEARCH',	'A',	'CRM.Marketing.dll',	120,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTREQUESTSETDTL'	,'AGENTREQUESTSETLST',	'CRM.Marketing.View.AgentRequestSetDtlView',	'DELETE',	'A',	'CRM.Marketing.dll',	120,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTREQUESTSETDTL'	,'AGENTREQUESTSETLST',	'CRM.Marketing.View.AgentRequestSetDtlView',	'UPDATE',	'A',	'CRM.Marketing.dll',	120,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''

	