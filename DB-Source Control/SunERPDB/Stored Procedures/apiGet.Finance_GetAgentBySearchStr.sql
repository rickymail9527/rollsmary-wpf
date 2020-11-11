SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentBySearchStr]
(
/*
	版面: 1.13 Get Agent By Search Str 獲取戶口帳戶 (按搜索字符串)

	EXEC [apiGet].[Finance_GetAgentBySearchStr] @pAgentSearchStr = N'001組 091015'
*/
	@pAgentSearchStr		NVARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentSearchStr   NVARCHAR(30) = @pAgentSearchStr

	SELECT  ma.wAgentCode,
			ma.wAgentCodeIn, 
			ma.wCName
	FROM  Rollsmary.dbo.mAgent ma 
	WHERE (ma.wAgentCode = @sAgentSearchStr
		OR ma.wAgentCode_Old = @sAgentSearchStr
		OR ma.wAgentCode_Display = @sAgentSearchStr
		OR ma.wAgentCode_Src = @sAgentSearchStr
		OR REPLACE(ma.wAgentCode, ' ', '') = REPLACE(@sAgentSearchStr, ' ', ''))
		AND ma.wStatus = 'A'
		AND ma.wType = 'AGENT'

END


SELECT ma.wAgentCode_Src, * FROM Rollsmary.dbo.mAgent ma  WHERE ma.wAgentCode =  N'001組 091015'
GO
