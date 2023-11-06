SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMUser_WebApi]
(
	@pStatus varchar(10)='',
	@pRoleCd varchar(15),
	@pLineGrp nvarchar(10)
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON;

	SELECT RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy,
		 wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept, wSysLang, wACExpiryDate, wPwdExpiryDate, wStaffSMS, wDomain, wUserDefActionCode, 
		 wStaffCardActionCode, wCardActCodeCrtDt
	FROM dbo.mUsr mu 
	WHERE 
		(mu.wRoleCd = @pRoleCd OR @pRoleCd = '' OR mu.wRoleCd LIKE '%'+ @pRoleCd +'%') 
		AND (mu.wStatus = @pStatus OR @pStatus = '')
		AND (mu.wLineGrp = @pLineGrp OR @pLineGrp = '');

END
GO
