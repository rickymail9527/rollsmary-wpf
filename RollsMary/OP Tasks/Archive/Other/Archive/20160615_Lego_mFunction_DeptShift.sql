-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'DEPTSHIFTLST'   ,'CRM',	'CRM.Master.View.DeptShiftLstView',			'MENU'	,	'A',	'CRM.Master.dll',	99,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DEPTSHIFTLST'	,'CRM',	'CRM.Master.View.DeptShiftLstView',			'INSERT',	'A',	'CRM.Master.dll',	99,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DEPTSHIFTLST'	,'CRM',	'CRM.Master.View.DeptShiftLstView',			'RESET'	,	'A',	'CRM.Master.dll',	99,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'DEPTSHIFTLST'	,'CRM',	'CRM.Master.View.DeptShiftLstView',			'SEARCH',	'A',	'CRM.Master.dll',	99,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DEPTSHIFTDTL'	,'DEPTSHIFTLST',	'CRM.Master.View.DeptShiftDtlView',	'DELETE',	'A',	'CRM.Master.dll',	99,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DEPTSHIFTDTL'	,'DEPTSHIFTLST',	'CRM.Master.View.DeptShiftDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	99,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''