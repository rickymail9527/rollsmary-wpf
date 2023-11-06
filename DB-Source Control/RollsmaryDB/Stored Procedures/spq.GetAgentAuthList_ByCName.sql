SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAuthList_ByCName] (
	@pCName AS NVARCHAR(500),
	@pType AS VARCHAR(50)
)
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
		wCName = @pCName
	AND
		@pType = '' OR wType = @pType
	ORDER BY
		wCName

END
GO
