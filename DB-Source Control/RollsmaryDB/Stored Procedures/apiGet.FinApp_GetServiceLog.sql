SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetServiceLog]
(	
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1 esl.RowID,
           esl.wProcessName,
           esl.wLocationGrp,
           esl.wTryRun,
           esl.wLineGrp,
           esl.wYearMth,
           esl.wStartDateTime,
           esl.wEndDateTime,
           esl.wUpdBy,
           esl.wAgentCodeIn 
	FROM dbo.eServiceLog esl WITH (NOLOCK)
	WHERE esl.wAgentCodeIn = @pAgentCodeIn
	ORDER BY esl.wStartDateTime DESC 
END




GO
