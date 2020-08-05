SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentLatestReturnedCommissionApplication]
(   
	  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON

	DECLARE @sRowID BIGINT
	SELECT TOP 1 @sRowID = RowID FROM dbo.AgentApplication WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'M' AND RecType = 'RETURNCOMM_APP' ORDER BY UpdDt desc

	EXEC apiGet.SUN_GetReturnedCommissionApplication @pRowID = @sRowID, -- bigint
	                                      @pUserID = NULL -- bigint

END
GO
