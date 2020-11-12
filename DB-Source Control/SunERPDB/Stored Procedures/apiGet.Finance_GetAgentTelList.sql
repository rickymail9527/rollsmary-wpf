SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentTelList]
(
/*
	15.1 .Get Agent Tel List  BO 獲取戶口的電話列表

	EXEC [apiGet].[Finance_GetAgentTelList] @pType = '', @pStatus = '', @pSearchOption = N'131', @pPageNo = 1, @pPageSize = 10, @pTotalCount = 0 
*/
	@pType			VARCHAR(50),	-- AUTH, AGENT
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

	DECLARE @sNow					DATETIME2 = dbo.fnUTC8Now(),
			@sTempPWDTimeout		INT,
			@sLoginOTPTimeout		INT,
			@sOTPTimeout     		INT

	SELECT @sTempPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'TEMP_PWD_TIMEOUT'
	SELECT @sLoginOTPTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'LOGIN_ONE_TIME_PWD_TIMEOUT'
	SELECT @sOTPTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_TIMEOUT'


	----DBML----
	IF 1 = 0 BEGIN
		SELECT			ISNULL(eust.wSeq, 0) AS wSeq,			ISNULL(eust.wCountryCode, '') AS wCountryCode,			ISNULL(eust.wDialCode, '') AS wDialCode,			ISNULL(eust.wTel, '') AS wTel,			ma.wAgentCodeIn,			CASE WHEN ali.SysStatus = 'T' THEN 'T' WHEN ali.AgentCodeIn IS NULL THEN 'I' ELSE 'A' END AS AppsStatus,			ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,			ISNULL(ali.SysStatus, 'T') AS SysStatus,			CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,			ma.wAgentCode_Old,			ma.wAgentCode,			ma.wCName,			ma.wType,			ma.wAuthIdentity,			ma.wSex,			ma.wStatus AS wAccountStatus,			ma.wAccountType,			CASE WHEN ISNULL(faaat_reset.RecStatus, '') <> 'O' THEN 'N' ELSE 'Y' END AS IsResetPW,			ISNULL(faaat_reset.RowID, 0) AS RequestId,			CONVERT(VARCHAR(50), '')  AS LastOTPProcessType		FROM RollsMary.dbo.mAgent ma		LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		LEFT JOIN SUNERP.dbo.FinanceAppsLoginInfo ali ON ali.AgentCodeIn = eust.wAgentCodeIn AND ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
		OUTER APPLY(
			SELECT TOP (1) aaat.RowID, aaat.RecStatus FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat WHERE aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_RESET_AGENT_PW' AND aaat.DialCode = eust.wDialCode AND aaat.Tel = eust.wTel AND aaat.CrtTimestamp > DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow) ORDER BY aaat.CrtTimestamp DESC
		) faaat_reset
	END
	----DBML----

	IF ISNULL(@pType, '') = '' BEGIN		SET @pType = 'AGENT,AUTH'	END	IF ISNULL(@pStatus, '') = '' BEGIN		SET @pStatus = 'A,I,T'	END	IF @pSearchOption IS NULL BEGIN		SET @pSearchOption = N''	END	IF ISNULL(@pPageNo, 0) <= 0 BEGIN		SET @pPageNo = 1		SET @pPageSize = 2100000000	END	ELSE IF ISNULL(@pPageSize, 0) <= 0 BEGIN		SET @pPageSize = 20	END	SELECT		DENSE_RANK() OVER(ORDER BY ma.wAgentCodeIn) AS RowNumber,		ISNULL(eust.wSeq, 0) AS wSeq,		ISNULL(eust.wCountryCode, '') AS wCountryCode,		ISNULL(eust.wDialCode, '') AS wDialCode,		ISNULL(eust.wTel, '') AS wTel,		CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,		ma.wAgentCodeIn,		ma.wAgentCode_Old,		ma.wAgentCode,		ma.wCName,		ma.wType,		ma.wAuthIdentity,		ma.wSex,		ma.wStatus AS wAccountStatus,		ma.wAccountType	INTO #tempTable_mAgent_eUsrSMSTel	FROM RollsMary.dbo.mAgent ma	LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'	INNER JOIN string_split(@pType, ',') t ON ma.wType = t.value	INNER JOIN string_split(@pStatus, ',') s ON ma.wStatus = s.value	WHERE (		@pSearchOption = '' 		OR		(	ma.wAgentCode	              LIKE '%' + @pSearchOption + '%' 			OR ma.wAgentCode_Old          LIKE '%' + @pSearchOption + '%' 			OR ma.wCName                  LIKE '%' + @pSearchOption + '%'			OR eust.wDialCode + eust.wTel LIKE '%' + @pSearchOption + '%'		)	)	OPTION (RECOMPILE)	SELECT 		@pTotalCount = MAX(RowNumber)	FROM #tempTable_mAgent_eUsrSMSTel 	SELECT 		ttaust.RowNumber,		ttaust.wSeq,		ttaust.wCountryCode,		ttaust.wDialCode,		ttaust.wTel,		ttaust.wAgentCodeIn,		CASE WHEN ali.SysStatus = 'T' THEN 'T' WHEN ali.AgentCodeIn IS NULL THEN 'I' ELSE 'A' END AS AppsStatus,		ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,		ISNULL(ali.SysStatus, 'T') AS SysStatus,		ttaust.SunBinding,		ttaust.wAgentCode_Old,		ttaust.wAgentCode,		ttaust.wCName,		ttaust.wType,		ttaust.wAuthIdentity,		ttaust.wSex,		ttaust.wAccountStatus,		ttaust.wAccountType,		CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_RESET_AGENT_PW' AND faaat.StartDateTime > DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow) THEN 'Y' ELSE 'N' END AS IsResetPW,		ISNULL(faaat.RowID, 0) AS RequestId,		CASE WHEN faaat.PasswordType IN ('BO_TEMP_AGENT_PW', 'BO_RESET_AGENT_PW') THEN (IIF (faaat.StartDateTime > DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow), faaat.ProcessType, '')) 
		     WHEN faaat.ProcessType IN ('TEL_ONETIME_LOGIN','SET_AGENT_LOGIN_PW','APPS_TEL_FIRST_LOGIN','TEL_FORGOT_PASSWORD','AGENT_FORGOT_PASSWORD') THEN (IIF (faaat.StartDateTime > DATEADD(SECOND, -1 * @sLoginOTPTimeout, @sNow), faaat.ProcessType, '')) 
	         ELSE (IIF (faaat.StartDateTime > DATEADD(SECOND, -1 * @sOTPTimeout, @sNow), faaat.ProcessType, '')) END 			   AS LastOTPProcessType	FROM #tempTable_mAgent_eUsrSMSTel ttaust	LEFT JOIN SUNERP.dbo.FinanceAppsLoginInfo ali ON ali.AgentCodeIn = ttaust.wAgentCodeIn AND ali.DialCode = ttaust.wDialCode AND ali.Tel = ttaust.wTel AND ali.IsActive = 'Y'	OUTER APPLY(
			SELECT TOP (1) aat.RowID, aat.PasswordType, aat.ProcessType, aatd.StartDateTime
			FROM SUNERP.dbo.FinanceAppsApiAuthTran aat 
			INNER JOIN SUNERP.dbo.FinanceAppsApiAuthTranDtl aatd ON aat.RowID = aatd.RefRowID  AND aatd.ProcessID = 'REQUEST'
			WHERE aat.DialCode = ttaust.wDialCode AND aat.Tel = ttaust.wTel AND (aat.AgentCodeIn = ttaust.wAgentCodeIn OR aat.AgentCodeIn = '') AND aat.RecStatus = 'O'
			ORDER BY aatd.StartDateTime DESC
	) faaat	WHERE ttaust.RowNumber > (@pPageNo - 1) * @pPageSize AND ttaust.RowNumber <= (@pPageNo * @pPageSize)	ORDER BY ttaust.RowNumber, ttaust.wSeq, ttaust.wTel	DROP TABLE IF EXISTS #tempTable_mAgent_eUsrSMSTel
END
GO
