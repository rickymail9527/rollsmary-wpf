-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'DIARYLST_COUNTER' ,'CRM',	'CRM.Master.View.DiaryLstView',			'MENU'	,	'A',	'CRM.Master.dll',	109,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DIARYLST_COUNTER'	,'CRM',	'CRM.Master.View.DiaryLstView',			'INSERT',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DIARYLST_COUNTER'	,'CRM',	'CRM.Master.View.DiaryLstView',			'RESET'	,	'A',	'CRM.Master.dll',	109,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'DIARYLST_COUNTER'	,'CRM',	'CRM.Master.View.DiaryLstView',			'SEARCH',	'A',	'CRM.Master.dll',	109,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DIARYDTL_COUNTER'	,'DIARYLST_COUNTER',	'CRM.Master.View.DiaryDtlView',	'DELETE',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'DIARYDTL_COUNTER'	,'DIARYLST_COUNTER',	'CRM.Master.View.DiaryDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	109,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	
	--SELECT * FROM mfunction where wParentCd='CRM' order by wSort