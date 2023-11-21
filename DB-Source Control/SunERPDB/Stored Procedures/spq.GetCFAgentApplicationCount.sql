SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCFAgentApplicationCount] 
(
	@pCompNo INT
)
AS
    BEGIN
        SET NOCOUNT ON;

	SELECT  
		COUNT(1) AS Total
	FROM dbo.AgentApplication aga
	INNER JOIN dbo.RollingApplication AS ra ON ra.RowID = aga.AppRID AND ra.CompNo = @pCompNo
	WHERE
		aga.RecType = 'ROLLING_APP' AND ra.TokenStatus = 'P'
    END;
GO
