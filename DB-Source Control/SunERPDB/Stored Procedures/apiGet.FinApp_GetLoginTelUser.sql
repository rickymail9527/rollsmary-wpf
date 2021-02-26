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
										   @pAppsId = '92dfa959b3e14251fc65f93dcc963f22ea8f5d4f0b98777964e9cef664aebda4|ios'

*/
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppsId VARCHAR(80)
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
					alid.LoginStatus = 'SUCCESS')
	BEGIN
		SET @sIsFirstLogin = 'N'
	END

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
		mlu.wTitle AS AuthIdentityLookup
	FROM Rollsmary.dbo.eUsrSMSTel eust
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn AND ma.wStatus = 'A'
	OUTER APPLY (
		SELECT TOP(1)
			wTitle
		FROM RollsMary.dbo.mLookUp pmlu 
		WHERE pmlu.wType = 'AUTH_IDENT'
		AND ISNULL(pmlu.wCode, '') <> ''
		AND CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END = ma.wType AND CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END = ISNULL(ma.wAuthIdentity, '')
	) mlu
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
		  eust.wDialCode = @pDialCode AND
		  eust.wTel = @pTel AND
		  eust.wType IN ('AGENT','AUTH') AND
		  eust.wStatus <> 'T'
	
END

GO
