SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetLoginTelAgentList]
(
/*
	Remark: OP#36912,Finance API, 獲取登錄電話相關戶口的信息，因為密碼是單向加密，所以需要去Server判斷

	EXEC [apiGet].[Finance_GetLoginTelAgentList] @pDialCode = '853',      
											    @pTel = '66660000',
												@pAgentCodeIn = '1000010856',
												@pAppsId = ''
*/
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pAppsId VARCHAR(80)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIsFirstLogin VARCHAR(1) = 'Y'

	DECLARE @vRtn TABLE (
		ParentAgentCodeIn	VARCHAR(14),
		ParentAgentCode_Old NVARCHAR(20),
		ParentAgentCode		NVARCHAR(20),
		ParentAgentCode_Display NVARCHAR(30),

		ParentAgentCName	NVARCHAR(50),
		ParentAgentType     VARCHAR(15),

		AgentCodeIn			VARCHAR(14),
		AgentCode_Old		NVARCHAR(20),
		AgentCode			NVARCHAR(20),
		AgentCode_Display   NVARCHAR(30),
		AgentCName			NVARCHAR(50),

		AccountType			VARCHAR(10),
		AccountTypeCName	NVARCHAR(50),
		Type				VARCHAR(50),
		AuthIdentity		VARCHAR(10),
		AppsStatus			VARCHAR(1),
		AppsPassword		VARCHAR(100),
		IsFirstLogin		VARCHAR(1),
		AppsPrivatePassword	VARCHAR(100),
		IsPrivatePwdSet		VARCHAR(1),
		IsAcceptAgreement   NVARCHAR(1),
		NeedSpecialOTP		NVARCHAR(1),
		InactiveLogout		VARCHAR(1),
		NeedAuth			VARCHAR(1),
		WrittenLang         VARCHAR(10)
	)

	IF EXISTS(SELECT 1
			  FROM dbo.FinanceAppsLoginInfoDtl alid
			  WHERE alid.AppsId = @pAppsId AND
					alid.DialCode = @pDialCode AND
					alid.Tel = @pTel AND
					alid.LoginStatus = 'SUCCESS')
	BEGIN
		SET @sIsFirstLogin = 'N'
	END

	INSERT INTO @vRtn
	(
		ParentAgentCodeIn,
		ParentAgentCode_Old,
		ParentAgentCode,
		ParentAgentCode_Display,
		ParentAgentCName,
		ParentAgentType,
	    AgentCodeIn,
	    AgentCode_Old,
	    AgentCode,
		AgentCode_Display,
	    AgentCName,
		AccountType,
		AccountTypeCName,
	    Type,
	    AuthIdentity,
		AppsStatus,
		AppsPassword,
		IsFirstLogin,
		AppsPrivatePassword,
		IsPrivatePwdSet,
		IsAcceptAgreement,
		NeedSpecialOTP,
		InactiveLogout,
		NeedAuth,
		WrittenLang
	)
	SELECT CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCodeIn WHEN (ma.wType = 'AUTH') THEN pma.wAgentCodeIn END,
		   CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCode_Old WHEN (ma.wType = 'AUTH') THEN pma.wAgentCode_Old END,
		   CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCode WHEN (ma.wType = 'AUTH') THEN pma.wAgentCode END,
		   CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCode_Display WHEN (ma.wType = 'AUTH') THEN pma.wAgentCode_Display END,
		   CASE WHEN (ma.wType = 'AGENT') THEN ma.wCName WHEN (ma.wType = 'AUTH') THEN pma.wCName END,
		   CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentType WHEN (ma.wType = 'AUTH') THEN pma.wAgentType END,
		   ma.wAgentCodeIn,
		   ma.wAgentCode_Old,
		   ma.wAgentCode,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wAccountType,
		   mlu.wTitle AS wAccountTypeCName,
		   ma.wType,
		   ma.wAuthIdentity,
		   CASE WHEN ali.SysStatus = 'T' THEN 'T' WHEN ali.AgentCodeIn IS NULL THEN 'I' ELSE 'A' END AS AppsStatus,
		   ali.AppsPassword,
		   @sIsFirstLogin,
		   ali.AppsPrivatePassword,
		   (CASE WHEN (ISNULL(ali.AppsPrivatePassword,'') <> '') THEN 'Y'
				ELSE 'N' END) AS IsPrivatePwdSet,
		   ISNULL(ali.AcceptAgreement,'N') AS IsAcceptAgreement,
		   ISNULL(ali.NeedSpecialOTP ,'N') AS NeedSpecialOTP,
		   ISNULL(ali.InactiveLogout ,'N') AS InactiveLogout,
		   ISNULL(ali.NeedAuth ,'N') AS NeedAuth,
		   ma.wWrittenLang
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.mAgent pma ON pma.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
	LEFT JOIN SUNERP.dbo.FinanceAppsLoginInfo ali ON ali.AgentCodeIn = eust.wAgentCodeIn AND ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
		  eust.wDialCode = @pDialCode AND
		  eust.wTel = @pTel AND
		  (eust.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND 
		  eust.wType IN ('AGENT','AUTH') AND
		  ma.wStatus = 'A' AND
		  ma.wType IN ('AGENT','AUTH') AND
		  eust.wStatus <> 'T'

	SELECT *
	FROM @vRtn vr
	
END









GO
