-- Add Entry function Menu

	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'GIFTLST'	,'CRM',	'CRM.Master.View.GIFTLSTView',	'MENU'	,'A',	'CRM.Master.dll',	94,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTLST'	,'CRM',	'CRM.Master.View.GIFTLSTView',	'INSERT'	,'A',	'CRM.Master.dll',	94,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTLST'	,'CRM',	'CRM.Master.View.GIFTLSTView',	'RESET'	,'A',	'CRM.Master.dll',	94,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'GIFTLST'	,'CRM',	'CRM.Master.View.GIFTLSTView',	'SEARCH',	'A',	'CRM.Master.dll',	94,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTDTL'	,'GIFTLST',	'CRM.Master.View.GiftDtlView',	'DELETE'	,'A',	'CRM.Master.dll',	94,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTDTL'	,'GIFTLST',	'CRM.Master.View.GiftDtlView',	'UPDATE'	,'A',	'CRM.Master.dll',	94,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	
	--select * from mFunction where wFunctioncd in ('hotelDTL', 'GIFTLST')

	
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'GIFTSUBLST'	,'CRM',	'CRM.Master.View.GiftSubLstView',	'MENU'	,'A',	'CRM.Master.dll',	95,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTSUBLST'	,'CRM',	'CRM.Master.View.GiftSubLstView',	'INSERT'	,'A',	'CRM.Master.dll',	95,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTSUBLST'	,'CRM',	'CRM.Master.View.GiftSubLstView',	'RESET'	,'A',	'CRM.Master.dll',	95,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'GIFTSUBLST'	,'CRM',	'CRM.Master.View.GiftSubLstView',	'SEARCH',	'A',	'CRM.Master.dll',	95,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTSUBDTL'	,'GIFTSUBLST',	'CRM.Master.View.GiftSubDtlView',	'DELETE'	,'A',	'CRM.Master.dll',	95,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'GIFTSUBDTL'	,'GIFTSUBLST',	'CRM.Master.View.GiftSubDtlView',	'UPDATE'	,'A',	'CRM.Master.dll',	95,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''


	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'EXPENSELST'	,'CRM',	'CRM.Master.View.ExpenseLstView',	'MENU'	,'A',	'CRM.Master.dll',	96,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSELST'	,'CRM',	'CRM.Master.View.ExpenseLstView',	'INSERT'	,'A',	'CRM.Master.dll',	96,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSELST'	,'CRM',	'CRM.Master.View.ExpenseLstView',	'RESET'	,'A',	'CRM.Master.dll',	96,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'EXPENSELST'	,'CRM',	'CRM.Master.View.ExpenseLstView',	'SEARCH',	'A',	'CRM.Master.dll',	96,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSEDTL'	,'EXPENSELST',	'CRM.Master.View.ExpenseDtlView',	'DELETE'	,'A',	'CRM.Master.dll',	96,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSEDTL'	,'EXPENSELST',	'CRM.Master.View.ExpenseDtlView',	'UPDATE'	,'A',	'CRM.Master.dll',	96,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	
	-------------------------------------------------------------------------
	insert into mFunction (wFunctionCd, wParentCd,	wNamespace,	wActionType,	wStatus,	wDllName,	wSort,	wChkStaffCard,
  						wChkActionCode,	wChkAuthStaffCard,	wChkAuthActionCode,	wChkIVR,	wIsKeepLog,	wReqAgentLock,	wDesc)
	
	Select 'EXPENSESUBLST'	,'CRM',	'CRM.Master.View.ExpenseSubLstView',	'MENU'	,'A',	'CRM.Master.dll',	97,	'N',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSESUBLST'	,'CRM',	'CRM.Master.View.ExpenseSubLstView',	'INSERT'	,'A',	'CRM.Master.dll',	97,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSESUBLST'	,'CRM',	'CRM.Master.View.ExpenseSubLstView',	'RESET'	,'A',	'CRM.Master.dll',	97,	'N',	'N'	,'N',	'N'	,'N',	'N'	,'N'	,''
	union
	Select 'EXPENSESUBLST'	,'CRM',	'CRM.Master.View.ExpenseSubLstView',	'SEARCH',	'A',	'CRM.Master.dll',	97,	'N'	,'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSESUBDTL'	,'EXPENSESUBLST',	'CRM.Master.View.ExpenseSubDtlView',	'DELETE'	,'A',	'CRM.Master.dll',	97,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
	union
	Select 'EXPENSESUBDTL'	,'EXPENSESUBLST',	'CRM.Master.View.ExpenseSubDtlView',	'UPDATE'	,'A',	'CRM.Master.dll',	97,	'Y',	'N',	'N',	'N',	'N',	'N',	'N'	,''
