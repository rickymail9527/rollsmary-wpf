-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'LOOKUPLST_APPOINTTYPE'    ,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'MENU'	,	'A',	'CRM.Master.dll',	110,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_APPOINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'INSERT',	'A',	'CRM.Master.dll',	110,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_APPOINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'RESET'	,	'A',	'CRM.Master.dll',	110,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'LOOKUPLST_APPOINTTYPE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'SEARCH',	'A',	'CRM.Master.dll',	110,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_APPOINTTYPE'	,'LOOKUPLST_APPOINTTYPE',	'CRM.Master.View.LookUpDtlView',	'DELETE',	'A',	'CRM.Master.dll',	110,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_APPOINTTYPE'	,'LOOKUPLST_APPOINTTYPE',	'CRM.Master.View.LookUpDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	110,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	
	UNION
	Select 'LOOKUPLST_APPOINTISSUE' ,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'MENU'	,	'A',	'CRM.Master.dll',	111,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_APPOINTISSUE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'INSERT',	'A',	'CRM.Master.dll',	111,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_APPOINTISSUE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'RESET'	,	'A',	'CRM.Master.dll',	111,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'LOOKUPLST_APPOINTISSUE'	,'CRMMASTER',	'CRM.Master.View.LookUpLstView',			'SEARCH',	'A',	'CRM.Master.dll',	111,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_APPOINTISSUE'	,'LOOKUPLST_APPOINTISSUE',	'CRM.Master.View.LookUpDtlView',	'DELETE',	'A',	'CRM.Master.dll',	111,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_APPOINTISSUE'	,'LOOKUPLST_APPOINTISSUE',	'CRM.Master.View.LookUpDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	111,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	