SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsr] (
	@pUsrID VARCHAR(14),
	@pLineGrp NVARCHAR(20),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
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
			wCheckActionMode,
			wTelExt
		FROM dbo.mUsr u
		WHERE (
				u.wUsrId = @pUsrID
				OR @pUsrID = ''
				)
			AND (
				u.wLineGrp = @pLineGrp
				OR @pLineGrp = N''
				)
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wCrtDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
GO
