SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingApplicationAgent_ByAPPRID]
(
	@pAPPRID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @sAPPRID BIGINT = @pAPPRID

	SELECT raa.RowID, raa.AgentCodeIn, ma.wAgentCode_Display AS AgentCode_Display, ma.wCName AS CName
	FROM sunerp.dbo.AgentApplication aa
	INNER JOIN sunerp.dbo.RollingApplication ra
	ON aa.AppRID = ra.RowID
	INNER JOIN dbo.RollingApplicationAgent raa
	ON ra.RowID = raa.RefRID
	AND raa.RecStatus = 'A'
	INNER JOIN RollsMary.dbo.mAgent ma
	ON raa.AgentCodeIn = ma.wAgentCodeIn
	WHERE aa.RowID = @pAPPRID
	ORDER BY raa.CrtTimestamp;


END
GO
