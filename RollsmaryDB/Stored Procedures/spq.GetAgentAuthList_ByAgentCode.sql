SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAuthList_ByAgentCode]
	@pAgentCode AS NVARCHAR(500)
AS
BEGIN

	SELECT 
		wAgentCodeIn, wSex, wTel, wCName
	FROM
		dbo.mAgent
	WHERE
		wStatus = 'A'
	AND
		wType = 'AUTH'
	AND
		(wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Display = @pAgentCode)
	ORDER BY
		wCName

END
GO
