--- mFunction MENU setup
IF NOT EXISTS(SELECT 1 FROM [dbo].[mFunction] WHERE wActionType = 'MENU')
BEGIN
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENT', 'ROOT', 'RollsMary.Agent', 'MENU', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENT_SUMMARY', 'AGENT', 'RollsMary.Agent.View.AgentSummaryView', 'MENU', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('COMPANYLST', 'SYSTEM', 'RollsMary.Master.View.CompanyLstView', 'MENU', 'A', 'RollsMary.Master.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CREDITCONTROLLST', 'SYSTEM', 'RollsMary.CreditControl.View.CreditControlLstView', 'MENU', 'A', 'RollsMary.CreditControl.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('EXPENSE', 'ROOT', 'RollsMary.Expense', 'MENU', 'A', 'RollsMary.Expense.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('MARKER', 'ROOT', 'RollsMary.Marker', 'MENU', 'A', 'RollsMary.Marker.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'MARKER_LST', 'MARKER', 'RollsMary.Marker', 'MENU', 'A', 'RollsMary.Marker.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'OPERATE', 'ROOT', 'RollsMary.Operate', 'MENU', 'A', 'RollsMary.Operate.dll', 7, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'REPORT', 'ROOT', 'RollsMary.Report.View.ReportSummaryView', 'MENU', 'A', 'RollsMary.Report.dll', 8, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'ROLLING', 'ROOT', 'RollsMary.Rolling', 'MENU', 'A', 'RollsMary.Rolling.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'SETTLEMENT', 'ROOT', 'RollsMary.Settlement', 'MENU', 'A', 'RollsMary.Settlement.dll', 6, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'SYSTEM', 'ROOT', 'RollsMary.System', 'MENU', 'A', 'RollsMary.Master.dll', 5, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'USRLST', 'SYSTEM', 'RollsMary.Master.View.UsrLstView', 'MENU', 'A', 'RollsMary.Master.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'MENU', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'SEARCH', 'A', 'RollsMary.Settlement.dll', 2, 'Y', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'INSERT', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
END
GO
--- mFunction MENU setup END

--- mFunction REPORT setup Start
IF NOT EXISTS(SELECT 1 FROM [dbo].[mFunction] WHERE wActionType = 'REPORT')
BEGIN
	/****************  menu 進入報表的設定 - start *************************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REPORTSUMMARY', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REPORTSUMMARY', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'RESET', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REPORTSUMMARY', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	/****************  menu 進入報表的設定 - end *************************/

	/*
	--月結出量總表 
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('SALARYSETTLELSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		--SALARYSETTLELSTRPT instead of SALARYSETTLEMENTLSTRPT
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSALARYSETTLELSTRPT', 'SALARYSETTLELSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		----RSALARYSETTLELSTRPT instead of SALARYSETTLEMENTLSTRPT

	--月結前調整報表
		INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('MTEADJREPFORACRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
		--SALARYSETTLELSTRPT instead of MONTHENDADJUSTREPORT
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMTEADJREPFORACRPT', 'MTEADJREPFORACRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		----RMTEADJREPFORACRPT instead of  RMTHENDADJUSTREPORTFORACCOUNTRPT
	
	--月結派息總報表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('INTERESTRATELSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');

	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RINTERESTRATERPT', 'INTERESTRATELSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	*/

	/****************************  借貸現況表 - start *************************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('MARKERRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');	

	--借貸提存表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERTRANRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll',2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERLSTRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');   	
		--借貸還款列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERLSTTRANRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
		--借貸歸還類別列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKRETTYLSTRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 5, 'N', 'N', 'N', 'N', 'N', 'N');
	-- print, export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERTRANRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERLSTRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKERLSTTRANRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RMARKRETTYLSTRPT', 'MARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 5, 'N', 'N', 'N', 'N', 'N', 'N');
	-- print, export setting end
	/*************************** 借貸現況表 - end *************************/

	/***************************營運借貸報表 -begin************************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('SPECIALMARKERRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 5 , 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECIALMARKERRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--借贷提存表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECMARKTRANRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	--借貸現況列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECMARKLSTRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECIALMARKERRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECIALMARKERRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECMARKTRANRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSPECMARKLSTRPT', 'SPECIALMARKERRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***************************營運借貸報表 -end************************/

	/***************************海外借貸報表 -start**********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('FORSPECMARKRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 6 , 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECIALMARKERRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		--借貸提存表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECMARKTRANRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
		--借貸現況列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECMARKLSTRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECIALMARKERRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECIALMARKERRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECMARKTRANRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFORSPECMARKLSTRPT', 'FORSPECMARKRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export,end
	/***********************海外借貸報表 -end**********************/

	/***********************M息現況列表 -begin*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('IOUPENALTYSTARPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 7 , 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RIOUPENALTYSTARPT', 'IOUPENALTYSTARPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RIOUPENALTYSTARPT', 'IOUPENALTYSTARPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************M息現況列表 -end*********************/

	/***********************M息歸還報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('IOUPENASETTLERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 8 , 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RIOUPENASETTLERPT', 'IOUPENASETTLERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RIOUPENASETTLERPT', 'IOUPENASETTLERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************M息歸還報表 -end*********************/

	/***********************欠前消費列表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('EXPENSEBFRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 9 , 'N', 'N', 'N', 'N', 'N', 'N');
		--欠前消費列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REXPENSEBFRPT', 'EXPENSEBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		--下線欠前消費列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REXPENSEBFSUMRPT', 'EXPENSEBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REXPENSEBFRPT', 'EXPENSEBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REXPENSEBFSUMRPT', 'EXPENSEBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************欠前消費列表 -end*********************/

	/***********************食津累數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('FOODDRINKBFRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 10 , 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOODDRINKBFRPT', 'FOODDRINKBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOODDRINKBFRPT', 'FOODDRINKBFRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************食津累數報表 -end*********************/

	/***********************轉碼報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROLLINGRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 11, 'N', 'N', 'N', 'N', 'N', 'N');	
		--轉碼總報表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROLLING1RPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');	
		--轉碼細數表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROLLING2RPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');	
		--轉碼細數列表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROLLINGLISTDTLRPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
		--轉碼日報表	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROLLINGDAILYRPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROLLING1RPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROLLING2RPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROLLINGLISTDTLRPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROLLINGDAILYRPT', 'ROLLINGRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',4, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************轉碼報表 -end*********************/

	/***********************VIP轉賬報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('TOPVIPROLLTREERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 12, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RTOPVIPROLLTREERPT', 'TOPVIPROLLTREERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RTOPVIPROLLTREERPT', 'TOPVIPROLLTREERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************VIP轉賬報表 -end*********************/

	/***********************VIP進出時間報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('VIPINOUTTIMERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 13, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RVIPINOUTTIMERPT', 'VIPINOUTTIMERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RVIPINOUTTIMERPT', 'VIPINOUTTIMERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************VIP進出時間報表 -end*********************/

	/***********************上下數月結總表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGWLYEARMTHRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 14, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGWLYEARMTHRPT', 'AGWLYEARMTHRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGWLYEARMTHRPT', 'AGWLYEARMTHRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************上下數月結總表 -end*********************/

	/***********************上下數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CUSTWINLOSSRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 15, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCUSTWINLOSSRPT', 'CUSTWINLOSSRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCUSTWINLOSSRPT', 'CUSTWINLOSSRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************上下數報表 -end*********************/

	/***********************存碼報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('DEPOSITCONDRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 16, 'N', 'N', 'N', 'N', 'N', 'N');
		--存碼現況總數表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CHIPSTORE2RPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
		--存碼細數表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CHIPSTORE1RPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
		--存碼出入數表
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCHIPTRANRPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');
		--已派月息報表	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RRPTMTHINTERESTRPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CHIPSTORE2RPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CHIPSTORE1RPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCHIPTRANRPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 3, 'N', 'N', 'N', 'N', 'N', 'N');	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RRPTMTHINTERESTRPT', 'DEPOSITCONDRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 4, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************存碼報表 -end*********************/

	/***********************消費(沒有轉碼)戶口列表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGEXWITHOUTROLSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 17, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGEXWITHOUTROLLSTRPT', 'AGEXWITHOUTROLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGEXWITHOUTROLLSTRPT', 'AGEXWITHOUTROLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************消費(沒有轉碼)戶口列表 -end*********************/

	/***********************貴賓房使用率報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('VIPUSAGERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 18, 'N', 'N', 'N', 'N', 'N', 'N');	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RVIPUSAGERPT', 'VIPUSAGERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RVIPUSAGERPT', 'VIPUSAGERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************貴賓房使用率報表 -end*********************/

	/***********************信用監控列表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CREDITCONTROLRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 19, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCREDITCONTROLRPT', 'CREDITCONTROLRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCREDITCONTROLRPT', 'CREDITCONTROLRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************信用監控列表 -end*********************/

	/***********************戶口層級樹列表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENTLEVELLSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 20, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTLEVELLSTRPT', 'AGENTLEVELLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTLEVELLSTRPT', 'AGENTLEVELLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************戶口層級樹列表 -end*********************/

	/***********************J11及J12博彩佣金報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('GAMINGCOMMISSIONRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 21, 'N', 'N', 'N', 'N', 'N', 'N');	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RGAMINGCOMMISRPT', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RGAMINGCOMMISRPT', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************J11及J12博彩佣金報表 -end*********************/

	/***********************戶口留檯時間報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CUSTSTAYINFORPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 22, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCUSTSTAYINFORPT', 'CUSTSTAYINFORPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCUSTSTAYINFORPT', 'CUSTSTAYINFORPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************戶口留檯時間報表 -end*********************/

	/***********************戶口資料表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENTINFORPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 23, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTINFORPT', 'AGENTINFORPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTINFORPT', 'AGENTINFORPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************戶口資料表 -end*********************/

	/***********************戶口SMS類型資料表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('SMSTYPERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 24, 'N', 'N', 'N', 'N', 'N', 'N');	
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSMSTYPERPT', 'SMSTYPERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSMSTYPERPT', 'SMSTYPERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************戶口SMS類型資料表 -end*********************/

	/***********************賬房銀頭報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('COUNTERBALAUDITRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 25, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCOUNTERBALAUDITRPT', 'COUNTERBALAUDITRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCOUNTERBALAUDITRPT', 'COUNTERBALAUDITRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************賬房銀頭報表 -end*********************/

	/***********************用戶監察表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('USERENQUIRYLOGLSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 26, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'USERENQUIRYLOGLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'USERENQUIRYLOGLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************用戶監察表 -end*********************/

	/***********************借貸批額報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CREDITTRANRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 27, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RPTCREDITTRANRPT', 'CREDITTRANRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RPTCREDITTRANRPT', 'CREDITTRANRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************借貸批額報表 -end*********************/

	/***********************客人特徵及部門備註統計表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('SUGTRANSTATRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 28, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSUGTRANSTATRPT', 'SUGTRANSTATRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSUGTRANSTATRPT', 'SUGTRANSTATRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************客人特徵及部門備註統計表 -end*********************/
	
	/***********************巨額報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROVERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 29, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROVETRANRPT', 'ROVERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RROVETRANRPT', 'ROVERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************巨額報表 -end*********************/

	/***********************私營報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('OPERATEEXTERNALRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 30, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATEEXTERNALRPT', 'OPERATEEXTERNALRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATEEXTERNALRPT', 'OPERATEEXTERNALRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************私營報表 -end*********************/

	/***********************即出報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('SETTLEINSTANTLSTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 31, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSETTTRANINSLSTRPT', 'SETTLEINSTANTLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RSETTTRANINSLSTRPT', 'SETTLEINSTANTLSTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************即出報表 -end*********************/

	/***********************市場部報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('CRMAGENTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 32, 'N', 'N', 'N', 'N', 'N', 'N');
		--輸贏排名(RRANKTWINLOSSRPT instead of rAgentWinLossTop20RPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RRANKTWINLOSSRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 5, 'N', 'N', 'N', 'N', 'N', 'N');
		--有額超過1個月無用名單(RDISPLAYOV1MRPT instead of rSubstandardAgentCreditOver1MRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RDISPLAYOV1MRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 10, 'N', 'N', 'N', 'N', 'N', 'N');
		--批額1千不達標(RAGCREOV1KROLUNRPT instead of rAgentCreditOver100KRollUnder1MRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGCREOV1KROLUNRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 15, 'N', 'N', 'N', 'N', 'N', 'N');
		--業務進步約見名單(RAGBOOKINGPRORPT instead of rAgentBookingProgressiveRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGBOOKINGPRORPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll',20, 'N', 'N', 'N', 'N', 'N', 'N');
		--停M名單(RNOMARKERLSTRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RNOMARKERLSTRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 25, 'N', 'N', 'N', 'N', 'N', 'N');
		--批M首月轉碼(RLA30DFIRMARKRACCRPT instead of rLatest30DaysFirstMarkerAccountRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RLA30DFIRMARKRACCRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 30, 'N', 'N', 'N', 'N', 'N', 'N');
		--已批額玩家戶口及轉碼(RCREDANDROLLSTRPT instead of rCreditAndRollingListRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCREDANDROLLSTRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 35, 'N', 'N', 'N', 'N', 'N', 'N');
		--ZZS/OT/OF/OK分析(RFOLZZSACCRPT instead of rFollowZZSAccountRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOLZZSACCRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 40, 'N', 'N', 'N', 'N', 'N', 'N');
		--批碼金額及戶口(RAGECREDAMOURPT instead of rAgentCreditAmountRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGECREDAMOURPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll',45, 'N', 'N', 'N', 'N', 'N', 'N');
		--新批玩家戶口及轉碼(RNEWAGECREDROLRPT instead of rNewAgentCreditRollingRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RNEWAGECREDROLRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 50, 'N', 'N', 'N', 'N', 'N', 'N');
		--每月存款大於過期Marker(RAGECHIBOMTHMARRPT instead of rAgentChipBookMoreThanMarkerRPT)
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGECHIBOMTHMARRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 55, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RRANKTWINLOSSRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 5, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RDISPLAYOV1MRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 10, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGCREOV1KROLUNRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 15, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGBOOKINGPRORPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',20, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RNOMARKERLSTRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 25, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RLA30DFIRMARKRACCRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 30, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RCREDANDROLLSTRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 35, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOLZZSACCRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 40, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGECREDAMOURPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll',45, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RNEWAGECREDROLRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 50, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGECHIBOMTHMARRPT', 'CRMAGENTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 55, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************市場部報表 -end*********************/

	/***********************戶口開場查詢資料報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENTFIRSTCHECKINRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 33, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGFIRCHECKININRPT', 'AGENTFIRSTCHECKINRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGFIRCHECKININRPT', 'AGENTFIRSTCHECKINRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************戶口開場查詢資料報表 -end*********************/

	/***********************遙距指令報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REMOTEOPERATIONRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 34, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RREMOTEOPERATIONRPT', 'REMOTEOPERATIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RREMOTEOPERATIONRPT', 'REMOTEOPERATIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************遙距指令報表 -end*********************/

	/***********************匯款管理 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('REMITTANCERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 35, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RREMITTANCERPT', 'REMITTANCERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RREMITTANCERPT', 'REMITTANCERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************匯款管理 -end*********************/

	/***********************二次授權報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('AGENTLOCKRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 36, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTLOCKRPT', 'AGENTLOCKRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RAGENTLOCKRPT', 'AGENTLOCKRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************二次授權報表 -end*********************/

	/***********************送禮報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('BONUSGIFTRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 37, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RBONUSGIFTRPT', 'BONUSGIFTRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RBONUSGIFTRPT', 'BONUSGIFTRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting end
	/***********************送禮報表 -end*********************/

	/***********************營運客人上/下數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('OPERATERPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 37, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECUSTWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECUSTWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECUSTWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	/***********************營運客人上/下數報表 -end*********************/

	/***********************營運公司上/下數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECOMPWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECOMPWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('ROPERATECOMPWLRPT', 'OPERATERPT', 'RollsMary.Report.View.ReportSummaryView', 'PRINT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	/***********************營運公司上/下數報表 -end*********************/

	/***********************海外客人上/下數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('FOREIGNRPT', 'REPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORTGRP', 'A', 'RollsMary.Report.dll', 37, 'N', 'N', 'N', 'N', 'N', 'N');
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'FOREIGNRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'FOREIGNRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	/***********************海外客人上/下數報表 -end*********************/

	/***********************海外公司上/下數報表 -start*********************/
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOREIGNCOMPWLRPT', 'FOREIGNRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');
	--print,export setting start
	INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
		VALUES ('RFOREIGNCOMPWLRPT', 'FOREIGNRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');
	/***********************海外公司上/下數報表 -end*********************/
END
GO
--- mFunction REPORT setup End

--- mParam --- Report setup Start
IF NOT EXISTS(SELECT 1 FROM [dbo].[mParam] WHERE wActionType = 'REPORT')
BEGIN
	/*
	--月結出總量表(RSALARYSETTLELSTRPT,兩個StackPanel(全部內容)沒加)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSALARYSETTLELSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_DISTIC','', NULL, NULL, NULL, N'地區',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RSALARYSETTLELSTRPT', 'pAgentCodeIn={0}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSALARYSETTLELSTRPT', 'pYearMth={0}', 'global_txtYearMth', 'TEXTBOX', '', NULL, NULL, NULL, N'週期',1)

	--月結出前調整報表(RMTEADJREPFORACRPT,一個StackPanel沒加)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMTEADJREPFORACRPT', 'pYearMth={0}', 'global_txtYearMth', 'TEXTBOX', '', NULL, NULL, NULL, N'週期',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMTEADJREPFORACRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_DISTIC','', NULL, NULL, NULL, N'地區',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMTEADJREPFORACRPT', 'pDisplayTryRun={0}', 'global_txtPreInfo', 'CHECKBOX', '', NULL , NULL, NULL, N'顯示預示資料',1)
	
	--月結派息總報表(RINTERESTRATERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RINTERESTRATERPT', 'pAgentCodeIn={0}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RINTERESTRATERPT', 'pConfirmInterRate={0}', 'global_txtTtlExpireOutstanding', 'CHECKBOX', '', NULL , NULL, NULL, N'確認此月份派息', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RINTERESTRATERPT', 'pGenerateData={0}', 'global_txtGenerateData', 'CHECKBOX', '', NULL , NULL, NULL, N'生成數據(預示用)', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RINTERESTRATERPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
	
	*/

	--借貸現況表
		--借貸現況表(RMARKERRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RMARKERRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, '^[A-Za-z]+$', N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERRPT', 'pShowLevel={0}&pShowSubLevel={1}&pAgentSubLevelCName={2}', 'global_txtLevel', 'UC_LVLSET', '', NULL, NULL, NULL, N'層')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERRPT', 'pSettleDate={0}', 'txtCutOffDate', 'DATEPICKER', '', NULL, NULL, NULL, N'截數日期')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RMARKERRPT', 'pSearchType={0}', 'txtSearchType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.MarkerSearchTypeLst', NULL, N'搜尋類型', 'N', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERRPT', 'pOverDueDays={0}', 'wOverdueDay', 'TEXTBOX', '', NULL, NULL, NULL, N'過期日數', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RMARKERRPT', 'pType={0}', 'wIOUType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CashTypeLst', NULL, N'借貸類', 'Y', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERRPT', 'pShowOverDueOnly={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RpRadioLst', NULL, N'過期M,全部', 1)
		--借貸提存表(RMARKERTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RMARKERTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMARKERTRANRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一/下線',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERTRANRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERTRANRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERTRANRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RMARKERTRANRPT', 'pIOUType={0}', 'txtSearchType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.MarkerTranSearchTypeLst', NULL, N'搜尋類型', 'Y', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RMARKERTRANRPT', 'pType={0}', 'wIOUType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CashTypeLst', NULL, N'借貸類', 'Y', 2)
		--借貸現況列表(RMARKERLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RMARKERLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMARKERLSTRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERLSTRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERLSTRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERLSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERLSTRPT', 'pSettleDate={0}', 'txtExpireDate', 'DATEPICKER', '', NULL, NULL, NULL, N'到期日')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERLSTRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERLSTRPT', 'pShowOverDueOnly={0}', 'global_txtTypeCode', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RpRadioLst', NULL, N'過期M,全部', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption], [wSort]) 
		VALUES ('RMARKERLSTRPT', 'pType={0}', 'wIOUType', 'COMBOBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CashTypeLst', NULL, N'借貸類', 'Y', 1)
		--借貸還款列表(RMARKERLSTTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RMARKERLSTTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMARKERLSTTRANRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERLSTTRANRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKERLSTTRANRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKERLSTTRANRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 1 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[whasAllOption], [wSort]) 
		VALUES ('RMARKERLSTTRANRPT','pType={0}', 'wIOUType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CashTypeLst', NULL, N'借貸類','Y', 1)
		--借貸歸還類別報表(RMARKRETTYLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RMARKRETTYLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMARKRETTYLSTRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKRETTYLSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RMARKRETTYLSTRPT', 'pUseCurDateTimeFilter={0}', 'txtUseCurDateTimeFilter' , 'CHECKBOX', '', NULL, NULL, NULL, N'用於輸入借貸日期作篩選' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption],[wSort]) 
		VALUES ('RMARKRETTYLSTRPT', 'pReturnType={0}', 'global_txtSearchType' , 'COMBOBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RMarkRetTypeLst',  NULL, N'搜尋類型' ,'Y',1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RMARKRETTYLSTRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 1 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption], [wSort]) 
		VALUES ('RMARKRETTYLSTRPT','pType={0}', 'wIOUType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CashTypeLst', NULL, N'借貸類','Y',2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RMARKRETTYLSTRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')

	--營運借貸報表
		--借貸現況表(RSPECIALMARKERRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RSPECIALMARKERRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECIALMARKERRPT', 'pShowLevel={0}&pShowSubLevel={1}&pAgentSubLevelCName={2}', 'global_txtLevel', 'UC_LVLSET', '', NULL, NULL, NULL, N'層')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECIALMARKERRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pSettleDate={0}', 'txtCutOffDate', 'DATEPICKER', '', NULL, NULL, NULL, N'截數日期',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pOperateRefNo={0}', 'txtOperateRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'營運編碼', 3 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECIALMARKERRPT', 'pFDate={0}&pTDate={1}', 'txtFromDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'結算日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pSearchType={0}', 'global_txtSearchType' , 'COMBOBOX', '','APP','RollsMary.Report.Helpers.RptOptionLst.MarkerSearchTypeLst', NULL, N'搜尋類型' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pOverDueDays={0}', 'wOverdueDay' , 'TEXTBOX', '', NULL, NULL, NULL, N'過期日數' , 4 )	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption], [wSort]) 
		VALUES ('RSPECIALMARKERRPT', 'pShowSpecial={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.SpecialMarkSearchTypeLst', NULL, N'過期M,顯示未結算,全部','Y', 1)
		--借貸提存表(RSPECMARKTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RSPECMARKTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECMARKTRANRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)		
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECMARKTRANRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECMARKTRANRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECMARKTRANRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption],[wSort]) 
		VALUES ('RSPECMARKTRANRPT', 'pIOUType={0}', 'global_txtSearchType' ,'COMBOBOX' ,'','APP', 'RollsMary.Report.Helpers.RptOptionLst.SpMarkerTranSearchTypeLst', NULL, N'搜尋類型','Y' ,1)	
		--借貸現況列表(RSPECMARKLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RSPECMARKLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSPECMARKLSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pSettleDate={0}', 'txtExpireDate', 'DATEPICKER', '', NULL, NULL, NULL, N'到期日',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RSPECMARKLSTRPT', 'pShowOverDueOnly={0}', 'global_txtTypeCode', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RpRadioLst', NULL, N'過期M,全部', 1)

	--海外借貸報表
		--借貸現況表(RFORSPECIALMARKERRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pShowLevel={0}&pShowSubLevel={1}&pAgentSubLevelCName={2}', 'global_txtLevel', 'UC_LVLSET', '', NULL, NULL, NULL, N'層')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pSettleDate={0}', 'txtCutOffDate', 'DATEPICKER', '', NULL, NULL, NULL, N'截數日期',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pOperateRefNo={0}', 'txtOperateRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'營運編碼', 3 )	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pFDate={0}&pTDate={1}', 'txtFromDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'結算日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pSearchType={0}', 'global_txtSearchType' , 'COMBOBOX', '','APP','RollsMary.Report.Helpers.RptOptionLst.MarkerSearchTypeLst', NULL, N'搜尋類型' ,1)	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pOverDueDays={0}', 'wOverdueDay' , 'TEXTBOX', '', NULL, NULL, NULL, N'過期日數' , 4 )	
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption], [wSort]) 
		VALUES ('RFORSPECIALMARKERRPT', 'pShowOverDueOnly={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.SpecialMarkSearchTypeLst', NULL, N'過期M,顯示未結算,全部','Y', 1)
		--借貸提存表(RFORSPECMARKTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)		
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption],[wSort]) 
		VALUES ('RFORSPECMARKTRANRPT', 'pType={0}', 'global_txtSearchType' ,'COMBOBOX' ,'','APP', 'RollsMary.Report.Helpers.RptOptionLst.SpMarkerTranSearchTypeLst', NULL, N'搜尋類型','Y' ,1)	
		--借貸現況列表(RFORSPECMARKLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pShowSubLevel={0}', '' , 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pSettleDate={0}', 'txtExpireDate', 'DATEPICKER', '', NULL, NULL, NULL, N'到期日',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pRefNo={0}', 'global_txtRefNo', 'TEXTBOX', '', NULL, NULL, NULL, N'單號碼', 2 )
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFORSPECMARKLSTRPT', 'pShowOverDueOnly={0}', 'global_txtTypeCode', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RpRadioLst', NULL, N'過期M,全部', 1)

	--M息現況報表(RIOUPENALTYSTARPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RIOUPENALTYSTARPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RIOUPENALTYSTARPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RIOUPENALTYSTARPT', 'pPenaltyType={0}', 'txtDisplay', 'LISTBOX','','APP'  , 'RollsMary.Report.Helpers.RptOptionLst.PenaltyTypeLst', NULL, N'借貸/海外/運營', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RIOUPENALTYSTARPT', 'pShowSettle={0}', 'txtDisplay', 'LISTBOX','','APP' , 'RollsMary.Report.Helpers.RptOptionLst.ShowSettleLst', NULL, N'M息餘數記錄/M息歸還記錄/預視此月份M息', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RIOUPENALTYSTARPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')

	--M息歸還報表(IOUPENASETTLERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RIOUPENASETTLERPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RIOUPENASETTLERPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RIOUPENASETTLERPT', 'pMType={0}', 'txtDisplay', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.PenaltyTypeLst', NULL, N'借貸/海外/營運')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RIOUPENASETTLERPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		

	--欠前消費報表
		--欠前消費報表(REXPENSEBFRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('REXPENSEBFRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_DISTIC','', NULL, NULL, NULL, N'地區',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('REXPENSEBFRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('REXPENSEBFRPT', 'pShowBf={0}', 'txtDisplay', 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ExpenseBFSettleLst', NULL, N'欠費餘數記錄/歸還記錄/此月份記錄',2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('REXPENSEBFRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--下線欠前消費報表(REXPENSEBFSUMRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('REXPENSEBFSUMRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_DISTIC','', NULL, NULL, NULL, N'地區',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('REXPENSEBFSUMRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('REXPENSEBFSUMRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')

	--食津累數報表(RFOODDRINKBFRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOODDRINKBFRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFOODDRINKBFRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOODDRINKBFRPT', 'pShowFoodDrink={0}', 'txtDisplay', 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.FoodDrinkDisplayLst', NULL, N'食津餘數記錄/累數使用記錄/此月份記錄')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOODDRINKBFRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RFOODDRINKBFRPT', 'pExpireYearMth={0}', 'wExpirePeriod', 'UC_DATE', '', NULL, NULL, NULL, N'限期','Y')
	--轉碼報表
		--轉碼總報表(ROLLING1RPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('ROLLING1RPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING1RPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING1RPT', 'pGroupByCardCode={0}', 'txtGroupByCardCode', 'CHECKBOX', '', NULL, NULL, NULL, N'以卡號分類', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING1RPT', 'pGroupByMType={0}', 'txtGroupByComM', 'CHECKBOX', '', NULL, NULL, NULL, N'以M現金，海外本地現金出碼及數類 分類', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING1RPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING1RPT', 'pAgentLevel={0}&pShowSubLevel={1}&pAgentSubLevelCName={2}', 'global_txtLevel', 'UC_LVLSET', '', NULL, NULL, NULL, N'層')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING1RPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING1RPT', 'pRtnCur={0}', 'txtpRtnCur', 'CHECKBOX', '', NULL, NULL, NULL, N'以港幣結算', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING1RPT', 'pAmt={0}', 'txtRollingMoney', 'TEXTBOX', '', NULL, NULL, NULL, N'轉碼超過(萬)')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROLLING1RPT', 'pChipType={0}', 'txtChipType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ChipTypeLst', NULL, N'數類','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROLLING1RPT', 'pShowTour={0}', '', 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.IncludeOthLineLst', NULL,  N'所有/非海外團/海外團','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING1RPT', 'pShiftDate={0}&pSelectShift={1}&pFDate={2}&pTDate={3}&pYearMth={4}', '', 'UC_DATE_R', '', NULL, NULL, NULL, N'單選(日期/週期)')
		--轉碼細數表(ROLLING2RPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('ROLLING2RPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING2RPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING2RPT', 'pAmt={0}', 'txtRollingMoney', 'TEXTBOX', '', NULL, NULL, NULL, N'轉碼超過(萬)')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROLLING2RPT', 'pChipType={0}', 'txtChipType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ChipTypeLst', NULL, N'數類','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROLLING2RPT', 'pShowTour={0}', '', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.IncludeOthLineLst', NULL, N'所有/非海外團/海外團','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROLLING2RPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROLLING2RPT', 'pShiftDate={0}&pSelectShift={1}&pFDate={2}&pTDate={3}&pYearMth={4}', '', 'UC_DATE_R', '', NULL, NULL, NULL, N'單選(日期/週期)')
		--轉碼細數列表(RROLLINGLISTDTLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pShowSubLevel={0}', '' , 'LISTBOX', '','APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一(下線)' ,1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pRtnCur={0}', 'txtpRtnCur', 'CHECKBOX', '', NULL, NULL, NULL, N'以港幣結算', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pShowTour={0}', '', 'LISTBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.IncludeOthLineLst', NULL, N'所有/非海外團/海外團','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pChipType={0}', 'txtChipType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ChipTypeLst', NULL, N'數類','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RROLLINGLISTDTLRPT', 'pShiftDate={0}&pSelectShift={1}&pFDate={2}&pTDate={3}&pYearMth={4}', '', 'UC_DATE_RA', '', NULL, NULL, NULL, N'單選(更期/日期/週期)')

		--轉碼日報表(RROLLINGDAILYRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RROLLINGDAILYRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pGroupByCardCode={0}', 'txtGroupByCardCode', 'CHECKBOX', '', NULL, NULL, NULL, N'以卡號分類', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pShowLineGrp={0}', 'txtLineGrp', 'TEXTBOX', 'A-Z', NULL, NULL, NULL, N'線組', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RROLLINGDAILYRPT', 'pAgentLevel={0}&pShowSubLevel={1}&pAgentSubLevelCName={2}', 'global_txtLevel', 'UC_LVLSET', '', NULL, NULL, NULL, N'層')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RROLLINGDAILYRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pRtnCur={0}', 'txtpRtnCur', 'CHECKBOX', '', NULL, NULL, NULL, N'以港幣結算', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pDate={0}', 'wDate' , 'DATEPICKER', '', NULL, NULL, NULL, N'日期' ,1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RROLLINGDAILYRPT', 'pChipType={0}', 'txtChipType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ChipTypeLst', NULL, N'數類','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption],[wSort]) 
		VALUES ('RROLLINGDAILYRPT', 'pShowTour={0}', '', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.IncludeOthLineLst', NULL, N'所有/非海外團/海外團','Y',1)
	
	--VIP轉碼報表(RTOPVIPROLLTREERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pVVIP={0}', 'VVIP', 'CHECKBOX', '', NULL, NULL, NULL, N'VVIP', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pVIP={0}', 'VIP', 'CHECKBOX', '', NULL, NULL, NULL, N'VIP', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pGolden={0}', 'txtGoldenAcc', 'CHECKBOX', '', NULL, NULL, NULL, N'金咭戶', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pNormal={0}', 'txtNormalAcc', 'CHECKBOX', '', NULL, NULL, NULL, N'基本戶', 4)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RTOPVIPROLLTREERPT', 'pHolder={0}', 'global_txtAgentTypeShare', 'CHECKBOX', '', NULL, NULL, NULL, N'股東', 5)	

	--VIP進出時間報表(RVIPINOUTTIMERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RVIPINOUTTIMERPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RVIPINOUTTIMERPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RVIPINOUTTIMERPT', 'pMemberType={0}', 'wIdentity', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RptMemberTypeLst', NULL, N'VVIP,VIP,', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RVIPINOUTTIMERPT', 'pHolder={0}', 'global_txtAgentTypeShare', 'CHECKBOX', '', NULL, NULL, NULL, N'股東', 5)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption]) 
		VALUES ('RVIPINOUTTIMERPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段', 'Y')

	--上下數月結總表(RAGWLYEARMTHRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGWLYEARMTHRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGWLYEARMTHRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGWLYEARMTHRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')

	--上下數報表(RCUSTWINLOSSRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RCUSTWINLOSSRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RCUSTWINLOSSRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCUSTWINLOSSRPT', 'pIncludeOthLineGrp={0}', 'txtIncludePartner', 'CHECKBOX', '', NULL, NULL, NULL, N'包括外柜數', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCUSTWINLOSSRPT', 'pAmt={0}', 'global_txtAmount', 'TEXTBOX', '', NULL, NULL, NULL, N'金額', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption]) 
		VALUES ('RCUSTWINLOSSRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段', 'N')

	--存碼報表
		--存碼現況總數表(CHIPSTORE2RPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE2RPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('CHIPSTORE2RPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE2RPT',  'pSearchType={0}&pDayIssueInterest={1}&pVoucherNo={2}', 'global_txtSearchType' , 'UC_DEPS_D', '', NULL, NULL, NULL, N'搜尋類型')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE2RPT',  'pHaveInterestAcctOnly={0}', 'txtHaveInterestAcctOnly' , 'CHECKBOX', '', NULL, NULL, NULL, N'只顯示收息戶口')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE2RPT',  'pSubAgentChecked={0}', 'txtWithDownLv' , 'CHECKBOX', '', NULL, NULL, NULL, N'連下線')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE2RPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--存碼細數表(CHIPSTORE1RPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('CHIPSTORE1RPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_DISTIC','', NULL, NULL, NULL, N'地區',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('CHIPSTORE1RPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE1RPT',  'pSearchType={0}&pDayIssueInterest={1}&pVoucherNo={2}', 'global_txtSearchType' , 'UC_DEPS_V', '', NULL, NULL, NULL, N'搜尋類型')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE1RPT',  'pIsInternal={0}', 'txtIsInternal' , 'CHECKBOX', '', NULL, NULL, NULL, N'顯示內部飛數')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('CHIPSTORE1RPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--存碼出入數表(RCHIPTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RCHIPTRANRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RCHIPTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RCHIPTRANRPT', 'pSelectAgentCName={0}', 'global_txtName', 'TEXTBOX', '', NULL, NULL, NULL, N'姓名',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RCHIPTRANRPT', 'pCustCName={0}', 'txtCustCName', 'TEXTBOX', '', NULL, NULL, NULL, N'存/提款人',2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RCHIPTRANRPT',  'pType={0}', 'global_txtSearchType' , 'COMBOBOX','', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.DepCondSearchTypeLst', NULL, N'搜尋類型',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RCHIPTRANRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--已派月息報表(RRPTMTHINTERESTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RRPTMTHINTERESTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_D', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RRPTMTHINTERESTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RRPTMTHINTERESTRPT', 'pDateOptType={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RptDateOptLst', NULL, N'應派息日期，操作日期')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RRPTMTHINTERESTRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_PT', '', NULL, NULL, NULL, N'/至')

	--消費(沒有轉碼)報表(RAGEXWITHOUTROLLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGEXWITHOUTROLLSTRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')

	--貴賓房使用率報表(RVIPUSAGERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RVIPUSAGERPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RVIPUSAGERPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')

	--信用監控報表(RCREDITCONTROLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RCREDITCONTROLRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'txtUpperAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'上線','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pDate={0}', 'wDate', 'DATEPICKER', '', NULL, NULL, NULL, N'日期', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pReturnDayRemind={0}', 'wReturnDayRemind', 'TEXTBOX', N'輸入數字', NULL, NULL, '^-?\d+$', N'還款日提醒', 1)
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pShowSubLevel={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一,下線', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pBadDebt={0}', 'txtOnlyBadDebt', 'CHECKBOX', '', NULL, NULL, NULL, N'只顯示壞賬', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pFreeze={0}', 'txtOnlyFreeze', 'CHECKBOX', '', NULL, NULL, NULL, N'只顯示凍結', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pShowAll={0}', 'txtCreditControlShowAll', 'CHECKBOX', '', NULL, NULL, NULL, N'顯示所有(包括壞賬及凍結)', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCREDITCONTROLRPT', 'pNotHoldCommission={0}', 'txtNotHoldCommission', 'CHECKBOX', '', NULL, NULL, NULL, N'不顯示HOLD佣', 4)

	--戶口層級樹報表(RAGENTLEVELLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTLEVELLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGENTLEVELLSTRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		
	--J11及J12博彩佣金報表(RGAMINGCOMMISRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RGAMINGCOMMISRPT', 'pCompNo={0}', 'wForCompNo', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RGAMINGCOMMISRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期', 1)

	--戶口留檯時間報表(RCUSTSTAYINFORPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RCUSTSTAYINFORPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RCUSTSTAYINFORPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RCUSTSTAYINFORPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')

	--戶口資料表(RAGENTINFORPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTINFORPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'txtUpperAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'上線','Y')
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RAGENTINFORPT', 'pIncludeAll={0}', 'txtIncludeTerminalAgent', 'CHECKBOX', '', NULL, NULL, NULL, N'包括已終止戶口', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGENTINFORPT', 'pFDate={0}&pTDate={1}', 'wAgentCreateDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'開戶日期/至')
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RAGENTINFORPT', 'pStoreNegative={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.StoreNegativeOptLst', NULL, N'負數卡,非負數卡,全部', 1)

	--戶口SMS類型報表(RSMSTYPERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort], [wIsNull]) 
		VALUES ('RSMSTYPERPT', 'pTel={0}', 'global_txtTel', 'TEXTBOX', N'提示:如果輸入多一個電話號碼,請用";"分隔', NULL, NULL, NULL, N'電話', 1, 'N')

	--賬房銀頭報表(RCOUNTERBALAUDITRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCOUNTERBALAUDITRPT', 'pDate={0}', 'wDate', 'DATEPICKER', '', NULL, NULL, NULL, N'日期', 1)
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RCOUNTERBALAUDITRPT', 'pType={0}', '', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CounterBalTypeLst', NULL, N'下拉', 1)

	--用戶監察表(RUSERENQUIRYLOGRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'txtUpperAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'上線','Y')
   	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'pUsrID={0}', 'wUsrId', 'TEXTBOX', '', NULL, NULL, NULL, N'登入名稱', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'pUsrName={0}', 'wUsrName', 'TEXTBOX', '', NULL, NULL, NULL, N'用戶名稱', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RUSERENQUIRYLOGRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')

	--借貸批額報表(RPTCREDITTRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RPTCREDITTRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pIncludeAll={0}', 'txtIncludeTerminalHistory', 'CHECKBOX', '', NULL, NULL, NULL, N'包括已終止歷史記錄', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pDirectCreditAcc={0}', 'txtDirectCreditAcc', 'CHECKBOX', '', NULL, NULL, NULL, N'只顯示公司授信戶口', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RPTCREDITTRANRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pSearchType={0}', 'txtSearchType', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CreditSearchTypeLst', NULL, N'搜尋類型', 'Y', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pIncludeDownLine={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一,下線', 1)
    INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'puCredit={0}', 'txtShowUCredit', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'可簽額(萬)', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'puCreditShare={0}', 'txtShowUCredit_Share', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'U可簽額(萬)', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pShareCredit={0}', 'txtShowShareCredit', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'股本(萬)', 3)
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pForeignCapital={0}', 'txtShowForeignCapital', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'海外股本(萬)', 3)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pMthInt={0}', 'txtShowMthInt', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'月息(萬)', 4)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pCashLoan={0}', 'txtShowCashLoanInt', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'個人借貸(萬)', 5)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pYellowCredit={0}', 'txtShowYellowCredit', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'營運借貸(萬)', 6)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pForeignCredit={0}', 'txtShowForeignCredit', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'海外借貸(萬)', 7)
UPDATE [dbo].[mParam] SET wSort = wSort + 1 WHERE wFunctionCd = 'RPTCREDITTRANRPT' AND wSort > 3;
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RPTCREDITTRANRPT', 'pForeignCapital={0}', 'wForeignCapitalAmt', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'海外股本(萬)', 4)


	--客人特徵及部门备注统计报表(RSUGTRANSTATRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption],[wSort]) 
		VALUES ('RSUGTRANSTATRPT', 'pType={0}', 'global_txtTypeCode', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.SuggestTranTypeOptLst', NULL, N'類型','N',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSUGTRANSTATRPT', 'pFromYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSUGTRANSTATRPT', 'pToYearMth={0}', 'global_txtTo', 'UC_DATE', '', NULL, NULL, NULL, N'至')

	---巨額報表(RROVETRANRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RROVETRANRPT', 'pDate={0}', 'wDate', 'DATEPICKER', '', NULL, NULL, NULL, N'日期', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RROVETRANRPT', 'pCompNo={0}', 'wComp', 'COMBOBOX','' ,'APP','RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RROVETRANRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')

    ---私營報表(ROPERATEEXTERNALRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROPERATEEXTERNALRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption],[wSort]) 
		VALUES ('ROPERATEEXTERNALRPT', 'pType={0}', 'global_txtTypeCode', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.OperateExternalPeriodLst', NULL, N'類型','N',2)
    
    ---即出報表(RSETTTRANINSLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort],[wIsNull]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口', 1,'Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}', 'global_txtComp', 'UC_COMP_L', '', NULL, NULL, NULL, N'地區和公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort],[wIsNull]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pInstantCardCodeIn={0}&pInstantCardCode={1}&pInstantCardCName={2}', 'txtInstantCommCard', 'UC_AGENT_I', '', NULL, NULL, NULL, N'即出咭戶口',2,'Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption],[wSort]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pSettleType={0}', 'global_txtTypeCode', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleTypeLst', NULL, N'類型','Y',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pElitMember={0}', 'txtMemberCard', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.MemberTypeLst', NULL, N'會員卡',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RSETTTRANINSLSTRPT', 'pShiftDate={0}&pSelectShift={1}&pFDate={2}&pTDate={3}&pYearMth={4}', '', 'UC_DATE_RA', '', NULL, NULL, NULL, N'單選(更期/日期/週期)')
		 
    ---市場部報表(RCRMAGENTRPT)
		--輸贏排名(RRANKTWINLOSSRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RRANKTWINLOSSRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--有額超過1個月無用名單(RDISPLAYOV1MRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RDISPLAYOV1MRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--批額1千不達標(RAGCREOV1KROLUNRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGCREOV1KROLUNRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--業務進步約見名單(RAGBOOKINGPRORPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RAGBOOKINGPRORPT', 'pYear={0}', 'txtYear', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RptYearLst', NULL, N'年份',1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wSort]) 
		VALUES ('RAGBOOKINGPRORPT', 'pSeason={0}', 'txtSeason', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RptSeasonLst', NULL, N'季度',2)
		--停M名單(RNOMARKERLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RNOMARKERLSTRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--批M首月轉碼(RLA30DFIRMARKRACCRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RLA30DFIRMARKRACCRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--已批額玩家戶口及轉碼(RCREDANDROLLSTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RCREDANDROLLSTRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--ZZS/OT/OF/OK分析(RFOLZZSACCRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOLZZSACCRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')
		--批碼金額及戶口(RAGECREDAMOURPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGECREDAMOURPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--新批玩家戶口及轉碼(RNEWAGECREDROLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RNEWAGECREDROLRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段')
		--每月存款大於過期Marker(RAGECHIBOMTHMARRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGECHIBOMTHMARRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', '', NULL, NULL, NULL, N'週期')

    ---戶口開場資料查詢報表(RAGFIRCHECKININRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wIsNull], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGFIRCHECKININRPT', 'pAmt={0}', 'txtMinCheckInCapital', 'TEXTBOX', N'金額必須大於 0', NULL, NULL, 'N', '^(([0-9]+\.[0-9]*[1-9][0-9]*)|([0-9]*[1-9][0-9]*\.[0-9]+)|([0-9]*[1-9][0-9]*))$', N'開場最低金額')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGFIRCHECKININRPT', 'pFDate={0}&pTDate={1}', 'txtDateRange', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期範圍/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RAGFIRCHECKININRPT', 'pShareGrp={0}', 'wLineGrp', 'TEXTBOX', 'AA,XX,ZZ', NULL, NULL, NULL, N'外圍代碼', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGFIRCHECKININRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')

    ---遙距指令報表(RREMOTEOPERATIONRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RREMOTEOPERATIONRPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption]) 
		VALUES ('RREMOTEOPERATIONRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段', 'Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption],[wSort]) 
		VALUES ('RREMOTEOPERATIONRPT', 'pType={0}', 'global_txtTypeCode', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RemoteOperationTypeLst', NULL, N'類型','Y',2)

    ---匯款報表(RREMITTANCERPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RREMITTANCERPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption],[wSort]) 
		VALUES ('RREMITTANCERPT', 'pType={0}', 'global_txtTypeCode', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.RemittanceTransType', NULL, N'類型','Y',2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption]) 
		VALUES ('RREMITTANCERPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段', 'Y')

   	---二次授權報表(RAGENTLOCKRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RAGENTLOCKRPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RAGENTLOCKRPT', 'pActionCode={0}', 'txtFunction', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.AgentLockTypeLst', NULL, N'功能', 'Y', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RAGENTLOCKRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	
	---送禮報表(RBONUSGIFTRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RBONUSGIFTRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wHasAllOption], [wSort]) 
		VALUES ('RBONUSGIFTRPT', 'pCompNo={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, N'公司', 'N', 1)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RBONUSGIFTRPT', 'pType={0}', 'txtGift', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.BonusGiftTypeLst', NULL, N'禮品', 2)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RBONUSGIFTRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')	

	--INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], 
	--	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	--	VALUES ('MARKERREPORT', 'MARKERREPORT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N');

	--營運客人上/下數報表(OPERATECUSTWLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('ROPERATECUSTWLRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROPERATECUSTWLRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROPERATECUSTWLRPT', 'pIntroduceMode={0}', 'txtIncludeCompany', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.OperateInfoDetailOptLst', NULL, N'所有/主要來貨/其他來貨','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROPERATECUSTWLRPT', 'pShowType={0}', 'txtStatus', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleStatusOptLst', NULL, N'未結算/已結算','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('ROPERATECUSTWLRPT', 'pShowCompWinLoss={0}', 'txtShowCompWinLoss', 'CHECKBOX', '', NULL, NULL, NULL, N'顯示公司上/下數', 1)
	

	--營運公司上/下數報表(OPERATECOMPWLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROPERATECOMPWLRPT', 'pOperateCompRID={0}', 'wComp', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.OperateCompOptLst', NULL, N'公司','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('ROPERATECOMPWLRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('ROPERATECOMPWLRPT', 'pShowType={0}', 'txtStatus', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleStatusOptLst', NULL, N'未結算/已結算','N')

	--海外客人上/下數報表(OPERATECUSTWLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pShowType={0}', 'txtStatus', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleStatusOptLst', NULL, N'未結算/已結算','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pShowCompWinLoss={0}', 'txtShowCompWinLoss', 'CHECKBOX', '', NULL, NULL, NULL, N'顯示公司上/下數', 1)

	--海外客人上/下數報表(OPERATECUSTWLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pShowType={0}', 'txtStatus', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleStatusOptLst', NULL, N'未結算/已結算','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RFOREIGNCUSTWLRPT', 'pShowCompWinLoss={0}', 'txtShowCompWinLoss', 'CHECKBOX', '', NULL, NULL, NULL, N'顯示公司上/下數', 1)

	--營運公司上/下數報表(OPERATECOMPWLRPT)
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RFOREIGNCOMPWLRPT', 'pForeignCompRID={0}', 'txtSite', 'COMBOBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ForeignGameSiteOptLst', NULL, N'場地','N')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark]) 
		VALUES ('RFOREIGNCOMPWLRPT', 'pFDate={0}&pTDate={1}', 'wDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'日期/至')
	INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wHasAllOption]) 
		VALUES ('RFOREIGNCOMPWLRPT', 'pShowType={0}', 'txtStatus', 'LISTBOX','' ,'APP', 'RollsMary.Report.Helpers.RptOptionLst.SettleStatusOptLst', NULL, N'未結算/已結算','N')
END
GO
--- mParam --- Report setup End

