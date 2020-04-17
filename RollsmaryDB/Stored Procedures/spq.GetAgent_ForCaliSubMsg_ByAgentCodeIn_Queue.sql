SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgent_ForCaliSubMsg_ByAgentCodeIn_Queue]
(
/*Only Get少量Field用于subMsg*/
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT wAgentCode, wCName, wLineGrp 
		FROM [dbo].[mAgent]
		WHERE wAgentCodeIn = @pAgentCodeIn;
END
GO
