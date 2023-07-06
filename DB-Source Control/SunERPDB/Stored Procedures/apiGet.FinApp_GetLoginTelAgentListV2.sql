SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLoginTelAgentListV2]
(
/*
	EXEC [apiGet].[FinApp_GetLoginTelAgentListV2] @pDialCode = '853',      
											    @pTel = '66660000'
*/
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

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
        IsPrivatePwdSet		VARCHAR(1),
        AuthCode            VARCHAR(10),
		AuthIdentity		NVARCHAR(10),
		WrittenLang         VARCHAR(10)
	)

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
        IsPrivatePwdSet,
        AuthCode,
	    AuthIdentity,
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
           (CASE WHEN (ISNULL(ali.AppsPrivatePassword,'') <> '') THEN 'Y' ELSE 'N' END) AS IsPrivatePwdSet,
           pmlu.wCode,
           pmlu.wTitle,
		   ma.wWrittenLang
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.mAgent pma ON pma.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
    LEFT JOIN RollsMary.dbo.mLookUp pmlu ON pmlu.wType = 'AUTH_IDENT' AND pmlu.wCode = CASE WHEN (ma.wType = 'AGENT') THEN 'AGENT' WHEN (ma.wType = 'AUTH') THEN ma.wAuthIdentity END
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
		  eust.wDialCode = @pDialCode AND
		  eust.wTel = @pTel AND
		  eust.wType IN ('AGENT','AUTH') AND
		  ma.wStatus IN ('A', 'I') AND
		  ma.wType IN ('AGENT','AUTH') AND
		  eust.wStatus <> 'T'

	SELECT *
	FROM @vRtn vr
	
END














GO
