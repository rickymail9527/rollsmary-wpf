Use RollsMary
--OP#35022  B數佣金設定按週期設定
--重要：還要設置DB Job， 在CreateSystemConfig   exec [util].[spaCreateSystemConfig] 'GEN_BPLAYSET'
UPDATE RollsMary.dbo.mBPlaySet  SET wYearMth = '202004' ,wUpdDt = GETDATE() WHERE wYearMth IS NULL


--OP#36757 權限修改加二次授權 FEATURE
--Update data:
UPDATE  RollsMary.dbo.mFunction SET wChkAuthStaffCard = 'Y' WHERE  wfunctioncd = 'ROLEDTL' AND wActionType = 'UPDATE'
UPDATE  RollsMary.dbo.mFunction SET wChkAuthStaffCard = 'Y' WHERE  wfunctioncd = 'USRDTL' AND wActionType = 'UPDATE'


--OP#36496 存碼細數表新增內部備註
IF NOT EXISTS(SELECT  * FROM RollsMary.dbo.mParam  WHERE wFunctionCd='CHIPSTORE1RPT' AND wLabelName='txtIsInternalRemark' )BEGIN
INSERT INTO RollsMary.dbo.mParam
(  wFunctionCd, wParamName,  wLabelName, wParamType, wDesc, wSourceType, wSource, wInputValidation,wIsNull, wInternalRemark,wHasAllOption,wSort)
VALUES
(  'CHIPSTORE1RPT', 'pIsInternalRemark={0}', 'txtIsInternalRemark', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'顯示內部備註', 'N', 3 )
END 


--OP#36389 尊悅卡內部條件報表優化(加報表UI加週期)
IF NOT EXISTS(SELECT 1 FROM  RollsMary.dbo.mParam WHERE  wFunctionCd ='RAGENTACCTYPEGINTERNALCONDRPT'  AND wInternalRemark =N'週期')BEGIN
INSERT INTO RollsMary.dbo.mParam
( wFunctionCd,  wParamName, wLabelName,wParamType,wDesc, wSourceType, wSource,wInputValidation, wIsNull, wInternalRemark, wHasAllOption, wSort)
VALUES (  'RAGENTACCTYPEGINTERNALCONDRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', N'', NULL, NULL, NULL, 'N', N'週期', 'N', 3 )
END

--OP#35293 新會籍MD,VIP升級保持身份報表
IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mParam WHERE wFunctionCd = 'RACCTYPEWILLUPDNRPT') BEGIN
	INSERT INTO RollsMary.dbo.mParam(wFunctionCd,wParamName,wLabelName,wParamType,wDesc,wSourceType,wSource,wInputValidation,wIsNull,wInternalRemark,wHasAllOption,wSort)
	SELECT 'RACCTYPEWILLUPDNRPT','pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}&pAgentCode={3}','global_txtAgent','UC_AGENT',N'',NULL,NULL,NULL,'Y',N'戶口','N',1 UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pDate={0}','txtQueryDate','DATEPICKER',N'',NULL,NULL,NULL,'N',N'日期','N',2  UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pSearchType={0}','global_txtSearchType','LISTBOX',N'','APP','RollsMary.Report.Helpers.RptOptionLst.AccTypeWillUpDnLst',NULL,'Y',N'搜尋類型','N',3 UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pIncludeInactiveAgent={0}','txtIncludeInactiveAccount','CHECKBOX',N'',NULL,NULL,NULL,'N',N'連不活躍戶口','N',4 
END

IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mFunction WHERE wFunctionCd = 'RACCTYPEWILLUPDNRPT') BEGIN
	INSERT INTO RollsMary.dbo.mFunction(wFunctionCd,wParentCd,wNamespace,wActionType,wStatus,wDllName,wSort,wChkStaffCard,wChkActionCode,wChkAuthStaffCard,wChkAuthActionCode,wChkIVR,wIsKeepLog,wReqAgentLock,wDesc)
	SELECT 'RACCTYPEWILLUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll',3,'Y','N','N','N','N','Y','N',N'' UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll',3,'N','N','N','N','N','Y','N',N'' 
END


--OP#31884 [Mary] J11及J12博彩佣金報表優化(加V2， 原報表保留)
IF NOT EXISTS (SELECT * FROM RollsMary.dbo.mFunction WHERE wFunctionCd  = 'RGAMINGCOMMISRPTV2')
BEGIN
	INSERT INTO RollsMary.dbo.mFunction
	( wFunctionCd,  wParentCd,   wNamespace,   wActionType,   wStatus,  wDllName,   wSort,  wChkStaffCard,  wChkActionCode, wChkAuthStaffCard, wChkAuthActionCode,  wChkIVR, wIsKeepLog, wReqAgentLock,wDesc)
	VALUES
	( 'RGAMINGCOMMISRPTV2', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 2, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'' ), 
	( 'RGAMINGCOMMISRPTV2', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'Y', 'N', N'' )
END


IF NOT EXISTS(SELECT * FROM RollsMary.dbo.mParam WHERE wFunctionCd = 'RGAMINGCOMMISRPTV2' ) 
BEGIN
	INSERT INTO RollsMary.dbo.mParam(wFunctionCd,wParamName,wLabelName,wParamType,wDesc,wSourceType,wSource,wInputValidation,wIsNull,wInternalRemark,wHasAllOption,wSort)
	VALUES
	( 'RGAMINGCOMMISRPTV2', 'pCompNo={0}', 'wForCompNo', 'COMBOBOX', N'', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, 'N', N'公司', 'N', 1 ), 
	(  'RGAMINGCOMMISRPTV2', 'pYearMth={0}', 'wYearMth', 'UC_DATE', N'', NULL, NULL, NULL, 'N', N'週期', 'N', 1  ), 
	(  'RGAMINGCOMMISRPTV2', 'pIncludeInactiveAccount={0}', 'txtIncludeInactiveAccount', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'連不活躍戶口', 'N', 2  ), 
	(  'RGAMINGCOMMISRPTV2', 'pOnlyGreaterThanMaxComm={0}', 'txtOnlyGreaterThanMaxComm', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'佣金比率大於1.25%', 'N', 3 )
END



--OP#35492,[新會籍] 客人入場提示會籍部SMS
--1.insert data into SUNERP.dbo.SMSFlowSet(要用Compare)
DECLARE @sThisTableName VARCHAR(50),
	    @sRowID BIGINT

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSFlowSet WHERE SMSType = 'CHECKIN_REMIND_COMP')
BEGIN
	 SET @sThisTableName = 'SMSFlowSet'
	 EXEC SUNERP.spa.GetRowId 99, @sThisTableName, @sRowID OUTPUT

	 INSERT INTO SUNERP.dbo.SMSFlowSet
	 (
	     RowID,
	     SMSType,
	     TemplateType,
	     FlowType,
	     RecStatus,
	     FollowTeamStatus,
	     FollowUsrStatus,
	     LineGrp,
	     DeptCode,
	     RecipientType,
	     FollowIsMain,
	     Sender
	 )
	 VALUES
	 (   @sRowID,   -- RowID - bigint
	     'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
	     'CHECKIN_REMIND_COMP',  -- TemplateType - varchar(50)
	     'MANAGE',  -- FlowType - varchar(10)
	     'A',  -- RecStatus - char(1)
	     'N',  -- FollowTeamStatus - char(1)
	     'N',  -- FollowUsrStatus - char(1)
	     N'', -- LineGrp - nvarchar(10)
	     '',  -- DeptCode - varchar(30)
	     5,   -- RecipientType - int
	     'N',  -- FollowIsMain - char(1)
	     'membership.sunpeople@suncity-group.com'   -- Sender - varchar(50)
	     )
END

--2.insert data into SUNERP.dbo.UsrSMSGroup
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSGroup WHERE SMSType = 'CHECKIN_REMIND_COMP')
BEGIN
	INSERT INTO SUNERP.dbo.UsrSMSGroup
	(
		CompNo,
		SMSGrp,
		SMSType,
		FlowType,
		Description,
		Seq,
		QueryStr
	)
	VALUES
	(   10,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_10',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   16,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_16',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   61,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_61',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   25,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_25',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   40,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_40',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   21,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_21',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   29,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_29',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   50,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_50',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   90,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_90',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   23,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_23',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   28,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_28',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   85,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_85',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   27,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_27',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   80,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_80',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   70,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_70',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   86,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_86',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   26,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_26',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   36,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_36',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   33,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_33',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   34,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_34',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   43,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_43',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   41,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_41',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   51,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_51',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   52,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_52',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		),
	(   54,   -- CompNo - int
		'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_54',  -- SMSGrp - varchar(50)
		'CHECKIN_REMIND_COMP',  -- SMSType - varchar(50)
		'MANAGE',  -- FlowType - varchar(10)
		N'客人入場提示會籍部', -- Description - nvarchar(50)
		1,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		)
END

--3.insert data into SUNERP.dbo.UsrSMSGroupSet
DECLARE @sThisTableName VARCHAR(50),
	    @sRowID BIGINT,
		@sStartRID BIGINT,
		@sRecCount INT = 25
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSGroupSet WHERE SMSGrp = 'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_10')
BEGIN
	SET @sThisTableName = 'UsrSMSGroupSet'

	EXEC SUNERP.spa.GetRowID_Mut @pCompNo = 99,                    -- int
                             @pTableName = @sThisTableName,                -- varchar(50)
                             @pRecNum = @sRecCount,                    -- bigint
                             @pReturnRID = @sRowID OUTPUT -- bigint

	SET @sStartRID = @sRowID - (@sRecCount);

	INSERT INTO SUNERP.dbo.UsrSMSGroupSet
	(
	    RowID,
	    SMSGrp,
	    AgentCodeIn,
	    CustomerRID,
	    OutputType,
	    RecStatus
	)
	VALUES
	(   @sStartRID + 1,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_10', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 2,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_16', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 3,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_61', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 4,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_25', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 5,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_40', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 6,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_21', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 7,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_29', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 8,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_50', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 9,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_90', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 10,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_23', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 11,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_28', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 12,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_85', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 13,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_27', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 14,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_80', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 15,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_70', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 16,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_86', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 17,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_26', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 18,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_36', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 19,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_33', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 20,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_34', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 21,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_43', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 22,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_41', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 23,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_51', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 24,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_52', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    ),
	(   @sStartRID + 25,  -- RowID - bigint
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_54', -- SMSGrp - varchar(50)
	    NULL, -- AgentCodeIn - varchar(14)
	    NULL,  -- CustomerRID - bigint
	    'SUNPPL_ID', -- OutputType - varchar(10)
	    'A'  -- RecStatus - char(1)
	    )
END

--4.insert data into SUNERP.dbo.UsrSMSGroup
DECLARE @sThisTableName VARCHAR(50),
	    @sRowID BIGINT,
		@sStartRID BIGINT,
		@sRecCount INT = 25
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_10')
BEGIN
	SET @sThisTableName = 'UsrSMSTel'

	EXEC SUNERP.spa.GetRowID_Mut @pCompNo = 99,                    -- int
                             @pTableName = @sThisTableName,                -- varchar(50)
                             @pRecNum = @sRecCount,                    -- bigint
                             @pReturnRID = @sRowID OUTPUT -- bigint

	SET @sStartRID = @sRowID - (@sRecCount);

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
	(   @sStartRID + 1,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'swmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_10',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 2,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'mgmmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_16',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 3,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'wynnscmembership',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_61',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 4,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'larcmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_25',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 5,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'glmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_40',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 6,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'galaxymembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_21',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 7,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'galaxy2membership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_29',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 8,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'venmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_50',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 9,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'crownmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_90',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 10,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'fsmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_23',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 11,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'sccmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_28',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 12,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'altiramembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_85',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 13,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'stdcmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_27',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 14,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'parismembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_80',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 15,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'wpmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_70',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 16,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'mgmcmembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_86',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 17,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'riomembership.mo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_26',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 18,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'codmembership.manila',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_36',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 19,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'solmembership.manila',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_33',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 20,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'solmembership.manila',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_34',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 21,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'membership.okada',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_43',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 22,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'membership.resortswo',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_41',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 23,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'membershipvn',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_51',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 24,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'membership.naga',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_52',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 25,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'MANAGE',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    'membership.xigang',  -- Tel - varchar(20)
	    'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_54',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    NULL,  -- RefTable - varchar(50)
	    NULL,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END


--5.insert data into SUNERP.dbo.SMSLexL1,SMSLexL2,SMSLexL3
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSLexL1 WHERE wTemplateType = 'CHECKIN_REMIND_COMP')
BEGIN
	INSERT INTO SUNERP.dbo.SMSLexL1
	(
	    wSMSLex1Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateDesc,
	    wTemplateValue
	)
	VALUES
	(   NULL,   -- wSMSLex1Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    N'SMS Template - 客人入場提示會籍部SMS - 繁體中文', -- wTemplateDesc - nvarchar(100)
	    N'<wtxtCheckIn><wCompCName>
<wAccountTypeName>
<wAgentCode_Display>
<wtxtAgentName>:<wAgentCName><w2AgentNickName>
<wtxtDateTime>:<wInDateTime>
<w2HasBenefit><w2HasPurchase>'  -- wTemplateValue - nvarchar(4000)
	    )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSLexL2 WHERE wTemplateType = 'CHECKIN_REMIND_COMP')
BEGIN
	INSERT INTO SUNERP.dbo.SMSLexL2
	(
	    wSMSLex2Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateName,
	    wPreCondition,
	    wIfCondition,
	    wIfTrueTemplateValue,
	    wIfFalseTemplateValue,
	    wL2FunctionCall,
	    wL3FormatCode,
	    wPostPrependText,
	    wPostAppendText,
	    wRemarks,
	    wIfTrueTemplateFunctionCall,
	    wIfFalseTemplateFunctionCall,
	    wFinalTemplateFunctionCall
	)
	VALUES
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wCompCName',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'CheckInRemindComp.CompCName', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wAccountTypeName',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'CheckInRemindComp.AccountTypeName', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wAgentCode_Display',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'CheckInRemindComp.AgentCode_Display', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wAgentCName',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'CheckInRemindComp.AgentCName', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2AgentNickName',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    '!string.IsNullOrEmpty(CheckInRemindComp.AgentNickName)', -- wIfCondition - nvarchar(1000)
	    N'(<wAgentNickName>)', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wAgentNickName',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'CheckInRemindComp.AgentNickName', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wInDateTime',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'ConvertDateFormat(CheckInRemindComp.InDateTime,"yyyy-MM-dd HH:mm","N")', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2HasBenefit',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    'CheckInRemindComp.HasBenefit == "Y"', -- wIfCondition - nvarchar(1000)
	    N'\r\n客人尚有禮遇未兌換', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2HasPurchase',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    'CheckInRemindComp.HasPurchase == "Y"', -- wIfCondition - nvarchar(1000)
	    N'\r\n客人於<wCompCName>有存貨未取', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    )
	
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSLexL3 WHERE wTemplateType = 'CHECKIN_REMIND_COMP')
BEGIN
	INSERT INTO SUNERP.dbo.SMSLexL3
	(
	    wSMSLex3Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateName,
	    wTemplateDesc,
	    wValue
	)
	VALUES
	(   NULL,   -- wSMSLex3Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    1,   -- wRecipientType - int
	    N'txtCheckIn', -- wTemplateName - nvarchar(40)
	    N'進場 - 繁體中文', -- wTemplateDesc - nvarchar(100)
	    N'<進場>'  -- wValue - nvarchar(3000)
	    ),
	(   NULL,   -- wSMSLex3Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    1,   -- wRecipientType - int
	    N'txtAgentName', -- wTemplateName - nvarchar(40)
	    N'戶名 - 繁體中文', -- wTemplateDesc - nvarchar(100)
	    N'戶名'  -- wValue - nvarchar(3000)
	    ),
	(   NULL,   -- wSMSLex3Id - int
	    'CHECKIN_REMIND_COMP',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    1,   -- wRecipientType - int
	    N'txtDateTime', -- wTemplateName - nvarchar(40)
	    N'時間 - 繁體中文', -- wTemplateDesc - nvarchar(100)
	    N'時間'  -- wValue - nvarchar(3000)
	    )
END

--6.insert data into SUNERP.dbo.SMSDisplayType(要用Compare)
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSDisplayType WHERE DisplayType = 'CHECKIN_REMIND_COMP')
BEGIN
	INSERT INTO SUNERP.dbo.SMSDisplayType
	(
		RecSource,
		DisplayType,
		Title,
		Category,
		Seq,
		RecStatus,
		CrtTimestamp,
		CrtBy,
		UpdDT,
		UpdBy
	)
	VALUES
	(   'SUNERP',            -- RecSource - varchar(50)
		'CHECKIN_REMIND_COMP',            -- DisplayType - varchar(50)
		N'客人入場提示會籍部',           -- Title - nvarchar(200)
		'GENERAL',            -- Category - varchar(50)
		109,             -- Seq - int
		'A',            -- RecStatus - char(1)
		'2019-12-25 15:30:19.0000000', -- CrtTimestamp - datetime2(7)
		1000000000,             -- CrtBy - bigint
		'2019-12-25 15:30:19.0000000', -- UpdDT - datetime2(7)
		1000000000              -- UpdBy - bigint
		)
END


--OP#35810,[新會籍] 需要對應跟進人組別發送SMS到不同的sunpeople群

--1.Insert data into SUNERP.dbo.SMSFlowSet(要用compare)
DECLARE @sThisTableName VARCHAR(50),
	    @sRowID BIGINT

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSFlowSet WHERE SMSType = 'ACCOUNTTYPE_UP' AND FlowType = 'FOLLOW')
BEGIN
	 SET @sThisTableName = 'SMSFlowSet'
	 EXEC SUNERP.spa.GetRowId 99, @sThisTableName, @sRowID OUTPUT

	 INSERT INTO SUNERP.dbo.SMSFlowSet
	 (
	     RowID,
	     SMSType,
	     TemplateType,
	     FlowType,
	     RecStatus,
	     FollowTeamStatus,
	     FollowUsrStatus,
	     LineGrp,
	     DeptCode,
	     RecipientType,
	     FollowIsMain,
	     Sender
	 )
	 VALUES
	 (   @sRowID,   -- RowID - bigint
	     'ACCOUNTTYPE_UP',  -- SMSType - varchar(50)
	     'ACCOUNTTYPE_UP',  -- TemplateType - varchar(50)
	     'FOLLOW',  -- FlowType - varchar(10)
	     'A',  -- RecStatus - char(1)
	     'Y',  -- FollowTeamStatus - char(1)
	     'N',  -- FollowUsrStatus - char(1)
	     N'', -- LineGrp - nvarchar(10)
	     'DEVELOP',  -- DeptCode - varchar(30)
	     5,   -- RecipientType - int
	     'Y',  -- FollowIsMain - char(1)
	     'membership.sunpeople@suncity-group.com'   -- Sender - varchar(50)
	     )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSFlowSet WHERE SMSType = 'ROLLINGDAILY_V3' AND FlowType = 'FOLLOW')
BEGIN
	 SET @sThisTableName = 'SMSFlowSet'
	 EXEC SUNERP.spa.GetRowId 99, @sThisTableName, @sRowID OUTPUT

	 INSERT INTO SUNERP.dbo.SMSFlowSet
	 (
	     RowID,
	     SMSType,
	     TemplateType,
	     FlowType,
	     RecStatus,
	     FollowTeamStatus,
	     FollowUsrStatus,
	     LineGrp,
	     DeptCode,
	     RecipientType,
	     FollowIsMain,
	     Sender
	 )
	 VALUES
	 (   @sRowID,   -- RowID - bigint
	     'ROLLINGDAILY_V3',  -- SMSType - varchar(50)
	     'ROLLINGDAILY_V3',  -- TemplateType - varchar(50)
	     'FOLLOW',  -- FlowType - varchar(10)
	     'A',  -- RecStatus - char(1)
	     'Y',  -- FollowTeamStatus - char(1)
	     'N',  -- FollowUsrStatus - char(1)
	     N'', -- LineGrp - nvarchar(10)
	     'DEVELOP',  -- DeptCode - varchar(30)
	     5,   -- RecipientType - int
	     'Y',  -- FollowIsMain - char(1)
	     'membership.sunpeople@suncity-group.com'   -- Sender - varchar(50)
	     )
END	

UPDATE SUNERP.dbo.SMSFlowSet
SET FollowTeamStatus = 'Y'
WHERE SMSType = 'ACCOUNTTYPE_KEEP' AND FlowType = 'FOLLOW'

--2.insert data into SUNERP.dbo.UsrSMSGroup
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSGroup WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP')
BEGIN
	INSERT INTO SUNERP.dbo.UsrSMSGroup
	(
		CompNo,
		SMSGrp,
		SMSType,
		FlowType,
		Description,
		Seq,
		QueryStr
	)
	VALUES
	(   0,   -- CompNo - int
		'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
		'ACCOUNTTYPE_UP',  -- SMSType - varchar(50)
		'FOLLOW',  -- FlowType - varchar(10)
		N'SUNERP會籍已升級', -- Description - nvarchar(50)
		2,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		)
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSGroup WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP')
BEGIN
	INSERT INTO SUNERP.dbo.UsrSMSGroup
	(
		CompNo,
		SMSGrp,
		SMSType,
		FlowType,
		Description,
		Seq,
		QueryStr
	)
	VALUES
	(   0,   -- CompNo - int
		'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
		'ACCOUNTTYPE_KEEP',  -- SMSType - varchar(50)
		'FOLLOW',  -- FlowType - varchar(10)
		N'SUNERP會籍保持身份', -- Description - nvarchar(50)
		3,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		)
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSGroup WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3')
BEGIN
	INSERT INTO SUNERP.dbo.UsrSMSGroup
	(
		CompNo,
		SMSGrp,
		SMSType,
		FlowType,
		Description,
		Seq,
		QueryStr
	)
	VALUES
	(   0,   -- CompNo - int
		'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
		'ROLLINGDAILY_V3',  -- SMSType - varchar(50)
		'FOLLOW',  -- FlowType - varchar(10)
		N'每日集團轉碼報表3.0', -- Description - nvarchar(50)
		3,   -- Seq - int
		N''  -- QueryStr - nvarchar(4000)
		)
END

--3.insert data into SUNERP.dbo.UsrSMSTel
DECLARE @sThisTableName VARCHAR(50),
	    @sRowID BIGINT,
		@sStartRID BIGINT,
		@sRecCount INT = 41

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP')
BEGIN
	SET @sThisTableName = 'UsrSMSTel'

	EXEC SUNERP.spa.GetRowID_Mut @pCompNo = 99,                    -- int
                             @pTableName = @sThisTableName,                -- varchar(50)
                             @pRecNum = @sRecCount,                    -- bigint
                             @pReturnRID = @sRowID OUTPUT -- bigint

	SET @sStartRID = @sRowID - (@sRecCount);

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
	(   @sStartRID + 1,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ev',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010080,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 2,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6er',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010003,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 3,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6et',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010002,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 4,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ew',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010081,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 5,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eu',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010001,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 6,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6es',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010000,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 7,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e9',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010069,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 8,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eA',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010096,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 9,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eB',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010174,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 10,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e5',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010005,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 11,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e6',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010062,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 12,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e7',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010063,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 13,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e8',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010094,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 14,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eC',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010064,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 15,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e4',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010143,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 16,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e1',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010072,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 17,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ey',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010074,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 18,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e3',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010073,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 19,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e0',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010146,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 20,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ez',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010071,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 21,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e2',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010077,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 22,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ex',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010070,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 23,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eI',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010078,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 24,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eH',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010087,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 25,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010125,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 26,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010075,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 27,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010121,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 28,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010116,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 29,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010122,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 30,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010117,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 31,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010123,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 32,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010119,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 33,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010124,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 34,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010120,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 35,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010178,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 36,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010179,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 37,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eD',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010060,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 38,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eF',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010090,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 39,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eE',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010061,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 40,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eQ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010145,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 41,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eG',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_UP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010092,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP')
BEGIN
	SET @sThisTableName = 'UsrSMSTel'

	EXEC SUNERP.spa.GetRowID_Mut @pCompNo = 99,                    -- int
                             @pTableName = @sThisTableName,                -- varchar(50)
                             @pRecNum = @sRecCount,                    -- bigint
                             @pReturnRID = @sRowID OUTPUT -- bigint

	SET @sStartRID = @sRowID - (@sRecCount);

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
	(   @sStartRID + 1,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ev',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010080,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 2,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6er',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010003,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 3,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6et',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010002,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 4,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ew',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010081,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 5,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eu',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010001,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 6,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6es',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010000,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 7,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e9',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010069,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 8,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eA',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010096,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 9,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eB',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010174,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 10,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e5',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010005,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 11,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e6',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010062,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 12,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e7',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010063,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 13,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e8',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010094,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 14,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eC',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010064,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 15,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e4',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010143,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 16,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e1',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010072,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 17,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ey',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010074,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 18,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e3',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010073,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 19,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e0',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010146,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 20,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ez',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010071,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 21,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e2',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010077,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 22,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ex',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010070,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 23,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eI',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010078,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 24,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eH',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010087,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 25,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010125,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 26,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010075,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 27,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010121,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 28,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010116,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 29,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010122,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 30,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010117,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 31,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010123,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 32,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010119,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 33,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010124,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 34,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010120,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 35,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010178,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 36,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010179,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 37,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eD',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010060,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 38,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eF',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010090,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 39,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eE',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010061,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 40,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eQ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010145,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 41,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eG',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ACCOUNTTYPE_KEEP',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010092,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.UsrSMSTel WHERE SMSGrp = 'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3')
BEGIN
	SET @sThisTableName = 'UsrSMSTel'

	EXEC SUNERP.spa.GetRowID_Mut @pCompNo = 99,                    -- int
                             @pTableName = @sThisTableName,                -- varchar(50)
                             @pRecNum = @sRecCount,                    -- bigint
                             @pReturnRID = @sRowID OUTPUT -- bigint

	SET @sStartRID = @sRowID - (@sRecCount);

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
	(   @sStartRID + 1,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ev',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010080,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 2,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6er',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010003,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 3,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6et',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010002,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 4,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ew',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010081,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 5,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eu',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010001,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 6,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6es',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010000,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 7,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e9',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010069,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 8,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eA',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010096,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 9,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eB',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010174,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 10,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e5',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010005,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 11,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e6',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010062,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 12,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e7',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010063,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 13,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e8',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010094,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 14,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eC',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010064,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 15,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e4',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010143,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 16,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e1',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010072,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 17,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ey',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010074,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 18,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e3',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010073,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 19,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e0',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010146,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 20,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ez',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010071,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 21,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6e2',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010077,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 22,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6ex',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010070,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 23,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eI',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010078,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 24,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eH',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010087,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 25,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010125,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 26,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eJ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010075,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 27,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010121,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 28,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eK',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010116,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 29,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010122,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 30,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eL',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010117,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 31,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010123,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 32,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eM',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010119,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 33,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010124,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 34,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eN',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010120,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 35,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010178,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 36,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eO',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010179,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 37,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eD',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010060,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 38,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eF',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010090,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 39,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eE',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010061,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 40,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eQ',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010145,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    ),
	(   @sStartRID + 41,   -- RowID - bigint
	    NULL,  -- AgentCodeIn - varchar(14)
	    NULL,   -- CustomerRID - bigint
	    'FOLLOW',  -- FlowType - varchar(10)
	    N'', -- UserLineGrp - nvarchar(10)
	    '',  -- DialCode - varchar(5)
	    '=bw6eG',  -- Tel - varchar(20)
	    'SMS_GRP_FOLLOWTEAM_ROLLINGDAILY_V3',  -- SMSGrp - varchar(50)
	    NULL,  -- ManageLvlAgentCodeIn - varchar(14)
	    0,   -- Seq - int
	    NULL,  -- CountryCode - char(3)
	    'N',  -- SunBinding - char(1)
	    NULL,  -- Lang - varchar(10)
	    'mTeam',  -- RefTable - varchar(50)
	    10000000010092,   -- RefRID - bigint
	    5,   -- RecipientType - int
	    'N'   -- IsHoldable - char(1)
	    )
END

--4.insert data into SUNERP.dbo.SMSLexL1，SUNERP.dbo.SMSLexL2
IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSLexL1 WHERE wTemplateType = 'ACCOUNTTYPE_UP' AND wRecipientType = 5)
BEGIN
	INSERT INTO SUNERP.dbo.SMSLexL1
	(
	    wSMSLex1Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateDesc,
	    wTemplateValue
	)
	SELECT wSMSLex1Id,
	    wTemplateType,
	    wLang,
	    5 AS wRecipientType,
	    wTemplateDesc,
	    wTemplateValue
	FROM SUNERP.dbo.SMSLexL1
	WHERE wTemplateType = 'ACCOUNTTYPE_UP' AND
		  wRecipientType = 6 AND
		  wLang = 'zh-TW'
END

IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SMSLexL2 WHERE wTemplateType = 'ACCOUNTTYPE_UP' AND wRecipientType = 5)
BEGIN
	INSERT INTO SUNERP.dbo.SMSLexL2
	(
	    wSMSLex2Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateName,
	    wPreCondition,
	    wIfCondition,
	    wIfTrueTemplateValue,
	    wIfFalseTemplateValue,
	    wL2FunctionCall,
	    wL3FormatCode,
	    wPostPrependText,
	    wPostAppendText,
	    wRemarks,
	    wIfTrueTemplateFunctionCall,
	    wIfFalseTemplateFunctionCall,
	    wFinalTemplateFunctionCall
	)
	SELECT wSMSLex2Id,
	    wTemplateType,
	    wLang,
	    5 AS wRecipientType,
	    wTemplateName,
	    wPreCondition,
	    wIfCondition,
	    wIfTrueTemplateValue,
	    wIfFalseTemplateValue,
	    wL2FunctionCall,
	    wL3FormatCode,
	    wPostPrependText,
	    wPostAppendText,
	    wRemarks,
	    wIfTrueTemplateFunctionCall,
	    wIfFalseTemplateFunctionCall,
	    wFinalTemplateFunctionCall
	FROM SUNERP.dbo.SMSLexL2
	WHERE wTemplateType = 'ACCOUNTTYPE_UP' AND
		  wRecipientType = 6 AND
		  wLang = 'zh-TW' 
END

--OP#27923,營運新增及修改問題
--1.insert data Into RollsMary.dbo.mSysTable
IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_OPERATESHARESMS_NEWSEQNO')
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
	(   'IS_ENABLE_OPERATESHARESMS_NEWSEQNO',  -- wItemCode - varchar(50)
	    N'股東的SMS有修改佔成或者是新加入的公司，金額和場次全部Reset，佔成不變的公司，不發離場和開場訊息，如果有加彩，發加彩訊息', -- wDesc - nvarchar(100)
	    N'Y', -- wValue - nvarchar(3000)
	    'SYS',  -- wType - varchar(10)
	    0,   -- wCompNo - int
	    0,   -- wIsEditByUser - smallint
	    ''   -- wLocationGrp - varchar(15)
	    )
END

--OP#36187,營運代理佣金率及SMS修改
--1.insert data into RollsMary_Operate.dbo.mLookUp
IF NOT EXISTS(SELECT 1 FROM RollsMary_Operate.dbo.mLookUp WHERE wType = 'COMM' AND wCode = '7')
BEGIN
	INSERT INTO RollsMary_Operate.dbo.mLookUp
	(
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
	)
	VALUES
	(   'COMM',            -- wType - varchar(15)
		'7',            -- wCode - varchar(30)
		1,             -- wSeqNo - smallint
		N'1100',           -- wTitle - nvarchar(50)
		N'B數代理佣金',           -- wDescr - nvarchar(500)
		'Y',            -- wActive - char(1)
		1000000251,             -- wUpdBy - bigint
		'2020-01-13 00:00:00.0000000', -- wUpdDt - datetime2(7)
		N'',           -- wUserLineGrp - nvarchar(10)
		NULL,            -- wParentCode - varchar(15)
		'N',            -- wCanEdit - char(1)
		'Y'             -- wCanSelect - char(1)
		)
END

IF NOT EXISTS(SELECT 1 FROM RollsMary_Operate.dbo.mLookUp WHERE wType = 'COMMTYPEDAY' AND wCode = '7')
BEGIN
	INSERT INTO RollsMary_Operate.dbo.mLookUp
	(
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
	)
	VALUES
	(   'COMMTYPEDAY',            -- wType - varchar(15)
		'7',            -- wCode - varchar(30)
		6,             -- wSeqNo - smallint
		N'30',           -- wTitle - nvarchar(50)
		NULL,           -- wDescr - nvarchar(500)
		'Y',            -- wActive - char(1)
		1000000251,             -- wUpdBy - bigint
		'2020-02-03 00:00:00.0000000', -- wUpdDt - datetime2(7)
		N'',           -- wUserLineGrp - nvarchar(10)
		NULL,            -- wParentCode - varchar(15)
		'N',            -- wCanEdit - char(1)
		'Y'             -- wCanSelect - char(1)
		)
END

UPDATE lu
SET lu.wSeqNo = 99
FROM RollsMary_Operate.dbo.mLookup lu
WHERE lu.wType='COMMTYPEDAY' AND
	  lu.wCode = 6

UPDATE RollsMary_Operate.dbo.mLookUp
SET wTitle = 2.75
WHERE wType IN ('COMMTYPERATE','COMMTYPERATENEW') AND wCode = '7'

--2.update RollsMary.dbo.mSMSLexL1,mSMSLexL2
UPDATE RollsMary.dbo.mSMSLexL1
SET wTemplateValue = REPLACE(wTemplateValue,'<wCommRate10>','<w2CommRate10>')
WHERE wTemplateType IN('SMS_OPERATE_RM_OPEN','SMS_OPERATE_RM_OPENCONT','SMS_OPERATE_RM_ADDCAPITAL','SMS_OPERATE_RM_CLOSE','SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_SETTLE_CU') AND wLang = 'zh-TW' AND wRecipientType IN (3,5)

IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_OPERATE_RM_OPEN' AND wTemplateName = 'w2CommRate10')
BEGIN
	INSERT INTO RollsMary.dbo.mSMSLexL2
	(
	    wSMSLex2Id,
	    wTemplateType,
	    wLang,
	    wRecipientType,
	    wTemplateName,
	    wPreCondition,
	    wIfCondition,
	    wIfTrueTemplateValue,
	    wIfFalseTemplateValue,
	    wL2FunctionCall,
	    wL3FormatCode,
	    wPostPrependText,
	    wPostAppendText,
	    wRemarks,
	    wIfTrueTemplateFunctionCall,
	    wIfFalseTemplateFunctionCall,
	    wFinalTemplateFunctionCall
	)
	VALUES
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPEN',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPEN',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPEN',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPEN',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPENCONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPENCONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPENCONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_OPENCONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_ADDCAPITAL',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_ADDCAPITAL',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_ADDCAPITAL',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_ADDCAPITAL',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSE',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSE',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSE',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSE',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSECONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSECONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSECONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_CLOSECONT',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_SETTLE_CU',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_SETTLE_CU',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'w2CommRate10',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    N'opstatus.wCommType == "7"', -- wIfCondition - nvarchar(1000)
	    N'<wComm>', -- wIfTrueTemplateValue - nvarchar(1000)
	    N'<wCommRate10>', -- wIfFalseTemplateValue - nvarchar(1000)
	    N'', -- wL2FunctionCall - nvarchar(500)
	    NULL, -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_SETTLE_CU',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    3,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    ),
	(   NULL,   -- wSMSLex2Id - int
	    'SMS_OPERATE_RM_SETTLE_CU',  -- wTemplateType - varchar(50)
	    'zh-TW',  -- wLang - varchar(10)
	    5,   -- wRecipientType - int
	    'wComm',  -- wTemplateName - varchar(50)
	    NULL, -- wPreCondition - nvarchar(1000)
	    NULL, -- wIfCondition - nvarchar(1000)
	    NULL, -- wIfTrueTemplateValue - nvarchar(1000)
	    NULL, -- wIfFalseTemplateValue - nvarchar(1000)
	    N'opstatus.wComm', -- wL2FunctionCall - nvarchar(500)
	    N'###0.####', -- wL3FormatCode - nvarchar(100)
	    NULL, -- wPostPrependText - nvarchar(50)
	    NULL, -- wPostAppendText - nvarchar(50)
	    NULL, -- wRemarks - nvarchar(200)
	    NULL, -- wIfTrueTemplateFunctionCall - nvarchar(200)
	    NULL, -- wIfFalseTemplateFunctionCall - nvarchar(200)
	    NULL  -- wFinalTemplateFunctionCall - nvarchar(200)
	    )
END