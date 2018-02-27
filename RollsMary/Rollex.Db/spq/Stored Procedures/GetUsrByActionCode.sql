CREATE PROCEDURE [spq].[GetUsrByActionCode]
	@pActionCode AS varchar(64)
AS
BEGIN
SELECT RowID, wCompNo, wCageCodeIn, wUsrId,wPass, wRoleCd, wTitle, wCName, wName, 
		wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, 
		wUpdDt, wTerminationDate,wActionCode, wDept, wSysLang, wACExpiryDate, wPwdExpiryDate, wStaffSMS, wDomain, wUserDefActionCode 
	FROM  dbo.mUsr
	WHERE wActionCode = @pActionCode;
END
