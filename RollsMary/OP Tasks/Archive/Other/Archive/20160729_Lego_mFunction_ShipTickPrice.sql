-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'SHIPTICKPRICELST' ,'CRMBOOKING', 'CRM.Booking.View.ShipTickPriceLstView',			'MENU'	,	'A',	'CRM.Booking.dll',	129,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPTICKPRICELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipTickPriceLstView',			'INSERT',	'A',	'CRM.Booking.dll',	129,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPTICKPRICELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipTickPriceLstView',			'RESET'	,	'A',	'CRM.Booking.dll',	129,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'SHIPTICKPRICELST'	,'CRMBOOKING',	'CRM.Booking.View.ShipTickPriceLstView',			'SEARCH',	'A',	'CRM.Booking.dll',	129,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPTICKPRICEDTL'	,'SHIPTICKPRICELST',	'CRM.Booking.View.ShipTickPriceDtlView',	'DELETE',	'A',	'CRM.Booking.dll',	129,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHIPTICKPRICEDTL'	,'SHIPTICKPRICELST',	'CRM.Booking.View.ShipTickPriceDtlView',	'UPDATE',	'A',	'CRM.Booking.dll',	129,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''



	