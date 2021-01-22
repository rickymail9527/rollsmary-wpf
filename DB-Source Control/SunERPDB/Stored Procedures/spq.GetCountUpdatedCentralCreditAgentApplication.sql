SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCentralCreditAgentApplication] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的場面提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
	
	SELECT 
		COUNT(1) AS RecCount,
		MAX(aga.UpdDt) AS UpdDT,
		MAX(mu.wCName) AS UpdByName
	FROM [SUNERP].[dbo].[AgentApplication] aga
	LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON aga.UpdBy = mu.RowID
	WHERE 
		aga.RecStatus IN ('A', 'F')
	AND
		aga.RecType IN ('PENALTY_APP', 'RETURNCOMM_APP')
END;

GO
