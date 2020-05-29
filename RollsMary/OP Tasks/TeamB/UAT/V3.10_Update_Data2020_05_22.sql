
IF NOT EXISTS(SELECT * FROM SUNERP.dbo.LookUpItem AS lui WHERE lui.RecType IN('ACCTYPE_SPEC_APPROVAL_TYPE','ACCTYPE_SPEC_APPROVAL_DN_TYPE'))
BEGIN
	INSERT INTO SUNERP.dbo.LookUpItem(RecType, RecCode, SeqNo, Title, RecDesc, RecStatus, UpdBy, UpdDT, UserLineGrp, ParentCode, CanEdit, CanSelect)
		VALUES
		('ACCTYPE_SPEC_APPROVAL_TYPE', 'INTERNAL_CONDITION', 1, N'內部條件', N'INTERNAL_CONDITION  內部條件', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' ), 
		('ACCTYPE_SPEC_APPROVAL_TYPE', 'HUAGE_APPROVA', 2, N'華哥特批', N'HUAGE_APPROVA 華哥特批  ', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' ), 
		('ACCTYPE_SPEC_APPROVAL_TYPE', 'SYS_FIX', 3, N'系統修復', N'SYS_FIX系統修復 ', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' ), 
		( 'ACCTYPE_SPEC_APPROVAL_TYPE', 'TRY_LEVEL', 4, N'体驗層級', N'TRY_LEVE体驗層級 ', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' ), 
		('ACCTYPE_SPEC_APPROVAL_DN_TYPE', 'DN_SYS_FIX', 1, N'系統修復', N'DN_SYS_FIX 系統修復 ', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' ), 
		( 'ACCTYPE_SPEC_APPROVAL_DN_TYPE', 'DN_INTERNAL_REQ', 2, N'內部要求', N'DN_INTERNAL_REQ 內部要求 ', 'A', 0, N'2020-05-15T16:17:28.1643974', N'', '', 'N', 'Y' )
END





IF NOT EXISTS(SELECT 1 FROM rollsmary.dbo.mFunction WHERE wFunctionCd = 'POPUPAGENTACCTYPEIMPORTPREVIEW') BEGIN
	INSERT INTO rollsmary.dbo.mFunction(wFunctionCd,wParentCd,wNamespace,wActionType,wStatus,wDllName,wSort,wChkStaffCard,wChkActionCode,wChkAuthStaffCard,wChkAuthActionCode,wChkIVR,wIsKeepLog,wReqAgentLock,wDesc)
	SELECT 'POPUPAGENTACCTYPEIMPORTPREVIEW','POPUPAGENTACCOUNTTYPEDTL','RollsMary.Agent.View.Popup.PopUpAgentAccTypeImportPreviewView','UPDATE','A','RollsMary.Agent.dll',1,'Y','N','N','N','N','Y','N',N''
END


UPDATE dbo.mParam  SET wParamName ='pSearchType={0}&pDayIssueInterest={1}&pVoucherNo={2}&pShowPJHold={3}&pShowStoreHoldM={4}'  WHERE wFunctionCd ='CHIPSTORE2RPT' AND wParamType = 'UC_DEPS_D'

UPDATE dbo.mParam  SET wParamName ='pSearchType={0}&pDayIssueInterest={1}&pVoucherNo={2}&pShowPJHold={3}&pShowStoreHoldM={4}' WHERE wFunctionCd ='CHIPSTORE1RPT' AND wParamType = 'UC_DEPS_V'

UPDATE  dbo.mParam  SET wParamName ='pType={0}&pDayIssueInterest={1}&pVoucherNo={2}&pShowPJHold={3}&pShowStoreHoldM={4}',wParamType ='UC_DEPS_D',wSourceType=NULL,wSource=NULL,wSort=6  WHERE wFunctionCd='RCHIPTRANRPT' AND wLabelName='global_txtSearchType'


IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mQueProcsGroup WHERE wGroupCode = 'DAILY_RECAL')
BEGIN
	INSERT INTO RollsMary.dbo.mQueProcsGroup
	(
		wGroupCode,
		wProcsType,
		wStatus,
		wProcsTypeDesc,
		wUpdDt
	)
	VALUES
	(   'DAILY_RECAL',           -- wGroupCode - varchar(20)
		'RECAL_CHIPTRAN_FOR_INT',           -- wProcsType - varchar(50)
		'A',           -- wStatus - varchar(3)
		N'每天生成方便存款回贈計算的記錄',          -- wProcsTypeDesc - nvarchar(500)
		'2020-04-30 00:00:00.0000000' -- wUpdDt - datetime2(7)
		)
END


UPDATE [SUNERP].[dbo].[SMSLexL1] SET wTemplateValue = N'太陽城集團尊華會會員轉碼里程數據：
截至<wDate>，您的戶口<wAgentCode> <wAgentCName>
<wAccountTypeName>

全月轉碼數 ：
<wRollAmt_Str><w2NextLine><w2AccountTypeToUpDown><w2NextLine>
轉碼詳情可於手機應用程式太陽城查數易查詢
http://bit.ly/2MGnh8u' WHERE wTemplateType = 'ROLLINGDAILY_V3' AND wRecipientType = 5


IF NOT EXISTS(SELECT 1 FROM [SUNERP].[dbo].[SMSLexL2] WHERE wRecipientType = 5 AND wTemplateType = 'ROLLINGDAILY_V3' AND wTemplateName = 'wAgentCName') BEGIN
	INSERT INTO [SUNERP].[dbo].[SMSLexL2](wSMSLex2Id,wTemplateType,wLang,wRecipientType,wTemplateName,wPreCondition,wIfCondition,wIfTrueTemplateValue,wIfFalseTemplateValue,wL2FunctionCall,wL3FormatCode,wPostPrependText,wPostAppendText,wRemarks,wIfTrueTemplateFunctionCall,wIfFalseTemplateFunctionCall,wFinalTemplateFunctionCall)
	SELECT NULL,'ROLLINGDAILY_V3','zh-TW',5,'wAgentCName',NULL,NULL,NULL,NULL,N'DailyRoll.AgentCName',NULL,NULL,NULL,NULL,NULL,NULL,NULL 
END