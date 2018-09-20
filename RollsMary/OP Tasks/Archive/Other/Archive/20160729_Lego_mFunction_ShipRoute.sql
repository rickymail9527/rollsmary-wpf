-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'SHIPROUTELST' ,'CRMBOOKING', 'CRM.Booking.View.ShipRouteLstView',			'MENU'	,	'A',	'CRM.Booking.dll',	128,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPROUTELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipRouteLstView',			'INSERT',	'A',	'CRM.Booking.dll',	128,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPROUTELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipRouteLstView',			'RESET'	,	'A',	'CRM.Booking.dll',	128,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'SHIPROUTELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipRouteLstView',			'SEARCH',	'A',	'CRM.Booking.dll',	128,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPROUTEDTL'	,'SHIPROUTELST',	'CRM.Booking.View.ShipRouteDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	128,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPROUTEDTL'	,'SHIPROUTELST',	'CRM.Booking.View.ShipRouteDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	128,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''



	