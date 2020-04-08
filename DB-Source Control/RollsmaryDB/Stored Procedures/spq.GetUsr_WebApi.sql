SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsr_WebApi] (
	@pRowID BIGINT,
	@pFilterStr NVARCHAR(100),
	@pStatus VARCHAR(10),
	@pPageNumber INT = 1,
	@pPageSize INT = 20

	/*
		exec [spq].[GetUsr_WebApi] 0, '', 'ACTIVE', 1, 10
	*/
	)
AS
BEGIN
	DECLARE @sCnt INT = 0;

	SELECT @sCnt = COUNT(1)
	FROM dbo.mUsr mu
	WHERE (
			mu.RowID = @pRowID
			OR @pRowID = 0
			)
		AND (
			mu.wUsrId = @pFilterStr
			)
		AND (
			mu.wStatus = @pStatus
			OR @pStatus = ''
			)

	SELECT mu.RowID,
		@sCnt AS wTotRec,
		mu.wCompNo,
		mu.wCageCodeIn,
		mu.wUsrId,
		mu.wPass,
		mu.wRoleCd,
		mu.wTitle,
		mu.wCName,
		mu.wName,
		mu.wEmail,
		mu.wLineGrp,
		mu.wStatus,
		mu.wLstLogin,
		mu.wLstFailed,
		mu.wFailCnt,
		mu.wCrtBy,
		mu.wCrtDt,
		mu.wUpdBy,
		mu.wUpdDt,
		mu.wTerminationDate,
		mu.wActionCode,
		mu.wDept,
		mu.wSysLang,
		mu.wACExpiryDate,
		mu.wPwdExpiryDate,
		mu.wStaffSMS,
		mu.wDomain,
		mu.wUserDefActionCode,
		mu.wStaffCardActionCode,
		mu.wCardActCodeCrtDt,
		mu.wCheckActionMode,
		mu.wSMSOption,
		mu.wSMSTel,
		mu.wPrivateTel,
		mu.wAutoCheck
	FROM dbo.mUsr mu
	WHERE (
			mu.RowID = @pRowID
			OR @pRowID = 0
			)
		AND (
			mu.wUsrId = @pFilterStr
			)
		AND (
			mu.wStatus = @pStatus
			OR @pStatus = ''
			)
	ORDER BY mu.RowID DESC OFFSET (@pPageNumber - 1)  * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
