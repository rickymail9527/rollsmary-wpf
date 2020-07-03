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

/****************************  注意： 上Live的時候，Value要改為3c965f6dc63b54041a5b0ae10e193a87      ************************/
IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SMS_SUNPEOPLE_OPSMAN_TOKEN')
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
	(   'SMS_SUNPEOPLE_OPSMAN_TOKEN',  -- wItemCode - varchar(50)
	    N'SUN PEOPLE API FOR OPSMAN TOKEN', -- wDesc - nvarchar(100)
	    N'007f6c988553e05a49e129099e969a90', -- wValue - nvarchar(3000)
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

--OP#39021 [新會籍] 接收尊華會訊息韓國分組
DECLARE @sThisTableName VARCHAR(50) = 'UsrSMSTel',
	    @sRowID BIGINT

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP' AND RefTable = 'mTeam' AND RefRID = 10000000010180)
BEGIN
	EXEC SUNERP.spa.GetRowID @pCompNo = 99,                    -- int
	                         @pTableName = @sThisTableName,                -- varchar(50)
	                         @pReturnRID = @sRowID OUTPUT -- bigint

	INSERT INTO SUNERP.dbo.UsrSMSTel
	(
	    RowID,
	    AgentCodeIn,
	    CustomerRID,
	    FlowType,
	    UserLineGrp,
	    DialCode,
	    Tel,
	    SMSGrp,
	    ManageLvlAgentCodeIn,
	    Seq,
	    CountryCode,
	    SunBinding,
	    Lang,
	    RefTable,
	    RefRID,
	    RecipientType,
	    IsHoldable
	)
	VALUES
	(   @sRowID,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6kt',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010180,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP' AND RefTable = 'mTeam' AND RefRID = 10000000010180)
BEGIN
	EXEC SUNERP.spa.GetRowID @pCompNo = 99,                    -- int
	                         @pTableName = @sThisTableName,                -- varchar(50)
	                         @pReturnRID = @sRowID OUTPUT -- bigint

	INSERT INTO SUNERP.dbo.UsrSMSTel
	(
	    RowID,
	    AgentCodeIn,
	    CustomerRID,
	    FlowType,
	    UserLineGrp,
	    DialCode,
	    Tel,
	    SMSGrp,
	    ManageLvlAgentCodeIn,
	    Seq,
	    CountryCode,
	    SunBinding,
	    Lang,
	    RefTable,
	    RefRID,
	    RecipientType,
	    IsHoldable
	)
	VALUES
	(   @sRowID,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6kt',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010180,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3' AND RefTable = 'mTeam' AND RefRID = 10000000010180)
BEGIN
	EXEC SUNERP.spa.GetRowID @pCompNo = 99,                    -- int
	                         @pTableName = @sThisTableName,                -- varchar(50)
	                         @pReturnRID = @sRowID OUTPUT -- bigint

	INSERT INTO SUNERP.dbo.UsrSMSTel
	(
	    RowID,
	    AgentCodeIn,
	    CustomerRID,
	    FlowType,
	    UserLineGrp,
	    DialCode,
	    Tel,
	    SMSGrp,
	    ManageLvlAgentCodeIn,
	    Seq,
	    CountryCode,
	    SunBinding,
	    Lang,
	    RefTable,
	    RefRID,
	    RecipientType,
	    IsHoldable
	)
	VALUES
	(   @sRowID,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6kt',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010180,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

UPDATE SUNERP.dbo.UsrSMSTel
SET Tel = '=bw5Hw'
WHERE SMSGrp IN ('SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP','SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP','SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3') AND
	  RefTable = 'mTeam' AND
	  RefRID = 10000000010064

GO
