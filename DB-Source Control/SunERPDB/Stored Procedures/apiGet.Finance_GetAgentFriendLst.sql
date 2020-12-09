SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentFriendLst] ( 
	/*
		Finance App
		8.2 Get Agent Friend Lst 轉帳-我的好友

		EXEC [apiGet].[Finance_GetAgentFriendLst] '1000010180'
	*/
	@pAgentCodeIn			VARCHAR(14)

)
AS
BEGIN
	SET NOCOUNT ON;
  

	SELECT  aafl.CrtTimestamp,
            aafl.AgentCodeIn AS AgentCodeIn,
			ma.wAgentCode AS AgentCode,
			ma.wCName AS CName,
			ma.wAgentCode_Old AS AgentCode_Old,
			ma.wAgentCode_Display  AS AgentCode_Display,
            aafl.AgentCodeIn_Friend  AS AgentCodeIn_Friend,
			mab.wAgentCode  AS AgentCode_Friend,
			aafl.AgentCName_Friend AS CName_Friend,
			mab.wAgentCode_Old AS AgentCode_Old_Friend,
			mab.wAgentCode_Display  AS AgentCode_Display_Friend
	FROM [SUNERP].[dbo].[FinanceAppsAgentFriendLst] aafl
		LEFT JOIN Rollsmary.dbo.mAgent ma 
			ON ma.wAgentCodeIn = aafl.AgentCodeIn 
		LEFT JOIN Rollsmary.dbo.mAgent mab 
			ON mab.wAgentCodeIn = aafl.AgentCodeIn_Friend 
	WHERE aafl.AgentCodeIn = @pAgentCodeIn 
		AND aafl.SysStatus = 'Y'

END
GO
