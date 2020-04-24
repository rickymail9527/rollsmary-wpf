SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetProgramCentreAgent]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  RowID = pc.RowID, 
                RefNo  = pc.RefNo,
                ProgramName   = p.ProgramName, 
                RecStatus = pc.RecStatus
        FROM SUNERP.dbo.ProgramCentre pc WITH(NOLOCK)
        INNER JOIN SUNERP.dbo.Program p WITH(NOLOCK) ON p.RowID = pc.ProgramRID
		--INNER JOIN sunerp.dbo.ProgramGroup pg ON p.ProgramGroupRID = pg.RowID
        WHERE pc.AgentCodeIn = @pAgentCodeIn
		AND pc.RecStatus IN ('R','A')
		--AND p.RecStatus IN ('R','A')
		--AND pg.RecStatus IN ('R','A')
    END

GO
