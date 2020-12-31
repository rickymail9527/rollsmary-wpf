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
    SELECT SUM(ISNULL(wOutstandingHKD,0)) AS wTotOutstandingHKD
	FROM dbo.mAgent ma
    LEFT JOIN dbo.mAgentIOU mai ON ma.wAgentCodeIn = mai.wAgentCodeIn AND wRollSource NOT IN ( 'HOLD_STORE' )
    WHERE ma.wAgentCodeIn = @pAgentCodeIn
          
END;
GO
