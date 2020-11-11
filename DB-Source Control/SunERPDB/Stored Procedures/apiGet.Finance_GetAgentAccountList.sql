SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentAccountList]
(
/*
	版面: 1.6.GetAgentAccountList 獲取戶口帳戶列表

	EXEC [apiGet].[Finance_GetAgentAccountList] @pAgentCode = N'678組 2321'
*/
	@pAgentCode		NVARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCode   NVARCHAR(30) = @pAgentCode

	SELECT  CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCode_Old WHEN (ma.wType = 'AUTH') THEN pma.wAgentCode_Old END AS ParentAgentCode_Old,
			CASE WHEN (ma.wType = 'AGENT') THEN ma.wAgentCodeIn WHEN (ma.wType = 'AUTH') THEN pma.wAgentCodeIn END AS ParentAgentCodeIn,
		    CASE WHEN (ma.wType = 'AGENT') THEN ma.wCName WHEN (ma.wType = 'AUTH') THEN pma.wCName END AS ParentAgentCName,
			ma.wAgentCode_Old,
			ma.wAgentCodeIn, 
			ma.wCName,
			ma.wType,
			CASE WHEN ma.wAuthIdentity IS NULL THEN '' ELSE ma.wAuthIdentity END AS wAuthIdentity
	FROM  Rollsmary.dbo.mAgent ma 
	INNER JOIN Rollsmary.dbo.mAgent pma ON pma.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE (ma.wAgentCode = @sAgentCode
		OR ma.wAgentCode_Old = @sAgentCode
		OR ma.wAgentCode_Display = @sAgentCode
		OR ma.wAgentCode_Src = @sAgentCode
		OR REPLACE(ma.wAgentCode, ' ', '') = @sAgentCode)
		AND ma.wStatus = 'A'

END



GO
