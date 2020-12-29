SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentAccWithFrdRelList]
(
/*
	Finance App
	8.6 Get Agent Account with friends relationship List 轉帳-獲取戶口帳戶列表 (連好友關係)

	EXEC [apiGet].[Finance_GetAgentAccWithFrdRelList] @pAgentCodeIn ='1000031235' , @pAgentCode_Target = N'003組 1'
*/
	@pAgentCodeIn		VARCHAR(14),
	@pAgentCode_Target  NVARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn   VARCHAR(14) = @pAgentCodeIn,
			@sAgentCode_Target   NVARCHAR(30) = @pAgentCode_Target

	SELECT  ma.wAgentCode_Old,
			ma.wAgentCodeIn, 
			ma.wCName,
			ma.wType,
			CASE WHEN ma.wAuthIdentity IS NULL		 THEN '' ELSE ma.wAuthIdentity END AS wAuthIdentity,
			CASE WHEN aafl.AgentCodeIn IS NULL		 THEN 'N' ELSE 'Y'  END AS wIsFriend,
			CASE WHEN aafl.AgentCName_Friend IS NULL THEN '' ELSE aafl.AgentCName_Friend END AS wAgentCName_Friend
	FROM  Rollsmary.dbo.mAgent ma 
		LEFT JOIN SUNERP.dbo.FinanceAppsAgentFriendLst aafl
			ON aafl.AgentCodeIn = @sAgentCodeIn AND ma.wAgentCodeIn =  aafl.AgentCodeIn_Friend AND aafl.SysStatus = 'Y'
	WHERE (ma.wAgentCode = @sAgentCode_Target
		OR ma.wAgentCode_Old = @sAgentCode_Target
		OR ma.wAgentCode_Display = @sAgentCode_Target
		OR ma.wAgentCode_Src = @sAgentCode_Target
		OR REPLACE(ma.wAgentCode, ' ', '') = @sAgentCode_Target)
		AND ma.wStatus = 'A'

END



GO
