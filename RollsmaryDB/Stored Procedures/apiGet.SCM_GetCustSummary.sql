SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetCustSummary] (
	/*
		exec [apiGet].[SCM_GetCustSummary] N'', '', 0, 0, 'A', 1, 20
	*/
	@pSearchStr NVARCHAR(50),
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT,
	@pUpLvlCustomerRid BIGINT,
	@pStatus CHAR(1),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT mc.RowID,
			mc.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			mc.wCustCName,
			mc.wCustEName,
			mc.wNickName,
			mc.wStatus,
			mc.wTelbCustomerID,
			mc.wTelbSMS,
			mc.wTelbCurrCode,
			mc.wTelbWrittenLang,
			mc.wTelbBPlayRatio,
			mc.wTelbCustomerNumID,
			mc.wTelbShadowLoginID,
			mc.wCreateDateTime,
			mc.wRemark,
			(CASE WHEN (ett.wSysStage IN ('208', '209')) THEN 0 ELSE ett.wSessionID END) AS wSessionID
		FROM dbo.mCustomer mc
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mc.wAgentCodeIn
		LEFT JOIN dbo.eTelebetTran ett
			ON ett.wCustomerRid = mc.RowID
				AND ett.wStatus = 'O'
		WHERE (
				mc.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
			AND (
				mc.RowID = @pCustomerRid
				OR @pCustomerRid = 0
				)
			AND (
				mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
				OR @pUpLvlCustomerRid = 0
				)
			AND (
				mc.wStatus = @pStatus
				OR @pStatus = ' '
				)
			AND (
				mc.wTelbCustomerID LIKE '%' + @pSearchStr + '%'
				OR mc.wTelbCustomerNumID LIKE '%' + @pSearchStr + '%'
				OR mc.wCustCName LIKE N'%' + @pSearchStr + N'%'
				OR mc.wGameOpUserId LIKE '%' + @pSearchStr + '%'
				)
			AND mc.wIsTelbet = 'Y'
			AND mc.wTelbAcctVer = 2
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT mc.RowID,
		mc.wAgentCodeIn,
		mc.wAgentCode,
		mc.wAgentCode_Old,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		mc.wStatus,
		mc.wTelbCustomerID,
		mc.wTelbSMS,
		mc.wTelbCurrCode,
		mc.wTelbWrittenLang,
		mc.wTelbBPlayRatio,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wCreateDateTime,
		mc.wRemark,
		mc.wSessionID,
		cnt.wRecordCount
	FROM cteData AS mc,
		cteCnt AS cnt
	ORDER BY mc.wCreateDateTime DESC OFFSET(@pPageNumber - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
GO
