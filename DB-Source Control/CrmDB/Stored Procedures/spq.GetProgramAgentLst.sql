SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetProgramAgentLst]
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sNow DATE = CONVERT(DATE, dbo.fnUTC8Now());

        SELECT  wAgentCodeIn = pc.AgentCodeIn,
                mc.wLocation
        FROM SUNERP.dbo.ProgramCentre pc WITH(NOLOCK)
        INNER JOIN RollsMary.dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = pc.CompNo
        WHERE pc.RecStatus IN ('R','A')
            --AND @sNow BETWEEN pc.StartDate AND pc.EndDate
        GROUP BY pc.AgentCodeIn, mc.wLocation;
    END
GO
