SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SC_GetAgentInfo_Auth]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	戶口概況 - 戶主+授權人名單
	*/

	-- exec apiGet.SC_GetAgentInfo_Auth '','AA9999'
	-- exec apiGet.SC_GetAgentInfo_Auth '1000010180',''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn	VARCHAR(14),	-- AgentCodeIn
		wAgentCode		NVARCHAR(20),	-- AgentCode
		wAgentCName		NVARCHAR(50),	-- Agent中文名稱
		wNickName		NVARCHAR(40),	-- Agent 別名
		wAuthIdentity		VARCHAR(10),	-- 身份
		wAuthIdentityName	NVARCHAR(20),	-- AUTH: 授權人, BOSS: 幕後老闆, STAFF: 伙記, ASSISTANT: 業務發展部助理
											-- FAMILY: 家人, PARTNER: 拍擋 CLIENT: 客人, OWNER: 戶主
		wAgentAcctType		VARCHAR(10),	-- 級別, 1 - 7 see below
		wAgentAcctTypeName	NVARCHAR(5),	-- 1:太陽客戶, 2:金太陽, 3:卓越, 4:非凡, 5:奇蹟, 6:傳奇, 7:至尊
		wTelSMS			VARCHAR(200),		-- 電話
		wBirthDate		DATE,				-- 出生日期
		wSex			CHAR(1),			-- 性別 M/F
		wSexCName		NCHAR(1),			-- 性別 男/女
		wAddress		NVARCHAR(200)		-- 地址
	);
	select * from @sRtnLst
	return	
	--*/
	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a 
		WHERE(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			AND wType = 'AGENT' AND wStatus = 'A'
	END
	--SELECT @sAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT 
		a.wAgentCodeIn
		,a.wAgentCode
		,wAgentCName = a.wCName
		,a.wNickName
		,a.wAuthIdentity
		,wAuthIdentityName = luAuthId.wTitle
		,a.wAccountType
		,wAccountTypeName = luAccountType.wTitle
		,wTelSMS = a.wTelSMS
		,wBirthDate = a.wBirthDate
		,wSex = a.wSex
		,wSexCName = CASE WHEN a.wSex = 'M' THEN N'男' ELSE N'女' END
		,wAddress = a.wAddress
	FROM (
		SELECT * FROM mAgent a WHERE 
			wUpLvlAgentCodeIn = @sAgentCodeIn AND wType = 'AUTH'
		AND wStatus = 'A'
		) AS a
	LEFT JOIN mLookUp luAccountType
		ON a.wAccountType = luAccountType.wCode
			AND luAccountType.wType = 'AGENT_ACCT_TYPE'
			AND luAccountType.wActive = 'Y'
	LEFT JOIN mLookUp luAuthId
		ON a.wAuthIdentity = luAuthId.wCode
			AND luAuthId.wType = 'ACCT_AUTHTYPE'
			AND luAuthId.wActive = 'Y'
END
GO
GRANT EXECUTE ON  [apiGet].[SC_GetAgentInfo_Auth] TO [ITUserSU]
GO
