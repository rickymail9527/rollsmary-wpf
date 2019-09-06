-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'LOOKUPLST_SHIP_TICKETTYPE'   ,'CRMBOOKING',	'CRM.Booking.View.LookUpLstView',			'MENU'	,	'A',	'CRM.Booking.dll',	125,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_SHIP_TICKETTYPE'	,'CRMBOOKING',	'CRM.Booking.View.LookUpLstView',			'INSERT',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPLST_SHIP_TICKETTYPE'	,'CRMBOOKING',	'CRM.Booking.View.LookUpLstView',			'RESET'	,	'A',	'CRM.Booking.dll',	125,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'LOOKUPLST_SHIP_TICKETTYPE'	,'CRMBOOKING',	'CRM.Booking.View.LookUpLstView',			'SEARCH',	'A',	'CRM.Booking.dll',	125,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_SHIP_TICKETTYPE'	,'LOOKUPLST_SHIP_TICKETTYPE',	'CRM.Booking.View.LookUpDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'LOOKUPDTL_SHIP_TICKETTYPE'	,'LOOKUPLST_SHIP_TICKETTYPE',	'CRM.Booking.View.LookUpDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	125,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''

