SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileSetEnableAppsList]
/*
	版面: 戶口 -> 股東下線設定  已開啓股東列表
	
	OP#36247 股東下線設定新增已開啓股東列表

	exec  [spq].[GetAgentProfileSetEnableAppsList]
*/

AS
BEGIN
　　SET NOCOUNT ON ;

	SELECT aps.AgentCodeIn, ma.wAgentCode_Display AS AgentCode_Display, ma.wCName AS AgentCName , aps.EnableAppsSetting, aps.UpdDT, ma.wStatus AS AgentStatus
		FROM SUNERP.dbo.AgentProfileSet aps
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = aps.AgentCodeIn
		WHERE aps.EnableAppsSetting = 'Y'
		ORDER BY ma.wAgentCode_Display;

END
GO
