SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsr_Queue] (
	@pStatus VARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		RowID,
	    wCompNo,
	    wCageCodeIn,
	    wUsrId,
	    wPass,
	    wRoleCd,
	    wTitle,
	    wCName,
	    wName,
	    wEmail,
	    wLineGrp,
	    wStatus,
	    wLstLogin,
	    wLstFailed,
	    wFailCnt,
	    wCrtBy,
	    wCrtDt,
	    wUpdBy,
	    wUpdDt,
	    wTerminationDate,
	    wActionCode,
	    wDept,
	    wSysLang,
	    wACExpiryDate,
	    wPwdExpiryDate,
	    wStaffSMS,
	    wDomain,
	    wUserDefActionCode,
	    wStaffCardActionCode,
	    wCardActCodeCrtDt,
	    wCheckActionMode,
	    wSMSOption,
	    wSMSTelCountryCode,
	    wSMSTel,
	    wPrivateTelCountryCode,
	    wPrivateTel,
	    wAutoCheck,
	    wTelExt,
	    wIDNo,
	    wSex,
	    wADAccount,
	    wNickName,
	    wDeskTel,
	    wAutoCheck_SUNPPL,
		mu.wIsLDAP
	FROM dbo.mUsr AS mu
	WHERE mu.wStatus = @pStatus
	AND ISNULL(mu.wIsLDAP,'N') = 'Y'

END
GO
