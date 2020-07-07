SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentLatestSpecificCommissionApplication]
(   
	  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON

	DECLARE @sRowID BIGINT
	SELECT TOP 1 @sRowID = RowID FROM dbo.AgentApplication WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'M' AND RecType = 'SPECIFICCOMM_APP' ORDER BY UpdDt desc

	EXEC apiGet.SUN_GetSpecificCommissionApplication @pRowID = @sRowID, -- bigint
	                                      @pUserID = NULL -- bigint

END
GO
