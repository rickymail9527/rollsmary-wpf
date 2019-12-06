--2016.04.26 之前的InitSQL Copy to zData/InitSQL2016_04_26
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改
--會計 - > 部門設定 DepartmentLst

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog], [wDesc])
	VALUES ('ROLLING_SYSRPT','REPORT','RollsMary.Report.View.ReportSummaryView','REPORTGRP','A','RollsMary.Report.dll','1','N','N','N','N','N','N',N'報表加多最外面一層（轉碼系統，會計系統，營運系統）')

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog], [wDesc])
	VALUES ('ACCOUNTING_SYSRPT','REPORT','RollsMary.Report.View.ReportSummaryView','REPORTGRP','A','RollsMary.Report.dll','2','N','N','N','N','N','N',N'報表加多最外面一層（轉碼系統，會計系統，營運系統）')

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog], [wDesc])
	VALUES ('OPERATE_SYSRPT','REPORT','RollsMary.Report.View.ReportSummaryView','REPORTGRP','A','RollsMary.Report.dll','3','N','N','N','N','N','N',N'報表加多最外面一層（轉碼系統，會計系統，營運系統）')


UPDATE [dbo].[mFunction] SET wParentCd = 'ROLLING_SYSRPT' WHERE wParentCd  ='REPORT' AND wActionType = 'REPORTGRP' AND wFunctionCd Not in('OPERATERPT')

UPDATE [dbo].[mFunction] SET wParentCd = 'OPERATE_SYSRPT' WHERE wParentCd  ='REPORT' AND wActionType = 'REPORTGRP' AND wFunctionCd  in('OPERATERPT')
/*
-- 2016-04-26 Updated to v2db
		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','MENU','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')

		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','INSERT','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')
	
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','SEARCH','A','RollsMary.Accounting.dll','5','Y','N','N','N','N','Y')
	
	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','RESET','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')
		
    INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','EDIT','A','RollsMary.Accounting.dll','5','N','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTLST','ACCOUNTING','RollsMary.Accounting.View.DepartmentLstView','DELETE','A','RollsMary.Accounting.dll','5','Y','N','N','N','N','N')
	
	-- DepartmentDtl
		INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTDTL','ACCOUNTING_DEPARTMENTLST','RollsMary.Accounting.View.DepartmentDtlView','DELETE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')

	INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ACCOUNTING_DEPARTMENTDTL','ACCOUNTING_DEPARTMENTLST','RollsMary.Accounting.View.DepartmentDtlView','UPDATE','A','RollsMary.Accounting.dll','1','Y','N','N','N','N','N')
	
-- end 2016-04-26 Updated to v2db
	*/
--股東個人交貨月報表	
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'ROPERATECAPITALTRANMRPT', N'OPERATERPT', N'RollsMary.Report.View.ReportSummaryView', N'EXPORT', N'A', N'RollsMary.Report.dll', 3, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'ROPERATECAPITALTRANMRPT', N'OPERATERPT', N'RollsMary.Report.View.ReportSummaryView', N'PRINT', N'A', N'RollsMary.Report.dll', 3, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'ROPERATECAPITALTRANMRPT', N'OPERATERPT', N'RollsMary.Report.View.ReportSummaryView', N'REPORT', N'A', N'RollsMary.Report.dll', 3, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--會計報表
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'ACCOUNTINGRPT', N'ACCOUNTING_SYSRPT', N'RollsMary.Report.View.ReportSummaryView', N'REPORTGRP', N'A', N'RollsMary.Report.dll', 38, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
--資產負債表
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'RBALANCESHEETSTANDARDREPORT', N'ACCOUNTINGRPT', N'RollsMary.Report.View.ReportSummaryView', N'EXPORT', N'A', N'RollsMary.Report.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'RBALANCESHEETSTANDARDREPORT', N'ACCOUNTINGRPT', N'RollsMary.Report.View.ReportSummaryView', N'REPORT', N'A', N'RollsMary.Report.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
--什支表 
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'RPROFITANDLOSSREPORT', N'ACCOUNTINGRPT', N'RollsMary.Report.View.ReportSummaryView', N'EXPORT', N'A', N'RollsMary.Report.dll', 2, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'RPROFITANDLOSSREPORT', N'ACCOUNTINGRPT', N'RollsMary.Report.View.ReportSummaryView', N'REPORT', N'A', N'RollsMary.Report.dll', 2, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
--消費明細報表
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'REXPTRANDTLRPT', N'AGEXWITHOUTROLSTRPT', N'RollsMary.Report.View.ReportSummaryView', N'EXPORT', N'A', N'RollsMary.Report.dll', 3, N'Y', N'N', N'N', N'N', N'N', N'Y', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'REXPTRANDTLRPT', N'AGEXWITHOUTROLSTRPT', N'RollsMary.Report.View.ReportSummaryView', N'REPORT', N'A', N'RollsMary.Report.dll', 3, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--營運-->營運管理DTL
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'OPERATETRANDTL', N'OPERATETRANLST', N'RollsMary.Operate.View.OperateTranDtlView', N'UPDATE', N'A', N'RollsMary.Operate.dll', 1, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--營運結算
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'OPERATESETTLE', N'OPERATETRANDTL', N'RollsMary.Operate.View.Popup.PopupOperateSettleView', N'UPDATE', N'A', N'RollsMary.Operate.dll', 1, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--營運管理佔成
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'POPUPBYOPERATEITEM', N'OPERATETRANDTL', N'RollsMary.Operate.View.Popup.PopupByOperateItemView', N'UPDATE', N'A', N'RollsMary.Operate.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--營運-->營運管理-->DTL-->詳情（PopupOperateCompShareLstView）
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'POPUPOPERATECOMPSHARELST', N'OPERATETRANDTL', N'RollsMary.Operate.View.Popup.PopupOperateCompShareLstView', N'EDIT', N'A', N'RollsMary.Operate.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--營運-->營運管理-->DTL-->路址
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'POPUPROUTELST', N'OPERATETRANDTL', N'RollsMary.Operate.View.Popup.PopupRouteLstView', N'CONFIRM', N'A', N'RollsMary.Operate.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)

--月結-->積分調整管理
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERLST', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferLstView', N'EDIT', N'A', N'RollsMary.Settlement.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', null)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERLST', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferLstView', N'INSERT', N'A', N'RollsMary.Settlement.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', null)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERLST', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferLstView', N'MENU', N'A', N'RollsMary.Settlement.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', null)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERLST', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferLstView', N'RESET', N'A', N'RollsMary.Settlement.dll', 1, N'N', N'N', N'N', N'N', N'N', N'N', N'N', null)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERLST', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferLstView', N'SEARCH', N'A', N'RollsMary.Settlement.dll', 1, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', null)

--月結-->積分調整管理-->積分調整DTL
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERDTL', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferDtlView', N'DELETE', N'A', N'RollsMary.Settlement.dll', 1, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', null)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) VALUES (N'BFTRANTRANSFERDTL', N'SETTLEMENT', N'RollsMary.Settlement.View.BFTranTransferDtlView', N'UPDATE', N'A', N'RollsMary.Settlement.dll', 1, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', null)

--營運-->營運場地管理
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'OPERATELOCATIONGRPLST', N'OPERATETRANLST', N'RollsMary.Operate.View.OperateTranDtlView', N'INSERT', N'A', N'RollsMary.Operate.dll', 2, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'OPERATELOCATIONGRPLST', N'OPERATETRANLST', N'RollsMary.Operate.View.OperateTranDtlView', N'SEARCH', N'A', N'RollsMary.Operate.dll', 2, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
VALUES (N'OPERATELOCATIONGRPLST', N'OPERATETRANLST', N'RollsMary.Operate.View.OperateTranDtlView', N'MENU', N'A', N'RollsMary.Operate.dll', 2, N'N', N'N', N'N', N'N', N'N', N'N', N'N', NULL)
