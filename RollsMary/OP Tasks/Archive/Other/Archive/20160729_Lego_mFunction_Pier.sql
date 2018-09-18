-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'PIERLST' ,'CRMBOOKING', 'CRM.Booking.View.PierLstView',			'MENU'	,	'A',	'CRM.Booking.dll',	125,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'PIERLST'	,'CRMBOOKING',	'CRM.Booking.View.PierLstView',			'INSERT',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'PIERLST'	,'CRMBOOKING',	'CRM.Booking.View.PierLstView',			'RESET'	,	'A',	'CRM.Booking.dll',	125,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'PIERLST'	,'CRMBOOKING',	'CRM.Booking.View.PierLstView',			'SEARCH',	'A',	'CRM.Booking.dll',	125,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'PIERDTL'	,'PIERLST',	'CRM.Booking.View.PierDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'PIERDTL'	,'PIERLST',	'CRM.Booking.View.PierDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''



	