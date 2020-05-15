SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetProgramLst]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  pc.RowID, 
                wRefNo  = p.RefNo,
                wName   = p.ProgramName, 
                wStatus = IIF(pc.RecStatus <> 'T' AND p.RecStatus <> 'T', 'A', 'T'),
                wStatus = IIF(pc.RecStatus IN ('R','A') AND p.RecStatus IN ('R','A'), 'A', 'T')
        FROM SUNERP.dbo.ProgramCentre pc WITH(NOLOCK)
        INNER JOIN SUNERP.dbo.Program p WITH(NOLOCK) ON p.RowID = pc.ProgramRID
        WHERE pc.AgentCodeIn = @pAgentCodeIn;
    END
GO
