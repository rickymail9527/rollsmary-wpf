SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMUsrById]
	@pRowId BIGINT
AS
BEGIN
	SELECT 
		RowID,
		wCompNo,
		wCageCodeIn AS bCageCodeIn,
		wUsrId AS bUsrId,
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
		wDomain
	FROM mUsr WHERE RowID = @pRowId
END
GO
