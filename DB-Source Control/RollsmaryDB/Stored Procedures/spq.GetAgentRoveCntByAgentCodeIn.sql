SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetAgentRoveCntByAgentCodeIn](
	@pAgentCodeIn   AS VARCHAR(14),
	@pCount  	AS INT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT @pCount=COUNT(RowID) FROM mAgentRove WHERE wAgentCodeIn = @pAgentCodeIn ;
    RETURN 0
END 
GO
