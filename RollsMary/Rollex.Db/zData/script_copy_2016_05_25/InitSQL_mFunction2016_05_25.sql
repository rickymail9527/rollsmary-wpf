--2015.11.25 之前的InitSQL Copy to zData/InitSQL2015_11_25
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_mParam_v2db_2015_11_25.sql

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('SMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView','SMS_MANUAL','A','RollsMary.Enquiry.dll','1','Y','N','N','N','N','N')


	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BPLAYSMSENQUIRY','BPLAY_ROOT','RollsMary.Enquiry.View.SMSEnquiryView','SMS_MANUAL','A','RollsMary.Enquiry.dll','1','Y','N','N','N','N','N')


	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FOREIGNSMSENQUIRY','FOREIGN','RollsMary.Enquiry.View.SMSEnquiryView','SMS_MANUAL','A','RollsMary.Enquiry.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('OPERATESMSENQUIRY','OPERATE','RollsMary.Enquiry.View.SMSEnquiryView','SMS_MANUAL','A','RollsMary.Enquiry.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChBALANCESHEETkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('TELBSMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView','SMS_MANUAL','A','RollsMary.Enquiry.dll','1','Y','N','N','N','N','N')

	--信貸批額 -->信貸額況列表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTSUMMARYCREDITINFORPT','CREDITTRANRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTSUMMARYCREDITINFORPT','CREDITTRANRPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll','1','N','N','N','N','N','N')

	--系統-->系統管理
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('SYSTABLELST','SYSTEM','RollsMary.Master.View.SysTableLstView','MENU','A','RollsMary.Master.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('SYSTABLELST','SYSTEM','RollsMary.Master.View.SysTableLstView','RESET','A','RollsMary.Master.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('SYSTABLELST','SYSTEM','RollsMary.Master.View.SysTableLstView','SEARCH','A','RollsMary.Master.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('SYSTABLELST','SYSTEM','RollsMary.Master.View.SysTableLstView','EDIT','A','RollsMary.Master.dll','1','N','N','N','N','N','N')

	--報表-->存碼報表-->存碼細數表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHIPSTORE1RPT','DEPOSITCONDRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','1','Y','N','N','N','N','N')



	--報表-->會員查詢 @2016-01-19 12:13:54 
	
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTRPT','REPORT','RollsMary.Report.View.ReportSummaryView','REPORTGRP','A','RollsMary.Report.dll','27','N','N','N','N','N','N')
		
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RACCTYPEUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RACCTYPEUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','1','Y','N','N','N','N','N')



	--場面-->場面確認
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('OPERATINGAPPROVAL','PLACE','RollsMary.Place.View.OperatingApprovalView','APPROVEDATA','A','RollsMary.Place.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('OPERATINGAPPROVAL','PLACE','RollsMary.Place.View.OperatingApprovalView','REJECT','A','RollsMary.Place.dll','1','Y','N','N','N','N','N')


	--報表-->戶口資料表-->戶口身份級別報表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTLEVELINFORPT','AGENTINFORPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','1','Y','N','N','N','N','Y')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTLEVELINFORPT','AGENTINFORPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll','1','Y','N','N','N','N','N')

	----報表-->戶口資料表-->可負數戶口報表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTNAGSTORERPT','AGENTINFORPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','3','Y','N','N','N','N','Y')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('RAGENTNAGSTORERPT','AGENTINFORPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll','3','Y','N','N','N','N','N')

	--會計
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING','ROOT','','MENU','A','RollsMary.Accounting.dll','26','N','N','N','N','N','N')

	--會計-->帳項資料圖
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHARTOFACC','ACCOUNTING','RollsMary.Accounting.View.ChartOfAccView','MENU','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHARTOFACC','ACCOUNTING','RollsMary.Accounting.View.ChartOfAccView','EDIT','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHARTOFACC','ACCOUNTING','RollsMary.Accounting.View.ChartOfAccView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHARTOFACC','ACCOUNTING','RollsMary.Accounting.View.ChartOfAccView','DELETE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHARTOFACCDTL','CHARTOFACC','RollsMary.Accounting.View.ChartOfAccDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	--會計 -->票單管理
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','MENU','A','RollsMary.Accounting.dll','10','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','SEARCH','A','RollsMary.Accounting.dll','10','Y','N','N','N','N','Y')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','EDIT','A','RollsMary.Accounting.dll','10','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','INSERT','A','RollsMary.Accounting.dll','10','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','IMPORT','A','RollsMary.Accounting.dll','10','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOULST','ACCOUNTING','RollsMary.Accounting.View.VouLstView','RESET','A','RollsMary.Accounting.dll','10','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','INSERT','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','DELETE','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','DELETEVOU','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','REVIEW','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','RESET','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTL','ACCOUNTING','RollsMary.Accounting.View.VouDtlView','CONFIRM','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACTIONVOUDTL','ACCOUNTING','RollsMary.Accounting.View.Popup.ActionVouDtlView','UPDATE','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')


	--會計 - > 部門設定 DepartmentLst
		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','MENU','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')

		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','INSERT','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')
	
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','SEARCH','A','RollsMary.Accounting.dll','5','Y','N','N','N','N','Y')
	
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','RESET','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')
		
    INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','EDIT','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','DELETE','A','RollsMary.Accounting.dll','5','Y','N','N','N','N','N')
	
	-- DepartmentDtl
		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTDTL','DEPARTMENTLST','RollsMary.Accounting.View.DepartmentDtlView','DELETE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('DEPARTMENTDTL','DEPARTMENTLST','RollsMary.Accounting.View.DepartmentDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	--會計-->匯率管理
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATELST','ACCOUNTING','RollsMary.Accounting.View.FxRateLstView','MENU','A','RollsMary.Accounting.dll','35','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATELST','ACCOUNTING','RollsMary.Accounting.View.FxRateLstView','INSERT','A','RollsMary.Accounting.dll','35','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATELST','ACCOUNTING','RollsMary.Accounting.View.FxRateLstView','EDIT','A','RollsMary.Accounting.dll','35','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATELST','ACCOUNTING','RollsMary.Accounting.View.FxRateLstView','SEARCH','A','RollsMary.Accounting.dll','35','Y','N','N','N','N','Y')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATELST','ACCOUNTING','RollsMary.Accounting.View.FxRateLstView','RESET','A','RollsMary.Accounting.dll','35','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATEDTL','FXRATELST','RollsMary.Accounting.View.FxRateDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FXRATEDTL','FXRATELST','RollsMary.Accounting.View.FxRateDtlView','DELETE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	--會計-->票單查詢
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTLLSTENQUIRY','ACCOUNTING','RollsMary.Accounting.View.VouDtlLstEnquiryView','MENU','A','RollsMary.Accounting.dll','40','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTLLSTENQUIRY','ACCOUNTING','RollsMary.Accounting.View.VouDtlLstEnquiryView','EXPORT','A','RollsMary.Accounting.dll','40','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTLLSTENQUIRY','ACCOUNTING','RollsMary.Accounting.View.VouDtlLstEnquiryView','RESET','A','RollsMary.Accounting.dll','40','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('VOUDTLLSTENQUIRY','ACCOUNTING','RollsMary.Accounting.View.VouDtlLstEnquiryView','SEARCH','A','RollsMary.Accounting.dll','40','Y','N','N','N','N','Y')

	--會計-->公司比例設定
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('COMPEXPSHARELST','ACCOUNTING','RollsMary.Accounting.View.CompExpShareLstView','MENU','A','RollsMary.Accounting.dll','30','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('COMPEXPSHARELST','ACCOUNTING','RollsMary.Accounting.View.CompExpShareLstView','INSERT','A','RollsMary.Accounting.dll','30','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('COMPEXPSHARELST','ACCOUNTING','RollsMary.Accounting.View.CompExpShareLstView','DELETE','A','RollsMary.Accounting.dll','30','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('COMPEXPSHARELST','ACCOUNTING','RollsMary.Accounting.View.CompExpShareLstView','EDIT','A','RollsMary.Accounting.dll','30','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('COMPEXPSHAREDTL','COMPEXPSHARELST','RollsMary.Accounting.View.CompExpShareDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	--會計-->什支表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSS','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossView','MENU','A','RollsMary.Accounting.dll','20','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSS','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossView','EXPORT','A','RollsMary.Accounting.dll','20','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSS','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossView','RESET','A','RollsMary.Accounting.dll','20','N','N','N','N','N','N')

	--會計-->資產負債表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BALANCESHEET','ACCOUNTING','RollsMary.Accounting.View.BalanceSheetView','MENU','A','RollsMary.Accounting.dll','15','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BALANCESHEET','ACCOUNTING','RollsMary.Accounting.View.BalanceSheetView','RESET','A','RollsMary.Accounting.dll','15','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BALANCESHEET','ACCOUNTING','RollsMary.Accounting.View.BalanceSheetView','EXPORT','A','RollsMary.Accounting.dll','15','Y','N','N','N','N','N')

	--會計-->損益表
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSSSTANDARD','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossStandardView','MENU','A','RollsMary.Accounting.dll','25','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSSSTANDARD','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossStandardView','EXPORT','A','RollsMary.Accounting.dll','25','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFITANDLOSSSTANDARD','ACCOUNTING','RollsMary.Accounting.View.ProfitAndLossStandardView','RESET','A','RollsMary.Accounting.dll','25','N','N','N','N','N','N')

	--查數易-->集團概況匯出  wParentCd放 系統裡面 設置權限去 系統-->詳情
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('POPUPLIST','SYSTEM','RollsMary.Base.View.Popup.PopupListView','EXPORT','A','RollsMary.Accounting.dll','1','N','N','N','N','N','N')







