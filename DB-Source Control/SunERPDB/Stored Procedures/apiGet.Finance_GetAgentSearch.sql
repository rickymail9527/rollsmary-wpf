SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentSearch]
(
/*
	版面: 15.5 Get Agent Search Result 獲取戶口搜索結果

	EXEC [apiGet].[Finance_GetAgentSearch] @pAgentSearchStr = N'AB771', @pTop = 100
*/
	@pAgentSearchStr		NVARCHAR(30),
	@pTop                   INT
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP (@pTop) ma.wAgentCode,
			           ma.wAgentCodeIn, 
			           ma.wCName,
			           ma.wType,
			           ma.wAuthIdentity
	FROM  Rollsmary.dbo.mAgent ma 
	WHERE ma.wAgentLevel >= 3
	AND (ma.wAgentCode LIKE '%' + @pAgentSearchStr + '%'
		 OR ma.wCName LIKE  '%' + @pAgentSearchStr + '%'
		 OR ma.wAgentCode_Old LIKE '%' + @pAgentSearchStr + '%')
		 AND ma.wStatus = 'A'
		 AND ma.wType IN ('AGENT', 'AUTH')

END
GO
