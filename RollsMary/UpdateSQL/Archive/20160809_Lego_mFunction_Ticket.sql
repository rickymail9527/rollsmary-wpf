-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'TICKETLST' ,'CRMBOOKING', 'CRM.Booking.View.TicketLstView',		'MENU'	,	'A',	'CRM.Booking.dll',	130,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TICKETLST'	,'CRMBOOKING',	'CRM.Booking.View.TicketLstView',	'INSERT',	'A',	'CRM.Booking.dll',	130,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TICKETLST'	,'CRMBOOKING',	'CRM.Booking.View.TicketLstView',	'RESET'	,	'A',	'CRM.Booking.dll',	130,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'TICKETLST'	,'CRMBOOKING',	'CRM.Booking.View.TicketLstView',	'SEARCH',	'A',	'CRM.Booking.dll',	130,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TICKETLST'	,'CRMBOOKING',	'CRM.Booking.View.TicketLstView',	'DELETE',	'A',	'CRM.Booking.dll',	130,	'Y'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TICKETDTL'	,'TICKETLST',	'CRM.Booking.View.TicketDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	130,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'TICKETDTL'	,'TICKETLST',	'CRM.Booking.View.TicketDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	130,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''




	