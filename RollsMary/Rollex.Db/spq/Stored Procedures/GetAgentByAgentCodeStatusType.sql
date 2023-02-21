CREATE PROCEDURE [spq].[GetAgentByAgentCodeStatusType]
(
	@pAgentCode		nvarchar(20)
)
AS
BEGIN
	SELECT * FROM mAgent 
		WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode)
		AND wStatus = 'A'
		AND wType = 'AGENT'
END
