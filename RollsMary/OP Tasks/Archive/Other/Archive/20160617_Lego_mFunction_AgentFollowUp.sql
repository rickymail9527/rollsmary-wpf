-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'AGENTFOLLOWUPLST'   ,'CRM',	'CRM.Master.View.AgentFollowUpLstView',			'MENU'	,	'A',	'CRM.Master.dll',	101,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTFOLLOWUPLST'	,'CRM',	'CRM.Master.View.AgentFollowUpLstView',			'INSERT',	'A',	'CRM.Master.dll',	101,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTFOLLOWUPLST'	,'CRM',	'CRM.Master.View.AgentFollowUpLstView',			'RESET'	,	'A',	'CRM.Master.dll',	101,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'AGENTFOLLOWUPLST'	,'CRM',	'CRM.Master.View.AgentFollowUpLstView',			'SEARCH',	'A',	'CRM.Master.dll',	101,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTFOLLOWUPDTL'	,'AGENTFOLLOWUPLST',	'CRM.Master.View.AgentFollowUpDtlView',	'DELETE',	'A',	'CRM.Master.dll',	101,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'AGENTFOLLOWUPDTL'	,'AGENTFOLLOWUPLST',	'CRM.Master.View.AgentFollowUpDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	101,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''