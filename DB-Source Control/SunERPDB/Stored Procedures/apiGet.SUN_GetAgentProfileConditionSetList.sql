SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileConditionSetList]
(
   /*
	  API>SUNV2  18.6.1 Get Agent Profile IndeAgentSet List  獲取下線獨立戶口設置列表 
	  2019-06-28  更改取下線方式
	  2019-08-04 12:29:13 Fix重複數據(重複數據來自MARY_GENAGENTPROFILECONDITIONSET_FIRSTTIME)

	  exec [apiGet].[SUN_GetAgentProfileConditionSetList] '1000010180'
	*/
	@pUplvlAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode AS AgentCode,
		ma.wCName AS AgentCName,
		ISNULL(apcs.ProfileTranType, 'I') AS ProfileTranType,
		ISNULL(apcs.IsDefaultSetting, 'Y') AS IsDefaultSetting
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.AgentProfileConditionSet apcs WITH(NOLOCK)
		ON apcs.AgentCodeIn = ma.wAgentCodeIn
		AND apcs.RecStatus = 'A'
		AND apcs.ProfileTranType = 'I'
	WHERE (
			ma.wAgentCodeIn = @pUplvlAgentCodeIn
			OR ma.wUpLvlAgentCodeIn = @pUplvlAgentCodeIn
			)
		AND ma.wType = 'AGENT'
		AND ma.wStatus IN ('A','I')
		AND ma.wIsShareGrp = ''
	GROUP BY ma.wAgentCodeIn,ma.wAgentCode,ma.wCName,ISNULL(apcs.ProfileTranType, 'I'),ISNULL(apcs.IsDefaultSetting, 'Y')
		   
END
GO
