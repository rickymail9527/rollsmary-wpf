SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentMDByAgentCodeIn]
(
	@pAgentCodeIn	VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sRowID					BIGINT = 0;
	        
	--DECLARE @sReturnRowID TABLE (
	--    RowID		BIGINT
	--)

	--SELECT RowID from @sReturnRowID
	--RETURN
	
	
	SELECT 
		TOP 1 @sRowID = RowID 
	FROM 
		[dbo].[AgentMD]
	WHERE
		AgentCodeIn = @pAgentCodeIn
	AND
		RecStatus = 'C'
	ORDER BY UpdDt DESC

	SELECT @sRowID AS RowID
END
GO
