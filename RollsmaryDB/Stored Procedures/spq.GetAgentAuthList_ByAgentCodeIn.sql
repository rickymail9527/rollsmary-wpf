SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentAuthList_ByAgentCodeIn]
(
	@pAgentCodeIn varchar(14),
	@pType char(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wEName, ma.wType,ma.wUpdDt
	FROM dbo.mAgent ma
	WHERE ((ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH') OR (ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT'))
	AND ma.wStatus = 'A'
	ORDER BY wType, ma.wUpdDt DESC
END
GO
