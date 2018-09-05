-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'LOOKUPLST_RELATE'   ,'CRM',	'CRM.Master.View.LookUpLstView',			'MENU'	,	'A',	'CRM.Master.dll',	98,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_RELATE'	,'CRM',	'CRM.Master.View.LookUpLstView',			'INSERT',	'A',	'CRM.Master.dll',	98,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_RELATE'	,'CRM',	'CRM.Master.View.LookUpLstView',			'RESET'	,	'A',	'CRM.Master.dll',	98,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'LOOKUPLST_RELATE'	,'CRM',	'CRM.Master.View.LookUpLstView',			'SEARCH',	'A',	'CRM.Master.dll',	98,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_RELATE'	,'LOOKUPLST_RELATE',	'CRM.Master.View.LookUpDtlView',	'DELETE',	'A',	'CRM.Master.dll',	98,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_RELATE'	,'LOOKUPLST_RELATE',	'CRM.Master.View.LookUpDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	98,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''

	/*
	select * from mFunction where wFunctionCd like '%Lookup%'
	select * from mRoleFunction where wFunctionCd like '%Lookup%'
	LOOKUPDTL_RELATE

	SELECT * FROM dbo.mFunction
WHERE wFunctionCd in ('SPECIALMARKERDTL_Y', 'SPECIALMARKERLST_Y')
	*/