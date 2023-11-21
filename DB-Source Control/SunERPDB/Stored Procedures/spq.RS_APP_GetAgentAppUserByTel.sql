SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[RS_APP_GetAgentAppUserByTel]
(				
   @pDialCode VARCHAR(5),
   @pTel VARCHAR(20) 
)
AS
BEGIN
	SET NOCOUNT ON;
						 
	SELECT TOP 1  @pDialCode + '-' + @pTel AS RowID
	FROM dbo.AgentAppUser aau
	WHERE aau.DialCode = @pDialCode
	AND aau.Tel = @pTel

END
GO
