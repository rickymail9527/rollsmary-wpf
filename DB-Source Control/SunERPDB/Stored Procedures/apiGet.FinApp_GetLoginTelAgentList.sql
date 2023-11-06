SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLoginTelAgentList]
(
/*
	EXEC [apiGet].[FinApp_GetLoginTelAgentList] @pDialCode = '853',      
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
		WrittenLang         VARCHAR(10),
		IsForSwitchAcct		BIT,
		RecType				VARCHAR(20)
	)

	DECLARE @sAuthIdentList TABLE(
		wType VARCHAR(15),
		wAuthIdentity VARCHAR(30),
		wSeqNo INT
	)

	INSERT INTO @sAuthIdentList
	(
	    wType,
	    wAuthIdentity,
	    wSeqNo
	)
	VALUES
	( 'AGENT', 'AGENT',  1 ),
	( 'AUTH', 'OWNER',  2 ),
	( 'AUTH', 'BOSS',  3 ),
	( 'AUTH', 'AUTH',  4 ),
	( 'AUTH', 'APPSAUTH',  5 ),
	( 'AUTH', 'STAFF',  6 ),
	( 'AUTH', 'PARTNER',  7 ),
	( 'AUTH', 'FAMILY',  8 ),
	( 'AUTH', 'PERSONAL',  9 ),
	( 'AUTH', 'LIMOAUTH',  10 ),
	( 'AUTH', 'WARRANTOR',  11 ),
	( 'AUTH', 'DIRECTOR',  12 ),
	( 'AUTH', 'ASSISTANT',  13 ),
	( 'AUTH', 'CLIENT',  14 ),
	( 'AUTH', 'CRM_CUST',  15 ),
	( 'AUTH', 'MARKETNG',  16 ),
	( 'AUTH', 'MDBOSS',  17 )
	
	;WITH cteDisplayAcct AS (
		SELECT ma.wAgentCode, MIN(wSeqNo) AS wSeqNo
		FROM Rollsmary.dbo.eUsrSMSTel eust
		INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
		LEFT JOIN @sAuthIdentList sail ON CASE WHEN (ma.wType = 'AGENT') THEN 'AGENT' WHEN (ma.wType = 'AUTH') THEN ma.wAuthIdentity END = sail.wAuthIdentity
		WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
			eust.wDialCode = @pDialCode AND
			eust.wTel = @pTel AND
			eust.wType IN ('AGENT','AUTH') AND
			ma.wStatus IN ('A', 'I') AND
			ma.wType IN ('AGENT','AUTH') AND
			eust.wStatus <> 'T'
		GROUP BY ma.wAgentCode
	),
	agentInfos AS
   (    SELECT eust.wAgentCodeIn, eust.wDialCode, eust.wTel, 'MARY' AS RecType
		FROM   RollsMary.dbo.eUsrSMSTel eust
		WHERE  eust.wSMSGrp = 'TEL_GRP_APP'
			AND eust.wDialCode = @pDialCode
			AND eust.wTel = @pTel
			AND eust.wType IN ( 'AGENT', 'AUTH' )
			AND eust.wStatus <> 'T'
		UNION --OP#44724,新增設定APP 授權人
		SELECT         aa.AppAuthAgentCodeIn AS wAgentCodeIn, aa.DialCode AS wDialCode, aa.Tel AS wTel, 'APPAUTH' AS RecType
		FROM           dbo.SupremeAppAuthSettingDtl aa
			INNER JOIN RollsMary.dbo.eUsrSMSTel eust --check the give auth not term-ed
						ON aa.AgentCodeIn = eust.wAgentCodeIn
						AND aa.DialCode = eust.wDialCode
						AND aa.Tel = eust.wTel
						AND eust.wStatus <> 'T'
		WHERE          aa.AppAuthDialCode = @pDialCode AND aa.AppAuthTel = @pTel AND aa.RecStatus = 'A')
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
		WrittenLang,
		IsForSwitchAcct,
		RecType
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
		   ma.wWrittenLang,
		   IIF(cda.wAgentCode IS NULL, 0, 1),
		    ai.RecType --OP#44724,新增APP 授權
	FROM agentInfos ai
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = ai.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.mAgent pma ON pma.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
    LEFT JOIN RollsMary.dbo.mLookUp pmlu ON pmlu.wType = 'AUTH_IDENT' AND pmlu.wCode = CASE WHEN (ma.wType = 'AGENT') THEN 'AGENT' WHEN (ma.wType = 'AUTH') THEN ma.wAuthIdentity END
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = ai.wDialCode AND ali.Tel = ai.wTel AND ali.IsActive = 'Y'
	LEFT JOIN @sAuthIdentList sail ON CASE WHEN (ma.wType = 'AGENT') THEN 'AGENT' WHEN (ma.wType = 'AUTH') THEN ma.wAuthIdentity END = sail.wAuthIdentity
	LEFT JOIN cteDisplayAcct cda ON cda.wAgentCode = ma.wAgentCode AND cda.wSeqNo = sail.wSeqNo
	WHERE ma.wStatus IN ('A', 'I') AND
		  ma.wType IN ('AGENT','AUTH');
	
	SELECT        vr.*
	FROM          @vRtn vr
		LEFT JOIN @vRtn vr_MARY
				  ON vr_MARY.ParentAgentCodeIn = vr.ParentAgentCodeIn
				 AND vr_MARY.RecType ='MARY' AND vr.RecType = 'APPAUTH'
	WHERE         vr_MARY.AgentCodeIn IS NULL; --filter out app auth same account already created in mary
	
END














GO
