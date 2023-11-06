SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[RS_APP_GetUserByRowId]
(				
   @pRowID VARCHAR(25)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1  @pRowID AS UserID, 
		IIF([aau].[Status] = 'A', 1, 0) AS [IsActive] 
	FROM dbo.AgentAppUser aau
	WHERE aau.DialCode + '-' + aau.Tel  = @pRowID

END
GO
