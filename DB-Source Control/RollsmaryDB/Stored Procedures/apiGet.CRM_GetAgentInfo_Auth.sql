SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRM_GetAgentInfo_Auth]
(	
	-- exec apiGet.CRM_GetAgentInfo_Auth '','AA9999'
	-- exec apiGet.CRM_GetAgentInfo_Auth '1000010180',''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	declare @sRtnLst as TABLE
	(
		RowID			BIGINT not null,			-- RowID
		wAgentCodeIn	VARCHAR(14),	-- AgentCodeIn
		wAgentCode		NVARCHAR(20),	-- AgentCode
		wAgentCName		NVARCHAR(50),	-- 中文名稱
		wAgentEName		NVARCHAR(30),	-- 英文名稱
		wNickName		NVARCHAR(40),	-- 別名
		wAuthIdentity		VARCHAR(10),	-- 身份
		wAuthIdentityName	NVARCHAR(20),	-- AUTH: 授權人, BOSS: 幕後老闆, STAFF: 伙記, ASSISTANT: 業務發展部助理
											-- FAMILY: 家人, PARTNER: 拍擋 CLIENT: 客人, OWNER: 戶主
		wTel			VARCHAR(150),		-- 電話
		wTelSMS			VARCHAR(200),		-- SMS
		wTelSMS_Roll	VARCHAR(200),		-- SMS for Rolling
		wIDType			VARCHAR(50),		-- 證件類型 
		wIDNo			VARCHAR(50),		-- 證件號碼
		wIDExpireDate	DATE,				-- 證件到期日
		wSpokenLang		VARCHAR(50),		--
		wWrittenLang	VARCHAR(50),		--
		wSex			CHAR(1) not null,			-- 性別 M/F
		wSexCName		NCHAR(1),			-- 性別 男/女
		wBirthDate		DATE,				-- 出生日期
		wAuComm			CHAR(1) not null,
		wAuShopping		CHAR(1) not null,
		wAuStore		CHAR(1) not null,
		wAuIOU			CHAR(1) not null,
		wAuRoom			CHAR(1) not null,
		wAuTicket		CHAR(1) not null,
		wAuExp			CHAR(1) not null,
		wAuStoreBook	CHAR(1) not null,
		wAuOther		CHAR(1) not null,
		wAuOtherRemark	NVARCHAR(100),
		wContactStatus	CHAR(1) not null			-- ?? 
	);
	select * from @sRtnLst
	return	
--*/
	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn NVARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a with (nolock)
		WHERE(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			AND wType = 'AGENT' AND wStatus = 'A'
	END
	--SELECT @sAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
	;WITH cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM dbo.mLookUp mlu
		LEFT JOIN dbo.mAgentAuthAccess maaa
			ON maaa.wAuTypeCode = mlu.wCode
		WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
			AND (
				wAgentCodeIn = @sAgentCodeIn
				OR @sAgentCodeIn = ''
				)
		GROUP BY maaa.wAgentCodeIn
	), cteAgentAuth AS (
		SELECT a.RowID,
			a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName,
			a.wEName,
			a.wNickName,
			a.wAuthIdentity,
			a.wTel,
			a.wTelSMS,
			a.wTelSMS_Roll,
			a.wIDType,
			a.wIDNo,
			a.wIDExpireDate,
			a.wSpokenLang,
			a.wWrittenLang,
			a.wSex,
			a.wBirthDate,
			ISNULL(caa.wAuComm, 'N') AS wAuComm,
			ISNULL(caa.wAuShopping, 'N') AS wAuShopping,
			ISNULL(caa.wAuStore, 'N') AS wAuStore,
			ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
			ISNULL(caa.wAuRoom, 'N') AS wAuRoom,
			a.wAuTicket,
			a.wAuExp,
			a.wAuStoreBook,
			a.wAuOther,
			a.wAuOtherRemark,
			a.wStatus
		FROM mAgent a WITH (NOLOCK)
		LEFT JOIN cteAuthAccess caa
			ON caa.wAgentCodeIn = a.wAgentCodeIn
		WHERE wUpLvlAgentCodeIn = @sAgentCodeIn
			AND wType = 'AUTH'
			AND wStatus = 'A'
	)
	SELECT
		a.RowID
		,a.wAgentCodeIn
		,a.wAgentCode
		,wAgentCName = a.wCName
		,wAgentEName = a.wEName
		,a.wNickName
		,a.wAuthIdentity
		,wAuthIdentityName = luAuthId.wTitle
		,wTel = a.wTel
		,wTelSMS = a.wTelSMS
		,wTelSMS_Roll = a.wTelSMS_Roll
		,a.wIDType
		,a.wIDNo
		,a.wIDExpireDate
		,a.wSpokenLang
		,a.wWrittenLang
		,wSex = a.wSex
		,wSexCName = CASE WHEN a.wSex = 'M' THEN N'男' ELSE N'女' END
		,wBirthDate = a.wBirthDate
		,wAuComm = ISNULL(a.wAuComm, 'N')
		,wAuShopping = ISNULL(a.wAuShopping, 'N')
		,wAuStore = ISNULL(a.wAuStore, 'N')
		,wAuIOU = ISNULL(a.wAuIOU, 'N')
		,wAuRoom = ISNULL(a.wAuRoom, 'N')
		,wAuTicket = ISNULL(a.wAuTicket, 'N')
		,wAuExp = ISNULL(a.wAuExp, 'N')
		,wAuStoreBook = ISNULL(a.wAuStoreBook, 'N')
		,wAuOther = ISNULL(a.wAuOther, 'N')
		,a.wAuOtherRemark
		,wContactStatus = a.wStatus
	FROM cteAgentAuth AS a
	LEFT JOIN mLookUp luAuthId with (nolock)
		ON a.wAuthIdentity = luAuthId.wCode
			AND luAuthId.wType = 'ACCT_AUTHTYPE'
			AND luAuthId.wActive = 'Y'
END
GO
GRANT EXECUTE ON  [apiGet].[CRM_GetAgentInfo_Auth] TO [ITUserSU]
GO
