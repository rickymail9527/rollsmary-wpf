-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'LOOKUPLST_POINTTYPE'    ,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'MENU'	,	'A',	'CRM.Master.dll',	109,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_POINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'INSERT',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_POINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'RESET'	,	'A',	'CRM.Master.dll',	109,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'LOOKUPLST_POINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'SEARCH',	'A',	'CRM.Master.dll',	109,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_POINTTYPE'	,'LOOKUPLST_POINTTYPE',	'CRM.Master.View.LookUpDtlView',	'DELETE',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_POINTTYPE'	,'LOOKUPLST_POINTTYPE',	'CRM.Master.View.LookUpDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''

	