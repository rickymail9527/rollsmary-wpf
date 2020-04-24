SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMUserByUsrId_WebApi] (
	@pUsrId VARCHAR(15),
	@pLineGrp NVARCHAR(10),
	@pStatus VARCHAR(10)
	)
	WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON

	SELECT RowID,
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
		wCheckActionMode
	FROM dbo.mUsr mu
	WHERE (
			mu.wUsrId = @pUsrId
			OR @pUsrId = ''
			)
		AND (
			mu.wLineGrp = @pLineGrp
			OR @pLineGrp = ''
			)
		AND (
			mu.wStatus = @pStatus
			OR @pStatus = ''
			)
END
GO
