-- Add Entry function Menu
	-------------------------------------------------------------------------

	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)

	SELECT 'PARENTCHILDDTL_COUNTERDIARYTYPE' as	wFunctionCd, 
			'PARENTCHILDLST_COUNTERDIARYTYPE' as wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName, 108 as wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc
	FROM mFunction where  
	wfunctioncd ='PARENTCHILDDTL_DAILYTASK'
	union 
	SELECT 
			'PARENTCHILDLST_COUNTERDIARYTYPE' as  wFunctionCd, 
			wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	108 as wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc	
	FROM 
		mFunction 
	where 
		wfunctioncd = 'PARENTCHILDLST_DAILYTASK'

	