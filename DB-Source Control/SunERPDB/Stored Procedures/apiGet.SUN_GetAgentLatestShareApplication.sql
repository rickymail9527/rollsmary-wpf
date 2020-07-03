SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentLatestShareApplication]
(   
	  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON

	DECLARE @sRowID BIGINT
	SELECT TOP 1 @sRowID = RowID FROM dbo.AgentApplication WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'M' AND RecType = 'SHARE_APP' ORDER BY UpdDt desc

	EXEC apiGet.SUN_GetShareApplication @pRowID = @sRowID, -- bigint
	                                      @pUserID = NULL -- bigint

END
GO
