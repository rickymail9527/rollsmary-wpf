Use RollsMary
-OP#35022  B數佣金設定按週期設定
--重要：還要設置DB Job， 在CreateSystemConfig   exec [util].[spaCreateSystemConfig] 'GEN_BPLAYSET'
UPDATE RollsMary.dbo.mBPlaySet  SET wYearMth = '202004' ,wUpdDt = GETDATE() WHERE wYearMth IS NULL


--OP#36757 權限修改加二次授權 FEATURE
--Update data:
UPDATE  mFunction SET wChkAuthStaffCard = 'Y' WHERE  wfunctioncd = 'ROLEDTL' AND wActionType = 'UPDATE'
UPDATE  mFunction SET wChkAuthStaffCard = 'Y' WHERE  wfunctioncd = 'USRDTL' AND wActionType = 'UPDATE'


--OP#36496 存碼細數表新增內部備註
IF NOT EXISTS(SELECT  * FROM dbo.mParam  WHERE wFunctionCd='CHIPSTORE1RPT' AND wLabelName='txtIsInternalRemark' )BEGIN
INSERT INTO dbo.mParam
(  wFunctionCd, wParamName,  wLabelName, wParamType, wDesc, wSourceType, wSource, wInputValidation,wIsNull, wInternalRemark,wHasAllOption,wSort)
VALUES
(  'CHIPSTORE1RPT', 'pIsInternalRemark={0}', 'txtIsInternalRemark', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'顯示內部備註', 'N', 3 )
END 


--OP#36389 尊悅卡內部條件報表優化(加報表UI加週期)
IF NOT EXISTS(SELECT 1 FROM  dbo.mParam WHERE  wFunctionCd ='RAGENTACCTYPEGINTERNALCONDRPT'  AND wInternalRemark =N'週期')BEGIN
INSERT INTO dbo.mParam
( wFunctionCd,  wParamName, wLabelName,wParamType,wDesc, wSourceType, wSource,wInputValidation, wIsNull, wInternalRemark, wHasAllOption, wSort)
VALUES (  'RAGENTACCTYPEGINTERNALCONDRPT', 'pYearMth={0}', 'wYearMth', 'UC_DATE', N'', NULL, NULL, NULL, 'N', N'週期', 'N', 3 )
END

--OP#35293 新會籍MD,VIP升級保持身份報表
IF NOT EXISTS(SELECT 1 FROM dbo.mParam WHERE wFunctionCd = 'RACCTYPEWILLUPDNRPT') BEGIN
	INSERT INTO dbo.mParam(wFunctionCd,wParamName,wLabelName,wParamType,wDesc,wSourceType,wSource,wInputValidation,wIsNull,wInternalRemark,wHasAllOption,wSort)
	SELECT 'RACCTYPEWILLUPDNRPT','pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}&pAgentCode={3}','global_txtAgent','UC_AGENT',N'',NULL,NULL,NULL,'Y',N'戶口','N',1 UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pDate={0}','txtQueryDate','DATEPICKER',N'',NULL,NULL,NULL,'N',N'日期','N',2  UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pSearchType={0}','global_txtSearchType','LISTBOX',N'','APP','RollsMary.Report.Helpers.RptOptionLst.AccTypeWillUpDnLst',NULL,'Y',N'搜尋類型','N',3 UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','pIncludeInactiveAgent={0}','txtIncludeInactiveAccount','CHECKBOX',N'',NULL,NULL,NULL,'N',N'連不活躍戶口','N',4 
END

IF NOT EXISTS(SELECT 1 FROM dbo.mFunction WHERE wFunctionCd = 'RACCTYPEWILLUPDNRPT') BEGIN
	INSERT INTO dbo.mFunction(wFunctionCd,wParentCd,wNamespace,wActionType,wStatus,wDllName,wSort,wChkStaffCard,wChkActionCode,wChkAuthStaffCard,wChkAuthActionCode,wChkIVR,wIsKeepLog,wReqAgentLock,wDesc)
	SELECT 'RACCTYPEWILLUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll',3,'Y','N','N','N','N','Y','N',N'' UNION ALL
	SELECT 'RACCTYPEWILLUPDNRPT','ACCOUNTRPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll',3,'N','N','N','N','N','Y','N',N'' 
END


--OP#31884 [Mary] J11及J12博彩佣金報表優化(加V2， 原報表保留)
IF NOT EXISTS (SELECT * FROM dbo.mFunction WHERE wFunctionCd  = 'RGAMINGCOMMISRPTV2')
BEGIN
	INSERT INTO dbo.mFunction
	( wFunctionCd,  wParentCd,   wNamespace,   wActionType,   wStatus,  wDllName,   wSort,  wChkStaffCard,  wChkActionCode, wChkAuthStaffCard, wChkAuthActionCode,  wChkIVR, wIsKeepLog, wReqAgentLock,wDesc)
	VALUES
	( 'RGAMINGCOMMISRPTV2', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'EXPORT', 'A', 'RollsMary.Report.dll', 2, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'' ), 
	( 'RGAMINGCOMMISRPTV2', 'GAMINGCOMMISSIONRPT', 'RollsMary.Report.View.ReportSummaryView', 'REPORT', 'A', 'RollsMary.Report.dll', 2, 'N', 'N', 'N', 'N', 'N', 'Y', 'N', N'' )
END


IF NOT EXISTS(SELECT * FROM dbo.mParam WHERE wFunctionCd = 'RGAMINGCOMMISRPTV2' ) 
BEGIN
	INSERT INTO dbo.mParam(wFunctionCd,wParamName,wLabelName,wParamType,wDesc,wSourceType,wSource,wInputValidation,wIsNull,wInternalRemark,wHasAllOption,wSort)
	VALUES
	( 'RGAMINGCOMMISRPTV2', 'pCompNo={0}', 'wForCompNo', 'COMBOBOX', N'', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.CompanyLst', NULL, 'N', N'公司', 'N', 1 ), 
	(  'RGAMINGCOMMISRPTV2', 'pYearMth={0}', 'wYearMth', 'UC_DATE', N'', NULL, NULL, NULL, 'N', N'週期', 'N', 1  ), 
	(  'RGAMINGCOMMISRPTV2', 'pIncludeInactiveAccount={0}', 'txtIncludeInactiveAccount', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'連不活躍戶口', 'N', 2  ), 
	(  'RGAMINGCOMMISRPTV2', 'pOnlyGreaterThanMaxComm={0}', 'txtOnlyGreaterThanMaxComm', 'CHECKBOX', N'', NULL, NULL, NULL, 'N', N'佣金比率大於1.25%', 'N', 3 )
END




