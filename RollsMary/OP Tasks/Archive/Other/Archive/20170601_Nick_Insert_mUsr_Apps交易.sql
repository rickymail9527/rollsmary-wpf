IF (SELECT COUNT(*) FROM dbo.mUsr mu WHERE mu.RowID = 100000001) = 0 BEGIN
INSERT INTO dbo.mUsr 
( RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus,
	wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept,
	wSysLang, wACExpiryDate, wPwdExpiryDate, wStaffSMS, wDomain, wUserDefActionCode, wStaffCardActionCode,
	wCardActCodeCrtDt, wCheckActionMode, wSMSOption, wSMSTel, wPrivateTel, wAutoCheck, wTelExt, wIDNo, wSex,
	wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount )
select	
	100000001, 10, '1000000001', 'SYSTEM', 'CdNY+4jlGz5ihpA6zDhsjdKM6Vc=', 'Administrator', N'Administrator 01', N'Apps¥æ©ö', N'Apps Payment', N'', N'', 'ACTIVE', NULL, NULL, 0, 0, null, 0, SYSDATETIME(), 
			NULL, 'zkIlnFsiZ7ahF+6RAF/Zuw==', 'IT', 'zh-TW', '2026-12-15', '2026-12-15', '', '', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'N', '', NULL, '', '', '', ''
END
