SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSTelbAgentWebPw] (
	/*
		版面：代理登入密碼（代理戶口）（UE）

		exec [telb].[SCMv3_GetSMSTelbAgentWebPw] '1000010180'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sSCMv3WebSite NVARCHAR(100),
			@sSCMv3AgentWebSite NVARCHAR(100)


	SELECT @sSCMv3WebSite = ms.wValue
	FROM dbo.mSysTable ms WITH(NOLOCK)
	WHERE ms.wItemCode = 'TELEBET_SCMV3_WEBSITE'

	SELECT @sSCMv3AgentWebSite = ms.wValue
	FROM dbo.mSysTable ms WITH(NOLOCK)
	WHERE ms.wItemCode = 'TELEBET_SCMV3_AGENT_WEBSITE'


	SELECT ma.wAgentCodeIn,
		   ma.wAgentCode,
		   ma.wCName,
		   ma.wAgentCode_Display,
		   ma.wAgentCode_Old,
		   ma.wSex,
		   ISNULL(@sSCMv3WebSite,'') AS wSCMv3WebSite,
		   ISNULL(@sSCMv3AgentWebSite,'') AS wSCMv3AgentWebSite,
		   IIF(ISNULL(ma.wAgentCode_Old,'') = '',ma.wAgentCode,ma.wAgentCode_Old) AS wAgentLoginID,
		   ma.wWebPassword,
		   N'' AS wAgentLoginPW, --解密後的密碼
		   ma.wWrittenLang
	FROM dbo.mAgent ma WITH(NOLOCK)
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
END
GO
