-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'TRAVELAGENCYLST' ,'CRMBOOKING', 'CRM.Booking.View.TravelAgencyLstView',		'MENU'	,	'A',	'CRM.Booking.dll',	135,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TRAVELAGENCYLST'	,'CRMBOOKING',	'CRM.Booking.View.TravelAgencyLstView',	'INSERT',	'A',	'CRM.Booking.dll',	135,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TRAVELAGENCYLST'	,'CRMBOOKING',	'CRM.Booking.View.TravelAgencyLstView',	'RESET'	,	'A',	'CRM.Booking.dll',	135,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'TRAVELAGENCYLST'	,'CRMBOOKING',	'CRM.Booking.View.TravelAgencyLstView',	'SEARCH',	'A',	'CRM.Booking.dll',	135,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TRAVELAGENCYDTL'	,'TRAVELAGENCYLST',	'CRM.Booking.View.TravelAgencyDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	135,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TRAVELAGENCYDTL'	,'TRAVELAGENCYLST',	'CRM.Booking.View.TravelAgencyDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	135,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''




	