-- Add Entry function Menu
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'SHOPLST_RESTAURANT' ,'CRM',	'CRM.Master.View.ShopLstView',			'MENU'	,	'A',	'CRM.Master.dll',	102,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPLST_RESTAURANT'	,'CRM',	'CRM.Master.View.ShopLstView',			'INSERT',	'A',	'CRM.Master.dll',	102,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPLST_RESTAURANT'	,'CRM',	'CRM.Master.View.ShopLstView',			'RESET'	,	'A',	'CRM.Master.dll',	102,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'SHOPLST_RESTAURANT'	,'CRM',	'CRM.Master.View.ShopLstView',			'SEARCH',	'A',	'CRM.Master.dll',	102,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPDTL_RESTAURANT'	,'SHOPLST_RESTAURANT',	'CRM.Master.View.ShopDtlView',	'DELETE',	'A',	'CRM.Master.dll',	102,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPDTL_RESTAURANT'	,'SHOPLST_RESTAURANT',	'CRM.Master.View.ShopDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	102,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	-- SPA
	union
	Select 'SHOPLST_SPA' ,'CRM',	'CRM.Master.View.ShopLstView',			'MENU'	,	'A',	'CRM.Master.dll',	103,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPLST_SPA'	,'CRM',	'CRM.Master.View.ShopLstView',			'INSERT',	'A',	'CRM.Master.dll',	103,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPLST_SPA'	,'CRM',	'CRM.Master.View.ShopLstView',			'RESET'	,	'A',	'CRM.Master.dll',	103,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'SHOPLST_SPA'	,'CRM',	'CRM.Master.View.ShopLstView',			'SEARCH',	'A',	'CRM.Master.dll',	103,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPDTL_SPA'	,'SHOPLST_SPA',	'CRM.Master.View.ShopDtlView',	'DELETE',	'A',	'CRM.Master.dll',	103,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'SHOPDTL_SPA'	,'SHOPLST_SPA',	'CRM.Master.View.ShopDtlView',	'UPDATE',	'A',	'CRM.Master.dll',	103,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''



	--SELECT * FROM mfunction where wParentCd='CRM' order by wSort