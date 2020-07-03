--V3.11 Update Data
USE [RollsMary]

--OP#38774 營運SMS - 客上2倍SMS報數
/****************************  注意： 上Live的時候，Group Id要改為=bw56F      ************************/
IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID')
BEGIN
	INSERT INTO RollsMary.dbo.mSysTable
	(
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(   'OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID',  -- wItemCode - varchar(50)
	    N'客上2倍SMS報數 To OpsMan -GroupID', -- wDesc - nvarchar(100)
	    N'=bw56E', -- wValue - nvarchar(3000)
	    'SYS',  -- wType - varchar(10)
	    0,   -- wCompNo - int
	    0,   -- wIsEditByUser - smallint
	    ''   -- wLocationGrp - varchar(15)
	    )
END



--OP#36183 [新會籍] 欠前消息系統優化
IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mRptLang WHERE wType = 'rExpenseBF' AND wFieldName = 'txtCardExpense')
BEGIN
	INSERT  INTO RollsMary.dbo.mRptLang(wType, wLang,wFieldName,wItemDesc,wValue,wFontName, wFontSize)
	VALUES
	('rExpenseBF', 'zh-TW',  'txtCardExpense',   N'卡消費',N'卡消費',N'新細明體',11  )

END


--OP#35169  FEATURE 新增黑名單匯入功能
IF NOT EXISTS (SELECT * FROM dbo.mFunction WHERE wFunctionCd  = 'BLACKLISTIMPORTLST')
BEGIN
	INSERT INTO dbo.mFunction
	( wFunctionCd,  wParentCd,   wNamespace,   wActionType,   wStatus,  wDllName,   wSort,  wChkStaffCard,  wChkActionCode, wChkAuthStaffCard, wChkAuthActionCode,  wChkIVR, wIsKeepLog, wReqAgentLock,wDesc)
	VALUES
	( 'BLACKLISTIMPORTLST', 'BLACKLISTDTL', 'RollsMary.Agent.View.BlackListImportLstView', 'EDIT', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTLST', 'BLACKLISTDTL', 'RollsMary.Agent.View.BlackListImportLstView', 'INSERT', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTLST', 'BLACKLISTDTL', 'RollsMary.Agent.View.BlackListImportLstView', 'MENU', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTLST', 'BLACKLISTDTL', 'RollsMary.Agent.View.BlackListImportLstView', 'RESET', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTLST', 'BLACKLISTDTL', 'RollsMary.Agent.View.BlackListImportLstView', 'SEARCH', 'A', 'RollsMary.Agent.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N', 'N', N'' )
END

IF NOT EXISTS (SELECT * FROM dbo.mFunction WHERE wFunctionCd  = 'BLACKLISTIMPORTDTL')
BEGIN
	INSERT INTO dbo.mFunction
	( wFunctionCd,  wParentCd,   wNamespace,   wActionType,   wStatus,  wDllName,   wSort,  wChkStaffCard,  wChkActionCode, wChkAuthStaffCard, wChkAuthActionCode,  wChkIVR, wIsKeepLog, wReqAgentLock,wDesc)
	VALUES
	( 'BLACKLISTIMPORTDTL', 'BLACKLISTIMPORTLST', 'RollsMary.Agent.View.BlackListImportDtlView', 'EDIT', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTDTL', 'BLACKLISTIMPORTLST', 'RollsMary.Agent.View.BlackListImportDtlView', 'RESET', 'A', 'RollsMary.Agent.dll', 1, 'N', 'N', 'N', 'N', 'N', 'N', 'N', N'' ), 
	( 'BLACKLISTIMPORTDTL', 'BLACKLISTIMPORTLST', 'RollsMary.Agent.View.BlackListImportDtlView', 'UPDATE', 'A', 'RollsMary.Agent.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N', 'N', N'' )

END



--OP#38752 借貸提示新增現金M
IF NOT EXISTS(SELECT 1 FROM mFunction WHERE wFunctionCd = 'IOUWARNLST_CH') BEGIN
	INSERT INTO mFunction(wFunctionCd,wParentCd,wNamespace,wActionType,wStatus,wDllName,wSort,wChkStaffCard,wChkActionCode,wChkAuthStaffCard,wChkAuthActionCode,wChkIVR,wIsKeepLog,wReqAgentLock,wDesc)
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','EXPORT','A','RollsMary.Others.dll',3,'Y','N','N','N','N','Y','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','INSERT','A','RollsMary.Others.dll',3,'N','N','N','N','N','N','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','MENU','A','RollsMary.Others.dll',3,'N','N','N','N','N','N','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','RESET','A','RollsMary.Others.dll',3,'N','N','N','N','N','N','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','SEARCH','A','RollsMary.Others.dll',3,'Y','N','N','N','N','Y','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','SMS','A','RollsMary.Others.dll',3,'Y','N','N','N','N','N','N',N'' UNION ALL
	SELECT 'IOUWARNLST_CH','CREDITCONTROL_ROOT','RollsMary.Others.View.IOUWarnLstView','UPDATE','A','RollsMary.Others.dll',3,'Y','N','N','N','N','N','N',N'' 
END


GO
