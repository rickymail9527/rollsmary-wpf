SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentIOUOutstandingHKD]
(@pAgentCodeIn AS VARCHAR(14) = '')
WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SUM(wOutstandingHKD) AS TotOutstandingHKD
    FROM RollsMary.dbo.mAgentIOU
    WHERE wAgentCodeIn = @pAgentCodeIn
          AND wRollSource NOT IN ( 'HOLD_STORE' );
END;


GO
