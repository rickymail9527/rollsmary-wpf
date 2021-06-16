SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileConditionSetList] (
	@pAgentCodeIn VARCHAR(14) = ''

	/*
	2019-06-28 更改取下線方式
	2019-08-05 處理AgentCName為空問題

	exec [spq].[GetAgentProfileConditionSetList] '1000010180'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		ISNULL(apcs.RowID, 0) AS RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
		CONCAT(ma.wAgentCode, ' | ', ma.wCName) AS AgentCodeDisplay,
		ma.wAgentCode AS AgentCode,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Src AS AgentCode_Src,
		ISNULL(ma.wCName,'') AS AgentCName,
		IIF(ma.wAgentCodeIn = @pAgentCodeIn, 'Y', 'N') AS IsUpLvlAgent,
		ISNULL(apcs.IsDefaultSetting, 'Y') AS IsDefaultSetting
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN dbo.AgentProfileConditionSet apcs
		ON apcs.AgentCodeIn = ma.wAgentCodeIn
		AND apcs.RecStatus = 'A'
		AND apcs.ProfileTranType = 'I'
	WHERE (
			ma.wAgentCodeIn = @pAgentCodeIn
			OR ma.wUpLvlAgentCodeIn = @pAgentCodeIn
			)
		AND ma.wType = 'AGENT'
		AND ma.wStatus IN ('A','I')
		AND ma.wIsShareGrp = ''

END



GO
