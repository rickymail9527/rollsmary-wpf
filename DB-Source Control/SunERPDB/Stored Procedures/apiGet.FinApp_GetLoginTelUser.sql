SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLoginTelUser]
(
/*
	Remark: OP#36912,Finance API, 獲取登錄電話相關戶口的信息，因為密碼是單向加密，所以需要去Server判斷

	EXEC [apiGet].[FinApp_GetLoginTelUser] @pDialCode = '852',      
										   @pTel = '12345678',
										   @pAppsId = '30DAEE0D-9176-4FFD-8054-1ABD3EE50046',
										   @pAgentCodeIn = '',
										   @pAppType = 'INTERNATIONAL'

*/
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppsId VARCHAR(80),
	@pAgentCodeIn VARCHAR(14) = '',
	@pAppType VARCHAR(20) = 'MACAU' --2021 Add AppType -kim 
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIsFirstLogin VARCHAR(1) = 'Y'

	IF EXISTS(SELECT 1
			  FROM dbo.FinAppLoginInfoDtl alid
			  WHERE alid.AppsId = @pAppsId AND
					alid.DialCode = @pDialCode AND
					alid.Tel = @pTel AND
					alid.LoginStatus = 'SUCCESS' AND
					alid.AppType = @pAppType --2021 Add AppType -kim 
					)
	BEGIN
		SET @sIsFirstLogin = 'N'
	END

	DECLARE
		@sMaxTermVer		INT = 0,
		@sCustomerTermVer	INT = -1,
		@sAgentCode			NVARCHAR(20)

	SELECT @sCustomerTermVer = ISNULL(MAX(fatl.TermsVer), -1) FROM dbo.FinAppTermsLog fatl
	WHERE 
		fatl.NickName = ''
		AND fatl.DialCode = @pDialCode
		AND fatl.Tel = @pTel

	SELECT @sMaxTermVer = ISNULL(MAX(fat.TermsVer), 0) FROM dbo.FinAppTerms fat
	WHERE fat.IsConfirm = 'Y'

	--Get all this agentcode agent
	IF (@pAgentCodeIn != '')
	BEGIN
		SELECT @sAgentCode = ma.wAgentCode
		FROM Rollsmary.dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
	END 

	 ;WITH
    agentCode AS
    (   SELECT AppAuthAgentCodeIn AS wAgentCodeIn,
               'APPAUTH' AS RecType,
               AppAuthDialCode AS wDialCode,
               AppAuthTel AS wTel
        FROM   dbo.SupremeAppAuthSettingDtl --OP#44724,新增APP 授權
        WHERE  AppAuthDialCode = @pDialCode
           AND AppAuthTel = @pTel
           AND RecStatus = 'A'
           AND (AppAuthAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
        UNION
        SELECT         eust.wAgentCodeIn, 'MARY' AS RecType, eust.wDialCode, eust.wTel
        FROM           RollsMary.dbo.eUsrSMSTel eust
            INNER JOIN RollsMary.dbo.mAgent ma
                       ON ma.wAgentCodeIn = eust.wAgentCodeIn AND ma.wStatus IN ( 'A', 'I' )
        WHERE          eust.wSMSGrp = 'TEL_GRP_APP'
                   AND eust.wDialCode = @pDialCode
                   AND eust.wTel = @pTel
                   AND eust.wType IN ( 'AGENT', 'AUTH' )
                   AND eust.wStatus <> 'T'
                   AND (ma.wAgentCode = @sAgentCode OR @pAgentCodeIn = ''))
	SELECT 
		CASE WHEN ali.SysStatus IN ('A', 'I', 'T') THEN ali.SysStatus ELSE 'I' END AS AppsStatus,
		@sIsFirstLogin AS IsFirstLogin,
		ali.AppsPassword,
		ali.AppsPrivatePassword,
		(CASE WHEN (ISNULL(ali.AppsPrivatePassword,'') <> '') THEN 'Y' ELSE 'N' END) AS IsPrivatePwdSet,
		ISNULL(ali.AcceptAgreement, 'N') AS IsAcceptAgreement,
		ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,
		ISNULL(ali.InactiveLogout, 'N') AS InactiveLogout,
		ISNULL(ali.NeedAuth, 'N') AS NeedAuth,
		ma.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Display AS AgentCode_Display,
		ma.wCName AS AgentCName,
        ma.wType AS [Type], 
		ISNULL(ma.wAuthIdentity, '') AS AuthIdentity,
		ISNULL(ma.wWrittenLang, 'HKG') AS WrittenLang,
		mlu.wTitle AS AuthIdentityLookup,
		CASE WHEN @sCustomerTermVer < @sMaxTermVer THEN 'Y' ELSE 'N' END AS NeedResignTC,
		CONVERT(VARCHAR(100), CONVERT(VARBINARY(50), REVERSE(@pTel + @pDialCode))) AS RoutingKeySuffix,
		ac.RecType--OP#44724,新增APP 授權
	FROM agentCode ac
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = ac.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = ac.wDialCode AND ali.Tel = ac.wTel AND ali.IsActive = 'Y' --AND ali.AppType = @pAppType
	OUTER APPLY (
		SELECT TOP(1)
			wTitle
		FROM RollsMary.dbo.mLookUp pmlu 
		WHERE pmlu.wType = 'AUTH_IDENT'
		AND ISNULL(pmlu.wCode, '') <> ''
		AND CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END = ma.wType AND CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END = ISNULL(ma.wAuthIdentity, '')
	) mlu
		  
END



GO
