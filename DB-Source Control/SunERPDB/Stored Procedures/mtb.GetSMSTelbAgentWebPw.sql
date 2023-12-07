SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [mtb].[GetSMSTelbAgentWebPw] (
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
	FROM RollsMary.dbo.mSysTable ms WITH(NOLOCK)
	WHERE ms.wItemCode = 'TELEBET_SCMV3_WEBSITE'

	SELECT @sSCMv3AgentWebSite = ms.wValue
	FROM RollsMary.dbo.mSysTable ms WITH(NOLOCK)
	WHERE ms.wItemCode = 'TELEBET_SCMV3_AGENT_WEBSITE'


	SELECT ma.wAgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode AS AgentCode,
		   ma.wCName AS CName,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wAgentCode_Old AS AgentCode_Old,
		   ma.wSex AS Sex,
		   ISNULL(@sSCMv3WebSite,'') AS SCMv3WebSite,
		   ISNULL(@sSCMv3AgentWebSite,'') AS SCMv3AgentWebSite,
		   IIF(ISNULL(ma.wAgentCode_Old,'') = '',ma.wAgentCode,ma.wAgentCode_Old) AS AgentLoginID,
		   ma.wWebPassword AS WebPassword,
		   N'' AS AgentLoginPW, --解密後的密碼
		   ma.wWrittenLang AS WrittenLang
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
END
GO
