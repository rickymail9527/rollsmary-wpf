SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMUserByUsrId]
( -- wcf.GetUsrByUsrId(), 另外两个参数不用的忽略
	@pUsrId			varchar(15),
	@pLineGrp nvarchar(10) = null
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON

	Select RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp,
		wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode,
		wDept, wSysLang, wACExpiryDate, wPwdExpiryDate, wStaffSMS, wDomain, wUserDefActionCode, wStaffCardActionCode,
		wCardActCodeCrtDt, wCheckActionMode, wSMSOption, wSMSTelCountryCode, wSMSTel, wPrivateTelCountryCode, wPrivateTel,
		wAutoCheck, wTelExt, wIDNo, wSex, wADAccount 
	FROM dbo.mUsr mu 
	WHERE 
		(mu.wUsrId = @pUsrId)
	AND (mu.wLineGrp = @pLineGrp)
	
END
GO
