SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSubLevelList_ByAgentCodeIn]
(
	@pAgentCodeIn varchar(14),
	@pType char(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode_Old, ma.wCName, ma.wEName, ma.wType, ma.wUpdDt
	FROM dbo.mAgent ma
	WHERE (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT')
	AND ma.wStatus = 'A'
	ORDER BY wType, wUpdDt DESC
END
GO
