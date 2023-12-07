SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSubAgentForRemark]
(
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;
	--DECLARE @stemp Table (
	--	AgentCodeIn VARCHAR(14)
	--);

	--SELECT * FROM @stemp

	SELECT DISTINCT mal.wAgentCodeIn AS AgentCodeIn FROM dbo.mAgentLevel mal WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND mal.wType = 'AGENT'

END;
GO
