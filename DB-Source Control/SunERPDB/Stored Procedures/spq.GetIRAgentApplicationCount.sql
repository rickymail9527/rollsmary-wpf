SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIRAgentApplicationCount] 
(
	@pCompNo INT
)
AS
    BEGIN
        SET NOCOUNT ON;

	SELECT  
		COUNT(1) AS Total
	FROM dbo.AgentApplication aga
	INNER JOIN dbo.InstantRebateApplication AS ira ON ira.RowID = aga.AppRID AND ira.CompNo = @pCompNo
	WHERE
		aga.RecType = 'INSREBATE_APP' AND ira.TokenStatus = 'P'
    END;
GO
