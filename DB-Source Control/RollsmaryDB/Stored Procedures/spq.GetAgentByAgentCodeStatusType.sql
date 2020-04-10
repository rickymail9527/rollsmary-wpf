SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
GO
