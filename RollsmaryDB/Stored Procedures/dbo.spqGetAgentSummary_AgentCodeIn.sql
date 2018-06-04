SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_AgentCodeIn]
(
	@pAgentCodeIn	AS VARCHAR(14),
	@pYear		AS varchar(4),
	@pMonth		AS varchar(2),
	@pAgentCode	AS nvarchar(20) OUTPUT,
	@pCName		AS nvarchar(30) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dAgentCodeIn AS VARCHAR(14);
	
	SELECT @dAgentCodeIn = wAgentCodeIn, @pAgentCode = wAgentCode, @pCName = wCName 
			FROM mAgent 
		WHERE wAgentCodeIn = @pAgentCodeIn;

	-- Insert statements for procedure here
	EXEC [dbo].[spqGetAgentSummary_AmountByCage]
	--(
		@pAgentCodeIn	= @dAgentCodeIn,
		@pYear			= @pYear,
		@pMonth			= @pMonth,
		@pCardCodeIn    = '';
	--)
END



GO
