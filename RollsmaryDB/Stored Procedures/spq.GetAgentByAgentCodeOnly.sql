SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByAgentCodeOnly]
	/*
	EXEC [dbo].[GetAgentByAgentCodeOnly] N'001組 12', ''
	*/
	@pAgentCode NVARCHAR(20),
	@pLineGrp	VARCHAR(50)
AS
BEGIN
	SELECT * FROM mAgent WHERE wAgentCode = @pAgentCode AND wStatus = 'A' AND wType = 'AGENT'
	AND (wLineGrp = @pLineGrp OR @pLineGrp = '')
END
GO
