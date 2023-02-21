SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROC [spq].[GetProgramCentreAgent]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;

		EXEC sunerp.spq.GetProgramCentreAgent @pAgentCodeIn = @pAgentCodeIn -- varchar(14)
       
    END
GO
