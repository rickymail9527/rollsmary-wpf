SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckAccountInfoApplicationByAgentCodeIn]
(
/*
*/
	@pAgentCodeIn VARCHAR(14),
	@pAlteredAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT aga.RowID
	FROM dbo.AgentApplication AS aga
	INNER JOIN dbo.AccountInfoApplication as aia
		ON aia.RowID = aga.AppRID
	WHERE RecType = 'ACCTINFO_APP' 
		AND RecStatus IN ('W', 'P', 'A', 'F') 
		AND aga.AgentCodeIn = @pAgentCodeIn
		AND aia.AgentCodeIn = @pAlteredAgentCodeIn
END




GO
