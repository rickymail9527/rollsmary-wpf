SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentTelList]
(
/*
	15.1 .Get Agent Tel List  BO 獲取戶口的電話列表

	EXEC [apiGet].[FinApp_GetAgentTelList] @pType = '', @pAuthIdentity = '', @pStatus = '', @pSearchOption = N'131', @pPageNo = 1, @pPageSize = 10, @pTotalCount = 0 
	EXEC [apiGet].[FinApp_GetAgentTelList] @pType = '', @pAuthIdentity = '', @pStatus = '', @pSearchOption = N'AA1', @pPageNo = 1, @pPageSize = 20, @pTotalCount = 0 
	EXEC [test].[FinApp_GetAgentTelList] @pType = '', @pAuthIdentity = '', @pStatus = '', @pSearchOption = N'AA1', @pPageNo = 1, @pPageSize = 20, @pTotalCount = 0 
*/
	@pType			VARCHAR(50),	-- AUTH, AGENT
	@pAuthIdentity  VARCHAR(100),   -- Have value when @pType = 'AUTH'
	@pStatus		VARCHAR(10),    -- A, I, T
	@pSearchOption  NVARCHAR(50),   -- Search for wAgentCode/ wAgentCode_Old/ wCName/ wDialCode+wTel, cannot be empty
	@pPageNo        INT,
	@pPageSize      INT,
	@pTotalCount	INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sNow					DATETIME2 = dbo.fnUTC8Now()

	----DBML----
	IF 1 = 0 BEGIN
		SELECT
			ISNULL(eust.wSeq, 0) AS wSeq,
			ISNULL(eust.wCountryCode, '') AS wCountryCode,
			ISNULL(eust.wDialCode, '') AS wDialCode,
			ISNULL(eust.wTel, '') AS wTel,
			ma.wAgentCodeIn,
			CASE WHEN ali.SysStatus = 'T' THEN 'T' WHEN ali.CrtTimestamp IS NULL THEN 'I' ELSE 'A' END AS AppsStatus,
			ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,
			ISNULL(ali.SysStatus, 'T') AS SysStatus,
			CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,
			ma.wAgentCode_Old,
			ma.wAgentCode,
			ma.wCName,
			ma.wType,
			ma.wAuthIdentity,
			ma.wSex,
			ma.wStatus AS wAccountStatus,
			ma.wAccountType,
			CASE WHEN ISNULL(faaat_reset.RecStatus, '') <> 'O' THEN 'N' ELSE 'Y' END AS IsResetPW,
			CASE WHEN ISNULL(faaat_reset.RecStatus, '') <> 'O' THEN 'N' ELSE 'Y' END AS IsTempPW,
			ISNULL(faaat_reset.RowID, 0) AS RequestId,
			CONVERT(VARCHAR(50), '')  AS LastOTPProcessType,
			'N' AS HaveApplication
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON  ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
		OUTER APPLY(
			SELECT TOP (1) aaat.RowID, aaat.RecStatus FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat WHERE aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_RESET_AGENT_PW' AND aaat.DialCode = eust.wDialCode AND aaat.Tel = eust.wTel ORDER BY aaat.CrtTimestamp DESC
		) faaat_reset
	END
	----DBML----

	IF ISNULL(@pType, '') = '' BEGIN
		SET @pType = ''
	END
	IF ISNULL(@pAuthIdentity, '') = '' BEGIN
		SET @pAuthIdentity = ''
	END
	IF ISNULL(@pStatus, '') = '' BEGIN
		SET @pStatus = 'A,I,T'
	END
	IF @pSearchOption IS NULL BEGIN
		SET @pSearchOption = N''
	END
	IF ISNULL(@pPageNo, 0) <= 0 BEGIN
		SET @pPageNo = 1
		SET @pPageSize = 2100000000
	END
	ELSE IF ISNULL(@pPageSize, 0) <= 0 BEGIN
		SET @pPageSize = 20
	END

	IF @pType = '' AND @pAuthIdentity = '' BEGIN
		SET @pType = 'AGENT,AUTH'
	END

	SELECT
		DENSE_RANK() OVER(ORDER BY  mlu.wSeqNo, ma.wAgentCodeIn, eust.RowID) AS RowNumber,
		ISNULL(eust.wSeq, 0) AS wSeq,
		ISNULL(eust.wCountryCode, '') AS wCountryCode,
		ISNULL(eust.wDialCode, '') AS wDialCode,
		ISNULL(eust.wTel, '') AS wTel,
		CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,
		ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wCName,
		ma.wType,
		ma.wAuthIdentity,
		ma.wSex,
		ma.wStatus AS wAccountStatus,
		ma.wAccountType,
		mlu.wSeqNo
	INTO #tempTable_mAgent_eUsrSMSTel
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	INNER JOIN RollsMary.dbo.mLookUp mlu ON mlu.wCode = CASE WHEN ma.wType = 'AGENT' THEN ma.wType ELSE ma.wAuthIdentity END AND mlu.wType = 'AUTH_IDENT'
	INNER JOIN string_split(@pType, ',') t ON ma.wType = t.value
	INNER JOIN string_split(@pStatus, ',') s ON ma.wStatus = s.value
	WHERE ma.wAgentLevel >= 3
	AND (@pAuthIdentity = '' OR ISNULL(ma.wAuthIdentity, '') = @pAuthIdentity)
	AND (
		@pSearchOption = '' 
		OR
		(	ma.wAgentCode	              LIKE '%' + @pSearchOption + '%' 
			OR ma.wAgentCode_Old          LIKE '%' + @pSearchOption + '%' 
			OR ma.wCName                  LIKE '%' + @pSearchOption + '%'
			OR eust.wDialCode + eust.wTel LIKE '%' + @pSearchOption + '%'
		)
	)

	OPTION (RECOMPILE)

	



	SELECT 
		ttmaeust.wAgentCodeIn,
		COUNT(aa.RowID) AS ApplicationCount
	INTO #tmpAgentApplicationCount
	FROM dbo.AgentApplication aa
	INNER JOIN #tempTable_mAgent_eUsrSMSTel ttmaeust
		ON aa.AgentCodeIn = ttmaeust.wAgentCodeIn
	WHERE 
		aa.RecType = 'ACCTINFO_APP'
		AND aa.RecStatus IN ('W', 'P', 'A', 'F')
	GROUP BY ttmaeust.wAgentCodeIn
	
	SELECT 
		ttaust.RowNumber,
		ttaust.wSeq,
		ttaust.wCountryCode,
		ttaust.wDialCode,
		ttaust.wTel,
		ttaust.wAgentCodeIn,
		CASE WHEN ali.SysStatus = 'T' THEN 'T' WHEN ali.CrtTimestamp IS NULL THEN 'I' ELSE 'A' END AS AppsStatus,
		ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,
		ISNULL(ali.SysStatus, 'T') AS SysStatus,
		ttaust.SunBinding,
		ttaust.wAgentCode_Old,
		ttaust.wAgentCode,
		ttaust.wCName,
		ttaust.wType,
		ttaust.wAuthIdentity,
		ttaust.wSex,
		ttaust.wAccountStatus,
		ttaust.wAccountType,
		CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_RESET_AGENT_PW' THEN 'Y' ELSE 'N' END AS IsResetPW,
		CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_TEMP_AGENT_PW' THEN 'Y' ELSE 'N' END AS IsTempPW,
		ISNULL(faaat.RowID, 0) AS RequestId,
		faaat.ProcessType AS LastOTPProcessType,
		CASE WHEN ISNULL(taac.ApplicationCount, 0) > 0 THEN 'Y' ELSE 'N' END AS HaveApplication,
		ttaust.wSeqNo	
	FROM #tempTable_mAgent_eUsrSMSTel ttaust
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = ttaust.wDialCode AND ali.Tel = ttaust.wTel AND ali.IsActive = 'Y'
	LEFT JOIN #tmpAgentApplicationCount taac ON taac.wAgentCodeIn = ttaust.wAgentCodeIn
	OUTER APPLY(
			SELECT TOP (1) aat.RowID, aat.PasswordType, aat.ProcessType, aatd.StartDateTime
			FROM SUNERP.dbo.FinanceAppsApiAuthTran aat 
			INNER JOIN SUNERP.dbo.FinanceAppsApiAuthTranDtl aatd ON aat.RowID = aatd.RefRowID  AND aatd.ProcessID = 'REQUEST'
			WHERE aat.DialCode = ttaust.wDialCode AND aat.Tel = ttaust.wTel AND (aat.AgentCodeIn = ttaust.wAgentCodeIn OR aat.AgentCodeIn = '') AND aat.RecStatus = 'O'
			ORDER BY aatd.StartDateTime DESC
	) faaat
	WHERE ttaust.RowNumber > (@pPageNo - 1) * @pPageSize AND ttaust.RowNumber <= (@pPageNo * @pPageSize)
	ORDER BY ttaust.RowNumber

	SELECT @pTotalCount = COUNT(1)
	FROM #tempTable_mAgent_eUsrSMSTel ttaust
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = ttaust.wDialCode AND ali.Tel = ttaust.wTel AND ali.IsActive = 'Y'
	LEFT JOIN #tmpAgentApplicationCount taac ON taac.wAgentCodeIn = ttaust.wAgentCodeIn
	OUTER APPLY(
			SELECT TOP (1) aat.RowID, aat.PasswordType, aat.ProcessType, aatd.StartDateTime
			FROM SUNERP.dbo.FinanceAppsApiAuthTran aat 
			INNER JOIN SUNERP.dbo.FinanceAppsApiAuthTranDtl aatd ON aat.RowID = aatd.RefRowID  AND aatd.ProcessID = 'REQUEST'
			WHERE aat.DialCode = ttaust.wDialCode AND aat.Tel = ttaust.wTel AND (aat.AgentCodeIn = ttaust.wAgentCodeIn OR aat.AgentCodeIn = '') AND aat.RecStatus = 'O'
			ORDER BY aatd.StartDateTime DESC
	) faaat

	DROP TABLE IF EXISTS #tempTable_mAgent_eUsrSMSTel
END
GO
