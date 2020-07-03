SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentListByUpLvlAgentCodeIn]
(
/*
	版面:SUN API: 18.11 OP#30231  取得下線戶口List
  2019-06-28 Create

  exec [apiGet].[SUN_GetAgentListByUpLvlAgentCodeIn] '1000010180'
   
*/
   @pLvlAgentCodeIn	 VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT ma.wAgentCodeIn AS AgentCodeIn,
		CONCAT (
			ma.wAgentCode,
			' | ',
			ma.wCName
			) AS AgentCodeDisplay,
		ma.wAgentCode AS AgentCode,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Src AS AgentCode_Src,
		ma.wCName AS AgentCName
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wUpLvlAgentCodeIn = @pLvlAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus IN ('A', 'I')
		AND ma.wIsShareGrp = ''

END
GO
