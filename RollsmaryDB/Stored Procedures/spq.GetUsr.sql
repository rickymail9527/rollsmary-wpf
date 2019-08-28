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

	WITH cteUsr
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
	cteTeam AS (
		SELECT t.wUsrRID, min(t.wTeamRID) AS wTeamRid
		FROM cteUsr u
		INNER JOIN eTeamMembers t
		ON  u.RowID = t.wUsrRID
		WHERE t.wStatus ='A' AND t.wYearMth =''
		Group BY t.wUsrRID
	),
	cteData AS (
		SELECT u.*, tm.wTeamRid, t.wName AS wTeamName
		FROM cteUsr u
		LEFT JOIN cteTeam tm
		ON tm.wUsrRID = u.RowID
		LEFT JOIN mTeam t
		ON t.RowID = tm.wTeamRid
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
